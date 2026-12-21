import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:zaigraj/src/models/teren.dart';
import 'package:zaigraj/src/models/rezervacija.dart';
import 'package:zaigraj/src/models/zapora.dart';
import 'package:zaigraj/src/services/storitev_terenov.dart';
import 'package:zaigraj/src/services/storitev_rezervacij.dart';

typedef Termin = ({bool prost, String? razlog, String? id});

typedef DnevnaRazpolozljivost = ({
int cena,
int odpiranje,
int zapiranje,
List<Termin> termini,
});

class StoritevRazpolozljivosti extends ChangeNotifier {
  final StoritevTerenov _storitevTerenov = StoritevTerenov();
  final StoritevRezervacij _storitevRezervacij = StoritevRezervacij();

  final Map<String, StreamSubscription<List<Zapora>>> _narocnineZapor = {};
  final Map<String, StreamSubscription<List<Zasedenost>>>
  _narocnineZasedenosti = {};

  final Map<String, Map<DateTime?, List<Zapora>>> _zapore = {};
  final Map<String, Map<DateTime, List<(int, String)>>> _zasedenost = {};
  final Map<String, Map<DateTime, DnevnaRazpolozljivost>> _prostiTermini = {};

  final Set<String> _pending = {};
  final Map<String, Object> _errors = {};

  int _generation = 0;
  bool _disposed = false;

  bool get isLoading => _pending.isNotEmpty;

  Object? get error => _errors.isEmpty ? null : _errors.values.first;

  Map<DateTime, DnevnaRazpolozljivost>? razpolozljivostTerena(String terenId) {
    final dnevi = _prostiTermini[terenId];
    return dnevi == null ? null : UnmodifiableMapView(dnevi);
  }

  DnevnaRazpolozljivost? razpolozljivostZaDan(String terenId, DateTime izbraniDatum) {
    return _prostiTermini[terenId]?[_dateOnly(izbraniDatum)];
  }

  Termin? pridobiTermin(String terminId, DateTime izbraniDatum, int ura) {
    final dnevi = razpolozljivostZaDan(terminId, izbraniDatum);
    if (dnevi == null || ura < dnevi.odpiranje || ura >= dnevi.zapiranje) {
      return null;
    }
    return dnevi.termini[ura - dnevi.odpiranje];
  }

  Future<void> spremljajRazpolozljivost(
      Iterable<Teren> tereni,
      DateTime prviDan,
      DateTime zadnjiDan,
      ) async {
    if (_disposed) return;

    final izbraniTereni = tereni.toList();
    final generation = ++_generation;

    await _prekliciNarocnine();

    if (_disposed || generation != _generation) return;

    _zapore.clear();
    _zasedenost.clear();
    _prostiTermini.clear();
    _pending.clear();
    _errors.clear();

    for (final teren in izbraniTereni) {
      _pending.add('${teren.terenId}:closures');
      _pending.add('${teren.terenId}:occupancy');
    }

    notifyListeners();

    for (final teren in izbraniTereni) {
      final id = teren.terenId;
      final closureKey = '$id:closures';
      final occupancyKey = '$id:occupancy';

      _narocnineZapor[id] = _storitevTerenov
          .spremljajZapore(id, prviDan, zadnjiDan)
          .listen(
            (zapore) {
          if (_disposed || generation != _generation) return;

          final grouped = <DateTime?, List<Zapora>>{};
          for (final zapora in zapore) {
            final datum = zapora.datum;
            grouped
                .putIfAbsent(
              datum == null ? null : _dateOnly(datum),
                  () => [],
            )
                .add(zapora);
          }

          _zapore[id] = grouped;
          _errors.remove(closureKey);
          _pending.remove(closureKey);

          _recalculateIfReady(teren, prviDan, zadnjiDan);
          notifyListeners();
        },
        onError: (Object error) {
          debugPrint('Availability error ($id): $error');
          if (_disposed || generation != _generation) return;

          _errors[closureKey] = error;
          _pending.remove(closureKey);
          _zapore.remove(id);
          _prostiTermini.remove(id);

          notifyListeners();
        },
      );

      _narocnineZasedenosti[id] = _storitevRezervacij
          .spremljajZasedenost(id, prviDan, zadnjiDan)
          .listen(
            (zasedenost) {
          if (_disposed || generation != _generation) return;

          final grouped = <DateTime, List<(int, String)>>{};
          for (final termin in zasedenost) {
            final datum = _dateOnly(termin.datum);
            final ura = termin.zacetnaUra;
            final rezervacijaId = termin.rezervacijaId;

            if (ura < 0 || ura > 23) continue;

            grouped.putIfAbsent(datum, () => []).add((ura, rezervacijaId));
          }

          _zasedenost[id] = grouped;
          _errors.remove(occupancyKey);
          _pending.remove(occupancyKey);

          _recalculateIfReady(teren, prviDan, zadnjiDan);
          notifyListeners();
        },
        onError: (Object error) {
          debugPrint('Availability error ($id): $error');
          if (_disposed || generation != _generation) return;

          _errors[occupancyKey] = error;
          _pending.remove(occupancyKey);
          _zasedenost.remove(id);
          _prostiTermini.remove(id);

          notifyListeners();
        },
      );
    }
  }

