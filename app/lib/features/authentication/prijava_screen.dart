import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class PrijavaScreen extends StatefulWidget {
  const PrijavaScreen({super.key});

  @override
  State<PrijavaScreen> createState() => _PrijavaScreenState();
}

class _PrijavaScreenState extends State<PrijavaScreen> {
  final _eposta = TextEditingController();
  final _geslo = TextEditingController();
  bool _nalaganje = false;
  String? _napaka;

  @override
  void dispose() {
    _eposta.dispose();
    _geslo.dispose();
    super.dispose();
  }

  Future<void> _prijava() async {
    setState(() {
      _nalaganje = true;
      _napaka = null;
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _eposta.text.trim(),
        password: _geslo.text,
      );
      if (mounted) context.go('/termini');
    } on FirebaseAuthException catch (e) {
      setState(() => _napaka = switch (e.code) {
            'invalid-email' => 'Neveljaven e-poštni naslov.',
            'invalid-credential' ||
            'wrong-password' ||
            'user-not-found' =>
              'Napačna e-pošta ali geslo.',
            'too-many-requests' => 'Preveč poskusov. Poskusite kasneje.',
            'network-request-failed' => 'Ni internetne povezave.',
            _ => 'Prijava ni uspela (${e.code}).',
          });
    } finally {
      if (mounted) setState(() => _nalaganje = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prijava')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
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
            if (_napaka != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_napaka!, style: const TextStyle(color: Colors.red)),
              ),
            FilledButton(
              onPressed: _nalaganje ? null : _prijava,
              child: _nalaganje
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Prijava'),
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
