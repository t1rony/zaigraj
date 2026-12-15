import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/models/court_model.dart';
import 'package:zaigraj/models/rezervacija_model.dart';
import 'package:zaigraj/services/availability_service.dart';
import 'package:zaigraj/widgets/courts_widgets.dart';

class TerminiScreen extends StatelessWidget {
  const TerminiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DanTedenTerminiScreen(title: "Termini",
        terminiBuilder: _buildTermini
    );
  }


  Widget _buildTermini(
      BuildContext context,
      List<Court> courts,
      DateTime datum,
      AvailabilityService availability,
      ) {
    return ListView.separated(
      itemCount: courts.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        return _buildCourtCard(
          context,
          courts[index],
          datum,
          availability,
        );
      },
    );
  }

  Widget _buildCourtCard(
      BuildContext context,
      Court court,
      DateTime datum,
      AvailabilityService availability,
      ) {
    final day = availability.getDayAvailability(
      court.courtId,
      datum,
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
      Court court,
      DateTime datum,
      int hour,
      int cena,
      Termin termin,
      ) {
    final label = '${hour.toString().padLeft(2, '0')}:00';

    final isPast = _isPastSlot(datum, hour);
    final isAvailable = termin.prost && !isPast;

    return Tooltip(
      message: isPast
          ? 'Termin je potekel.'
          : termin.razlog ?? label,
      child: ActionChip(
        label: Text(label),
        onPressed: isAvailable
            ? () => _selectTermin(
          context,
          court,
          datum,
          hour,
          cena,
        )
            : null,
      ),
    );
  }

  bool _isPastSlot(DateTime datum, int hour) {
    final slotStart = DateTime(
      datum.year,
      datum.month,
      datum.day,
      hour,
    );

    return !slotStart.isAfter(DateTime.now());
  }

  void _selectTermin(
      BuildContext context,
      Court court,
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

    context.push(
      '/player/povzetek-rezervacije',
      extra: osnutek,
    );
  }
}