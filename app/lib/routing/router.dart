import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/features/screens.dart';
import 'package:zaigraj/src/services/storitev_prijave.dart';
import 'package:zaigraj/src/models/rezervacija.dart' show RezervacijaOsnutek;

final _auth = StoritevPrijave();

final router = GoRouter(
  debugLogDiagnostics: true,
  initialLocation: '/prijava',
  refreshListenable: _auth,

  redirect: (context, state) {
    if (_auth.isLoading) {
      return null;
    }

    // final user = _auth.currentUser;
    // final appUser = _auth.userData;
    final location = state.matchedLocation;

    final isAuthPage = location == '/prijava' || location == '/registracija';

    if (!_auth.jePrijavljen) {
      return isAuthPage ? null : '/prijava';
    }

    final isPlayer = _auth.jeIgralec;

    debugPrint('Role: ${_auth.profil?.vloga}');
    debugPrint('Location: ${state.matchedLocation}');
    debugPrint(
      'Redirect: ${state.matchedLocation}, '
          'loading: ${_auth.isLoading}, '
          'role: ${_auth.profil?.vloga}',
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
