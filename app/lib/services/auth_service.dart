import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:zaigraj/models/user_model.dart';

class AuthService extends ChangeNotifier {
  static final AuthService instance = AuthService._internal();

  // Instances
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
  // Constructors
  AuthService._internal() {
    _auth.authStateChanges().listen((user) async {
      await _userSubscription?.cancel();

      _userSubscription = null;
      _userData = null;
      _isLoading = true;

      if (user == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      _userSubscription = _users.doc(user.uid).snapshots().listen( (snapshot) {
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
          _userData = null;
          _isLoading = false;
          notifyListeners();
        }
      );
    });
  }

  // Getters and Setters
  User? get currentUser => _auth.currentUser;
  AppUser? get userData => _userData;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => currentUser != null;
  bool get hasValidProfile => _userData != null;
  //Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Public methods

  Future<void> login(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password
    );
  }

  Future<void> register({
    required String name,
    required String surname,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user!;
    final fullName = '$name $surname';

    try {
      await user.updateDisplayName(fullName);
      final appUser = AppUser(
        uid: user.uid,
        ime: name,
        priimek: surname,
        email: email,
        vloga: UserRole.igralec,
      );

      await _users.doc(user.uid).set(appUser);
    } catch (_) {
      try {
        await user.delete();
      } catch (_) {
        throw FirebaseAuthException(code: 'incomplete-registration');
      }

      rethrow;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  String errorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Račun s tem e-poštnim naslovom že obstaja';

      case 'invalid-email':
        return 'Neveljaven e-poštni naslov';

      case 'weak-password':
        return 'Geslo je prešibko';

      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Napačen e-poštni naslov ali geslo';

      case 'network-request-failed':
        return 'Napaka omrežne povezave';

      case 'permission-denied':
        return 'Dostop do podatkovne baze je zavrnjen';

      case 'incomplete-registration':
        return 'Registracija ni dokončana. Račun morda že obstaja.';

      default:
        return 'Prišlo je do napake ($code)';
    }
  }

  // Validatorji
  bool isNameValid(String value) {
    final name = value.trim();
    return name.isNotEmpty && name.length <= 50;
  }

  bool isEmailValid(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());
  }

  bool isPasswordValid(String password) => password.length >= 6;

  bool isEmailAndPasswordValid({
    required String email,
    required String password,
  }) => isEmailValid(email) && isPasswordValid(password);

  bool isNameAndSurnameValid({required String name, required String surname}) =>
      isNameValid(name) && isNameValid(surname);
}
