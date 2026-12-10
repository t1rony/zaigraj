import 'package:material_ui/material_ui.dart';

class DnevniUrnikScreen extends StatelessWidget {
  const DnevniUrnikScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dnevni urnik')),
      body: const Center(child: Text('Dnevni urnik')),
    );
  }
}
