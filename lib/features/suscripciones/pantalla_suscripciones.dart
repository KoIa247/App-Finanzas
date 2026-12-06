import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas.dart';
import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../domain/actividad.dart';
import '../../domain/finanzas.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/async.dart';
import '../../widgets/comunes.dart';
import '../shell/caparazon.dart';

/// Suscripciones, como en el v44: lo fijo de cada mes arriba, con lo que
/// cuesta al anio y el proximo cobro; despues la lista.
///
/// Nada de esto se guarda en una tabla. Sale de mirar el historial cada vez,
/// asi que una suscripcion que deja de cobrarse deja de aparecer sola.
class PantallaSuscripciones extends ConsumerStatefulWidget {
  const PantallaSuscripciones({super.key});

  @override
  ConsumerState<PantallaSuscripciones> createState() => _Estado();
}

enum _Filtro { todas, activas, bajas }

/// Lo que cobra cada mes, en la moneda en que de verdad se cobra: una
/// suscripcion en dolares que se vea en soles invita a buscarla en el estado
/// de cuenta equivocado.
double mensualDe(Suscripcion s) =>
    s.monedaOriginal != 'PEN' && s.importeOriginal > 0
        ? s.importeOriginal
        : s.importePromedio;

/// La proxima en cobrarse a partir de [hoy] (dia del mes), entre las activas.
Suscripcion? proximaSuscripcion(List<Suscripcion> activas, int hoy) {
  Suscripcion? mejor;
  var dist = 99;
  for (final s in activas) {
    final d = s.diaAproximado >= hoy
        ? s.diaAproximado - hoy
        : s.diaAproximado + 31 - hoy;
    if (d < dist) {
      dist = d;
      mejor = s;
    }
  }
  return mejor;
}

