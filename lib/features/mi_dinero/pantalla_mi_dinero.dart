import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema.dart';
import '../../l10n/app_localizations.dart';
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

/// El segmentado del prototipo: un riel claro con la opcion elegida en una
/// pastilla de superficie.
class Segmentado<T> extends StatelessWidget {
  const Segmentado({
    super.key,
    required this.valor,
    required this.opciones,
    required this.alCambiar,
  });

  final T valor;
  final Map<T, String> opciones;
  final ValueChanged<T> alCambiar;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.superficie2,
        borderRadius: BorderRadius.circular(radioPastilla),
      ),
      child: Row(
        children: [
          for (final e in opciones.entries)
            Expanded(
              child: Semantics(
                selected: e.key == valor,
                button: true,
                child: GestureDetector(
                  onTap: () => alCambiar(e.key),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: e.key == valor ? t.superficie : Colors.transparent,
                      borderRadius: BorderRadius.circular(radioPastilla),
                      boxShadow: e.key == valor
                          ? [
                              BoxShadow(
                                color: t.tinta.withValues(alpha: 0.08),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      e.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fuenteTexto,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: e.key == valor
                            ? t.tinta
                            : t.tinta.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
