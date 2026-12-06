import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas.dart';
import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../data/repos/vistas.dart';
import '../../domain/actividad.dart';
import '../../domain/equilibrio.dart';
import '../../domain/movimiento.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/animaciones.dart';
import '../../widgets/comunes.dart';
import '../../widgets/marca.dart';
import '../../widgets/nenufar.dart';
import '../../widgets/piezas.dart';
import '../inicio/hoja_equilibrio.dart';
import '../insights/pantalla_insights.dart';
import '../shell/caparazon.dart';
import 'pantalla_plan.dart';

/// «Este mes» de Plan: el presupuesto disponible, tu equilibrio con el
/// detalle de cada pilar y los limites por categoria.
class PlanMes extends ConsumerStatefulWidget {
  const PlanMes({super.key});

  @override
  ConsumerState<PlanMes> createState() => _EstadoPlanMes();
}

class _EstadoPlanMes extends ConsumerState<PlanMes> {
  /// La lista de categorias completa. El aviso de excedidas la abre.
  bool _todas = false;

  @override
  Widget build(BuildContext context) {
    final datos = ref.watch(planProvider);
    return RefreshIndicator(
      onRefresh: () async => ref.read(revisionProvider.notifier).refrescar(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 110),
        children: [
          // Al editar un limite se recarga el plan: sin esto la pantalla
          // pestanearia con la rana en cada toque del +.
          datos.when(
            skipLoadingOnReload: true,
            data: (d) => _Contenido(
              d,
              todas: _todas,
              alVerTodas: (v) => setState(() => _todas = v),
            ),
            loading: () => const SizedBox(
              height: 320,
              child: Center(child: RanaCargando(tamanio: 30)),
            ),
            error: (e, _) => Vacio(
              titulo: L10n.of(context).noSePudoCargar,
              detalle: '$e',
              icono: Icons.cloud_off_outlined,
            ),
          ),
        ],
      ),
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido(this.d, {required this.todas, required this.alVerTodas});

  final DatosPlan d;
  final bool todas;
  final ValueChanged<bool> alVerTodas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EntradaPop(
          child: _HeroPresupuesto(d, alVerExcedidas: () => alVerTodas(true)),
        ),
        if (d.sinClasificar > 0) ...[
          const SizedBox(height: 12),
          _FilaSinClasificar(d.sinClasificar),
        ],
        if (d.suscripciones.activas > 0) ...[
          const SizedBox(height: 12),
          _FilaSuscripciones(d),
        ],
        _FilaCompras(d),
        const SizedBox(height: 12),
        _TarjetaEquilibrio(d),
        const SizedBox(height: 12),
        _TarjetaCategorias(d, todas: todas, alVerTodas: alVerTodas),
        if (d.esActual) ...[
          const SizedBox(height: 12),
          const FilaInsight(),
          const SizedBox(height: 12),
          const _FilaProyeccion(),
        ],
        if (d.promedioGasto > 0) ...[
          const SizedBox(height: 12),
          _Tarjeta(
            relleno: const EdgeInsets.all(6),
            child: FilaLista(
              icono: Icons.bar_chart_rounded,
              titulo: l.planTuHistoria,
              texto: l.planTuHistoriaTexto(plataQuiza(d.promedioGasto,
                  moneda: d.moneda, tapado: ref.watch(privacidadProvider))),
              alTocar: () =>
                  ref.read(vistaPlanProvider.notifier).ir(VistaPlan.historial),
            ),
          ),
        ],
      ],
    );
  }
}

/// «Asi cerraras tu mes»: el estimado al cierre y como queda frente al
/// presupuesto. Abre la proyeccion.
class _FilaProyeccion extends ConsumerWidget {
  const _FilaProyeccion();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final d = ref.watch(proyeccionProvider).valueOrNull;
    if (d == null) return const SizedBox.shrink();
    final p = d.calcular();
    final tapado = ref.watch(privacidadProvider);
    String m(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);
    final nota = p.presupuesto <= 0
        ? l.proyFilaSinPresupuesto
        : p.frentePresupuesto.abs() < 0.5
            ? l.proyEnLinea
            : p.dentroDelPresupuesto
                ? l.proyDebajo(m(p.frentePresupuesto))
                : l.proyEncima(m(-p.frentePresupuesto));

    return Material(
      color: t.superficie,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () =>
            ref.read(vistaPlanProvider.notifier).ir(VistaPlan.proyeccion),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0x3D86C79A),
                  shape: BoxShape.circle,
                ),
                child:
                    Icon(Icons.trending_up_rounded, size: 17, color: t.bueno),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.proyTitulo(nombreMesL(context, d.periodo)),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: t.tinta,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(nota, style: _tenue(context, size: 11.5)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    m(p.total),
                    style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: t.tinta,
                    ),
                  ),
                  Text(l.proyEstimadoCorto, style: _tenue(context, size: 10.5)),
                ],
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

