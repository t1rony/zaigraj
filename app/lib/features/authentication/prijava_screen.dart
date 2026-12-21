import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/src/utils/rezultat.dart';
import 'package:zaigraj/src/utils/preverjanje_vnosa.dart';

class PrijavaScreen extends StatefulWidget {
  const PrijavaScreen({super.key});

  @override
  State<PrijavaScreen> createState() => _PrijavaScreenState();
}

class _PrijavaScreenState extends State<PrijavaScreen> {
  final _auth = StoritevPrijave();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Rebuild on every keystroke so validation and the button state update.
    _emailController.addListener(_onChanged);
    _passwordController.addListener(_onChanged);
  }

  void _onChanged() {
    setState(() => _errorMessage = null);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _auth.prijava(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;

    switch (result) {
      case Success():
      // Navigate if your router doesn't automatically redirect on auth state.
        break;
      case Failure(:final error, :final stackTrace):
        debugPrint('Login failed: $error');
        debugPrintStack(stackTrace: stackTrace);
        setState(() => _errorMessage = result.sporociloZaUporabnika());
    }

    setState(() => _isLoading = false);
  }

  bool get _isValid => isEmailAndPasswordValid(
    email: _emailController.text,
    password: _passwordController.text,
  );

  @override
  Widget build(BuildContext context) {
    final email = _emailController.text;
    final password = _passwordController.text;

    return Scaffold(
      appBar: AppBar(title: const Text('Prijava')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _emailController,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: 'E-pošta',
                errorText:
                    _emailController.text.isNotEmpty &&
                        !isEmailValid(email)
                    ? 'Neveljaven e-poštni naslov'
                    : null,
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Geslo',
                errorText:
                    _passwordController.text.isNotEmpty &&
                        !isPasswordValid(password)
                    ? 'Geslo mora imeti vsaj 8 znakov'
                    : null,
              ),
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) {
                if (_isValid && !_isLoading) _login();
              },
            ),
            const SizedBox(height: 16),
            if (_errorMessage != null) ...[
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
            ],
            FilledButton(
              onPressed: _isValid && !_isLoading ? _login : null,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Prijava'),
            ),
            const SizedBox(height: 24),
            const Text('Nimate računa?', textAlign: TextAlign.center),
            TextButton(
              onPressed: () => context.push('/registracija'),
              child: const Text('Ustvari račun'),
            ),
          ],
        ),
      ),
    );
  }
}