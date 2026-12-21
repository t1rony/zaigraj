import 'package:material_ui/material_ui.dart';
import 'package:zaigraj/src/services/storitev_prijave.dart';
import 'package:zaigraj/src/widgets/loading_overlay.dart';

import 'routing/router.dart';
import 'theme/theme.dart';
import 'theme/util.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = StoritevPrijave();
    // final auth = AuthService.instance;
    final brightness = View.of(context).platformDispatcher.platformBrightness;

    // Retrieves the default theme for the platform
    //TextTheme textTheme = Theme.of(context).textTheme;

    // Use with Google Fonts package to use downloadable fonts
    TextTheme textTheme = createTextTheme(context, "Manrope", "Manrope");

    MaterialTheme theme = MaterialTheme(textTheme);

    return MaterialApp.router(
      title: 'Rezervacija igrišč',
      routerConfig: router,
      theme: brightness == Brightness.light ? theme.light() : theme.dark(),

      builder: (context, child) {
        return ListenableBuilder(
          listenable: auth,
          child: child,
          builder: (context, child) {
            return Stack(
              fit: StackFit.expand,
              children: [
                Offstage(
                  offstage: auth.profileFailure != null,
                  child: LoadingOverlay(
                    isLoading: auth.isLoading,
                    child: child!,
                  ),
                ),
                if (auth.profileFailure != null)
                  Material(
                    child: SafeArea(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Profila ni bilo mogoče naložiti. Poskusite znova ali se odjavite.',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: auth.ponovnoNaloziProfil,
                                child: const Text('Poskusi znova'),
                              ),
                              TextButton(
                                onPressed: auth.odjava,
                                child: const Text('Odjava'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
