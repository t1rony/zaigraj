import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/widgets/app_bar.dart';
import 'package:zaigraj/models/court_model.dart';
import 'package:zaigraj/services/court_service.dart';
import 'package:zaigraj/services/availability_service.dart';
import 'package:zaigraj/models/rezervacija_model.dart';

class TerminiScreen extends StatefulWidget {
  const TerminiScreen({super.key});

  @override
  State<TerminiScreen> createState() => _TerminiScreenState();
}

class _TerminiScreenState extends State<TerminiScreen> {
  // Services

  final _courts = CourtService.instance;
  final _availability = AvailabilityService();

  late final AppLifecycleListener _lifecycleListener;

  // State

  String? _selectedSport;

  late DateTime _weekStart;
  late DateTime _selectedDate;

  late DateTime _today;
  late DateTime _currentWeek;
  late DateTime _upperWeek;

  // Constants

  static const int _weeksAhead = 4;

  static const _weekdays = [
    'PON', 'TOR', 'SRE', 'ČET', 'PET', 'SOB', 'NED',
  ];

  static const _months = [
    'januar', 'februar', 'marec', 'april',
    'maj', 'junij', 'julij', 'avgust',
    'september', 'oktober', 'november', 'december',
  ];

  // Lifecycle

  @override
  void initState() {
    super.initState();

    _updateTedenDan();

    _selectedDate = _today;
    _weekStart = _currentWeek;

    _lifecycleListener = AppLifecycleListener(
      onResume: _refreshDates,
    );

    _courts.addListener(_onCourtsChanged);

    _selectedSport = _courts.tereni.keys.firstOrNull;

    _loadAvailability();
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _courts.removeListener(_onCourtsChanged);
    _availability.dispose();

    super.dispose();
  }

  // Getters

  List<Court> get _selectedCourts =>
      _courts.tereni[_selectedSport] ?? [];

  bool get _isWeekLowerBound =>
      !_weekStart.isAfter(_currentWeek);

  bool get _isWeekUpperBound =>
      !_weekStart.isBefore(_upperWeek);

  // Date helpers

  DateTime _dateOnly(DateTime date) {
    return DateTime(
      date.year,
      date.month,
      date.day,
    );
  }

  DateTime _addDays(DateTime date, int days) {
    return DateTime(
      date.year,
      date.month,
      date.day + days,
    );
  }

  DateTime _getMonday(DateTime date) {
    return _addDays(
      date,
      -(date.weekday - DateTime.monday),
    );
  }

  DateTime _weekDate(int offset) {
    return _addDays(_weekStart, offset);
  }

  String _formatDate(DateTime date) {
    return '${date.day}. ${_months[date.month - 1]}';
  }

  // Date management

  void _updateTedenDan() {
    _today = _dateOnly(DateTime.now());
    _currentWeek = _getMonday(_today);
    _upperWeek = _addDays(_currentWeek, _weeksAhead * 7);
  }

  void _validateDates() {
    // Selected week cannot be in the past.
    if (_weekStart.isBefore(_currentWeek)) {
      _weekStart = _currentWeek;
    }

    // Selected week cannot exceed the upper boundary.
    if (_weekStart.isAfter(_upperWeek)) {
      _weekStart = _upperWeek;
    }

    // Selected date must belong to the selected week.
    if (_selectedDate.isBefore(_weekStart) ||
        _selectedDate.isAfter(_weekDate(6))) {
      _selectedDate = _weekStart;
    }

    // Selected date cannot be in the past.
    if (_selectedDate.isBefore(_today)) {
      _selectedDate = _today;
    }
  }

  void _refreshDates() {
    if (!mounted) return;

    final previousWeek = _weekStart;

    setState(() {
      _updateTedenDan();
      _validateDates();
    });

    if (previousWeek != _weekStart) {
      _loadAvailability();
    }
  }

  void _changeWeek(int direction) {
    final previousWeek = _weekStart;

    setState(() {
      _updateTedenDan();

      _weekStart = _weekDate(direction * 7);
      _selectedDate = _weekStart;

      _validateDates();
    });

    if (previousWeek != _weekStart) {
      _loadAvailability();
    }
  }

  bool _isPastSlot(int hour) {
    final slotStart = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      hour,
    );

