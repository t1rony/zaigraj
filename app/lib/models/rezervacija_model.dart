import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zaigraj/models/court_model.dart';

enum StatusRezervacije {
  aktivna,
  odpovedana,
}

class Rezervacija {
  // Identifikacija
  final String rezervacijaId;
  final String zasedenostId;

  // Teren
  final String courtId;
  final String courtIme;
  final String courtSport;

  // Termin
  final DateTime datum;
  final int zacetnaUra;
  final DateTime zacetek;

  // Igralec
  final String igralecId;
  final String igralecIme;

  // Podatki rezervacije
  final int cena;
  final StatusRezervacije status;
  final DateTime? odpovedano;

  const Rezervacija({
    required this.zasedenostId,
    required this.rezervacijaId,
    required this.courtId,
    required this.courtIme,
    required this.courtSport,
    required this.datum,
    required this.zacetnaUra,
    required this.zacetek,
    required this.igralecId,
    required this.igralecIme,
    required this.cena,
    required this.status,
    this.odpovedano,
  });

  factory Rezervacija.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> snapshot,
      SnapshotOptions? options,
      ) {
    final data = snapshot.data();

    if (data == null) {
      throw StateError('Rezervacija document does not exist');
    }

    return Rezervacija(
      zasedenostId: data['zasedenostId'],
      rezervacijaId: snapshot.id,
      courtId: data['terenId'] as String,
      courtIme: data['terenIme'] as String,
      courtSport: data['sport'] as String,
      datum: DateTime.parse(data['datum'] as String),
      zacetnaUra: data['ura'] as int,
      zacetek: (data['zacetek'] as Timestamp).toDate(),
      igralecId: data['igralecId'] as String,
      igralecIme: data['igralecIme'] as String,
      cena: data['cena'] as int,
      status: StatusRezervacije.values.byName(data['status'] as String),
      odpovedano: (data['odpovedano'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'terenId': courtId,
      'terenIme': courtIme,
      'sport': courtSport,
      'datum': datum.toIso8601String().split('T').first,
      'ura': zacetnaUra,
      'zacetek': Timestamp.fromDate(zacetek),
      'igralecId': igralecId,
      'igralecIme': igralecIme,
      'cena': cena,
      'status': status.name,
      'ustvarjeno': FieldValue.serverTimestamp(),
      'odpovedano': odpovedano == null
          ? null
          : Timestamp.fromDate(odpovedano!),
      'zasedenostId': zasedenostId,
    };
  }

  DateTime get konec => zacetek.add(const Duration(hours: 1));

  bool get jeAktivna =>
      status == StatusRezervacije.aktivna;

  bool get jeZakljucena =>
      jeAktivna && !konec.isAfter(DateTime.now());

  bool get jePrihajajoca =>
      jeAktivna && !jeZakljucena;

  bool get jePreklicljiva =>
      jeAktivna && zacetek.isAfter(DateTime.now());

  String get prikazStatusa {
    if (!jeAktivna) return 'Preklicano';
    if (jeZakljucena) return 'Zaključeno';
    if (!zacetek.isAfter(DateTime.now())) return 'V teku';

    return 'Potrjeno';
  }
}

class Zasedenost {
  final String zasedenostId;
  final String rezervacijaId;
  final String courtId;
  final DateTime datum;
  final int zacetnaUra;

  const Zasedenost({
    required this.rezervacijaId,
    required this.zasedenostId,
    required this.courtId,
    required this.datum,
    required this.zacetnaUra,
});

  factory Zasedenost.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> snapshot,
      SnapshotOptions? options,
      ) {
    final data = snapshot.data();

    if (data == null) {
      throw StateError('Zasedenost document does not exist');
    }

    return Zasedenost(
      zasedenostId: snapshot.id,
      rezervacijaId: data['rezervacijaId'] as String,
      courtId: data['terenId'] as String,
      datum: DateTime.parse(data['datum'] as String),
      zacetnaUra: data['ura'] as int,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'rezervacijaId': rezervacijaId,
      'terenId': courtId,
      'datum': datum.toIso8601String().split('T').first,
      'ura': zacetnaUra,
    };
  }
}

class RezervacijaOsnutek {
  final Court termin;
  final DateTime datum;
  final int ura;
  final int cena;

  const RezervacijaOsnutek({
    required this.termin,
    required this.datum,
    required this.ura,
    required this.cena
});
}

String formatCena(int cena) {
  final euros = cena ~/ 100;
  final cents = cena % 100;

  return '$euros,${cents.toString().padLeft(2, '0')} €';
}