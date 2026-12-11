import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole {
  upravljalec,
  igralec;

  static UserRole fromString(String? value) {
    return UserRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => .igralec,
    );
  }
}

enum Collections { uporabniki }

class AppUser {
  // Fields
  final String uid;
  final String ime;
  final String priimek;
  final String email;
  final UserRole vloga;

  const AppUser({
    required this.uid,
    required this.ime,
    required this.priimek,
    required this.email,
    required this.vloga,
  });

  factory AppUser.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> snapshot,
      SnapshotOptions? options,
      ) {
    final data = snapshot.data();

    if (data == null) {
      throw StateError('User document does not exist');
    }

    return AppUser(
      uid: snapshot.id,
      ime: data['ime'] as String,
      priimek: data['priimek'] as String,
      email: data['email'] as String,
      vloga: UserRole.fromString(data['vloga'] as String?),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'ime': ime,
      'priimek': priimek,
      'email': email,
      'vloga': vloga.name,
      'ustvarjeno': FieldValue.serverTimestamp(),
    };
  }
}
