import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../domain/equilibrio.dart';
import '../../domain/meta.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/async.dart';
import '../../widgets/nenufar.dart';
import '../insights/generador.dart';
import '../insights/pantalla_insights.dart';
import 'camino.dart';
import 'hojas_metas.dart';

/// Metas, como en el prototipo v44: tu proximo salto con su camino de
/// nenufares, como va tu Impulso y el resto de tus metas por prioridad.
class PantallaMetas extends ConsumerWidget {
  const PantallaMetas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datos = ref.watch(metasProvider);
    return RefreshIndicator(
      onRefresh: () async => ref.read(revisionProvider.notifier).refrescar(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 110),
        children: [
          datos.vista(
            (lista) => _Contenido(lista),
            alReintentar: () => ref.invalidate(metasProvider),
            altoCarga: 320,
          ),
        ],
      ),
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido(this.lista);

  final List<AvanceMeta> lista;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final moneda = ref.watch(monedaProvider);
    final activas = lista.where((m) => m.meta.activa).toList();
    final pendientes = activas.where((m) => !m.cumplida).toList();
    final logradas = activas.where((m) => m.cumplida).toList();
    final principal = pendientes.firstOrNull;
    final otras = pendientes.skip(1).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (principal == null)
          _SinMetas(moneda: moneda)
        else
          _Principal(principal, todas: activas),
        const SizedBox(height: 12),
        const _FilaImpulso(),
        const SizedBox(height: 12),
        const FilaInsight(tipos: {TipoInsight.ahorro}),
        if (otras.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 26, 4, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.metTusOtras,
                    style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w600,
                      fontSize: 17,
                      color: t.tinta,
                    ),
                  ),
                ),
                Text(
                  l.metPorPrioridad,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: t.tinta.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          for (final m in otras)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _FilaMeta(m, todas: activas),
            ),
        ],
        if (logradas.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 18, 4, 12),
            child: Text(
              l.metLogradas,
              style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w600,
                fontSize: 17,
                color: t.tinta,
              ),
            ),
          ),
          for (final m in logradas)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _FilaMeta(m, todas: activas),
            ),
        ],
        const SizedBox(height: 14),
        _BotonNueva(moneda: moneda),
      ],
    );
  }
}

Color _fondoPrincipal(BuildContext c) =>
    Theme.of(c).brightness == Brightness.dark
        ? const Color(0xFF1E2A22)
        : const Color(0xFFE6EFDF);

class _Principal extends ConsumerWidget {
  const _Principal(this.m, {required this.todas});

  final AvanceMeta m;
  final List<AvanceMeta> todas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v,
        moneda: m.meta.moneda, tapado: tapado, conDecimales: false);
    final tenue = t.tinta.withValues(alpha: 0.66);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        color: _fondoPrincipal(context),
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: t.tinta.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
            spreadRadius: -14,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.tuProximoSalto.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.3,
                    color: t.bueno,
                  ),
                ),
              ),
              _Menu(m, todas: todas),
            ],
          ),
          Text(
            m.meta.nombre,
            style: TextStyle(
              fontFamily: fuenteTitular,
              fontWeight: FontWeight.w600,
              fontSize: 21,
              color: t.tinta,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    p(m.ahorrado),
                    style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w700,
                      fontSize: 32,
                      letterSpacing: -0.8,
                      color: t.tinta,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(l.metDe(p(m.meta.objetivo)),
                  style: TextStyle(fontSize: 12.5, color: tenue)),
              const Spacer(),
              Text(
                '${(m.porcentaje * 100).round()}%',
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                  color: t.bueno,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(l.metParaSalto(p(m.paraProximoSalto)),
              style: TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w600, color: t.tinta)),
          if (m.ahorrado > 0)
            Text(
              l.metComposicion(p(m.reservado), p(m.aportado)),
              style: TextStyle(fontSize: 11.5, color: tenue),
            ),
          const SizedBox(height: 14),
          CaminoNenufares(porcentaje: m.porcentaje),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => abrirAporte(context, meta: m.meta),
                  child: Text(l.metAportar),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => abrirDetalleMeta(context, m.meta.id),
                  child: Text(l.mdVerDetalle),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Menu extends ConsumerWidget {
  const _Menu(this.m, {required this.todas});

  final AvanceMeta m;
  final List<AvanceMeta> todas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_horiz_rounded, color: t.tinta),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: t.superficie,
      onSelected: (v) async {
        final repo = ref.read(repositorioProvider);
        switch (v) {
          case 'editar':
            abrirFormMeta(context, previa: m.meta, moneda: m.meta.moneda);
          case 'principal':
            await repo.hacerPrincipal(m.meta, [for (final x in todas) x.meta]);
            ref.read(revisionProvider.notifier).refrescar();
          case 'archivar':
            await repo.archivarMeta(m.meta.id);
            ref.read(revisionProvider.notifier).refrescar();
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'editar', child: Text(l.metEditar)),
        if (todas.isNotEmpty && todas.first.meta.id != m.meta.id)
          PopupMenuItem(value: 'principal', child: Text(l.metHacerPrincipal)),
        PopupMenuItem(value: 'archivar', child: Text(l.metArchivar)),
      ],
    );
  }
}

