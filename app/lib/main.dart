import 'package:firebase_core/firebase_core.dart' show Firebase;
import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/app.dart';
import 'package:zaigraj/src/utils/ljubljana_time.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  initLjubljanaTime();

  runApp(const MyApp());
}
