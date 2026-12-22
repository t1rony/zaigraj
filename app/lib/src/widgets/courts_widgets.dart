import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/src/models/teren.dart';
import 'package:zaigraj/src/services/storitev_razpolozljivosti.dart';
import 'package:zaigraj/src/services/storitev_terenov.dart';
import 'package:zaigraj/src/widgets/app_bar.dart';

typedef TerminiBuilder = Widget Function(
  BuildContext context,
  List<Teren> courts,
  DateTime datum,
  StoritevRazpolozljivosti availability,
);

class DanTedenTerminiScreen extends StatefulWidget {
  const DanTedenTerminiScreen({
    super.key,
    required this.title,
    required this.terminiBuilder,
  });

  final String title;
  final TerminiBuilder terminiBuilder;

  @override
  State<DanTedenTerminiScreen> createState() => _DanTedenTerminiScreenState();
}

class _DanTedenTerminiScreenState extends State<DanTedenTerminiScreen> {
  // Services

  final _courts = StoritevTerenov();
  final _availability = StoritevRazpolozljivosti();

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

  static const _weekdays = ['PON', 'TOR', 'SRE', 'ČET', 'PET', 'SOB', 'NED'];

  static const _months = [
    'januar',
    'februar',
    'marec',
    'april',
    'maj',
    'junij',
    'julij',
    'avgust',
    'september',
    'oktober',
    'november',
    'december',
  ];

  // Lifecycle

  @override
  void initState() {
    super.initState();

    _updateTedenDan();

    _selectedDate = _today;
    _weekStart = _currentWeek;

    _lifecycleListener = AppLifecycleListener(onResume: _refreshDates);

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

  List<Teren> get _selectedCourts => _courts.tereni[_selectedSport] ?? [];

  bool get _isWeekLowerBound => !_weekStart.isAfter(_currentWeek);

  bool get _isWeekUpperBound => !_weekStart.isBefore(_upperWeek);

  // Date helpers

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  DateTime _addDays(DateTime date, int days) {
    return DateTime(date.year, date.month, date.day + days);
  }

  DateTime _getMonday(DateTime date) {
    return _addDays(date, -(date.weekday - DateTime.monday));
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
    _availability.spremljajTeden(_selectedCourts, _weekStart);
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

  // Main layout

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PrijavljenAppBar(title: widget.title),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSportSelector(),

            const SizedBox(height: 16),

            _buildWeekSelector(),
            _buildDaySelector(),

            const Divider(height: 24),

            Expanded(child: _buildAvailability()),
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
        return DropdownMenuEntry(value: sport, label: sport);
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
          onPressed: _isWeekLowerBound ? null : () => _changeWeek(-1),
          icon: const Icon(Icons.chevron_left),
        ),

        Text(
          '${_formatDate(_weekStart)} – ${_formatDate(weekEnd)}',
          style: Theme.of(context).textTheme.titleMedium,
        ),

        IconButton(
          onPressed: _isWeekUpperBound ? null : () => _changeWeek(1),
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
                onSelected: isPast ? null : (_) => _selectDate(date),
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
      listenable: Listenable.merge([_courts, _availability]),
      builder: (context, child) {
        final courtFailed = _courts.error != null;
        if (courtFailed ||
            (!_courts.isLoading && _availability.error != null)) {
          return Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    courtFailed
                        ? 'Napaka pri nalaganju igrišč.'
                        : 'Napaka pri nalaganju terminov.',
                  ),
                  TextButton(
                    onPressed: courtFailed ? _courts.retry : _loadAvailability,
                    child: const Text('Poskusi znova'),
                  ),
                ],
              ),
            ),
          );
        }
        if (_courts.isLoading || _availability.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_selectedCourts.isEmpty) {
          return const Center(child: Text('Ni razpoložljivih igrišč.'));
        }

        return widget.terminiBuilder(
          context,
          _selectedCourts,
          _selectedDate,
          _availability,
        );
      },
    );
  }
}
