import 'dart:async';
import 'dart:collection';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:zaigraj/src/models/teren.dart';
import 'package:zaigraj/src/models/zapora.dart';
import 'package:zaigraj/src/services/auth_service.dart';

class CourtService extends ChangeNotifier {
  static final CourtService _instance = CourtService._internal();
  factory CourtService() => _instance;

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AuthService _auth = AuthService();

  late final CollectionReference<Teren> _tereniStore = _db
      .collection('tereni')
      .withConverter<Teren>(
    fromFirestore: Teren.fromFirestore,
    toFirestore: (_, _) =>
    throw UnsupportedError('CourtService is read-only'),
  );

  StreamSubscription<Map<String, List<Teren>>>? _subscription;
  int _generation = 0;
  String? _subscribedUid;
  final Map<String, List<Teren>> _tereni = {};

  bool _isLoading = true;
  Object? _error;

  CourtService._internal() {
    _auth.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  Map<String, List<Teren>> get tereni => UnmodifiableMapView({
    for (final entry in _tereni.entries)
      entry.key: List<Teren>.unmodifiable(entry.value),
  });

  bool get isLoading => _isLoading;
  Object? get error => _error;

  void _onAuthChanged() {
    final uid = _auth.currentUser?.uid;
    final isReady = !_auth.isLoading && _auth.isLoggedIn && uid != null;

    if (!isReady) {
      _generation++;
      unawaited(_subscription?.cancel());
      _subscription = null;
      _subscribedUid = null;

      _tereni.clear();
      _error = null;
      _isLoading = _auth.isLoading;

      notifyListeners();
      return;
    }

    if (_subscription != null && _subscribedUid == uid) {
      return;
    }

    unawaited(_subscription?.cancel());
    _subscribedUid = uid;
    _tereni.clear();
    _isLoading = true;
    _error = null;
    notifyListeners();

    _startSubscription();
  }

  void retry() {
    _subscribedUid = null;
    _onAuthChanged();
  }

  void _startSubscription() {
    final generation = ++_generation;
    _subscription = _tereniStore
        .orderBy('sport')
        .orderBy('ime')
        .snapshots()
        .map((snapshot) {
      final nextBySport = <String, List<Teren>>{};

      for (final doc in snapshot.docs) {
        final Teren teren;
        try {
          teren = doc.data();
        } catch (_) {
          if (kDebugMode) debugPrint('Invalid court: ${doc.id}');
          rethrow;
        }
        nextBySport.putIfAbsent(teren.sport, () => []).add(teren);
      }

      return nextBySport;
    })
        .listen(
          (nextBySport) {
        if (generation != _generation) return;
        _tereni
          ..clear()
          ..addAll(nextBySport);
        _isLoading = false;
        _error = null;

        debugPrint('Sports: ${_tereni.keys}');

        notifyListeners();
      },
      onError: (Object error, StackTrace stack) {
        if (generation != _generation) return;
        _tereni.clear();
        _isLoading = false;
        _error = error;

        if (kDebugMode) {
          debugPrintStack(label: 'CourtService: $error', stackTrace: stack);
        }

        notifyListeners();
      },
    );
  }

  Stream<List<Zapora>> watchClosures(
      String courtId,
      DateTime dayStart,
      DateTime dayEnd,
      ) {
    final from = dayStart.toIso8601String().split('T').first;
    final to = dayEnd.toIso8601String().split('T').first;

    return _tereniStore
        .doc(courtId)
        .collection('zapore')
        .withConverter<Zapora>(
      fromFirestore: Zapora.fromFirestore,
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
    _generation++;
    _auth.removeListener(_onAuthChanged);
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}