/// «Compras planificadas»: lo de la lista de deseos que planeas comprar este
/// mes. Solo aparece si hay algo.
class _FilaCompras extends ConsumerWidget {
  const _FilaCompras(this.d);

  final DatosPlan d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final des = ref.watch(deseosProvider).valueOrNull;
    final lista = des?.planificadosEn(d.periodo, d.moneda) ?? const [];
    if (lista.isEmpty) return const SizedBox.shrink();
    final total = lista.fold(0.0, (a, x) => a + (x.precioEstimado ?? 0));
    final tapado = ref.watch(privacidadProvider);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Material(
        color: t.superficie,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => ref.read(vistaPlanProvider.notifier).ir(VistaPlan.deseos),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Color(0x38E08B5B),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.shopping_bag_outlined,
                      size: 17, color: t.aviso),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              l.desComprasPlanificadas,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: t.tinta,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          ChipEstado('${lista.length}', TonoChip.neutro),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lista.map((x) => x.nombre).join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _tenue(context, size: 11.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      plataQuiza(total, moneda: d.moneda, tapado: tapado),
                      style: TextStyle(
                        fontFamily: fuenteTitular,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: t.tinta,
                      ),
                    ),
                    Text(l.proyEstimadoCorto,
                        style: _tenue(context, size: 10.5)),
                  ],
                ),
                Icon(Icons.chevron_right_rounded,
                    size: 16, color: t.tinta.withValues(alpha: 0.4)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// La tarjeta clara de Plan.
class _Tarjeta extends StatelessWidget {
  const _Tarjeta({
    required this.child,
    this.relleno = const EdgeInsets.fromLTRB(20, 20, 20, 18),
  });

  final Widget child;
  final EdgeInsets relleno;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: relleno,
      decoration: BoxDecoration(
        color: context.tokens.superficie,
        borderRadius: BorderRadius.circular(28),
      ),
      child: child,
    );
  }
}

TextStyle _titulo(BuildContext context) => TextStyle(
      fontFamily: fuenteTitular,
      fontWeight: FontWeight.w600,
      fontSize: 19,
      letterSpacing: -0.4,
      color: context.tokens.tinta,
    );

TextStyle _tenue(BuildContext context, {double size = 12}) => TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w500,
      height: 1.4,
      color: context.tokens.tinta.withValues(alpha: 0.66),
    );

TextStyle _rotulo(BuildContext context) => TextStyle(
      fontSize: 10.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.1,
      color: context.tokens.tinta.withValues(alpha: 0.6),
    );

// ============================================================================
//  PRESUPUESTO DISPONIBLE
// ============================================================================

class _HeroPresupuesto extends ConsumerWidget {
  const _HeroPresupuesto(this.d, {required this.alVerExcedidas});

