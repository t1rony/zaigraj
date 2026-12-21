import 'package:cloud_firestore/cloud_firestore.dart'
    show DocumentSnapshot, SnapshotOptions;
import 'package:zaigraj/src/utils/bitne_maske.dart';

enum TipZapore { enkratna, ponavljajoca }

class Zapora {

  // Fields
  final TipZapore tip;
  final DateTime? datum;
  final int dneviMaska;
  final int maska;
  final String? razlog;

  // Constructors
  const Zapora({
    required this.tip,
    this.datum,
    required this.dneviMaska,
    required this.maska,
    this.razlog,
  });

  factory Zapora.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();

    if (data == null) {
      throw StateError('Zapora document does not exist');
    }

    return Zapora(
      tip: TipZapore.values.byName(data['tip'] as String),
      datum: data['datum'] == null
          ? null
          : DateTime.parse(data['datum'] as String),
      dneviMaska: toMask(
        List<int>.from(data['dnevi']),
        vrstaMaske: VrstaMaske.tedenska,
        stetjeOdEna: true,
      ),
      maska: toMask(
        List<int>.from(data['ure']),
        vrstaMaske: VrstaMaske.dnevna,
        stetjeOdEna: false,
      ),
      razlog: data['razlog'] as String?,
    );
  }
}
