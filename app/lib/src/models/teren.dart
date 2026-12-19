import 'package:cloud_firestore/cloud_firestore.dart'
    show DocumentSnapshot, SnapshotOptions;
import 'package:zaigraj/src/models/delovni_cas.dart' show DelovniCas;

class Teren {
  // Fields
  final String courtId;
  final String ime;
  final String sport;
  final int igralci;

  final List<DelovniCas> delovniCasi;

  // Constructors
  Teren({
    required this.courtId,
    required this.ime,
    required this.sport,
    required this.igralci,
    required this.delovniCasi,
  });

  factory Teren.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();

    if (data == null) {
      throw StateError('Court document does not exist');
    }

    final delovniCasi = <DelovniCas>[];
    for (final item in data['delovniCas'] as List) {
      delovniCasi.add(DelovniCas.fromMap(item as Map<String, dynamic>));
    }

    return Teren(
      courtId: snapshot.id,
      ime: data['ime'] as String,
      sport: data['sport'] as String,
      igralci: data['igralci'] as int,
      delovniCasi: delovniCasi,
    );
  }
}
