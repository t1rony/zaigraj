import 'package:zaigraj/src/utils/bitne_maske.dart';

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
      dneviMaska: toMask(
        List<int>.from(data['dnevi']),
        vrstaMaske: VrstaMaske.tedenska,
        stetjeOdEna: true,
      ),
      odpiranje: data['odpiranje'] as int,
      zapiranje: data['zapiranje'] as int,
    );
  }
}
