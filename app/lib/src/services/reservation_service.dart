import 'dart:async';
import 'package:zaigraj/src/exceptions/reservation_exception.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zaigraj/src/models/rezervacija.dart';
import 'package:zaigraj/src/utils/result_failure.dart';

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

  String _requireReadyUid() {
    final uid = _auth.currentUser?.uid;
    if (_auth.isLoading || !_auth.isLoggedIn || uid == null) {
      throw StateError('Uporabnik ni prijavljen.');
    }
    return uid;
  }

  String _requireReadyPlayerUid() {
    final uid = _requireReadyUid();
    if (!_auth.isPlayer) {
      throw StateError('Rezervacija je dovoljena le igralcem.');
    }
    return uid;
  }

  Stream<List<Rezervacija>> watchUserReservations(String igralecId) {
    return _rezervacijaStore
        .where('igralecId', isEqualTo: igralecId)
        .orderBy('zacetek')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Stream<List<Rezervacija>> watchMyReservations() {
    if (_auth.isLoading || !_auth.isLoggedIn) {
      return Stream.error(StateError('Uporabnik ni prijavljen.'));
    }
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return Stream.error(StateError('Uporabnik ni prijavljen.'));
    }
    return watchUserReservations(uid);
  }

  Stream<List<Zasedenost>> watchOccupancy(
    String courtId,
    DateTime dayStart,
    DateTime dayEnd,
  ) {
    final from = dayStart.toIso8601String().split('T').first;
    final to = dayEnd.toIso8601String().split('T').first;

    return _zasedenostStore
        .where('terenId', isEqualTo: courtId)
        .where('datum', isGreaterThanOrEqualTo: from)
        .where('datum', isLessThanOrEqualTo: to)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Stream<Map<String, Rezervacija>> watchDayReservations(DateTime datum) {
    final dateKey = datum.toIso8601String().split('T').first;

    return _rezervacijaStore
        .where('datum', isEqualTo: dateKey)
        .where('status', isEqualTo: 'aktivna')
        .snapshots()
        .map(
          (snapshot) => {for (final doc in snapshot.docs) doc.id: doc.data()},
        );
  }

  Future<Result<void>> cancelReservation(String rezervacijaId) async {
    try {
      final uid = _requireReadyUid();
      final rezervacijaRef = _rezervacijaStore.doc(rezervacijaId);

      await _db.runTransaction((transaction) async {
        final snapshot = await transaction.get(rezervacijaRef);
        final rezervacija = snapshot.data();

        if (rezervacija == null) {
          throw StateError('Rezervacija ne obstaja.');
        }

        if (rezervacija.igralecId != uid) {
          throw StateError('Rezervacija ne pripada uporabniku.');
        }

        if (!rezervacija.jePreklicljiva) {
          throw StateError('Rezervacije ni več mogoče preklicati.');
        }

        final zasedenostRef = _zasedenostStore.doc(rezervacija.zasedenostId);
        final zasedenostSnapshot = await transaction.get(zasedenostRef);
        final zasedenost = zasedenostSnapshot.data();

        if (zasedenost == null || zasedenost.rezervacijaId != rezervacijaId) {
          throw StateError('Podatki o zasedenosti se ne ujemajo.');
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

  Future<Result<void>> reserveCourt(RezervacijaOsnutek osnutek) async {
    try {
      final uid = _requireReadyPlayerUid();
      final userData = _auth.userData!;

      final court = osnutek.termin;
      final datum = osnutek.datum;
      final ura = osnutek.ura;
      final dateKey = datum.toIso8601String().split('T').first;
      final zacetek = DateTime(datum.year, datum.month, datum.day, ura);

      if (!zacetek.isAfter(DateTime.now())) {
        throw StateError('Izbrani termin je že potekel.');
      }

      final zasedenostId = '${court.courtId}_${dateKey}_$ura';
      final rezervacijaRef = _rezervacijaStore.doc();
      final zasedenostRef = _zasedenostStore.doc(zasedenostId);
      final rezervacijaId = rezervacijaRef.id;

      final rezervacija = Rezervacija(
        rezervacijaId: rezervacijaId,
        zasedenostId: zasedenostId,
        courtId: court.courtId,
        courtIme: court.ime,
        courtSport: court.sport,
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
        courtId: court.courtId,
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
}
