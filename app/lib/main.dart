import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:app/firebase_options.dart';
import 'package:app/app/router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ZaigrajApp());
}

class ZaigrajApp extends StatelessWidget {
  const ZaigrajApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Zaigraj',
      theme: ThemeData(colorSchemeSeed: Colors.green),
      routerConfig: router,
    );
  }
}