  final DatosPlan d;
  final VoidCallback alVerExcedidas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final tapado = ref.watch(privacidadProvider);
    final ink = HeroColores.tinta(context);
    final tenue = HeroColores.tenue(context);
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);
    final conLimites = d.asignado > 0;
    final mes = nombreMesL(context, d.periodo);

    // Sin limites, o en un mes cerrado, la cifra es el gasto del mes.
    final verDisponible = conLimites && d.esActual;
    final excedido = d.disponible < 0;
    final kicker = !verDisponible
        ? l.planGastoTotal
        : excedido
            ? l.planPresupuestoExcedido
            : l.planPresupuestoDisponible;
    final uso = d.asignado > 0 ? d.gastadoConLimite / d.asignado : 0.0;
    final excedidas = d.excedidas;

    Widget fila(String a, String b, {String? extra}) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Expanded(
                  child: Text(a, style: TextStyle(fontSize: 13, color: tenue))),
              Text(
                b,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  color: ink,
                ),
              ),
              if (extra != null) ...[
                const SizedBox(width: 6),
                Text(extra,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: tenue)),
              ],
            ],
          ),
        );

    return FondoHero(
      hojas: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    kicker.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.6,
                      color: excedido && verDisponible
                          ? const Color(0xFFF2A7B8)
                          : Tokens.menta,
                    ),
                  ),
                ),
                const BotonOjoHero(),
              ],
            ),
            const SizedBox(height: 8),
            CifraGrande(
              monto: verDisponible ? d.disponible : d.gastoTotal,
              moneda: d.moneda,
              tapado: tapado,
            ),
            const SizedBox(height: 14),
            if (verDisponible) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(radioPastilla),
                child: Container(
                  height: 8,
                  color: ink.withValues(alpha: 0.16),
                  child: CrecerX(
                    duracion: const Duration(milliseconds: 700),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: uso.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color:
                              excedido ? const Color(0xFFF2A7B8) : Tokens.menta,
                          borderRadius: BorderRadius.circular(radioPastilla),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              fila(l.planGastado, p(d.gastadoConLimite),
                  extra: '${(uso * 100).round()}%'),
              fila(l.planAsignadoEn(d.conLimite.length), p(d.asignado)),
              Divider(color: ink.withValues(alpha: 0.12), height: 18),
              Text(
                l.planAvanceMes(
                    (d.avance * 100).round(), d.diasDelMes - d.dia, mes),
                style: TextStyle(fontSize: 12, color: tenue),
              ),
              if (excedidas.isNotEmpty) ...[
                const SizedBox(height: 12),
                Material(
                  color: ink.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: alVerExcedidas,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                      child: Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF2A7B8),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l.planExcedidas(excedidas.length),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: ink,
                              ),
                            ),
                          ),
                          Text(
                            '+${p(excedidas.fold(0.0, (a, c) => a - c.disponible))}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFF2A7B8),
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded,
                              size: 16, color: ink.withValues(alpha: 0.5)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ] else
              Text(
                !d.esActual
                    ? (conLimites
                        ? l.planCerradoConLimites(p(d.asignado))
                        : l.planCerrado)
                    : l.planSinLimites,
                style: TextStyle(fontSize: 12.5, height: 1.45, color: tenue),
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
//  FILAS DE ARRIBA
// ============================================================================

class _FilaSinClasificar extends ConsumerWidget {
  const _FilaSinClasificar(this.n);

  final int n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    return Material(
      color: const Color(0x33E08B5B),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          ref
              .read(filtroActividadProvider.notifier)
              .poner(const FiltroActividad(categoria: sinClasificar));
          ref.read(seccionProvider.notifier).ir(Seccion.actividad);
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFF9E4420),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.sell_outlined,
                    size: 16, color: Color(0xFFF5EAD8)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.planSinClasificar(n),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: t.tinta,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(l.planSinClasificarTexto,
                        style: _tenue(context, size: 11.5)),
                  ],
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

class _FilaSuscripciones extends ConsumerWidget {
  const _FilaSuscripciones(this.d);

  final DatosPlan d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final s = d.suscripciones;
    final tapado = ref.watch(privacidadProvider);
    String cuando(int x) => x <= 0
        ? l.cuandoHoy
        : x == 1
            ? l.cuandoManana
            : l.cuandoEnDias(x);

    return Material(
      color: t.superficie,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () =>
            ref.read(seccionProvider.notifier).ir(Seccion.suscripciones),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0x5CCFB8E8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.autorenew_rounded,
                    size: 17, color: Color(0xFF52346C)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            l.secSuscripciones,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: t.tinta,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ChipEstado(l.planActivas(s.activas), TonoChip.neutro),
                      ],
                    ),
                    if (d.esActual && s.diasProxima >= 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        l.planProximoCobro(s.proxima, cuando(s.diasProxima)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _tenue(context, size: 11.5),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    plataQuiza(s.mensual, moneda: d.moneda, tapado: tapado),
                    style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: t.tinta,
                    ),
                  ),
                  Text(l.planAlMes, style: _tenue(context, size: 10.5)),
                ],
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

// ============================================================================
//  TU EQUILIBRIO
// ============================================================================

class _TarjetaEquilibrio extends ConsumerStatefulWidget {
  const _TarjetaEquilibrio(this.d);

  final DatosPlan d;

  @override
  ConsumerState<_TarjetaEquilibrio> createState() => _EstadoEquilibrio();
}