  Future<void> spremljajTeden(Iterable<Teren> tereni, DateTime datum) {
    final start = _dateOnly(datum);
    final end = DateTime(start.year, start.month, start.day + 6);
    return spremljajRazpolozljivost(tereni, start, end);
  }

  void _recalculateIfReady(
      Teren teren,
      DateTime prviDan,
      DateTime zadnjiDan,
      ) {
    final id = teren.terenId;
    final closureKey = '$id:closures';
    final occupancyKey = '$id:occupancy';

    if (_pending.contains(closureKey) ||
        _pending.contains(occupancyKey) ||
        _errors.containsKey(closureKey) ||
        _errors.containsKey(occupancyKey)) {
      return;
    }

    _recalculate(teren, prviDan, zadnjiDan);
  }

  void _recalculate(
      Teren teren,
      DateTime prviDan,
      DateTime zadnjiDan,
      ) {
    final zapore = _zapore[teren.terenId] ?? {};
    final zasedenost = _zasedenost[teren.terenId] ?? {};

    final start = _dateOnly(prviDan);
    final end = _dateOnly(zadnjiDan);

    final days = <DateTime, DnevnaRazpolozljivost>{};
    final repeatingClosures = zapore[null] ?? [];

    for (
    DateTime current = start;
    !current.isAfter(end);
    current = DateTime(current.year, current.month, current.day + 1)
    ) {
      final weekdayBit = 1 << (current.weekday - 1);

      for (final delovniCas in teren.delovniCasi) {
        if ((delovniCas.dneviMaska & weekdayBit) == 0) {
          continue;
        }

        final cena = delovniCas.cena;
        final odpiranje = delovniCas.odpiranje;
        final zapiranje = delovniCas.zapiranje;

        if (odpiranje < 0 || zapiranje > 24 || zapiranje <= odpiranje) {
          continue;
        }

        days[current] = (
        cena: cena,
        odpiranje: odpiranje,
        zapiranje: zapiranje,
        termini: List<Termin>.filled(
          zapiranje - odpiranje,
          (prost: true, razlog: null, id: null),
        ),
        );

        break;
      }

      final day = days[current];
      if (day == null) continue;

      for (final closure in repeatingClosures) {
        if ((closure.dneviMaska & weekdayBit) != 0) {
          _upostevajZaporo(closure, day);
        }
      }

      for (final closure in zapore[current] ?? <Zapora>[]) {
        _upostevajZaporo(closure, day);
      }

      _upostevajZasedenost(zasedenost[current] ?? [], day);
    }

    _prostiTermini[teren.terenId] = days;
  }

  void _upostevajZaporo(Zapora zapora, DnevnaRazpolozljivost dan) {
    for (int ura = dan.odpiranje; ura < dan.zapiranje; ura++) {
      if ((zapora.maska & (1 << ura)) != 0) {
        dan.termini[ura - dan.odpiranje] = (
        prost: false,
        razlog: zapora.razlog,
        id: null,
        );
      }
    }
  }

  void _upostevajZasedenost(
      List<(int, String)> pariZasedenosti,
      DnevnaRazpolozljivost dan,
      ) {
    for (final (ura, rezervacijaId) in pariZasedenosti) {
      if (ura < dan.odpiranje || ura >= dan.zapiranje) {
        debugPrint('Ura izven meja odpiranja.');
        continue;
      }

      final index = ura - dan.odpiranje;
      if (dan.termini[index].prost) {
        dan.termini[index] = (
        prost: false,
        razlog: 'Rezervirano',
        id: rezervacijaId,
        );
      }
    }
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  Future<void> _prekliciNarocnine() async {
    final subscriptions = [
      ..._narocnineZapor.values,
      ..._narocnineZasedenosti.values,
    ];

    _narocnineZapor.clear();
    _narocnineZasedenosti.clear();

    await Future.wait(
      subscriptions.map((subscription) => subscription.cancel()),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;

    unawaited(_prekliciNarocnine());

    super.dispose();
  }
}