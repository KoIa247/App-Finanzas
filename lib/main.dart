import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/tema.dart';
import 'features/shell/caparazon.dart';
import 'l10n/app_localizations.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Vertical nada mas: es una app de consulta rapida, y el apaisado no aporta
  // nada a cambio de duplicar el trabajo de disenio.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const ProviderScope(child: AppFinanzas()));
}

class AppFinanzas extends ConsumerWidget {
  const AppFinanzas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a11y = ref.watch(accesibilidadProvider);
    return MaterialApp(
      title: 'Leep',
      debugShowCheckedModeBanner: false,
      themeMode: ref.watch(temaProvider),
      theme: _conToque(construirTema(Brightness.light), a11y.toque),
      darkTheme: _conToque(construirTema(Brightness.dark), a11y.toque),
      // La app esta pensada para Peru: castellano de fabrica, con el ingles
      // del prototipo para quien lo elija en el cajon.
      locale: ref.watch(idiomaProvider),
      supportedLocales: const [Locale('es', 'PE'), Locale('es'), Locale('en')],
      localizationsDelegates: const [
        L10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        // Lo que pide el telefono por su cuenta, multiplicado por lo que el
        // usuario haya elegido en Accesibilidad. El tope sigue existiendo
        // para que los tableros de cifras no se rompan.
        final mq = MediaQuery.of(context);
        final delTelefono = mq.textScaler.clamp(maxScaleFactor: 1.35).scale(1);
        return MediaQuery(
          data: mq.copyWith(
            textScaler:
                TextScaler.linear(delTelefono * ref.watch(escalaProvider)),
            disableAnimations: mq.disableAnimations || !a11y.animaciones,
          ),
          child: child!,
        );
      },
      home: const Caparazon(),
    );
  }
}

/// Areas de toque grandes: botones y filas del tema crecen un paso.
ThemeData _conToque(ThemeData tema, bool toque) => toque
    ? tema.copyWith(
        visualDensity: const VisualDensity(vertical: 2, horizontal: 1),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      )
    : tema;
