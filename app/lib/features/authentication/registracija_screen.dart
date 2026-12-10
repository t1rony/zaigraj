import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class RegistracijaScreen extends StatefulWidget {
  const RegistracijaScreen({super.key});

  @override
  State<RegistracijaScreen> createState() => _RegistracijaScreenState();
}

class _RegistracijaScreenState extends State<RegistracijaScreen> {
  final _ime = TextEditingController();
  final _eposta = TextEditingController();
  final _geslo = TextEditingController();
  final _ponoviGeslo = TextEditingController();
  bool _nalaganje = false;
  String? _napaka;

  @override
  void dispose() {
    _ime.dispose();
    _eposta.dispose();
    _geslo.dispose();
    _ponoviGeslo.dispose();
    super.dispose();
  }

  Future<void> _registracija() async {
    if (_ime.text.trim().isEmpty) {
      setState(() => _napaka = 'Vnesite ime in priimek.');
      return;
    }
    if (_geslo.text != _ponoviGeslo.text) {
      setState(() => _napaka = 'Gesli se ne ujemata.');
      return;
    }
    setState(() {
      _nalaganje = true;
      _napaka = null;
    });
    try {
      final rezultat = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _eposta.text.trim(),
        password: _geslo.text,
      );
      await rezultat.user?.updateDisplayName(_ime.text.trim());
      if (mounted) context.go('/termini');
    } on FirebaseAuthException catch (e) {
      setState(() => _napaka = switch (e.code) {
            'invalid-email' => 'Neveljaven e-poštni naslov.',
            'email-already-in-use' => 'Račun s to e-pošto že obstaja.',
            'weak-password' => 'Geslo mora imeti vsaj 6 znakov.',
            'network-request-failed' => 'Ni internetne povezave.',
            _ => 'Registracija ni uspela (${e.code}).',
          });
    } finally {
      if (mounted) setState(() => _nalaganje = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registracija')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _ime,
              decoration: const InputDecoration(labelText: 'Ime in priimek'),
            ),
            TextField(
              controller: _eposta,
              decoration: const InputDecoration(labelText: 'E-pošta'),
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: _geslo,
              decoration: const InputDecoration(labelText: 'Geslo'),
              obscureText: true,
            ),
            TextField(
              controller: _ponoviGeslo,
              decoration: const InputDecoration(labelText: 'Ponovi geslo'),
              obscureText: true,
            ),
            if (_napaka != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_napaka!, style: const TextStyle(color: Colors.red)),
              ),
            FilledButton(
              onPressed: _nalaganje ? null : _registracija,
              child: _nalaganje
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Ustvari račun'),
            ),
            TextButton(
              onPressed: () {
                context.pop();
              },
              child: const Text("Nazaj"),
            )
          ],
        ),
      ),
    );
  }
}
