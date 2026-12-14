import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/widgets/app_bar.dart';

class DnevniUrnikScreen extends StatefulWidget {
  const DnevniUrnikScreen({super.key});

  @override
  State<DnevniUrnikScreen> createState() => _DnevniUrnikScreenState();
}

class _DnevniUrnikScreenState extends State<DnevniUrnikScreen> {

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: PrijavljenAppBar(title: 'Dnevni urnik'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

          ],
        ),
      ),
    );
  }
}
