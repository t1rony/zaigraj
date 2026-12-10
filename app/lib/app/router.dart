import 'package:go_router/go_router.dart';
import 'package:app/screens/vsi/prijava.dart';
import 'package:app/screens/igralci/registracija.dart';
import 'package:app/screens/igralci/termini.dart';
import 'package:app/screens/igralci/povzetek_rezervacije.dart';
import 'package:app/screens/igralci/moje_rezervacije.dart';
import 'package:app/screens/upravljalci_igrisc/dnevni_urnik.dart';

final router = GoRouter(
  initialLocation: '/prijava',
  routes: [
    GoRoute(path: '/prijava', builder: (context, state) => const PrijavaScreen()),
    GoRoute(path: '/registracija', builder: (context, state) => const RegistracijaScreen()),
    GoRoute(path: '/termini', builder: (context, state) => const TerminiScreen()),
    GoRoute(path: '/povzetek_rezervacije', builder: (context, state) => const PovzetekRezervacijeScreen()),
    GoRoute(path: '/moje_rezervacije', builder: (context, state) => const MojeRezervacijeScreen()),
    GoRoute(path: '/dnevni_urnik', builder: (context, state) => const DnevniUrnikScreen()),
  ],
);