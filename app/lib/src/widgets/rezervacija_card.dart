import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/src/models/rezervacija.dart';

class RezervacijaCard extends StatelessWidget {
  final Rezervacija rezervacija;
  final VoidCallback? onCancel;

  const RezervacijaCard({super.key, required this.rezervacija, this.onCancel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // Header

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rezervacija.terenIme,
                        style: theme.textTheme.titleLarge,
                      ),

                      const SizedBox(height: 4),

                      Text(
                        _formatSport(rezervacija.terenSport),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                _buildStatus(context),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),

            // Reservation details
            _buildDetail(
              context,
              Icons.calendar_today_outlined,
              _formatDate(rezervacija.datum),
            ),

            const SizedBox(height: 12),

            _buildDetail(
              context,
              Icons.schedule,
              '${_formatTime(rezervacija.zacetek)} – '
              '${_formatTime(rezervacija.konec)}',
            ),

            const SizedBox(height: 12),

            _buildDetail(
              context,
              Icons.euro_symbol,
              _formatCena(rezervacija.cena),
            ),

            // Cancellation action
            if (rezervacija.jePrekljicljiva && onCancel != null) ...[
              const SizedBox(height: 12),
              const Divider(),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onCancel,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  child: const Text('Prekliči rezervacijo'),
                ),
              ),
            ] else if (rezervacija.jeAktivna &&
                rezervacija.zacetek.isAfter(DateTime.now()) &&
                !rezervacija.jePrekljicljiva) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),

              Text(
                'Odpoved je mogoča najpozneje 2 uri pred terminom.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatus(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final Color background;
    final Color foreground;
    final IconData icon;

    if (!rezervacija.jeAktivna) {
      background = colors.errorContainer;
      foreground = colors.onErrorContainer;
      icon = Icons.cancel_outlined;
    } else if (rezervacija.jeZakljucena) {
      background = colors.surfaceContainerHighest;
      foreground = colors.onSurfaceVariant;
      icon = Icons.done_all;
    } else {
      background = colors.primaryContainer;
      foreground = colors.onPrimaryContainer;
      icon = Icons.check_circle_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),

      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),

          const SizedBox(width: 6),

          Text(
            rezervacija.prikazStatusa,
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetail(BuildContext context, IconData icon, String value) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),

        const SizedBox(width: 12),

        Expanded(child: Text(value, style: theme.textTheme.bodyLarge)),
      ],
    );
  }

  String _formatDate(DateTime datum) {
    const dnevi = [
      'Ponedeljek',
      'Torek',
      'Sreda',
      'Četrtek',
      'Petek',
      'Sobota',
      'Nedelja',
    ];

    return '${dnevi[datum.weekday - 1]}, '
        '${datum.day}. ${datum.month}. ${datum.year}';
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  String _formatCena(int cena) {
    final euros = cena ~/ 100;
    final cents = (cena % 100).toString().padLeft(2, '0');

    return '$euros,$cents €';
  }

  String _formatSport(String sport) {
    if (sport.isEmpty) return sport;

    return sport[0].toUpperCase() + sport.substring(1);
  }
}
