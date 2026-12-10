import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class PrijavaScreen extends StatelessWidget {
  const PrijavaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prijava')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const TextField(decoration: InputDecoration(labelText: 'E-pošta')),
            const TextField(decoration: InputDecoration(labelText: 'Geslo'), obscureText: true),
            FilledButton(
              onPressed: () {
                context.go('/termini');
              },
              child: const Text('Prijava'),
            ),
            const Text("Nimate računa?"),
            FilledButton(
              onPressed: () {
                context.push('/registracija');
              },
              child: const Text('Ustvari račun'),
            )
          ],
        ),
      ),
    );
  }
}