class _FilaMeta extends ConsumerWidget {
  const _FilaMeta(this.m, {required this.todas});

  final AvanceMeta m;
  final List<AvanceMeta> todas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v,
        moneda: m.meta.moneda, tapado: tapado, conDecimales: false);
    final hitos = (m.porcentaje * 4).floor();

    return Material(
      color: t.superficie,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => abrirDetalleMeta(context, m.meta.id),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            m.meta.nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: fuenteTitular,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: t.tinta,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${(m.porcentaje * 100).round()}%',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: t.bueno,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (var i = 0; i < 5; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.diagonal3Values(1, 0.55, 1),
                              child: Nenufar(
                                color: i <= hitos && m.ahorrado > 0
                                    ? t.bueno.withValues(alpha: 0.75)
                                    : t.tinta.withValues(alpha: 0.12),
                                tamanio: 16,
                              ),
                            ),
                          ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l.metDeObjetivo(p(m.ahorrado), p(m.meta.objetivo)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: t.tinta.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (!m.cumplida)
                FilledButton.tonal(
                  onPressed: () => abrirAporte(context, meta: m.meta),
                  style: FilledButton.styleFrom(
                    backgroundColor: t.bueno.withValues(alpha: 0.12),
                    foregroundColor: t.bueno,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                  child: Text(l.metAportar),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «Impulso de noviembre»: cuanto aportaste a metas e inversiones contra lo
/// planificado.
class _FilaImpulso extends ConsumerWidget {
  const _FilaImpulso();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(inicioProvider).valueOrNull;
    if (d == null || !d.equilibrio.plan.tieneIngreso) {
      return const SizedBox.shrink();
    }
    final l = L10n.of(context);
    final t = context.tokens;
    final e = d.equilibrio;
    final plan = e.planDe(Pilar.impulso);
    final u = plan > 0 ? e.aportado / plan : 0.0;
    final tapado = ref.watch(privacidadProvider);
    String p(double v) =>
        plataQuiza(v, moneda: d.moneda, tapado: tapado, conDecimales: false);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      decoration: BoxDecoration(
        color: t.superficie,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(1, 0.6, 1),
            child: const Nenufar(color: Tokens.pilarImpulso, tamanio: 40),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.metImpulsoDe(nombreMesL(context, d.periodo)),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: t.tinta,
                        ),
                      ),
                    ),
                    Text(
                      '${(u * 100).round()}%',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: t.impulso,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(radioPastilla),
                  child: LinearProgressIndicator(
                    value: u.clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: t.tinta.withValues(alpha: 0.08),
                    valueColor:
                        const AlwaysStoppedAnimation(Tokens.pilarImpulso),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.metAportaste(p(e.aportado), p(plan)),
                  style: TextStyle(
                      fontSize: 11.5, color: t.tinta.withValues(alpha: 0.6)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SinMetas extends StatelessWidget {
  const _SinMetas({required this.moneda});

  final String moneda;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        color: _fondoPrincipal(context),
        borderRadius: BorderRadius.circular(34),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.tuProximoSalto.toUpperCase(),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.3,
              color: t.bueno,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l.metaSinMetaTitulo,
            style: TextStyle(
              fontFamily: fuenteTitular,
              fontWeight: FontWeight.w600,
              fontSize: 20,
              color: t.tinta,
            ),
          ),
          const SizedBox(height: 6),
          Text(l.metSinMetasTexto,
              style: TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: t.tinta.withValues(alpha: 0.66))),
          const SizedBox(height: 10),
          const CaminoNenufares(porcentaje: 0),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => abrirFormMeta(context, moneda: moneda),
            child: Text(l.metNueva),
          ),
        ],
      ),
    );
  }
}

class _BotonNueva extends StatelessWidget {
  const _BotonNueva({required this.moneda});

  final String moneda;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    return OutlinedButton.icon(
      onPressed: () => abrirFormMeta(context, moneda: moneda),
      style: OutlinedButton.styleFrom(
        foregroundColor: t.bueno,
        side: BorderSide(color: t.bueno.withValues(alpha: 0.4)),
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      icon: const Icon(Icons.add_rounded),
      label: Text(l.metNueva),
    );
  }
}
