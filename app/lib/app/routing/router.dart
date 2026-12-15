import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/features/authentication/prijava_screen.dart';
import 'package:zaigraj/features/authentication/registracija_screen.dart';
import 'package:zaigraj/features/reservations/termini_screen.dart';
import 'package:zaigraj/features/reservations/povzetek_rezervacije_screen.dart';
import 'package:zaigraj/features/reservations/moje_rezervacije_screen.dart';
import 'package:zaigraj/features/management/dnevni_urnik_screen.dart';
import 'package:zaigraj/models/rezervacija_model.dart';
import 'package:zaigraj/services/auth_service.dart';
import 'package:zaigraj/models/user_model.dart';

final _auth = AuthService.instance;

final router = GoRouter(
  debugLogDiagnostics: true,
  initialLocation: '/prijava',
  refreshListenable: _auth,

  redirect: (context, state) {
    if (_auth.isLoading) {
      return null;
    }

    final user = _auth.currentUser;
    final appUser = _auth.userData;
    final location = state.matchedLocation;

    final isAuthPage = location == '/prijava' || location == '/registracija';

    if (user == null || appUser == null) {
      return isAuthPage ? null : '/prijava';
    }

    final isPlayer = appUser.vloga == UserRole.igralec;

    debugPrint('Role: ${_auth.userData?.vloga}');
    debugPrint('Location: ${state.matchedLocation}');
    debugPrint(
      'Redirect: ${state.matchedLocation}, '
          'loading: ${_auth.isLoading}, '
          'role: ${_auth.userData?.vloga}',
    );

    final home = isPlayer ? '/player/moje-rezervacije' : '/manager/dnevni-urnik';

    final prefix = isPlayer ? '/player/' : '/manager/';

    if (isAuthPage) {
      return home;
    }

    if (!location.startsWith(prefix)) {
      return home;
    }

    return null;
  },
  routes: [
    GoRoute(
      path: '/prijava',
      builder: (context, state) => const PrijavaScreen(),
    ),
    GoRoute(
      path: '/registracija',
      builder: (context, state) => const RegistracijaScreen(),
    ),
    GoRoute(
      path: '/player/termini',
      builder: (context, state) => const TerminiScreen(),
    ),
    GoRoute(
      path: '/player/povzetek-rezervacije',

      redirect: (context, state) {
        if (state.extra is! RezervacijaOsnutek) {
          return '/player/termini';
        }

        return null;
      },

      builder: (context, state) => PovzetekRezervacijeScreen(
        osnutek: state.extra as RezervacijaOsnutek,
      ),
    ),
    GoRoute(
      path: '/player/moje-rezervacije',
      builder: (context, state) => const MojeRezervacijeScreen(),
    ),
    GoRoute(
      path: '/manager/dnevni-urnik',
      builder: (context, state) => const DnevniUrnikScreen(),
    ),
  ],
);
