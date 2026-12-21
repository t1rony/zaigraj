import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/src/models/rezervacija.dart';
import 'package:zaigraj/src/models/teren.dart';
import 'package:zaigraj/src/services/storitev_razpolozljivosti.dart';
import 'package:zaigraj/src/widgets/courts_widgets.dart';

class TerminiScreen extends StatelessWidget {
  const TerminiScreen({super.key});

  bool _hasAvailableSlots(
      List<Teren> courts,
      DateTime datum,
      StoritevRazpolozljivosti availability,
      ) {
    for (final court in courts) {
      final day = availability.razpolozljivostZaDan(
        court.terenId,
        datum,
      );

      if (day == null) continue;

      for (final (index, termin) in day.termini.indexed) {
        final hour = day.odpiranje + index;

        if (termin.prost && !_isPastSlot(datum, hour)) {
          return true;
        }
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return DanTedenTerminiScreen(
      title: "Termini",
      terminiBuilder: _buildTermini,
    );
  }

  Widget _buildTermini(
    BuildContext context,
    List<Teren> courts,
    DateTime datum,
    StoritevRazpolozljivosti availability,
  ) {
    if (!_hasAvailableSlots(courts, datum, availability)) {
      return const Center(
        child: Text('Za ta dan ni prostih terminov.'),
      );
    }

    return ListView.separated(
      itemCount: courts.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        return _buildCourtCard(context, courts[index], datum, availability);
      },
    );
  }

  Widget _buildCourtCard(
    BuildContext context,
    Teren court,
    DateTime datum,
    StoritevRazpolozljivosti availability,
  ) {
    final day = availability.razpolozljivostZaDan(court.terenId, datum);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(court.ime, style: Theme.of(context).textTheme.titleLarge),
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
                  (index) => _buildTimeSlot(
                    context,
                    court,
                    datum,
                    day.odpiranje + index,
                    day.cena,
                    day.termini[index],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSlot(
    BuildContext context,
    Teren court,
    DateTime datum,
    int hour,
    int cena,
    Termin termin,
  ) {
    final label = '${hour.toString().padLeft(2, '0')}:00';

    final isPast = _isPastSlot(datum, hour);
    final isAvailable = termin.prost && !isPast;

    return Tooltip(
      message: isPast ? 'Termin je potekel.' : termin.razlog ?? label,
      child: ActionChip(
        label: Text(label),
        onPressed: isAvailable
            ? () => _selectTermin(context, court, datum, hour, cena)
            : null,
      ),
    );
  }

  bool _isPastSlot(DateTime datum, int hour) {
    final slotStart = DateTime(datum.year, datum.month, datum.day, hour);

    return !slotStart.isAfter(DateTime.now());
  }

  void _selectTermin(
    BuildContext context,
    Teren court,
    DateTime datum,
    int hour,
    int cena,
  ) {
    if (_isPastSlot(datum, hour)) return;

    final osnutek = RezervacijaOsnutek(
      termin: court,
      datum: datum,
      ura: hour,
      cena: cena,
    );

    context.push('/player/povzetek-rezervacije', extra: osnutek);
  }
}
