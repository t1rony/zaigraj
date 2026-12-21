import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:zaigraj/src/utils/rezultat.dart';
import 'package:zaigraj/src/models/uporabnik.dart';

class StoritevPrijave extends ChangeNotifier {
  static final StoritevPrijave instance = StoritevPrijave._internal();
  factory StoritevPrijave() => instance;

  final _firebaseAuth = FirebaseAuth.instance;
  final _baza = FirebaseFirestore.instance;

  late final CollectionReference<Uporabnik> _uporabniki = _baza
      .collection('uporabniki')
      .withConverter<Uporabnik>(
    fromFirestore: Uporabnik.fromFirestore,
    toFirestore: (user, _) => user.toFirestore(),
  );

  Uporabnik? _profil;
  StreamSubscription<DocumentSnapshot<Uporabnik>>? _narocninaProfila;
  bool _isLoading = true;
  int _sessionGeneration = 0;

  bool _registering = false;
  Failure<void>? _profileFailure;
  Failure<void>? get profileFailure => _profileFailure;

  StoritevPrijave._internal() {
    _firebaseAuth.authStateChanges().listen(_spremljajProfil);
  }

  void ponovnoNaloziProfil() => _spremljajProfil(trenutniUporabnik);

  void _spremljajProfil(User? user) {
    final generation = ++_sessionGeneration;
    unawaited(_narocninaProfila?.cancel());
    _narocninaProfila = null;
    _profil = null;
    _profileFailure = null;
    _isLoading = user != null;
    notifyListeners();

    // Registration writes the profile after Firebase signs the user in.
    if (user == null || _registering) return;

    _narocninaProfila = _uporabniki
        .doc(user.uid)
        .snapshots()
        .listen(
          (snapshot) {
        if (generation != _sessionGeneration) return;
        try {
          final profile = snapshot.data();
          if (profile == null) throw StateError('Missing user profile');
          _profil = profile;
        } catch (error, stack) {
          _profileFailed(error, stack);
          return;
        }
        _profileFailure = null;
        _isLoading = false;
        notifyListeners();
      },
      onError: (Object error, StackTrace stack) {
        if (generation == _sessionGeneration) _profileFailed(error, stack);
      },
    );
  }

  void _profileFailed(Object error, StackTrace stack) {
    _profil = null;
    _isLoading = false;
    _profileFailure = Failure<void>(error, stack);
    if (kDebugMode) {
      debugPrintStack(label: 'Profile: $error', stackTrace: stack);
    }
    notifyListeners();
  }

  User? get trenutniUporabnik => _firebaseAuth.currentUser;
  Uporabnik? get profil => _profil;
  bool get isLoading => _isLoading;
  bool get _isAuthenticated => trenutniUporabnik != null;
  bool get _hasValidProfile => profil != null;
  bool get jePrijavljen => _isAuthenticated && _hasValidProfile;
  bool get jeIgralec => _profil?.vloga == VlogaUporabnika.igralec;

  Future<Rezultat<void>> prijava(String email, String geslo) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(email: email, password: geslo);
      return const Success(null);
    } catch (error, stackTrace) {
      return Failure(error, stackTrace);
    }
  }

  Future<Rezultat<void>> registracija({
    required String ime,
    required String priimek,
    required String email,
    required String geslo,
  }) async {
    User? createdUser;
    _registering = true;

    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: geslo,
      );
      createdUser = credential.user!;

      final fullName = '$ime $priimek';
      await createdUser.updateDisplayName(fullName);

      final appUser = Uporabnik(
        ime: ime,
        priimek: priimek,
        email: email,
        vloga: VlogaUporabnika.igralec,
      );
      await _uporabniki.doc(createdUser.uid).set(appUser);

      return const Success(null);
    } catch (error, stackTrace) {
      if (createdUser != null) {
        try {
          await createdUser.delete();
        } catch (deleteError, deleteStackTrace) {
          return Failure(
            FirebaseAuthException(code: 'incomplete-registration'),
            deleteStackTrace,
          );
        }
      }
      return Failure(error, stackTrace);
    } finally {
      _registering = false;
      if (createdUser != null || _isLoading) _spremljajProfil(trenutniUporabnik);
    }
  }

  Future<void> odjava() async {
    await _firebaseAuth.signOut();
  }

  // Future<void> resetPassword(String email) async {
  //   await _auth.sendPasswordResetEmail(email: email);
  // }
}