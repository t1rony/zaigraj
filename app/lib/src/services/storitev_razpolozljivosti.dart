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
  final CourtService _storitevTerenov = CourtService();
  final ReservationService _storitevRezervacij = ReservationService();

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

  Map<DateTime, DnevnaRazpolozljivost>? getCourtAvailability(String terenId) {
    final days = _prostiTermini[terenId];
    return days == null ? null : UnmodifiableMapView(days);
  }

  DnevnaRazpolozljivost? getDayAvailability(String courtId, DateTime date) {
    return _prostiTermini[courtId]?[_dateOnly(date)];
  }

  Termin? getTermin(String courtId, DateTime date, int hour) {
    final day = getDayAvailability(courtId, date);
    if (day == null || hour < day.odpiranje || hour >= day.zapiranje) {
      return null;
    }
    return day.termini[hour - day.odpiranje];
  }

  Future<void> watchAvailability(
      Iterable<Teren> courts,
      DateTime dayStart,
      DateTime dayEnd,
      ) async {
    if (_disposed) return;

    final selectedCourts = courts.toList();
    final generation = ++_generation;

    await _cancelSubscriptions();

    if (_disposed || generation != _generation) return;

    _zapore.clear();
    _zasedenost.clear();
    _prostiTermini.clear();
    _pending.clear();
    _errors.clear();

    for (final court in selectedCourts) {
      _pending.add('${court.courtId}:closures');
      _pending.add('${court.courtId}:occupancy');
    }

    notifyListeners();

    for (final court in selectedCourts) {
      final id = court.courtId;
      final closureKey = '$id:closures';
      final occupancyKey = '$id:occupancy';

      _narocnineZapor[id] = _storitevTerenov
          .watchClosures(id, dayStart, dayEnd)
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

          _recalculateIfReady(court, dayStart, dayEnd);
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
          .spremljajZasedenost(id, dayStart, dayEnd)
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

          _recalculateIfReady(court, dayStart, dayEnd);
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

  Future<void> watchWeek(Iterable<Teren> courts, DateTime date) {
    final start = _dateOnly(date);
    final end = DateTime(start.year, start.month, start.day + 6);
    return watchAvailability(courts, start, end);
  }

  void _recalculateIfReady(
      Teren court,
      DateTime dayStart,
      DateTime dayEnd,
      ) {
    final id = court.courtId;
    final closureKey = '$id:closures';
    final occupancyKey = '$id:occupancy';

    if (_pending.contains(closureKey) ||
        _pending.contains(occupancyKey) ||
        _errors.containsKey(closureKey) ||
        _errors.containsKey(occupancyKey)) {
      return;
    }

    _recalculate(court, dayStart, dayEnd);
  }

  void _recalculate(
      Teren court,
      DateTime dayStart,
      DateTime dayEnd,
      ) {
    final zapore = _zapore[court.courtId] ?? {};
    final zasedenost = _zasedenost[court.courtId] ?? {};

    final start = _dateOnly(dayStart);
    final end = _dateOnly(dayEnd);

    final days = <DateTime, DnevnaRazpolozljivost>{};
    final repeatingClosures = zapore[null] ?? [];

    for (
    DateTime current = start;
    !current.isAfter(end);
    current = DateTime(current.year, current.month, current.day + 1)
    ) {
      final weekdayBit = 1 << (current.weekday - 1);

      for (final delovniCas in court.delovniCasi) {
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
          _applyClosure(closure, day);
        }
      }

      for (final closure in zapore[current] ?? <Zapora>[]) {
        _applyClosure(closure, day);
      }

      _applyOccupancy(zasedenost[current] ?? [], day);
    }

    _prostiTermini[court.courtId] = days;
  }

  void _applyClosure(Zapora closure, DnevnaRazpolozljivost day) {
    for (int hour = day.odpiranje; hour < day.zapiranje; hour++) {
      if ((closure.maska & (1 << hour)) != 0) {
        day.termini[hour - day.odpiranje] = (
        prost: false,
        razlog: closure.razlog,
        id: null,
        );
      }
    }
  }

  void _applyOccupancy(
      List<(int, String)> pariZasedenosti,
      DnevnaRazpolozljivost day,
      ) {
    for (final (ura, reservationId) in pariZasedenosti) {
      if (ura < day.odpiranje || ura >= day.zapiranje) {
        debugPrint('Ura izven meja odpiranja.');
        continue;
      }

      final index = ura - day.odpiranje;
      if (day.termini[index].prost) {
        day.termini[index] = (
        prost: false,
        razlog: 'Rezervirano',
        id: reservationId,
        );
      }
    }
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  Future<void> _cancelSubscriptions() async {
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

    unawaited(_cancelSubscriptions());

    super.dispose();
  }
}