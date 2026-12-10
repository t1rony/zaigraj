import 'package:material_ui/material_ui.dart';

class MojeRezervacijeScreen extends StatelessWidget {
  const MojeRezervacijeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Moje rezervacije')),
      body: const Center(child: Text('Moje rezervacije')),
    );
  }
}
