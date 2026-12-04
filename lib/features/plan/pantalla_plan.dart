import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/fechas.dart';
import '../../core/tema.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/piezas.dart';
import '../deseos/plan_deseos.dart';
import 'plan_calendario.dart';
import 'plan_historial.dart';
import 'plan_mes.dart';
import 'plan_proyeccion.dart';

/// Las tres vistas de Plan del prototipo v44, mas la proyeccion, que se
/// abre desde «Este mes» y vuelve ahi.
enum VistaPlan { mes, calendario, historial, proyeccion, deseos }

final vistaPlanProvider =
    NotifierProvider<VistaPlanNotifier, VistaPlan>(VistaPlanNotifier.new);

class VistaPlanNotifier extends Notifier<VistaPlan> {
  @override
  VistaPlan build() => VistaPlan.mes;

  void ir(VistaPlan v) => state = v;
}

/// Plan: lo que decidiste para el mes y como va.
class PantallaPlan extends ConsumerWidget {
  const PantallaPlan({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vista = ref.watch(vistaPlanProvider);
    final l = L10n.of(context);
    final t = context.tokens;

    // La lista de deseos es una vista propia, como en el prototipo: sin el
    // mes ni las pestanias de periodo.
    if (vista == VistaPlan.deseos) return const PlanDeseos();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 22, 12),
          child: Row(
            children: [
              Text(
                l.navPlan,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w600,
                  fontSize: 25,
                  letterSpacing: -0.6,
                  color: t.tinta,
                ),
              ),
              const Spacer(),
              // El mes solo manda en «Este mes»: el historial mira todos.
              if (vista == VistaPlan.mes) ...[
                const _SelectorMes(),
                const SizedBox(width: 6),
                const _SelectorAnio(),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Segmentado<VistaPlan>(
            // La proyeccion es parte de «Este mes».
            valor: vista == VistaPlan.proyeccion ? VistaPlan.mes : vista,
            relleno: true,
            opciones: {
              VistaPlan.mes: l.planEsteMes,
              VistaPlan.calendario: l.planCalendario,
              VistaPlan.historial: l.planHistorial,
            },
            alCambiar: (v) => ref.read(vistaPlanProvider.notifier).ir(v),
          ),
        ),
        Expanded(
          child: switch (vista) {
            VistaPlan.mes => const PlanMes(),
            VistaPlan.proyeccion => const PlanProyeccion(),
            VistaPlan.deseos => const PlanDeseos(),
            VistaPlan.calendario => const PlanCalendario(),
            VistaPlan.historial => const PlanHistorial(),
          },
        ),
      ],
    );
  }
}

/// La pastilla con borde de los selectores de Plan.
class _Pastilla extends StatelessWidget {
  const _Pastilla(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        border: Border.all(color: t.tinta.withValues(alpha: 0.16)),
        borderRadius: BorderRadius.circular(radioPastilla),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            texto,
            style: TextStyle(
              fontFamily: fuenteTexto,
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: t.tinta,
            ),
          ),
          const SizedBox(width: 5),
          Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: t.tinta),
        ],
      ),
    );
  }
}

String _mayuscula(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

class _SelectorMes extends ConsumerWidget {
  const _SelectorMes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodo = ref.watch(periodoProvider);
    final anio = int.parse(periodo.substring(0, 4));
    final mes = int.parse(periodo.substring(5, 7));
    final idioma = Localizations.localeOf(context).languageCode;
    final actual = periodoActual();
    final t = context.tokens;
    String nombre(int m) =>
        _mayuscula(DateFormat.MMMM(idioma).format(DateTime(anio, m)));
    String p(int m) => '$anio-${m.toString().padLeft(2, '0')}';

    return PopupMenuButton<int>(
      tooltip: L10n.of(context).cambiarMes,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      color: t.superficie,
      onSelected: (m) => ref.read(periodoProvider.notifier).cambiar(p(m)),
      itemBuilder: (_) => [
        // Los meses que todavia no llegan no tienen nada que planificar.
        for (var m = 1; m <= 12; m++)
          if (p(m).compareTo(actual) <= 0)
            PopupMenuItem(
              value: m,
              height: 40,
              child: Text(
                nombre(m),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                  color: m == mes ? t.bueno : t.tinta,
                ),
              ),
            ),
      ],
      child: _Pastilla(nombre(mes)),
    );
  }
}

class _SelectorAnio extends ConsumerWidget {
  const _SelectorAnio();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodo = ref.watch(periodoProvider);
    final anio = int.parse(periodo.substring(0, 4));
    final mes = periodo.substring(5, 7);
    final actual = periodoActual();
    final anioActual = int.parse(actual.substring(0, 4));
    final periodos = ref.watch(periodosProvider).valueOrNull ?? const [];
    final anios = {
      anioActual,
      for (final x in periodos) int.tryParse(x.substring(0, 4)) ?? anioActual,
    }.toList()
      ..sort();
    final t = context.tokens;

    return PopupMenuButton<int>(
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      color: t.superficie,
      onSelected: (a) {
        // Se conserva el mes; si en ese anio todavia no llega, el ultimo.
        final candidato = '$a-$mes';
        ref
            .read(periodoProvider.notifier)
            .cambiar(candidato.compareTo(actual) > 0 ? actual : candidato);
      },
      itemBuilder: (_) => [
        for (final a in anios.reversed)
          PopupMenuItem(
            value: a,
            height: 40,
            child: Text(
              '$a',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
                color: a == anio ? t.bueno : t.tinta,
              ),
            ),
          ),
      ],
      child: _Pastilla('$anio'),
    );
  }
}
