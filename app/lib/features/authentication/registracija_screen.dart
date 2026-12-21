import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/src/utils/preverjanje_vnosa.dart';
import 'package:zaigraj/src/utils/rezultat.dart';

class RegistracijaScreen extends StatefulWidget {
  const RegistracijaScreen({super.key});

  @override
  State<RegistracijaScreen> createState() => _RegistracijaScreenState();
}

class _RegistracijaScreenState extends State<RegistracijaScreen> {
  final _nameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatedPasswordController = TextEditingController();

  final _auth = StoritevPrijave();

  bool _isLoading = false;
  String? _errorMessage;

  List<TextEditingController> get _controllers => [
    _nameController,
    _surnameController,
    _emailController,
    _passwordController,
    _repeatedPasswordController,
  ];

  @override
  void initState() {
    super.initState();
    // Rebuild on every keystroke so validation and the button state update.
    for (final c in _controllers) {
      c.addListener(_onChanged);
    }
  }

  void _onChanged() {
    setState(() => _errorMessage = null);
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _passwordsMatch =>
      _passwordController.text == _repeatedPasswordController.text;

  bool get _isValid =>
      _passwordsMatch &&
      isNameAndSurnameValid(
        name: _nameController.text,
        surname: _surnameController.text,
      ) &&
      isEmailAndPasswordValid(
        email: _emailController.text,
        password: _passwordController.text,
      );

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final surname = _surnameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _auth.registracija(
      ime: name,
      priimek: surname,
      email: email,
      geslo: password,
    );

    if (!mounted) return;

    switch (result) {
      case Success():
        // Navigate if your router doesn't automatically redirect on auth state.
        break;
      case Failure(:final error, :final stackTrace):
        debugPrint('Registration failed: $error');
        debugPrintStack(stackTrace: stackTrace);
        setState(() => _errorMessage = result.sporociloZaUporabnika());
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final name = _nameController.text;
    final surname = _surnameController.text;
    final email = _emailController.text;
    final password = _passwordController.text;
    final repeated = _repeatedPasswordController.text;

    return Scaffold(
      appBar: AppBar(title: const Text('Registracija')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Ime',
                errorText: name.isNotEmpty && !isNameValid(name)
                    ? 'Neveljavno ime'
                    : null,
              ),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.givenName],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _surnameController,
              decoration: InputDecoration(
                labelText: 'Priimek',
                errorText: surname.isNotEmpty && !isNameValid(surname)
                    ? 'Neveljaven priimek'
                    : null,
              ),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.familyName],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: 'E-pošta',
                errorText: email.isNotEmpty && !isEmailValid(email)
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
              autocorrect: false,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Geslo',
                errorText: password.isNotEmpty && !isPasswordValid(password)
                    ? 'Geslo mora imeti vsaj 8 znakov'
                    : null,
              ),
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _repeatedPasswordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Ponovno vnesi geslo',
                errorText: repeated.isNotEmpty && !_passwordsMatch
                    ? 'Gesli se ne ujemata'
                    : null,
              ),
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              onSubmitted: (_) {
                if (_isValid && !_isLoading) _register();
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
              onPressed: _isValid && !_isLoading ? _register : null,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Ustvari račun'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _isLoading ? null : () => context.pop(),
              child: const Text('Nazaj'),
            ),
          ],
        ),
      ),
    );
  }
}