class _EstadoEquilibrio extends ConsumerState<_TarjetaEquilibrio> {
  Pilar? _abierto;

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final l = L10n.of(context);
    final t = context.tokens;
    final e = d.equilibrio;
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);

    void ajustar() => abrirAjusteEquilibrio(
          context,
          moneda: d.moneda,
          plan: e.plan,
        );

    return _Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.tuEquilibrio, style: _titulo(context)),
                    if (e.plan.tieneIngreso) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${l.planIngresoPlanificado(p(e.plan.ingreso))} · '
                        '${d.sinAsignar >= 0 ? l.planSinAsignar(p(d.sinAsignar)) : l.planAsignadoDeMas(p(-d.sinAsignar))}',
                        style: _tenue(context, size: 11.5),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: ajustar,
                style: FilledButton.styleFrom(
                  backgroundColor: t.bueno.withValues(alpha: 0.1),
                  foregroundColor: t.bueno,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  textStyle: const TextStyle(
                    fontFamily: fuenteTexto,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
                icon: const Icon(Icons.tune_rounded, size: 16),
                label: Text(l.planAjustar),
              ),
            ],
          ),
          if (!e.plan.tieneIngreso) ...[
            const SizedBox(height: 10),
            Text(l.planSinIngreso, style: _tenue(context, size: 12.5)),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child:
                  FilledButton(onPressed: ajustar, child: Text(l.fijarIngreso)),
            ),
          ] else ...[
            const SizedBox(height: 16),
            _BarraGrande(e),
            const SizedBox(height: 10),
            Row(
              children: [
                _Leyenda(Tokens.pilarBase.withValues(alpha: 0.3),
                    l.planLeyendaPlanificado),
                const SizedBox(width: 14),
                _Leyenda(Tokens.pilarBase, l.planLeyendaUsado),
              ],
            ),
            const SizedBox(height: 10),
            for (final pilar in Pilar.values)
              _FilaPilar(
                d: d,
                pilar: pilar,
                abierto: _abierto == pilar,
                alTocar: () =>
                    setState(() => _abierto = _abierto == pilar ? null : pilar),
              ),
          ],
        ],
      ),
    );
  }
}

class _Leyenda extends StatelessWidget {
  const _Leyenda(this.color, this.texto);

  final Color color;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 6),
          Text(texto, style: _tenue(context, size: 11)),
        ],
      );
}

/// La barra de tres tramos: el ancho de cada uno es lo planificado y el
/// relleno, lo que ya se uso.
class _BarraGrande extends StatelessWidget {
  const _BarraGrande(this.e);

  final Equilibrio e;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (i, p) in Pilar.values.indexed)
          Expanded(
            flex: math.max(1, e.plan.pct(p)),
            child: Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 34,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ColoredBox(
                            color: colorPilar(p).withValues(alpha: 0.3)),
                      ),
                      Positioned.fill(
                        child: CrecerX(
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: e.ejecucion(p).clamp(0.0, 1.0),
                            child: ColoredBox(
                              color: e.excedido(p)
                                  ? Tokens.pilarExcedido
                                  : colorPilar(p),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 9),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${e.plan.pct(p)}%',
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FilaPilar extends ConsumerWidget {
  const _FilaPilar({
    required this.d,
    required this.pilar,
    required this.abierto,
    required this.alTocar,
  });

  final DatosPlan d;
  final Pilar pilar;
  final bool abierto;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final e = d.equilibrio;
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);
    final esImp = pilar == Pilar.impulso;
    final resto = d.restoDe(pilar);
    final tinta = !esImp && resto < 0
        ? t.critico
        : switch (pilar) {
            Pilar.base => t.bueno,
            Pilar.disfrute => t.disfrute,
            Pilar.impulso => t.impulso,
          };

    final (restoTxt, restoColor) = esImp
        ? (
            resto > 0.005 ? l.planPendienteAportar(p(resto)) : l.planCumpliste,
            resto > 0.005 ? t.impulso : t.bueno,
          )
        : resto >= 0
            ? (l.planDisponibles(p(resto)), t.tinta.withValues(alpha: 0.66))
            : (l.planExcedidoPor(p(-resto)), t.critico);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        color: abierto ? t.tinta.withValues(alpha: 0.04) : Colors.transparent,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: abierto,
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: alTocar,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
                child: Row(
                  children: [
                    Nenufar(color: colorPilar(pilar), tamanio: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nombrePilar(l, pilar),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: t.tinta,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text.rich(
                            TextSpan(children: [
                              TextSpan(
                                text: '${(e.ejecucion(pilar) * 100).round()}% ',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: tinta,
                                ),
                              ),
                              TextSpan(
                                text: esImp ? l.verboAportado : l.verboGastado,
                              ),
                            ]),
                            style: _tenue(context, size: 11.5),
                          ),
                          if (d.ritmoAlto(pilar)) ...[
                            const SizedBox(height: 3),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(top: 5),
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE08B5B),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    l.planRitmoAlto,
                                    style: TextStyle(
                                      fontSize: 11,
                                      height: 1.35,
                                      color: t.aviso,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        restoTxt,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                          color: restoColor,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: abierto ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(Icons.keyboard_arrow_down_rounded,
                          size: 18, color: t.tinta.withValues(alpha: 0.5)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: curvaLeep,
            alignment: Alignment.topCenter,
            child: abierto
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                    child: esImp
                        ? _DetalleImpulso(d)
                        : _DetalleGasto(d: d, pilar: pilar),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Una de las cuatro cifras del detalle de un pilar.
class _Cifra extends StatelessWidget {
  const _Cifra(this.etiqueta, this.valor, this.nota, {this.color});

  final String etiqueta;
  final String valor;
  final String nota;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: t.tinta.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiqueta, style: _tenue(context, size: 11)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valor,
              style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: color ?? t.tinta,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(nota, style: _tenue(context, size: 10.5)),
        ],
      ),
    );
  }
}

Widget _rejilla(List<Widget> hijos) => Column(
      children: [
        for (var i = 0; i < hijos.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: hijos[i]),
                  const SizedBox(width: 8),
                  Expanded(
                      child: i + 1 < hijos.length
                          ? hijos[i + 1]
                          : const SizedBox()),
                ],
              ),
            ),
          ),
      ],
    );

