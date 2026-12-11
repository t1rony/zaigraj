import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/services/auth_service.dart';
import 'package:zaigraj/services/court_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TerminiScreen extends StatefulWidget {
  const TerminiScreen({super.key});

  @override
  State<TerminiScreen> createState() => _TerminiScreenState();
}

class _TerminiScreenState extends State<TerminiScreen> {
  final _auth = AuthService.instance;

  Future<void> _logout() async {
    await _auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    final appUser = _auth.userData;

    return Scaffold(
      appBar: AppBar(title: const Text('Dnevni urnik')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Pozdravljen, ${appUser?.ime} ${appUser?.priimek}"),
            FilledButton(
              onPressed: _logout,
              child: const Text('Odjava'),
            ),
          ],
        ),
      ),
    );
  }
}