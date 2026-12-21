import 'dart:async';
import 'dart:collection';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:zaigraj/src/models/teren.dart';
import 'package:zaigraj/src/models/zapora.dart';
import 'package:zaigraj/src/services/storitev_prijave.dart';

class StoritevTerenov extends ChangeNotifier {
  static final StoritevTerenov _instance = StoritevTerenov._internal();
  factory StoritevTerenov() => _instance;

  final FirebaseFirestore _baza = FirebaseFirestore.instance;
  final StoritevPrijave _prijava = StoritevPrijave();

  late final CollectionReference<Teren> _zbirkaTerenov = _baza
      .collection('tereni')
      .withConverter<Teren>(
    fromFirestore: Teren.fromFirestore,
    toFirestore: (_, _) =>
    throw UnsupportedError('CourtService is read-only'),
  );

  StreamSubscription<Map<String, List<Teren>>>? _narocnina;
  int _generation = 0;
  String? _subscribedUid;
  final Map<String, List<Teren>> _tereni = {};

  bool _isLoading = true;
  Object? _error;

  StoritevTerenov._internal() {
    _prijava.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  Map<String, List<Teren>> get tereni => UnmodifiableMapView({
    for (final entry in _tereni.entries)
      entry.key: List<Teren>.unmodifiable(entry.value),
  });

  bool get isLoading => _isLoading;
  Object? get error => _error;

  void _onAuthChanged() {
    final uid = _prijava.trenutniUporabnik?.uid;
    final isReady = !_prijava.isLoading && _prijava.jePrijavljen && uid != null;

    if (!isReady) {
      _generation++;
      unawaited(_narocnina?.cancel());
      _narocnina = null;
      _subscribedUid = null;

      _tereni.clear();
      _error = null;
      _isLoading = _prijava.isLoading;

      notifyListeners();
      return;
    }

    if (_narocnina != null && _subscribedUid == uid) {
      return;
    }

    unawaited(_narocnina?.cancel());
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
    _narocnina = _zbirkaTerenov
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

  Stream<List<Zapora>> spremljajZapore(
      String terenId,
      DateTime prviDan,
      DateTime zadnjiDan,
      ) {
    final from = prviDan.toIso8601String().split('T').first;
    final to = zadnjiDan.toIso8601String().split('T').first;

    return _zbirkaTerenov
        .doc(terenId)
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
    _prijava.removeListener(_onAuthChanged);
    unawaited(_narocnina?.cancel());
    super.dispose();
  }
}