class _BarraFina extends StatelessWidget {
  const _BarraFina(this.valor, this.color, {this.alto = 6});

  final double valor;
  final Color color;
  final double alto;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radioPastilla),
        child: Container(
          height: alto,
          color: context.tokens.tinta.withValues(alpha: 0.08),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: valor.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(radioPastilla),
              ),
            ),
          ),
        ),
      );
}

/// El detalle de Base o Disfrute: sus cuatro cifras, que categorias cuentan
/// ahi (con el boton para mudarlas) y sus movimientos.
class _DetalleGasto extends ConsumerWidget {
  const _DetalleGasto({required this.d, required this.pilar});

  final DatosPlan d;
  final Pilar pilar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final e = d.equilibrio;
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);
    final otro = pilar == Pilar.base ? Pilar.disfrute : Pilar.base;
    final otroNombre = nombrePilar(l, otro);
    final usado = e.usado(pilar);
    final resto = d.restoDe(pilar);
    final comp = d.comprometido.de(pilar);

    final cats = d.categorias
        .where((c) => c.gastadoEn(pilar).abs() > 0.004)
        .toList()
      ..sort((a, b) => b.gastadoEn(pilar).compareTo(a.gastadoEn(pilar)));
    final movs = d.movimientosDe(pilar).toList();

    Future<void> mover(String cat, String? sub) async {
      await ref.read(repositorioProvider).moverAPilar(cat, sub, otro);
      ref.read(revisionProvider.notifier).refrescar();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(sub == null
            ? l.planMovidaCategoria(cat, otroNombre)
            : l.planMovidaSub(sub.isEmpty ? cat : sub, otroNombre)),
      ));
    }

    Widget botonMover(String texto, VoidCallback alTocar) => SizedBox(
          height: 28,
          child: OutlinedButton(
            onPressed: alTocar,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              side: BorderSide(color: t.tinta.withValues(alpha: 0.14)),
              foregroundColor: t.tinta.withValues(alpha: 0.8),
              textStyle: const TextStyle(
                fontFamily: fuenteTexto,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(texto),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BarraFina(e.ejecucion(pilar),
            e.excedido(pilar) ? Tokens.pilarExcedido : colorPilar(pilar),
            alto: 8),
        const SizedBox(height: 12),
        _rejilla([
          _Cifra(l.planPlanificado, p(e.planDe(pilar)),
              l.planPctIngreso(e.plan.pct(pilar))),
          _Cifra(l.planGastado, p(usado), l.planRegistradoMes),
          _Cifra(l.planComprometido, p(comp),
              comp > 0 ? l.planComprometidoNota : l.planNadaConFecha),
          resto >= 0
              ? _Cifra(l.planDisponible, p(resto), l.planSinTocarComprometido)
              : _Cifra(l.planExcedido, p(-resto), l.planContandoComprometido,
                  color: t.critico),
        ]),
        if (cats.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(l.planQueCuentaAqui.toUpperCase(), style: _rotulo(context)),
          for (final c in cats) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(
                        text: c.categoria,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: t.tinta,
                        ),
                      ),
                      TextSpan(
                        text: usado > 0
                            ? '  ${(c.gastadoEn(pilar) / usado * 100).round()}%'
                            : '',
                        style: _tenue(context, size: 11),
                      ),
                    ]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                Text(
                  p(c.gastadoEn(pilar)),
                  style: TextStyle(
                    fontFamily: fuenteTitular,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: t.tinta,
                  ),
                ),
                const SizedBox(width: 8),
                botonMover(
                    l.planTodoA(otroNombre), () => mover(c.categoria, null)),
              ],
            ),
            Container(
              margin: const EdgeInsets.only(top: 6, left: 2),
              padding: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: t.tinta.withValues(alpha: 0.12)),
                ),
              ),
              child: Column(
                children: [
                  for (final s in c.subs.where((s) => s.pilar == pilar))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        s.subcategoria.isEmpty
                                            ? c.categoria
                                            : s.subcategoria,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 12, color: t.tinta),
                                      ),
                                    ),
                                    Text(p(s.gastado),
                                        style: TextStyle(
                                            fontSize: 12, color: t.tinta)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                _BarraFina(
                                  c.gastadoEn(pilar) > 0
                                      ? s.gastado / c.gastadoEn(pilar)
                                      : 0,
                                  colorPilar(pilar),
                                  alto: 3,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          botonMover('→ $otroNombre',
                              () => mover(c.categoria, s.subcategoria)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
        if (movs.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(l.planMovimientos.toUpperCase(), style: _rotulo(context)),
          const SizedBox(height: 4),
          for (final m in movs.take(4)) _FilaMov(m, moneda: d.moneda),
          if (movs.length > 4)
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: t.bueno,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                textStyle: const TextStyle(
                  fontFamily: fuenteTexto,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: () =>
                  ref.read(seccionProvider.notifier).ir(Seccion.actividad),
              child: Text(l.planVerMovimientos(movs.length)),
            ),
        ],
      ],
    );
  }
}

