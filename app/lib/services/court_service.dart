import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:zaigraj/models/court_model.dart';
import 'package:zaigraj/services/auth_service.dart';

class CourtService extends ChangeNotifier {
  static final CourtService instance = CourtService._internal();

  final _db = FirebaseFirestore.instance;
  final _auth = AuthService.instance;

  late final _tereniStore = _db
      .collection('tereni')
      .withConverter<Court>(
        fromFirestore: Court.fromFirestore,
        toFirestore: (_, _) =>
            throw UnsupportedError('CourtService is read-only'),
      );

  StreamSubscription<QuerySnapshot<Court>>? _subscription;
  String? _subscribedUid;
  final Map<String, List<Court>> tereni = {};

  bool _isLoading = true;
  Object? _error;

  CourtService._internal() {
    AuthService.instance.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  _onAuthChanged() {
    final uid = _auth.currentUser?.uid;

    final isReady = !_auth.isLoading && uid != null && _auth.userData?.uid == uid;

    if (!isReady) {
      _subscription?.cancel();
      _subscription = null;
      _subscribedUid = null;

      tereni.clear();
      _error = null;
      _isLoading = _auth.isLoading;

      notifyListeners();
      return;
    }

    if (_subscription != null && _subscribedUid == uid) {
      return;
    }

    _subscription?.cancel();
    _subscribedUid = uid;

    _startSubscription();
  }

  void _startSubscription() {
    tereni.clear();
    _subscription = _tereniStore
        .orderBy('sport')
        .orderBy('ime')
        .snapshots()
        .listen(
          (snapshot) {
        tereni.clear();

        for (final doc in snapshot.docs) {
          final teren = doc.data();
          tereni.putIfAbsent(teren.sport, () => []).add(teren);
        }

        _isLoading = false;
        _error = null;

        debugPrint('Loaded ${snapshot.docs.length} courts');
        debugPrint('Sports: ${tereni.keys}');

        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _error = error;

        debugPrint('CourtService: $error');

        notifyListeners();
      },
    );
  }

  bool get isLoading => _isLoading;
  Object? get error => _error;

  Stream<List<Closure>> watchClosures(
    String courtId,
    DateTime dayStart,
    DateTime dayEnd,
  ) {
    final from = dayStart.toIso8601String().split('T').first;
    final to = dayEnd.toIso8601String().split('T').first;

    return _tereniStore
        .doc(courtId)
        .collection('zapore')
        .withConverter<Closure>(
          fromFirestore: Closure.fromFirestore,
          toFirestore: (_, _) =>
              throw UnsupportedError('CourtService is read-only'),
        )
        .where(
          Filter.or(
            Filter.and(
              Filter('datum', isGreaterThanOrEqualTo: from),
              Filter('datum', isLessThanOrEqualTo: to),
            ),
            Filter('tip', isEqualTo: TipZapore.ponavljajoca.name),
          ),
        )
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    _subscription?.cancel();
    super.dispose();
  }
}
