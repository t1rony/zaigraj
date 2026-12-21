import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/src/services/storitev_prijave.dart';

class PrijavljenAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PrijavljenAppBar({
    super.key,
    required this.title,
    this.toolbarHeight = 80,
    this.bottom,
  });

  final String title;
  final double toolbarHeight;
  static final _auth = StoritevPrijave();
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize => Size.fromHeight(
    toolbarHeight + (bottom?.preferredSize.height ?? 0),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return AppBar(
      toolbarHeight: toolbarHeight,
      title: Text(
        title,
        style: const TextStyle(fontSize: 28),
      ),
      actionsPadding: const EdgeInsets.only(right: 16),
      bottom: bottom,
      actions: [
        ListenableBuilder(
          listenable: _auth,
          builder: (context, _) {
            final appUser = _auth.profil;
            final initials = appUser != null
                ? (appUser.ime[0] + appUser.priimek[0]).toUpperCase()
                : null;

            return MenuAnchor(
              menuChildren: [
                if (appUser != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      '${appUser.ime} ${appUser.priimek}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                MenuItemButton(
                  onPressed: _auth.odjava,
                  leadingIcon: const Icon(Icons.logout),
                  child: const Text('Odjava'),
                ),
              ],
              builder: (context, controller, child) {
                return IconButton(
                  iconSize: 44,
                  tooltip: 'Profil',
                  onPressed: () {
                    if (controller.isOpen) {
                      controller.close();
                    } else {
                      controller.open();
                    }
                  },
                  icon: CircleAvatar(
                    radius: 22,
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.onPrimaryContainer,
                    child: initials != null
                        ? Text(
                      initials,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                        : const Icon(Icons.person, size: 26),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}