import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class RegistracijaScreen extends StatelessWidget {
  const RegistracijaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registracija')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(decoration: InputDecoration(labelText: 'Ime in priimek')),
            TextField(decoration: InputDecoration(labelText: 'E-pošta')),
            TextField(decoration: InputDecoration(labelText: 'Geslo'), obscureText: true),
            TextField(decoration: InputDecoration(labelText: 'Ponovi geslo'), obscureText: true),
            FilledButton(
              onPressed: () {
                context.go('/termini');
              },
              child: const Text('Ustvari račun'),
            ),
            TextButton(
              onPressed: () {
                context.pop();
              },
              child: const Text("Nazaj")
            )
          ],
        ),
      ),
    );
  }
}