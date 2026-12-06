import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../data/repos/vistas.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/async.dart';
import '../movimientos/ficha_movimiento.dart';
import '../plan/pantalla_plan.dart';
import '../shell/caparazon.dart';
import 'generador.dart';

/// Genera los insights del libro en el idioma y con el formato de la app.
({List<Insight> activos, List<Insight> descartados}) insightsDe(
  BuildContext context,
  DatosInsights d, {
  bool tapado = false,
}) {
  final l = L10n.of(context);
  final idioma = Localizations.localeOf(context).languageCode;
  return generarInsights(
    l,
    d,
    plata: (v) => plataQuiza(v, moneda: d.plan.moneda, tapado: tapado),
    mesAnio: (periodo) {
      final f = DateTime.tryParse(
          periodo.length == 7 ? '$periodo-01' : periodo.substring(0, 10));
      if (f == null) return periodo;
      final s = DateFormat.yMMM(idioma).format(f).replaceAll('.', '');
      return s[0].toUpperCase() + s.substring(1);
    },
    fecha: (f) =>
        DateFormat(idioma == 'en' ? 'MMMM d' : "d 'de' MMMM", idioma).format(f),
  );
}

/// Lleva a la pantalla de la que habla un insight.
void irDestinoInsight(WidgetRef ref, Insight i) {
  final vista = ref.read(vistaPlanProvider.notifier);
  final seccion = ref.read(seccionProvider.notifier);
  switch (i.destino) {
    case DestinoInsight.plan:
      vista.ir(VistaPlan.mes);
      seccion.ir(Seccion.plan);
    case DestinoInsight.proyeccion:
      vista.ir(VistaPlan.proyeccion);
      seccion.ir(Seccion.plan);
    case DestinoInsight.calendario:
      vista.ir(VistaPlan.calendario);
      seccion.ir(Seccion.plan);
    case DestinoInsight.suscripciones:
      seccion.ir(Seccion.suscripciones);
    case DestinoInsight.metas:
      seccion.ir(Seccion.metas);
  }
}

/// Fondo y tinta de cada tono.
(Color, Color) coloresTono(BuildContext context, TonoInsight t) {
  final k = context.tokens;
  final oscuro = Theme.of(context).brightness == Brightness.dark;
  return switch (t) {
    TonoInsight.mal => (const Color(0x24C2566F), k.critico),
    TonoInsight.ojo => (const Color(0x33E08B5B), k.aviso),
    TonoInsight.info => (const Color(0x387AA7C7), k.impulso),
    TonoInsight.op => (
        const Color(0x52CFB8E8),
        oscuro ? const Color(0xFFCFB8E8) : const Color(0xFF52346C),
      ),
    TonoInsight.bien => (const Color(0x4286C79A), k.bueno),
  };
}

/// El centro de Insights.
class PantallaInsights extends ConsumerStatefulWidget {
  const PantallaInsights({super.key});

  @override
  ConsumerState<PantallaInsights> createState() => _Estado();
}

class _Estado extends ConsumerState<PantallaInsights> {
  TipoInsight? _filtro;
  String? _abierto;
  bool _verDescartados = false;
  bool _marcados = false;

