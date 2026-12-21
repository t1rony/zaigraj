import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zaigraj/src/exceptions/reservation_exception.dart';
import 'package:zaigraj/src/models/rezervacija.dart';
import 'package:zaigraj/src/utils/rezultat.dart';

class ReservationService {
  static final ReservationService _instance = ReservationService._internal();
  factory ReservationService() => _instance;

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AuthService _auth = AuthService();

  late final CollectionReference<Rezervacija> _rezervacijaStore = _db
      .collection('rezervacije')
      .withConverter<Rezervacija>(
        fromFirestore: Rezervacija.fromFirestore,
        toFirestore: (rezervacija, _) => rezervacija.toFirestore(),
      );

  late final CollectionReference<Zasedenost> _zasedenostStore = _db
      .collection('zasedenost')
      .withConverter<Zasedenost>(
        fromFirestore: Zasedenost.fromFirestore,
        toFirestore: (zasedenost, _) => zasedenost.toFirestore(),
      );

  ReservationService._internal();

  // Zagotovi, da je igralec prijavljen in vrne user id.
  String _requireReadyUid() {
    final uid = _auth.currentUser?.uid;
    if (!_auth.isLoggedIn || uid == null) {
      throw ReservationException('Uporabnik ni prijavljen.');
    }
    return uid;
  }

  // Zagotovi, da je uporabnik igralec in vrne user id.
  String _requireReadyPlayerUid() {
    final uid = _requireReadyUid();
    if (!_auth.isPlayer) {
      throw ReservationException('Rezervacija je dovoljena le igralcem.');
    }
    return uid;
  }

  /* ---
      REZERVACIJE
   --- */

  // Spremljaj rezervacije po opcijskih { igralecId, datum, status }
  Stream<QuerySnapshot<Rezervacija>> _spremljajRezervacije({
    String? igralecId,
    DateTime? datum,
    StatusRezervacije? status,
  }) {
    Query<Rezervacija> query = _rezervacijaStore;

    if (igralecId != null) {
      query = query.where('igralecId', isEqualTo: igralecId);
    }

    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }

    if (datum != null) {
      query = query.where(
        'datum',
        isEqualTo: datum.toIso8601String().split('T').first,
      );
    } else {
      query = query.orderBy('zacetek');
    }

    return query.snapshots();
  }

  /// Spremljaj rezervacije trenutno prijavljenega igralca.
  Stream<List<Rezervacija>> spremljajMojeRezervacije({
    DateTime? datum,
    StatusRezervacije? status,
  }) {
    final uid = _auth.currentUser?.uid;

    if (_auth.isLoading || !_auth.isLoggedIn || uid == null) {
      return Stream.error(ReservationException('Uporabnik ni prijavljen.'));
    }

    return _spremljajRezervacije(
      igralecId: uid,
      datum: datum,
      status: status,
    ).map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  /// Spremljaj aktivne rezervacije na specificni dan, za vse igralce.
  Stream<Map<String, Rezervacija>> spremljajRezervacijePoDnevu(DateTime datum) {
    return _spremljajRezervacije(
      datum: datum,
      status: StatusRezervacije.aktivna,
    ).map((snapshot) => {for (final doc in snapshot.docs) doc.id: doc.data()});
  }

  /// Odpovej rezervacijo z id
  Future<Rezultat<void>> odpovejRezervacijo(String rezervacijaId) async {
    try {
      final uid = _requireReadyUid();
      final rezervacijaRef = _rezervacijaStore.doc(rezervacijaId);

      await _db.runTransaction((transaction) async {
        final snapshot = await transaction.get(rezervacijaRef);
        final rezervacija = snapshot.data();

        if (rezervacija == null) {
          throw ReservationException('Rezervacija ne obstaja.');
        }

        if (rezervacija.igralecId != uid) {
          throw ReservationException('Rezervacija ne pripada uporabniku.');
        }

        if (!rezervacija.jePrekljicljiva) {
          throw ReservationException('Rezervacije ni več mogoče preklicati.');
        }

        final zasedenostRef = _zasedenostStore.doc(rezervacija.zasedenostId);
        final zasedenostSnapshot = await transaction.get(zasedenostRef);
        final zasedenost = zasedenostSnapshot.data();

        if (zasedenost == null || zasedenost.rezervacijaId != rezervacijaId) {
          throw ReservationException('Podatki o zasedenosti se ne ujemajo.');
        }

        transaction.update(rezervacijaRef, {
          'status': StatusRezervacije.odpovedana.name,
          'odpovedano': FieldValue.serverTimestamp(),
        });

        transaction.delete(zasedenostRef);
      });

      return const Success(null);
    } catch (error, stackTrace) {
      return Failure(error, stackTrace);
    }
  }

  /// Rezerviraj termin z osnutkom.
  Future<Rezultat<void>> rezervirajTermin(RezervacijaOsnutek osnutek) async {
    try {
      final uid = _requireReadyPlayerUid();
      final userData = _auth.userData!;

      final termin = osnutek.termin;
      final datum = osnutek.datum;
      final ura = osnutek.ura;
      final dateKey = datum.toIso8601String().split('T').first;
      final zacetek = DateTime(datum.year, datum.month, datum.day, ura);

      if (!zacetek.isAfter(DateTime.now())) {
        throw ReservationException('Izbrani termin je že potekel.');
      }

      final reservations = await spremljajMojeRezervacije(
        datum: datum,
        status: StatusRezervacije.aktivna,
      ).first;

      if (reservations.any((r) => r.zacetnaUra == ura)) {
        throw const ReservationException(
          'V tem času že imate rezervacijo.',
        );
      }

      final zasedenostId = '${termin.courtId}_${dateKey}_$ura';
      final rezervacijaRef = _rezervacijaStore.doc();
      final zasedenostRef = _zasedenostStore.doc(zasedenostId);
      final rezervacijaId = rezervacijaRef.id;

      final rezervacija = Rezervacija(
        rezervacijaId: rezervacijaId,
        zasedenostId: zasedenostId,
        courtId: termin.courtId,
        courtIme: termin.ime,
        courtSport: termin.sport,
        datum: datum,
        zacetnaUra: ura,
        zacetek: zacetek,
        igralecId: uid,
        igralecIme: '${userData.ime} ${userData.priimek}',
        cena: osnutek.cena,
        status: StatusRezervacije.aktivna,
      );

      final zasedenost = Zasedenost(
        rezervacijaId: rezervacijaId,
        courtId: termin.courtId,
        datum: datum,
        zacetnaUra: ura,
      );

      await _db.runTransaction((transaction) async {
        final snapshot = await transaction.get(zasedenostRef);
        if (snapshot.exists) {
          throw ReservationException('Izbrani termin ni več na voljo.');
        }

        transaction.set(rezervacijaRef, rezervacija);
        transaction.set(zasedenostRef, zasedenost);
      });

      return const Success(null);
    } catch (error, stackTrace) {
      return Failure(error, stackTrace);
    }
  }

  /* ---
      ZASEDENOST
   --- */

  /// Spremljaj zasedenost terena.
  Stream<List<Zasedenost>> spremljajZasedenost(
    String terenId,
    DateTime odTegaDneva,
    DateTime doTegaDneva,
  ) {
    final from = odTegaDneva.toIso8601String().split('T').first;
    final to = doTegaDneva.toIso8601String().split('T').first;

    return _zasedenostStore
        .where('terenId', isEqualTo: terenId)
        .where('datum', isGreaterThanOrEqualTo: from)
        .where('datum', isLessThanOrEqualTo: to)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}
