import 'package:cloud_firestore/cloud_firestore.dart';

class Court {
  // Fields
  final String courtId;
  final String ime;
  final String sport;
  final int igralci;

  final List<DelovniCas> delovniCasi;

  // Constructors
  Court({
    required this.courtId,
    required this.ime,
    required this.sport,
    required this.igralci,
    required this.delovniCasi,
  });

  factory Court.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> snapshot,
      SnapshotOptions? options,
      ) {
    final data = snapshot.data();

    if (data == null) {
      throw StateError('Court document does not exist');
    }

    final delovniCasi = <DelovniCas>[];
    for (final item in data['delovniCas'] as List) {
      delovniCasi.add(
        DelovniCas.fromMap(item as Map<String, dynamic>),
      );
    }

    return Court(
      courtId: snapshot.id,
      ime: data['ime'] as String,
      sport: data['sport'] as String,
      igralci: data['igralci'] as int,
      delovniCasi: delovniCasi,
    );
  }
}

class DelovniCas {
  // Fields
  final int cena;
  final int dneviMaska;
  final int odpiranje;
  final int zapiranje;

  // Constructors
  const DelovniCas({
    required this.cena,
    required this.dneviMaska,
    required this.odpiranje,
    required this.zapiranje,
  });

  factory DelovniCas.fromMap(Map<String, dynamic> data) {
    return DelovniCas(
      cena: data['cena'] as int,
      dneviMaska: _toMask(
        List<int>.from(data['dnevi']),
        offset: 1,
      ),
      odpiranje: data['odpiranje'] as int,
      zapiranje: data['zapiranje'] as int,
    );
  }
}

enum TipZapore {
  enkratna,
  ponavljajoca,
}

class Closure {
  // Fields
  final TipZapore tip;
  final DateTime? datum;
  final int dneviMaska;
  final int maska;
  final String? razlog;

  // Constructors
  const Closure({
    required this.tip,
    this.datum,
    required this.dneviMaska,
    required this.maska,
    this.razlog,
  });

  factory Closure.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> snapshot,
      SnapshotOptions? options,
      ) {
    final data = snapshot.data();

    if (data == null) {
      throw StateError('Zapora document does not exist');
    }

    return Closure(
      tip: TipZapore.values.byName(data['tip'] as String),
      datum: data['datum'] == null
          ? null
          : DateTime.parse(data['datum'] as String),
      dneviMaska: _toMask(
        List<int>.from(data['dnevi']),
        offset: 1,
      ),
      maska: _toMask(
        List<int>.from(data['ure']),
      ),
      razlog: data['razlog'] as String?,
    );
  }
}

// Shared helper functions
int _toMask(List<int> values, {int offset = 0}) {
  int mask = 0;

  for (final value in values) {
    mask |= 1 << (value - offset);
  }

  return mask;
}