class _Estado extends ConsumerState<PantallaSuscripciones> {
  _Filtro _filtro = _Filtro.todas;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    return ref.watch(suscripcionesProvider).vista((todas) {
      final activas = todas.where((s) => s.activa).toList();
      final bajas = todas.where((s) => !s.activa).toList();
      if (todas.isEmpty) {
        return Vacio(
          titulo: l.subVacioTitulo,
          detalle: l.subVacioTexto,
          icono: Icons.autorenew_rounded,
        );
      }
      final lista = switch (_filtro) {
        _Filtro.todas => todas,
        _Filtro.activas => activas,
        _Filtro.bajas => bajas,
      };

      Widget chip(_Filtro f, String s, int n) => Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Material(
              color: _filtro == f ? t.marca : t.superficie,
              borderRadius: BorderRadius.circular(radioPastilla),
              child: InkWell(
                borderRadius: BorderRadius.circular(radioPastilla),
                onTap: () => setState(() => _filtro = f),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                  child: Text(
                    '$s · $n',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: _filtro == f ? t.marcaTinta : t.tinta,
                    ),
                  ),
                ),
              ),
            ),
          );

      return RefreshIndicator(
        onRefresh: () async => ref.read(revisionProvider.notifier).refrescar(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
          children: [
            _Resumen(activas),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  chip(_Filtro.todas, l.subTodas, todas.length),
                  chip(_Filtro.activas, l.subActivas, activas.length),
                  if (bajas.isNotEmpty)
                    chip(_Filtro.bajas, l.subPuedeQueNo, bajas.length),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (lista.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: t.superficie,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    for (final (i, s) in lista.indexed) ...[
                      if (i > 0)
                        Container(
                          height: 1,
                          margin: const EdgeInsets.only(left: 62, right: 14),
                          color: t.tinta.withValues(alpha: 0.07),
                        ),
                      _Fila(s),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 14),
            Text(
              l.subNota,
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: t.tinta.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _Resumen extends ConsumerWidget {
  const _Resumen(this.activas);

  final List<Suscripcion> activas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    // El total suma monedas distintas: solo se puede en soles, que es en lo
    // que se guarda el promedio de todas.
    String p(double v) => plataQuiza(v, moneda: 'PEN', tapado: tapado);
    final mensual = activas.fold(0.0, (a, s) => a + s.importePromedio);
    final hoy = DateTime.parse(hoyLima()).day;
    final prox = proximaSuscripcion(activas, hoy);
    final tenue = t.tinta.withValues(alpha: 0.64);

    Widget dato(String valor, String etiqueta) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                valor,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: t.tinta,
                ),
              ),
              Text(etiqueta, style: TextStyle(fontSize: 11, color: tenue)),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: t.superficie,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.subFijo.toUpperCase(),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: tenue,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            p(mensual),
            style: TextStyle(
              fontFamily: fuenteTitular,
              fontWeight: FontWeight.w700,
              fontSize: 32,
              letterSpacing: -0.6,
              color: t.tinta,
            ),
          ),
          Text(l.subActivasN(activas.length),
              style: TextStyle(fontSize: 12.5, color: tenue)),
          const SizedBox(height: 14),
          Container(height: 1, color: t.tinta.withValues(alpha: 0.07)),
          const SizedBox(height: 12),
          Row(
            children: [
              dato(p(mensual * 12), l.subAlAnio),
              dato(
                prox == null ? '—' : l.subDia(prox.diaAproximado),
                prox == null ? l.subProximo : l.subProximoDe(prox.comercio),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Fila extends ConsumerWidget {
  const _Fila(this.s);

  final Suscripcion s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    final moneda = s.monedaOriginal != 'PEN' && s.importeOriginal > 0
        ? s.monedaOriginal
        : ref.watch(monedaProvider);
    final cats = ref.watch(categoriasProvider).valueOrNull ?? const [];
    final cat = cats
            .where((c) =>
                c.categoria == s.categoria && c.subcategoria == s.subcategoria)
            .firstOrNull ??
        cats.where((c) => c.categoria == s.categoria).firstOrNull;
    final tenue = t.tinta.withValues(alpha: 0.6);
    final mensual = mensualDe(s);
    final origen = switch (s.origen) {
      'MANUAL' => l.subOrigenTuya,
      'REGLA' => l.subOrigenRegla,
      _ => l.subOrigenDetectada,
    };

    return Opacity(
      opacity: s.activa ? 1 : 0.72,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _acciones(context, ref),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InsigniaCategoria(
                color: Tokens.desdeHex(cat?.color ?? '#C87A3E'),
                icono: cat?.icono ?? '',
                tamano: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.comercio,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: t.tinta,
                            ),
                          ),
                        ),
                        Text(
                          plataQuiza(mensual, moneda: moneda, tapado: tapado),
                          style: TextStyle(
                            fontFamily: fuenteTitular,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: t.tinta,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l.subMensualDia(s.diaAproximado),
                            style: TextStyle(fontSize: 11.5, color: tenue),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: t.tinta.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(radioPastilla),
                          ),
                          child: Text(
                            origen,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: t.tinta.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.ultimoCargo.isEmpty
                                ? ''
                                : l.subUltimo(
                                    fechaCortaL(context, s.ultimoCargo)),
                            style: TextStyle(fontSize: 11.5, color: tenue),
                          ),
                        ),
                        Text(
                          l.subAlAnioDe(plataQuiza(mensual * 12,
                              moneda: moneda, tapado: tapado)),
                          style: TextStyle(fontSize: 11.5, color: tenue),
                        ),
                      ],
                    ),
                    if (!s.activa) ...[
                      const SizedBox(height: 6),
                      Text(
                        l.subSinCobrar(s.diasSinCobrar),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: t.aviso,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _acciones(BuildContext context, WidgetRef ref) async {
    final l = L10n.of(context);
    final t = context.tokens;
    final que = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.comercio,
              style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: t.tinta,
              ),
            ),
            Text(
              l.subCargos(s.cargos, s.meses),
              style: TextStyle(
                  fontSize: 12.5, color: t.tinta.withValues(alpha: 0.64)),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: () => Navigator.pop(ctx, 'ver'),
              child: Text(l.subVerCobros),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx, 'no'),
              child: Text(s.activa ? l.subNoEs : l.subYaNoLaTengo),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || que == null) return;
    if (que == 'ver') {
      ref
          .read(filtroActividadProvider.notifier)
          .poner(FiltroActividad(texto: s.comercio));
      ref.read(seccionProvider.notifier).ir(Seccion.actividad);
      return;
    }
    await ref
        .read(repositorioProvider)
        .marcarSuscripcion(s.comercio, esta: false);
    ref.read(revisionProvider.notifier).refrescar();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l.subYaNoCuenta(s.comercio))),
    );
  }
}
