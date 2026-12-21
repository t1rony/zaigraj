import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/src/models/rezervacija.dart';
import 'package:zaigraj/src/services/storitev_rezervacij.dart';
import 'package:zaigraj/src/utils/rezultat.dart';
import 'package:zaigraj/src/widgets/app_bar.dart';

class PovzetekRezervacijeScreen extends StatefulWidget {
  final RezervacijaOsnutek osnutek;

  const PovzetekRezervacijeScreen({super.key, required this.osnutek});

  @override
  State<PovzetekRezervacijeScreen> createState() =>
      _PovzetekRezervacijeScreenState();
}

class _PovzetekRezervacijeScreenState extends State<PovzetekRezervacijeScreen> {
  final _reservationService = StoritevRezervacij();

  bool _isSubmitting = false;
  String? _error;

  RezervacijaOsnutek get _osnutek => widget.osnutek;

  Future<void> _confirmReservation() async {
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final result = await _reservationService.rezervirajTermin(_osnutek);
    if (!mounted) return;

    switch (result) {
      case Success():
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Termin je rezerviran.'),
            duration: Duration(seconds: 3),
          ),
        );
        context.go('/player/moje-rezervacije');
      case Failure(:final error, :final stackTrace):
        debugPrintStack(
          label: 'Reservation error: $error',
          stackTrace: stackTrace,
        );
        setState(() {
          _isSubmitting = false;
          _error = result.sporociloZaUporabnika();
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Main
    return Scaffold(
      appBar: PrijavljenAppBar(title: 'Povzetek'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(child: _buildReservationSummary()),
            ),
            if (_error case final message?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    message,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),

            _buildConfirmationButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildReservationSummary() {
    final theme = Theme.of(context);
    final court = _osnutek.termin;
    final hour = _osnutek.ura;
    final date = _osnutek.datum;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(court.ime, style: theme.textTheme.headlineSmall),

            const SizedBox(height: 4),

            Text(
              '${court.sport} · ${court.igralci} igralci',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),

            const Divider(height: 32),

            _buildDetail(
              Icons.calendar_today_outlined,
              'Datum',
              '${date.day}. ${date.month}. ${date.year}',
            ),

            const SizedBox(height: 24),

            _buildDetail(Icons.schedule, 'Termin', '$hour:00 – ${hour + 1}:00'),

            const SizedBox(height: 24),

            _buildDetail(Icons.timelapse, 'Trajanje', '60 minut'),

            const SizedBox(height: 24),

            _buildDetail(Icons.euro_symbol, 'Cena', formatCena(_osnutek.cena)),
          ],
        ),
      ),
    );
  }

  Widget _buildDetail(IconData icon, String label, String value) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 24, color: theme.colorScheme.primary),

        const SizedBox(width: 16),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 4),

              Text(value, style: theme.textTheme.titleMedium),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmationButton() {
    return FilledButton(
      onPressed: _isSubmitting ? null : _confirmReservation,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(_isSubmitting ? 'Potrjevanje...' : 'Potrdi rezervacijo'),
      ),
    );
  }
}
