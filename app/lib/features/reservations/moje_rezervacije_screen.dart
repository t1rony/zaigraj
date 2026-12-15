import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:zaigraj/models/rezervacija_model.dart';
import 'package:zaigraj/services/reservation_service.dart';
import 'package:zaigraj/widgets/app_bar.dart';
import 'package:zaigraj/widgets/rezervacija_card.dart';

class MojeRezervacijeScreen extends StatefulWidget {
  const MojeRezervacijeScreen({super.key});

  @override
  State<MojeRezervacijeScreen> createState() =>
      _MojeRezervacijeScreenState();
}

class _MojeRezervacijeScreenState
    extends State<MojeRezervacijeScreen> {

  final _reservationService = ReservationService.instance;

  late final Stream<List<Rezervacija>> _reservationStream;
  late final Timer _timer;
  final Set<String> _cancelling = {};

  Future<void> _cancelReservation(Rezervacija rezervacija) async {
    final id = rezervacija.rezervacijaId;

    if (_cancelling.contains(id)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Preklic rezervacije'),
        content: Text(
          'Ali res želite preklicati rezervacijo '
              'za ${rezervacija.courtIme}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Nazaj'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Prekliči rezervacijo'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      _cancelling.add(id);
    });

    try {
      await _reservationService.cancelReservation(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rezervacija je preklicana.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      debugPrint('Cancellation error: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is StateError
                ? e.message
                : 'Napaka pri preklicu rezervacije.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _cancelling.remove(id);
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();

    _reservationStream =
        _reservationService.watchMyReservations();

    _timer = Timer.periodic(
      const Duration(minutes: 1),
          (_) {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: PrijavljenAppBar(
          title: 'Moje rezervacije',
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Prihajajoče'),
              Tab(text: 'Zgodovina'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            context.push('/player/termini');
          },
          icon: const Icon(Icons.add),
          label: const Text('Rezerviraj'),
        ),

        body: StreamBuilder<List<Rezervacija>>(
          stream: _reservationStream,
          builder: (context, snapshot) {

            if (snapshot.hasError) {
              debugPrint(
                'Reservation stream error: ${snapshot.error}',
              );

              return _buildEmptyState(
                icon: Icons.error_outline,
                title: 'Napaka pri nalaganju',
                description:
                'Rezervacij ni bilo mogoče pridobiti.',
              );
            }

            if (snapshot.connectionState ==
                ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final rezervacije = snapshot.data ?? [];

            final prihajajoce = rezervacije
                .where((r) => r.jePrihajajoca)
                .toList();

            final zgodovina = rezervacije
                .where((r) => !r.jePrihajajoca)
                .toList()
                .reversed
                .toList();

            return TabBarView(
              children: [
                _buildReservationList(
                  prihajajoce,
                  isHistory: false,
                ),
                _buildReservationList(
                  zgodovina,
                  isHistory: true,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildReservationList(
      List<Rezervacija> rezervacije, {
        required bool isHistory,
      }) {
    if (rezervacije.isEmpty) {
      return _buildEmptyState(
        icon: isHistory
            ? Icons.history
            : Icons.calendar_month_outlined,
        title: isHistory
            ? 'Ni preteklih rezervacij'
            : 'Ni prihajajočih rezervacij',
        description: isHistory
            ? 'Tukaj bodo prikazane vaše pretekle rezervacije.'
            : 'Izberite prost termin in rezervirajte igrišče.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: rezervacije.length,

      separatorBuilder: (context, index) =>
      const SizedBox(height: 12),

      itemBuilder: (context, index) {
        final rezervacija = rezervacije[index];

        return RezervacijaCard(
          key: ValueKey(rezervacija.rezervacijaId),
          rezervacija: rezervacija,
          onCancel: _cancelling.contains(rezervacija.rezervacijaId)
              ? null
              : () => _cancelReservation(rezervacija),
        );
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String description,
    Widget? action,
  }) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant,
            ),

            const SizedBox(height: 20),

            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(
              description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),

            if (action != null) ...[
              const SizedBox(height: 24),
              action,
            ],
          ],
        ),
      ),
    );
  }
}