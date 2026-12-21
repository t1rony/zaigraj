import 'package:firebase_core/firebase_core.dart' show Firebase, Timestamp;
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:zaigraj/aplikacija.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  late final tz.Location ljubljana;

  await Firebase.initializeApp();
  tz_data.initializeTimeZones();
  ljubljana = tz.getLocation('Europe/Ljubljana');

  runApp(const MyApp());
}
