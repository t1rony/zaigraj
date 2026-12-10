import 'package:material_ui/material_ui.dart';

class PovzetekRezervacijeScreen extends StatelessWidget {
  const PovzetekRezervacijeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Povzetek rezervacije')),
      body: const Center(child: Text('Povzetek rezervacije')),
    );
  }
}