class _FilaMov extends ConsumerWidget {
  const _FilaMov(this.m, {required this.moneda});

  final Movimiento m;
  final String moneda;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    final nombre = m.comercio.isNotEmpty
        ? m.comercio
        : m.descripcion.isNotEmpty
            ? m.descripcion
            : m.categoriaCompleta;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.tinta.withValues(alpha: 0.06),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.receipt_long_outlined, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: t.tinta,
                  ),
                ),
                Text(
                  '${m.subcategoria.isEmpty ? m.categoria : m.subcategoria}'
                  ' · ${fechaCortaL(context, m.fecha)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _tenue(context, size: 11),
                ),
              ],
            ),
          ),
          Text(
            '−${plataQuiza(m.gasto, moneda: moneda, tapado: tapado)}',
            style: TextStyle(
              fontFamily: fuenteTitular,
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
              color: t.tinta,
            ),
          ),
        ],
      ),
    );
  }
}

/// El detalle de Impulso: a donde fueron los aportes del mes.
class _DetalleImpulso extends ConsumerWidget {
  const _DetalleImpulso(this.d);

  final DatosPlan d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final e = d.equilibrio;
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);
    String p0(double v) =>
        plataQuiza(v, moneda: d.moneda, tapado: tapado, conDecimales: false);
    final resto = d.restoDe(Pilar.impulso);
    void irMetas() => ref.read(seccionProvider.notifier).ir(Seccion.metas);

    Widget destino(IconData icono, String nombre, String mes, String nota,
            double? avance) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: t.tinta.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
                child: Icon(icono, size: 16, color: t.impulso),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: t.tinta,
                            ),
                          ),
                        ),
                        Text(
                          mes,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: t.tinta,
                          ),
                        ),
                      ],
                    ),
                    if (avance != null) ...[
                      const SizedBox(height: 5),
                      _BarraFina(avance, Tokens.pilarImpulso, alto: 4),
                    ],
                    const SizedBox(height: 4),
                    Text(nota, style: _tenue(context, size: 11)),
                  ],
                ),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BarraFina(e.ejecucion(Pilar.impulso), Tokens.pilarImpulso, alto: 8),
        const SizedBox(height: 12),
        _rejilla([
          _Cifra(l.planPlanificado, p(e.planDe(Pilar.impulso)),
              l.planPctIngreso(e.plan.pct(Pilar.impulso))),
          _Cifra(l.planAportado, p(e.aportado), l.planAportesDelMes),
          _Cifra(
            l.planProgramado,
            p(d.comprometido.impulso),
            d.comprometido.impulso > 0
                ? l.planProgramadoNota
                : l.planNadaConFecha,
          ),
          _Cifra(
            l.planPendienteAportarCorto,
            p(math.max(0, resto)),
            l.planParaLlegar,
            color: t.impulso,
          ),
        ]),
        const SizedBox(height: 12),
        Text(l.planAportesNoSonGasto, style: _tenue(context, size: 11.5)),
        const SizedBox(height: 14),
        Text(l.planADondeVa.toUpperCase(), style: _rotulo(context)),
        for (final m in d.metas)
          destino(
            Icons.flag_outlined,
            m.meta.nombre,
            l.planEsteMesMonto(p0(m.aportadoEnPeriodo)),
            l.planAcumulado(p0(m.ahorrado), p0(m.meta.objetivo)),
            m.porcentaje,
          ),
        destino(
          Icons.trending_up_rounded,
          l.miDineroInversiones,
          l.planEsteMesMonto(p0(d.invertido)),
          l.planAportesPortafolio,
          null,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonal(
                onPressed: irMetas,
                style: FilledButton.styleFrom(
                  backgroundColor: Tokens.pilarImpulso.withValues(alpha: 0.22),
                  foregroundColor: t.impulso,
                ),
                child: Text(l.planVerMetas),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ============================================================================
//  GASTOS POR CATEGORIA
// ============================================================================

class _TarjetaCategorias extends ConsumerStatefulWidget {
  const _TarjetaCategorias(
    this.d, {
    required this.todas,
    required this.alVerTodas,
  });

  final DatosPlan d;
  final bool todas;
  final ValueChanged<bool> alVerTodas;

  @override
  ConsumerState<_TarjetaCategorias> createState() => _EstadoCategorias();
}

class _EstadoCategorias extends ConsumerState<_TarjetaCategorias> {
  bool _editando = false;
  final Set<String> _abiertas = {};

  static const double _paso = 50;

  Future<void> _fijar(String cat, double monto) async {
    await ref
        .read(daoProvider)
        .guardarLimite(widget.d.periodo, widget.d.moneda, cat, monto);
    ref.read(revisionProvider.notifier).refrescar();
  }

  Future<void> _escribir(CategoriaPlan c) async {
    final l = L10n.of(context);
    final ctrl = TextEditingController(
        text: c.limite > 0 ? c.limite.toStringAsFixed(0) : '');
    final v = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.planLimiteDe(c.categoria)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          decoration: InputDecoration(
            prefixText: widget.d.moneda == 'USD' ? r'$ ' : 'S/ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 0.0),
            child: Text(l.planQuitarLimite),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(ctx, double.tryParse(ctrl.text) ?? c.limite),
            child: Text(l.guardar),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (v != null) await _fijar(c.categoria, v);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);
    String n(double v) => tapado ? '••••' : numeroConDecimales(v);

    final conLimite = d.conLimite.toList();
    final sinLimite = d.sinLimite.toList();
    final todas = widget.todas || _editando;
    final visibles = todas ? conLimite : conLimite.take(3).toList();
    final verSinLimite = todas || conLimite.isEmpty;

    return _Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.planGastosPorCategoria, style: _titulo(context)),
                    const SizedBox(height: 4),
                    Text(
                      l.planEsteMesTotal(p(conLimite.isEmpty
                          ? d.gastoTotal
                          : d.gastadoConLimite)),
                      style: _tenue(context, size: 11.5),
                    ),
                  ],
                ),
              ),
              FilledButton.tonal(
                onPressed: () => setState(() => _editando = !_editando),
                style: FilledButton.styleFrom(
                  backgroundColor: t.bueno.withValues(alpha: 0.1),
                  foregroundColor: t.bueno,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  textStyle: const TextStyle(
                    fontFamily: fuenteTexto,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
                child: Text(_editando ? l.planDejarEditar : l.planEditar),
              ),
            ],
          ),
          if (conLimite.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: Text(l.planColCategoria.toUpperCase(),
                        style: _rotulo(context))),
                SizedBox(
                  width: 74,
                  child: Text(l.planColGastado.toUpperCase(),
                      textAlign: TextAlign.right, style: _rotulo(context)),
                ),
                SizedBox(
                  width: 74,
                  child: Text(l.planColAsignado.toUpperCase(),
                      textAlign: TextAlign.right, style: _rotulo(context)),
                ),
              ],
            ),
            for (final c in visibles)
              _FilaCategoria(
                c: c,
                d: d,
                abierta: _abiertas.contains(c.categoria),
                editando: _editando,
                n: n,
                p: p,
                alTocar: () => setState(() => _abiertas.contains(c.categoria)
                    ? _abiertas.remove(c.categoria)
                    : _abiertas.add(c.categoria)),
                alMover: (delta) =>
                    _fijar(c.categoria, math.max(0, c.limite + delta)),
                alEscribir: () => _escribir(c),
                paso: _paso,
              ),
            if (conLimite.length > 3 && !_editando)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: t.bueno,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    textStyle: const TextStyle(
                      fontFamily: fuenteTexto,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: () => widget.alVerTodas(!widget.todas),
                  child: Text(widget.todas
                      ? l.verMenos
                      : l.planVerCategorias(conLimite.length)),
                ),
              ),
          ] else ...[
            const SizedBox(height: 12),
            Text(l.planSinLimitesTexto, style: _tenue(context, size: 12.5)),
          ],
          if (verSinLimite && sinLimite.isNotEmpty) ...[
            Divider(height: 28, color: t.tinta.withValues(alpha: 0.08)),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.planSinLimite.toUpperCase(),
                          style: _rotulo(context)),
                      const SizedBox(height: 2),
                      Text(l.planSinLimiteTexto,
                          style: _tenue(context, size: 11)),
                    ],
                  ),
                ),
                Text(
                  n(d.gastadoSinLimite),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: t.tinta,
                  ),
                ),
              ],
            ),
            for (final c in sinLimite)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.categoria,
                        style: TextStyle(fontSize: 13, color: t.tinta),
                      ),
                    ),
                    Text(
                      n(c.gastado),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: t.tinta,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 28,
                      child: FilledButton.tonal(
                        onPressed: () {
                          setState(() => _editando = true);
                          // Arranca en lo ya gastado, redondeado hacia arriba.
                          _fijar(
                              c.categoria,
                              math.max(
                                  _paso, (c.gastado / _paso).ceil() * _paso));
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: t.bueno.withValues(alpha: 0.12),
                          foregroundColor: t.bueno,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          textStyle: const TextStyle(
                            fontFamily: fuenteTexto,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: Text(l.planMasLimite),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (d.hayLimitesAnteriores && (_editando || conLimite.isEmpty))
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: t.tinta.withValues(alpha: 0.7),
                  textStyle: const TextStyle(
                    fontFamily: fuenteTexto,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: () async {
                  final cantidad =
                      await ref.read(daoProvider).copiarPresupuesto(
                            periodoAnterior(d.periodo),
                            d.periodo,
                            d.moneda,
                          );
                  ref.read(revisionProvider.notifier).refrescar();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(cantidad == 0
                        ? l.planNadaQueCopiar
                        : l.planCopiadas(cantidad)),
                  ));
                },
                child: Text(l.planCopiarLimites(
                    periodoCortoL(context, periodoAnterior(d.periodo)))),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilaCategoria extends StatelessWidget {
  const _FilaCategoria({
    required this.c,
    required this.d,
    required this.abierta,
    required this.editando,
    required this.n,
    required this.p,
    required this.alTocar,
    required this.alMover,
    required this.alEscribir,
    required this.paso,
  });

  final CategoriaPlan c;
  final DatosPlan d;
  final bool abierta;
  final bool editando;
  final String Function(double) n;
  final String Function(double) p;
  final VoidCallback alTocar;
  final ValueChanged<double> alMover;
  final VoidCallback alEscribir;
  final double paso;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    // Rojo si se paso; ambar si va mas rapido que el mes; verde si no.
    final color = c.excedida
        ? Tokens.pilarExcedido
        : d.esActual && c.uso > d.avance + 0.12
            ? const Color(0xFFD98B54)
            : Tokens.pilarBase;

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: c.subs.length > 1 ? alTocar : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.categoria,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: t.tinta,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 74,
                      child: Text(
                        n(c.gastado),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontFamily: fuenteTitular,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          color: c.excedida ? t.critico : t.tinta,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 74,
                      child: Text(
                        n(c.limite),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 13,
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
                        c.excedida
                            ? l.planExcedidoPor(p(-c.disponible))
                            : l.planDisponibles(p(c.disponible)),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: c.excedida ? FontWeight.w600 : null,
                          color: c.excedida
                              ? t.critico
                              : t.tinta.withValues(alpha: 0.66),
                        ),
                      ),
                    ),
                    if (c.subs.length > 1)
                      AnimatedRotation(
                        turns: abierta ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(Icons.keyboard_arrow_down_rounded,
                            size: 16, color: t.tinta.withValues(alpha: 0.4)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                _BarraFina(c.uso, color, alto: 4),
              ],
            ),
          ),
          if (abierta)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Column(
                children: [
                  for (final s in c.subs)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.subcategoria.isEmpty
                                  ? c.categoria
                                  : s.subcategoria,
                              style: _tenue(context, size: 12),
                            ),
                          ),
                          Text(n(s.gastado), style: _tenue(context, size: 12)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          if (editando)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: t.superficie2,
                  borderRadius: BorderRadius.circular(radioPastilla),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: l.planMenos(p(paso)),
                      onPressed: c.limite > 0 ? () => alMover(-paso) : null,
                      icon: const Icon(Icons.remove_rounded, size: 18),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: alEscribir,
                        child: Center(
                          child: Text(
                            p(c.limite),
                            style: TextStyle(
                              fontFamily: fuenteTitular,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: t.tinta,
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l.planMas(p(paso)),
                      onPressed: () => alMover(paso),
                      icon: const Icon(Icons.add_rounded, size: 18),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
