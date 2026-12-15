import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:zaigraj/models/court_model.dart';
import 'package:zaigraj/models/rezervacija_model.dart';
import 'package:zaigraj/services/court_service.dart';
import 'package:zaigraj/services/reservation_service.dart';

typedef Termin = ({bool prost, String? razlog, String? id});

typedef DnevnaRazpolozljivost = ({
  int cena,
  int odpiranje,
  int zapiranje,
  List<Termin> termini,
});

class AvailabilityService extends ChangeNotifier {
  final _courts = CourtService.instance;
  final _reservations = ReservationService.instance;

  // Subscriptions
  final _closureSubscriptions =
  <String, StreamSubscription<List<Closure>>>{};

  final _occupancySubscriptions =
  <String, StreamSubscription<List<Zasedenost>>>{};

  // Data
  final _zapore = <String, Map<DateTime?, List<Closure>>>{};

  final _zasedenost = <String, Map<DateTime, List<(int, String)>>>{};

  final _prostiTermini =
  <String, Map<DateTime, DnevnaRazpolozljivost>>{};

  // State
  final _pending = <String>{};
  final _errors = <String, Object>{};

  int _generation = 0;
  bool _disposed = false;

  // Getters
  bool get isLoading => _pending.isNotEmpty;

  Object? get error => _errors.isEmpty ? null : _errors.values.first;

  Map<DateTime, DnevnaRazpolozljivost>? getCourtAvailability(
      String courtId,
      ) {
    return _prostiTermini[courtId];
  }

  DnevnaRazpolozljivost? getDayAvailability(
      String courtId,
      DateTime date,
      ) {
    return _prostiTermini[courtId]?[_dateOnly(date)];
  }

  Termin? getTermin(String courtId, DateTime date, int hour) {
    final day = getDayAvailability(courtId, date);

    if (day == null || hour < day.odpiranje || hour >= day.zapiranje) {
      return null;
    }

    return day.termini[hour - day.odpiranje];
  }

  // Public methods
  Future<void> watchAvailability(
      Iterable<Court> courts,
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

      // Watch closures
      _closureSubscriptions[id] = _courts
          .watchClosures(id, dayStart, dayEnd)
          .listen(
            (zapore) {
          if (_disposed || generation != _generation) return;

          final grouped = <DateTime?, List<Closure>>{};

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
          _prostiTermini.remove(id);

          notifyListeners();
        },
      );

      // Watch occupancy
      _occupancySubscriptions[id] = _reservations
          .watchOccupancy(id, dayStart, dayEnd)
          .listen(
            (zasedenost) {
          if (_disposed || generation != _generation) return;

          final grouped = <DateTime, List<(int, String)>>{};

          for (final termin in zasedenost) {
            final datum = _dateOnly(termin.datum);
            final ura = termin.zacetnaUra;
            final rezervacijaId = termin.rezervacijaId;

            if (ura < 0 || ura > 23) continue;

            grouped.putIfAbsent(datum, () => [])
            .add(
                (ura, rezervacijaId)
            );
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
          _prostiTermini.remove(id);

          notifyListeners();
        },
      );
    }
  }

  Future<void> watchWeek(Iterable<Court> courts, DateTime date) {
    final start = _dateOnly(date);

    final end = DateTime(start.year, start.month, start.day + 6);

    return watchAvailability(courts, start, end);
  }

  // Availability calculation
  void _recalculateIfReady(
      Court court,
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
      Court court,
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

      // 1. Find working hours for the current day.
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
          (
          prost: true,
          razlog: null,
          id: null,
          ),
        ),
        );

        break;
      }

      final day = days[current];

      // No working hours on this day.
      if (day == null) continue;

      // 2. Apply recurring closures.
      for (final closure in repeatingClosures) {
        if ((closure.dneviMaska & weekdayBit) != 0) {
          _applyClosure(closure, day);
        }
      }

      // 3. Apply date-specific closures.
      for (final closure in zapore[current] ?? <Closure>[]) {
        _applyClosure(closure, day);
      }

      // 4. Apply existing reservations.
      _applyOccupancy(zasedenost[current] ?? [], day);
    }

    _prostiTermini[court.courtId] = days;
  }

  void _applyClosure(Closure closure, DnevnaRazpolozljivost day) {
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

  // Helpers
  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  Future<void> _cancelSubscriptions() async {
    final subscriptions = [
      ..._closureSubscriptions.values,
      ..._occupancySubscriptions.values,
    ];

    _closureSubscriptions.clear();
    _occupancySubscriptions.clear();

    await Future.wait(
      subscriptions.map((subscription) => subscription.cancel()),
    );
  }

  // Lifecycle
  @override
  void dispose() {
    _disposed = true;
    _generation++;

    unawaited(_cancelSubscriptions());

    super.dispose();
  }
}