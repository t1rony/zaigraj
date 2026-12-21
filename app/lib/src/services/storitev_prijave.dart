import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:zaigraj/src/utils/rezultat.dart';
import 'package:zaigraj/src/models/uporabnik.dart';

class AuthService extends ChangeNotifier {
  static final AuthService instance = AuthService._internal();
  factory AuthService() => instance;

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  late final CollectionReference<AppUser> _users = _db
      .collection('uporabniki')
      .withConverter<AppUser>(
    fromFirestore: AppUser.fromFirestore,
    toFirestore: (user, _) => user.toFirestore(),
  );

  AppUser? _userData;
  StreamSubscription<DocumentSnapshot<AppUser>>? _userSubscription;
  bool _isLoading = true;
  int _sessionGeneration = 0;

  bool _registering = false;
  Failure<void>? _profileFailure;
  Failure<void>? get profileFailure => _profileFailure;

  AuthService._internal() {
    _auth.authStateChanges().listen(_watchProfile);
  }

  void retryProfile() => _watchProfile(currentUser);

  void _watchProfile(User? user) {
    final generation = ++_sessionGeneration;
    unawaited(_userSubscription?.cancel());
    _userSubscription = null;
    _userData = null;
    _profileFailure = null;
    _isLoading = user != null;
    notifyListeners();

    // Registration writes the profile after Firebase signs the user in.
    if (user == null || _registering) return;

    _userSubscription = _users
        .doc(user.uid)
        .snapshots()
        .listen(
          (snapshot) {
        if (generation != _sessionGeneration) return;
        try {
          final profile = snapshot.data();
          if (profile == null) throw StateError('Missing user profile');
          _userData = profile;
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
    _userData = null;
    _isLoading = false;
    _profileFailure = Failure<void>(error, stack);
    if (kDebugMode) {
      debugPrintStack(label: 'Profile: $error', stackTrace: stack);
    }
    notifyListeners();
  }

  User? get currentUser => _auth.currentUser;
  AppUser? get userData => _userData;
  bool get isLoading => _isLoading;
  bool get _isAuthenticated => currentUser != null;
  bool get _hasValidProfile => userData != null;
  bool get isLoggedIn => _isAuthenticated && _hasValidProfile;
  bool get isPlayer => _userData?.vloga == UserRole.igralec;

  Future<Rezultat<void>> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return const Success(null);
    } catch (error, stackTrace) {
      return Failure(error, stackTrace);
    }
  }

  Future<Rezultat<void>> register({
    required String name,
    required String surname,
    required String email,
    required String password,
  }) async {
    User? createdUser;
    _registering = true;

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      createdUser = credential.user!;

      final fullName = '$name $surname';
      await createdUser.updateDisplayName(fullName);

      final appUser = AppUser(
        ime: name,
        priimek: surname,
        email: email,
        vloga: UserRole.igralec,
      );
      await _users.doc(createdUser.uid).set(appUser);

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
      if (createdUser != null || _isLoading) _watchProfile(currentUser);
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  // Future<void> resetPassword(String email) async {
  //   await _auth.sendPasswordResetEmail(email: email);
  // }
}