  /// Lo que se ve al abrir queda visto. La marca de «Nuevo» se conserva
  /// mientras la pantalla siga abierta: se lee de la lista que ya se armo.
  void _marcarVistos(List<Insight> activos) {
    if (_marcados || activos.isEmpty) return;
    _marcados = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Si no se puede guardar, lo peor que pasa es que sigan como nuevos.
      try {
        await ref
            .read(repositorioProvider)
            .marcarInsightsVistos({for (final i in activos) i.id: i.firma});
      } catch (_) {}
    });
  }

  Future<void> _descartar(Insight i) async {
    final l = L10n.of(context);
    final repo = ref.read(repositorioProvider);
    await repo.descartarInsight(i.id, i.firma);
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(l.insDescartado),
      action: SnackBarAction(
        label: l.insDeshacer,
        onPressed: () async {
          await repo.restaurarInsight(i.id);
          ref.read(revisionProvider.notifier).refrescar();
        },
      ),
    ));
  }

  Future<void> _restaurar(Insight i) async {
    await ref.read(repositorioProvider).restaurarInsight(i.id);
    ref.read(revisionProvider.notifier).refrescar();
  }

  @override
  Widget build(BuildContext context) {
    final datos = ref.watch(insightsProvider);
    final tapado = ref.watch(privacidadProvider);
    final l = L10n.of(context);
    final t = context.tokens;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 40),
      children: [
        Text(
          l.insSubtitulo,
          style: TextStyle(
            fontSize: 12,
            height: 1.45,
            color: t.tinta.withValues(alpha: 0.66),
          ),
        ),
        const SizedBox(height: 14),
        datos.vista(
          (d) {
            final r = insightsDe(context, d, tapado: tapado);
            _marcarVistos(r.activos);
            final cuenta = <TipoInsight, int>{};
            for (final i in r.activos) {
              cuenta[i.tipo] = (cuenta[i.tipo] ?? 0) + 1;
            }
            final visibles = _filtro == null
                ? r.activos
                : r.activos.where((i) => i.tipo == _filtro).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _Filtro(
                        texto: l.insTodos,
                        n: r.activos.length,
                        activo: _filtro == null,
                        alTocar: () => setState(() => _filtro = null),
                      ),
                      for (final tipo in TipoInsight.values)
                        if ((cuenta[tipo] ?? 0) > 0)
                          _Filtro(
                            texto: _nombreTipo(l, tipo),
                            n: cuenta[tipo]!,
                            activo: _filtro == tipo,
                            alTocar: () => setState(() => _filtro = tipo),
                          ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (visibles.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: t.superficie,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      l.insVacio,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: t.tinta.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                for (final i in visibles)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TarjetaInsight(
                      i,
                      abierta: _abierto == i.id,
                      alAbrir: () => setState(
                          () => _abierto = _abierto == i.id ? null : i.id),
                      alDescartar: () => _descartar(i),
                      alAccion: () => irDestinoInsight(ref, i),
                    ),
                  ),
                if (r.descartados.isNotEmpty) ...[
                  TextButton(
                    onPressed: () =>
                        setState(() => _verDescartados = !_verDescartados),
                    style: TextButton.styleFrom(
                      foregroundColor: t.tinta.withValues(alpha: 0.7),
                    ),
                    child: Text(_verDescartados
                        ? l.insOcultarDescartados
                        : l.insVerDescartados(r.descartados.length)),
                  ),
                  if (_verDescartados)
                    for (final i in r.descartados)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                i.titulo,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: t.tinta.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => _restaurar(i),
                              child: Text(l.insRestaurar),
                            ),
                          ],
                        ),
                      ),
                ],
              ],
            );
          },
          alReintentar: () => ref.invalidate(insightsProvider),
          altoCarga: 300,
        ),
      ],
    );
  }

  String _nombreTipo(L10n l, TipoInsight t) => switch (t) {
        TipoInsight.gastos => l.insTipoGastos,
        TipoInsight.presupuesto => l.insTipoPresupuesto,
        TipoInsight.ahorro => l.insTipoAhorro,
        TipoInsight.oportunidades => l.insTipoOportunidades,
        TipoInsight.alertas => l.insTipoAlertas,
      };
}

class _Filtro extends StatelessWidget {
  const _Filtro({
    required this.texto,
    required this.n,
    required this.activo,
    required this.alTocar,
  });

  final String texto;
  final int n;
  final bool activo;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: activo ? t.marca : t.superficie,
        shape: StadiumBorder(
          side: BorderSide(
            color: activo ? t.marca : t.tinta.withValues(alpha: 0.12),
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: alTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: '$texto '),
                TextSpan(
                  text: '$n',
                  style: TextStyle(
                    color: (activo ? t.marcaTinta : t.tinta)
                        .withValues(alpha: 0.6),
                  ),
                ),
              ]),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: activo ? t.marcaTinta : t.tinta,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// La tarjeta de un insight: su dato, su accion y, abierta, la cuenta y los