    return !slotStart.isAfter(DateTime.now());
  }

  // Data management

  void _onCourtsChanged() {
    if (!mounted) return;

    setState(() {
      if (!_courts.tereni.containsKey(_selectedSport)) {
        _selectedSport = _courts.tereni.keys.firstOrNull;
      }
    });

    _loadAvailability();
  }

  void _loadAvailability() {
    _availability.watchWeek(_selectedCourts, _weekStart);
  }

  // Selection

  void _selectSport(String? sport) {
    if (sport == null || sport == _selectedSport) return;

    setState(() {
      _selectedSport = sport;
    });

    _loadAvailability();
  }

  void _selectDate(DateTime date) {
    if (date.isBefore(_dateOnly(DateTime.now()))) {
      _refreshDates();
      return;
    }

    setState(() {
      _selectedDate = date;
    });
  }

  void _selectTermin(Court court, int hour, int cena) {
    if (_isPastSlot(hour)) {
      _refreshDates();
      return;
    }

    final osnutek = RezervacijaOsnutek(
        termin: court,
        datum: _selectedDate,
        ura: hour,
        cena: cena,
    );

    debugPrint(
      '${court.ime}, $_selectedDate, $hour:00',
    );

    context.push(
      '/player/povzetek-rezervacije',
      extra: osnutek,
    );
  }

  // Main layout

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PrijavljenAppBar(title: 'Termini'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSportSelector(),

            const SizedBox(height: 16),

            _buildWeekSelector(),
            _buildDaySelector(),

            const Divider(height: 24),

            Expanded(
              child: _buildAvailability(),
            ),
          ],
        ),
      ),
    );
  }

  // Sport selector

  Widget _buildSportSelector() {
    return DropdownMenu<String>(
      expandedInsets: EdgeInsets.zero,
      label: const Text('Šport'),
      initialSelection: _selectedSport,
      dropdownMenuEntries: _courts.tereni.keys.map((sport) {
        return DropdownMenuEntry(
          value: sport,
          label: sport,
        );
      }).toList(),
      onSelected: _selectSport,
    );
  }

  // Week navigation

  Widget _buildWeekSelector() {
    final weekEnd = _weekDate(6);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: _isWeekLowerBound
              ? null
              : () => _changeWeek(-1),
          icon: const Icon(Icons.chevron_left),
        ),

        Text(
          '${_formatDate(_weekStart)} – ${_formatDate(weekEnd)}',
          style: Theme.of(context).textTheme.titleMedium,
        ),

        IconButton(
          onPressed: _isWeekUpperBound
              ? null
              : () => _changeWeek(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  // Day selection

  Widget _buildDaySelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final date = _weekDate(index);
        final isPast = date.isBefore(_today);

        return Expanded(
          child: Column(
            children: [
              Text(
                _weekdays[index],
                style: Theme.of(context).textTheme.labelSmall,
              ),

              const SizedBox(height: 4),

              ChoiceChip(
                label: Text('${date.day}'),
                selected: date == _selectedDate,
                showCheckmark: false,
                labelPadding: EdgeInsets.zero,
                onSelected: isPast
                    ? null
                    : (_) => _selectDate(date),
              ),
            ],
          ),
        );
      }),
    );
  }

  // Availability list

  Widget _buildAvailability() {
    return ListenableBuilder(
      listenable: _availability,
      builder: (context, child) {
        if (_courts.isLoading || _availability.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (_courts.error != null || _availability.error != null) {
          return const Center(
            child: Text('Napaka pri nalaganju terminov.'),
          );
        }

        if (_selectedCourts.isEmpty) {
          return const Center(
            child: Text('Ni razpoložljivih igrišč.'),
          );
        }

        return ListView.separated(
          itemCount: _selectedCourts.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            return _buildCourtCard(_selectedCourts[index]);
          },
        );
      },
    );
  }

  // Individual court

  Widget _buildCourtCard(Court court) {
    final day = _availability.getDayAvailability(
      court.courtId,
      _selectedDate,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              court.ime,
              style: Theme.of(context).textTheme.titleLarge,
            ),

            Text(
              '${court.sport} · ${court.igralci} igralcev',
              style: Theme.of(context).textTheme.bodyMedium,
            ),

            const SizedBox(height: 16),

            if (day == null)
              const Text('Igrišče je zaprto.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: List.generate(
                  day.termini.length,
                      (index) {
                    return _buildTimeSlot(
                      court,
                      day.odpiranje + index,
                      day.cena,
                      day.termini[index],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Individual hourly slot

  Widget _buildTimeSlot(
      Court court,
      int hour,
      int cena,
      Termin termin,
      ) {
    final label = '${hour.toString().padLeft(2, '0')}:00';

    final isPast = _isPastSlot(hour);
    final isAvailable = termin.prost && !isPast;

    return Tooltip(
      message: isPast
          ? 'Termin je potekel.'
          : termin.razlog ?? label,
      child: ActionChip(
        label: Text(label),
        onPressed: isAvailable
            ? () => _selectTermin(court, hour, cena)
            : null,
      ),
    );
  }
}