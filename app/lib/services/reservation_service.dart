import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zaigraj/models/rezervacija_model.dart';
import 'package:zaigraj/services/auth_service.dart';

class ReservationService {
  static final ReservationService instance = ReservationService._internal();

  final _db = FirebaseFirestore.instance;
  final _auth = AuthService.instance;

  late final _rezervacijaStore = _db
      .collection('rezervacije')
      .withConverter(
        fromFirestore: Rezervacija.fromFirestore,
        toFirestore: (rezervacija, _) => rezervacija.toFirestore(),
      );
  late final _zasedenostStore = _db
      .collection('zasedenost')
      .withConverter(
        fromFirestore: Zasedenost.fromFirestore,
        toFirestore: (zasedenost, _) => zasedenost.toFirestore(),
      );

  ReservationService._internal();

  Stream<List<Rezervacija>> watchUserReservations(String igralecId) {
    return _rezervacijaStore
        .where('igralecId', isEqualTo: igralecId)
        .orderBy('zacetek')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Stream<List<Rezervacija>> watchMyReservations() {
    final userData = _auth.userData;

    if (_auth.isLoading ||
        userData == null ||
        _auth.currentUser?.uid != userData.uid) {
      throw StateError('Uporabnik ni prijavljen.');
    }
    return watchUserReservations(userData.uid);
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

  Stream<Map<String, Rezervacija>> watchDayReservations(
      DateTime datum,
      ) {
    final dateKey = datum.toIso8601String().split('T').first;

    return _rezervacijaStore
        .where('datum', isEqualTo: dateKey)
        .where('status', isEqualTo: 'aktivna')
        .snapshots()
        .map((snapshot) => {
      for (final doc in snapshot.docs)
        doc.id: doc.data(),
    });
  }

  Future<void> cancelReservation(String rezervacijaId) async {
    final userData = _auth.userData;

    if (_auth.isLoading ||
        userData == null ||
        _auth.currentUser?.uid != userData.uid) {
      throw StateError('Uporabnik ni prijavljen.');
    }

    final rezervacijaRef = _rezervacijaStore.doc(rezervacijaId);

    await _db.runTransaction((transaction) async {
      // Read reservation.
      final snapshot = await transaction.get(rezervacijaRef);
      final rezervacija = snapshot.data();

      if (rezervacija == null) {
        throw StateError('Rezervacija ne obstaja.');
      }

      // Validate ownership.
      if (rezervacija.igralecId != userData.uid) {
        throw StateError('Rezervacija ne pripada uporabniku.');
      }

      // Validate reservation status and time.
      if (!rezervacija.jePreklicljiva) {
        throw StateError('Rezervacije ni več mogoče preklicati.');
      }

      // Read occupancy.
      final zasedenostRef = _zasedenostStore.doc(
        rezervacija.zasedenostId,
      );

      final zasedenostSnapshot = await transaction.get(zasedenostRef);
      final zasedenost = zasedenostSnapshot.data();

      // Validate occupancy.
      if (zasedenost == null ||
          zasedenost.rezervacijaId != rezervacijaId) {
        throw StateError('Podatki o zasedenosti se ne ujemajo.');
      }

      // Cancel reservation.
      transaction.update(rezervacijaRef, {
        'status': StatusRezervacije.odpovedana.name,
        'odpovedano': FieldValue.serverTimestamp(),
      });

      // Free the slot.
      transaction.delete(zasedenostRef);
    });
  }

  Future<void> reserveCourt(RezervacijaOsnutek osnutek) async {
    final userData = _auth.userData;

    if (_auth.isLoading ||
        userData == null ||
        _auth.currentUser?.uid != userData.uid) {
      throw StateError('Uporabnik ni prijavljen.');
    }

    final court = osnutek.termin;
    final datum = osnutek.datum;
    final ura = osnutek.ura;

    final dateKey = datum.toIso8601String().split('T').first;

    final zacetek = DateTime(
      datum.year,
      datum.month,
      datum.day,
      ura,
    );

    if (!zacetek.isAfter(DateTime.now())) {
      throw StateError('Izbrani termin je že potekel.');
    }

    // Document references and IDs.
    final zasedenostId = '${court.courtId}_${dateKey}_$ura';

    final rezervacijaRef = _rezervacijaStore.doc();
    final zasedenostRef = _zasedenostStore.doc(zasedenostId);

    final rezervacijaId = rezervacijaRef.id;

    // Create reservation.
    final rezervacija = Rezervacija(
      rezervacijaId: rezervacijaId,
      zasedenostId: zasedenostId,
      courtId: court.courtId,
      courtIme: court.ime,
      courtSport: court.sport,
      datum: datum,
      zacetnaUra: ura,
      zacetek: zacetek,
      igralecId: userData.uid,
      igralecIme: '${userData.ime} ${userData.priimek}',
      cena: osnutek.cena,
      status: StatusRezervacije.aktivna,
    );

    // Create occupancy.
    final zasedenost = Zasedenost(
      zasedenostId: zasedenostId,
      rezervacijaId: rezervacijaId,
      courtId: court.courtId,
      datum: datum,
      zacetnaUra: ura,
    );

    //debugPrint('Rezervacija: ${rezervacija.toFirestore()}');
    //debugPrint('Zasedenost: ${zasedenost.toFirestore()}');

    //debugPrint('Rezervacija ID: ${rezervacijaRef.id}');
    //debugPrint('Zasedenost ID: ${zasedenostRef.id}');
    //debugPrint('User role: ${userData.vloga}');

    // Atomically write both documents.
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(zasedenostRef);

      if (snapshot.exists) {
        throw StateError('Izbrani termin ni več na voljo.');
      }

      transaction.set(rezervacijaRef, rezervacija);
      transaction.set(zasedenostRef, zasedenost);
    });
  }
}
