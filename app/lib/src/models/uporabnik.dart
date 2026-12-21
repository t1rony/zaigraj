import 'package:cloud_firestore/cloud_firestore.dart'
    show DocumentSnapshot, SnapshotOptions, FieldValue;

enum VlogaUporabnika {
  upravitelj,
  igralec;

  static VlogaUporabnika fromString(String? value) {
    return VlogaUporabnika.values.firstWhere(
      (role) => role.name == value,
      orElse: () => .igralec,
    );
  }
}

class Uporabnik {
  // Fields
  final String ime;
  final String priimek;
  final String email;
  final VlogaUporabnika vloga;

  const Uporabnik({
    required this.ime,
    required this.priimek,
    required this.email,
    required this.vloga,
  });

  factory Uporabnik.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();

    if (data == null) {
      throw StateError('User document does not exist');
    }

    return Uporabnik(
      ime: data['ime'] as String,
      priimek: data['priimek'] as String,
      email: data['email'] as String,
      vloga: VlogaUporabnika.fromString(data['vloga'] as String?),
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
