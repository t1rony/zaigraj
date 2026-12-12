import 'package:cloud_firestore/cloud_firestore.dart';

class Court {
  // Fields
  final String courtId;
  final String ime;
  final String sport;
  final int igralci;
  List<DelovniCas> _delovniCasi = [];
  Map<DateTime?, Zapora> _zapore = {};

  Court({
    required this.courtId,
    required this.ime,
    required this.sport,
    required this.igralci,
  });

  factory Court.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> snapshot,
      SnapshotOptions? options,
      ) {
    final data = snapshot.data();

    if (data == null) {
      throw StateError('Court document does not exist');
    }

    return Court(
      courtId: snapshot.id,
      ime: data['ime'] as String,
      sport: data['sport'] as String,
      igralci: data['igralci'] as int,
    );
  }

  // Map<String, dynamic> toFirestore() {
  //   return {
  //     'ime': ime,
  //     'sport': sport,
  //     'igralci': igralci,
  //     'ustvarjeno': FieldValue.serverTimestamp(),
  //   };
  // }
}

class DelovniCas {
  final int cena;
  final int dneviMaska;
  final int odpiranje;
  final int zapiranje;

  const DelovniCas({
    required this.cena,
    required this.dneviMaska,
    required this.odpiranje,
    required this.zapiranje,
  });
}

enum TipZapore {
  enkratna,
  ponavljajoca,
}

class Zapora {
  final TipZapore tip;
  final DateTime? datum;
  final int dneviMaska;
  final int maska;
  final String? razlog;

  const Zapora({
    required this.tip,
    this.datum,
    required this.dneviMaska,
    required this.maska,
    this.razlog,
  });
}