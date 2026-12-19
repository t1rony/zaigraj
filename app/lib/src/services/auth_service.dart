import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:zaigraj/src/utils/result_failure.dart';
import 'package:zaigraj/src/models/uporabnik.dart';

bool isNameValid(String value) {
  final name = value.trim();
  return name.isNotEmpty && name.length <= 50;
}

bool isEmailValid(String email) {
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());
}

bool isPasswordValid(String password) => password.length >= 8;

bool isEmailAndPasswordValid({
  required String email,
  required String password,
}) =>
    isEmailValid(email) && isPasswordValid(password);

bool isNameAndSurnameValid({required String name, required String surname}) =>
    isNameValid(name) && isNameValid(surname);

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;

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

  AuthService._internal() {
    _auth.authStateChanges().listen((user) {
      _sessionGeneration++;
      final currentGeneration = _sessionGeneration;

      unawaited(_userSubscription?.cancel());
      _userSubscription = null;
      _userData = null;

      if (user == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      _isLoading = true;
      notifyListeners();

      _userSubscription = _users.doc(user.uid).snapshots().listen(
            (snapshot) {
          if (currentGeneration != _sessionGeneration) return;
          try {
            _userData = snapshot.exists ? snapshot.data() : null;
          } catch (e) {
            _userData = null;
            debugPrint('Invalid user profile: $e');
          }

          _isLoading = false;
          notifyListeners();
        },
        onError: (Object error) {
          if (currentGeneration != _sessionGeneration) return;
          _userData = null;
          _isLoading = false;
          notifyListeners();
        },
      );
    });
  }

  User? get currentUser => _auth.currentUser;
  AppUser? get userData => _userData;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => currentUser != null;
  bool get hasValidProfile => userData != null;
  bool get isLoggedIn => isAuthenticated && hasValidProfile;
  bool get isPlayer => _userData?.vloga == UserRole.igralec;

  Future<Result<void>> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return const Success(null);
    } catch (error, stackTrace) {
      return Failure(error, stackTrace);
    }
  }

  Future<Result<void>> register({
    required String name,
    required String surname,
    required String email,
    required String password,
  }) async {
    User? createdUser;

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
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}