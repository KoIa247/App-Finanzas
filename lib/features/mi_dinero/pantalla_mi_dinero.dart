import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/piezas.dart';
import '../cuentas/pantalla_cuentas.dart';
import '../inversiones/pantalla_inversiones.dart';

/// Las tres caras de Mi dinero, como en el prototipo v44.
enum CaraMiDinero { cuentas, tarjetas, inversiones }

/// La cara elegida vive fuera de la pantalla para que Inicio pueda abrir Mi
/// dinero directo en Tarjetas cuando avisa de un pago.
final caraMiDineroProvider =
    NotifierProvider<CaraMiDineroNotifier, CaraMiDinero>(
        CaraMiDineroNotifier.new);

class CaraMiDineroNotifier extends Notifier<CaraMiDinero> {
  @override
  CaraMiDinero build() => CaraMiDinero.cuentas;

  void ir(CaraMiDinero c) => state = c;
}

/// Mi dinero: cuentas, tarjetas e inversiones.
///
/// Por ahora reune las pantallas que ya existian. El patrimonio en verde de
/// arriba y los saldos por cuenta del prototipo llegan en su propia fase.
class PantallaMiDinero extends ConsumerWidget {
  const PantallaMiDinero({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cara = ref.watch(caraMiDineroProvider);
    final l = L10n.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Segmentado<CaraMiDinero>(
            valor: cara,
            opciones: {
              CaraMiDinero.cuentas: l.miDineroCuentas,
              CaraMiDinero.tarjetas: l.miDineroTarjetas,
              CaraMiDinero.inversiones: l.miDineroInversiones,
            },
            alCambiar: (c) => ref.read(caraMiDineroProvider.notifier).ir(c),
          ),
        ),
        Expanded(
          child: switch (cara) {
            CaraMiDinero.cuentas => const PantallaCuentas(),
            CaraMiDinero.tarjetas => const PantallaCuentas(soloTarjetas: true),
            CaraMiDinero.inversiones => const PantallaInversiones(),
          },
        ),
      ],
    );
  }
}