/// movimientos que lo explican.
class TarjetaInsight extends StatelessWidget {
  const TarjetaInsight(
    this.i, {
    super.key,
    required this.abierta,
    required this.alAbrir,
    required this.alDescartar,
    required this.alAccion,
  });

  final Insight i;
  final bool abierta;
  final VoidCallback alAbrir;
  final VoidCallback alDescartar;
  final VoidCallback alAccion;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final (fondo, tinta) = coloresTono(context, i.tono);
    final tenue = t.tinta.withValues(alpha: 0.66);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
      decoration: BoxDecoration(
        color: t.superficie,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: fondo, shape: BoxShape.circle),
                child: Icon(i.icono, size: 19, color: tinta),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          i.kicker.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: tinta,
                          ),
                        ),
                        if (i.nuevo)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: t.marca,
                              borderRadius:
                                  BorderRadius.circular(radioPastilla),
                            ),
                            child: Text(
                              l.insNuevo.toUpperCase(),
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: t.marcaTinta,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            i.titulo,
                            style: TextStyle(
                              fontFamily: fuenteTitular,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              height: 1.3,
                              color: t.tinta,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          i.dato,
                          style: TextStyle(
                            fontFamily: fuenteTitular,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: tinta,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(i.texto,
                        style: TextStyle(
                            fontSize: 12, height: 1.45, color: tenue)),
                  ],
                ),
              ),
              IconButton(
                tooltip: l.insDescartar,
                onPressed: alDescartar,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close_rounded, size: 18, color: tenue),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 52),
            child: Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton(
                  onPressed: alAccion,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    textStyle: const TextStyle(
                      fontFamily: fuenteTexto,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                  ),
                  child: Text(i.accion),
                ),
                TextButton(
                  onPressed: alAbrir,
                  style: TextButton.styleFrom(
                    foregroundColor: t.bueno,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    textStyle: const TextStyle(
                      fontFamily: fuenteTexto,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                  ),
                  child: Text(abierta ? l.insOcultar : l.insPorQue),
                ),
              ],
            ),
          ),
          if (abierta) ...[
            const SizedBox(height: 12),
            Container(
              margin: const EdgeInsets.only(left: 52, right: 4),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.tinta.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (a, b) in i.filas)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(a,
                                style: TextStyle(fontSize: 12, color: tenue)),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              b,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: t.tinta,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  Text(i.regla,
                      style: TextStyle(
                          fontSize: 11.5, height: 1.45, color: tenue)),
                  if (i.movimientos.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      l.insEvidencia.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: tenue,
                      ),
                    ),
                    for (final m in i.movimientos.take(6)) FichaMovimiento(m),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// La fila compacta que Plan e Inicio muestran con el insight mas
/// importante. Abre el centro de Insights.
///
/// Con [tipos], solo cuentan los insights de esos tipos (Metas muestra los
/// de ahorro).
class FilaInsight extends ConsumerWidget {
  const FilaInsight({super.key, this.tipos});

  final Set<TipoInsight>? tipos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(insightsProvider).valueOrNull;
    if (d == null) return const SizedBox.shrink();
    final r = insightsDe(context, d, tapado: ref.watch(privacidadProvider));
    final activos = [
      for (final x in r.activos)
        if (tipos == null || tipos!.contains(x.tipo)) x,
    ];
    if (activos.isEmpty) return const SizedBox.shrink();
    final i = activos.first;
    final l = L10n.of(context);
    final t = context.tokens;
    final (fondo, tinta) = coloresTono(context, i.tono);

    return Material(
      color: t.superficie,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => ref.read(seccionProvider.notifier).ir(Seccion.insights),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: fondo, shape: BoxShape.circle),
                child: Icon(i.icono, size: 17, color: tinta),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l.insInsight} · ${i.kicker}'.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                        color: tinta,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      i.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: t.tinta,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                i.dato,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: tinta,
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  size: 16, color: t.tinta.withValues(alpha: 0.4)),
            ],
          ),
        ),
      ),
    );
  }
}
