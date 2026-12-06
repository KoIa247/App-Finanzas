import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../shell/caparazon.dart';

/// Accesibilidad, como en el v44: el tamanio en tres pasos, los interruptores
/// y lo que ya viene puesto. Todo se aplica al instante y queda guardado.
///
/// El v44 trae ademas «Mas contraste». No esta: la app pinta el texto
/// secundario pantalla por pantalla y un interruptor que solo cambiara una
/// parte prometeria algo que no cumple.
class PantallaAccesibilidad extends ConsumerWidget {
  const PantallaAccesibilidad({super.key});

  /// Los tres tamanios del v44. El telefono puede pedir mas por su cuenta y
  /// se multiplica con esto.
  static const tamanios = [1.0, 1.15, 1.3];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final escala = ref.watch(escalaProvider);
    final a = ref.watch(accesibilidadProvider);
    final notifier = ref.read(accesibilidadProvider.notifier);
    final tenue = t.tinta.withValues(alpha: 0.64);

    final nombres = [l.a11yNormal, l.a11yGrande, l.a11yMuyGrande];

    Widget interruptor(
      String titulo,
      String sub,
      bool valor,
      ValueChanged<bool> cambiar,
    ) =>
        MergeSemantics(
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: () => cambiar(!valor),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titulo,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: t.tinta,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          sub,
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.55,
                            color: tenue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Switch(value: valor, onChanged: cambiar),
                ],
              ),
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
      children: [
        Text(
          l.a11yIntro,
          style: TextStyle(fontSize: 13, height: 1.65, color: tenue),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
          decoration: BoxDecoration(
            color: t.superficie,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.a11yTamanio,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: t.tinta,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l.a11yTamanioSub,
                style: TextStyle(fontSize: 12, height: 1.6, color: tenue),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (final (i, v) in tamanios.indexed) ...[
                    if (i > 0) const SizedBox(width: 9),
                    Expanded(
                      child: _Tamanio(
                        tamanio: v,
                        nombre: nombres[i],
                        elegido: (escala - v).abs() < 0.01,
                        alTocar: () =>
                            ref.read(escalaProvider.notifier).cambiar(v),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        interruptor(
          l.a11yToque,
          l.a11yToqueSub,
          a.toque,
          (v) => notifier.poner(a.copyWith(toque: v)),
        ),
        interruptor(
          l.a11yEtiquetas,
          l.a11yEtiquetasSub,
          a.etiquetas,
          (v) => notifier.poner(a.copyWith(etiquetas: v)),
        ),
        interruptor(
          l.a11yAnimaciones,
          l.a11yAnimacionesSub,
          a.animaciones,
          (v) => notifier.poner(a.copyWith(animaciones: v)),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
          decoration: BoxDecoration(
            color: const Color(0x3386C79A),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.a11yPuesto,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: t.tinta,
                ),
              ),
              const SizedBox(height: 12),
              for (final s in [
                l.a11yPuesto1,
                l.a11yPuesto2,
                l.a11yPuesto3,
                l.a11yPuesto4,
                l.a11yPuesto5,
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child:
                            Icon(Icons.check_rounded, size: 17, color: t.marca),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          s,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.55,
                            color: t.tinta.withValues(alpha: 0.78),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () =>
              ref.read(seccionProvider.notifier).ir(Seccion.inicio),
          child: Text(l.a11yVerResumen),
        ),
      ],
    );
  }
}

/// Uno de los tres tamanios: la «A» ya dibujada a esa escala.
class _Tamanio extends StatelessWidget {
  const _Tamanio({
    required this.tamanio,
    required this.nombre,
    required this.elegido,
    required this.alTocar,
  });

  final double tamanio;
  final String nombre;
  final bool elegido;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fg = elegido ? t.marcaTinta : t.tinta.withValues(alpha: 0.66);
    return Semantics(
      button: true,
      selected: elegido,
      label: nombre,
      excludeSemantics: true,
      child: Material(
        color: elegido ? t.marca : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: elegido ? t.marca : t.tinta.withValues(alpha: 0.16),
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: alTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Text(
                  'A',
                  style: TextStyle(
                    fontFamily: fuenteTitular,
                    fontWeight: FontWeight.w700,
                    fontSize: 13 * tamanio,
                    height: 1,
                    color: fg,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
