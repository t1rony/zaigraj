import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/models/court_model.dart';
import 'package:zaigraj/models/rezervacija_model.dart';
import 'package:zaigraj/services/availability_service.dart';
import 'package:zaigraj/services/reservation_service.dart';
import 'package:zaigraj/widgets/courts_widgets.dart';

class DnevniUrnikScreen extends StatelessWidget {
  const DnevniUrnikScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DanTedenTerminiScreen(
      title: 'Dnevni urnik',
      terminiBuilder: (context, courts, datum, availability) {
        return _Urnik(
          courts: courts,
          datum: datum,
          availability: availability,
        );
      },
    );
  }
}

class _Urnik extends StatefulWidget {
  const _Urnik({
    required this.courts,
    required this.datum,
    required this.availability,
  });

  final List<Court> courts;
  final DateTime datum;
  final AvailabilityService availability;

  @override
  State<_Urnik> createState() => _UrnikState();
}

class _UrnikState extends State<_Urnik> {
  final _reservationService = ReservationService.instance;

  late Stream<Map<String, Rezervacija>> _reservationStream;

  @override
  void initState() {
    super.initState();
    _watchReservations();
  }

  @override
  void didUpdateWidget(covariant _Urnik oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.datum != widget.datum) {
      _watchReservations();
    }
  }

  void _watchReservations() {
    _reservationStream = _reservationService
        .watchDayReservations(widget.datum);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, Rezervacija>>(
      stream: _reservationStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Reservation error: ${snapshot.error}');

          return const Center(
            child: Text('Napaka pri nalaganju rezervacij.'),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return _buildUrnik(
          context,
          widget.courts,
          widget.datum,
          widget.availability,
          snapshot.data ?? const {},
        );
      },
    );
  }

  Widget _buildUrnik(
      BuildContext context,
      List<Court> courts,
      DateTime datum,
      AvailabilityService availability,
      Map<String, Rezervacija> rezervacije,
      ) {
    final colors = Theme.of(context).colorScheme;
    final days = <DnevnaRazpolozljivost?>[];

    int minOdpiranje = 24;
    int maxZapiranje = 0;

    for (final court in courts) {
      final day = availability.getDayAvailability(
        court.courtId,
        datum,
      );

      days.add(day);

      if (day != null) {
        if (day.odpiranje < minOdpiranje) {
          minOdpiranje = day.odpiranje;
        }

        if (day.zapiranje > maxZapiranje) {
          maxZapiranje = day.zapiranje;
        }
      }
    }

    if (minOdpiranje >= maxZapiranje) {
      return const Center(
        child: Text('Ni razpoložljivih terminov.'),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Table(
          defaultColumnWidth: const FixedColumnWidth(130),
          columnWidths: const {
            0: FixedColumnWidth(50),
          },
          border: TableBorder(
            horizontalInside: BorderSide(
              color: colors.outlineVariant,
            ),
            verticalInside: BorderSide(
              color: colors.outlineVariant,
            ),
          ),
          children: [
            // Header
            TableRow(
              children: [
                const SizedBox(height: 48),

                for (final court in courts)
                  SizedBox(
                    height: 48,
                    child: Center(
                      child: Text(
                        court.ime,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // Hours
            for (int ura = minOdpiranje;
            ura < maxZapiranje;
            ura++)
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      '${ura.toString().padLeft(2, '0')}:00',
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),

                  for (final day in days)
                    _buildTermin(
                      context,
                      day != null &&
                          ura >= day.odpiranje &&
                          ura < day.zapiranje
                          ? day.termini[ura - day.odpiranje]
                          : null,
                      rezervacije,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTermin(
      BuildContext context,
      Termin? termin,
      Map<String, Rezervacija> rezervacije,
      ) {
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      height: 40,
      child: switch (termin) {
      // Outside working hours
        null => ColoredBox(
          color: colors.surfaceContainerHighest,
        ),

      // Available
        (prost: true, razlog: _, id: _) =>
        const SizedBox.expand(),

      // Reserved or closed
        (prost: false, razlog: final razlog, id: final id) =>
            Container(
              margin: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: id != null
                    ? colors.primaryContainer
                    : colors.errorContainer,
                borderRadius: BorderRadius.circular(4),
              ),
              clipBehavior: Clip.antiAlias,
              child: Row(
                children: [
                  Container(
                    width: 3,
                    color: id != null
                        ? colors.primary
                        : colors.error,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        id != null
                            ? rezervacije[id]?.igralecIme ?? 'Rezervirano'
                            : razlog ?? 'Zaprto',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: id != null
                              ? colors.onPrimaryContainer
                              : colors.onErrorContainer,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
      },
    );
  }
}