import 'package:go_router/go_router.dart';
import 'package:zaigraj/features/authentication/prijava_screen.dart';
import 'package:zaigraj/features/authentication/registracija_screen.dart';
import 'package:zaigraj/features/reservations/termini_screen.dart';
import 'package:zaigraj/features/reservations/povzetek_rezervacije_screen.dart';
import 'package:zaigraj/features/reservations/moje_rezervacije_screen.dart';
import 'package:zaigraj/features/management/dnevni_urnik_screen.dart';

final _router = GoRouter(
  initialLocation: '/prijava',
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
      builder: (context, state) => const PovzetekRezervacijeScreen(),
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
