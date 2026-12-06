import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../domain/enums.dart';
import '../../domain/movimiento.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/async.dart';
import '../../widgets/comunes.dart';
import '../movimientos/detalle_movimiento.dart';
import '../movimientos/editor_movimiento.dart';
import '../movimientos/selector_categoria.dart';

/// «Del correo», como en el v44: lo que llego sin una regla segura espera tu
/// decision. Al clasificarlo se vuelve regla y la proxima vez entra solo.
/// Abajo, lo que este mes ya entro solo.
class PantallaRevision extends ConsumerWidget {
  const PantallaRevision({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final pendientes = ref.watch(pendientesProvider);
    final solas = (ref.watch(actividadProvider).valueOrNull ?? const [])
        .where(
            (m) => m.fuente == Fuente.email && m.esVivo && !m.necesitaRevision)
        .toList();

    return RefreshIndicator(
      onRefresh: () async => ref.read(revisionProvider.notifier).refrescar(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
        children: [
          Text(
            l.revIntro,
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: t.tinta.withValues(alpha: 0.64),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: t.bueno,
                padding: EdgeInsets.zero,
              ),
              icon: const Icon(Icons.auto_fix_high_rounded, size: 17),
              label: Text(l.revReaplicar),
              onPressed: () async {
                final n = await ref.read(repositorioProvider).reclasificar();
                ref.read(revisionProvider.notifier).refrescar();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content:
                      Text(n == 0 ? l.revNadaQueReaplicar : l.revResueltos(n)),
                ));
              },
            ),
          ),
          const SizedBox(height: 8),
          pendientes.vista(
            (lista) => lista.isEmpty
                ? const _TodoEnOrden()
                : Column(
                    children: [
                      for (final m in lista) _Pendiente(m),
                    ],
                  ),
            alReintentar: () => ref.invalidate(pendientesProvider),
            altoCarga: 120,
          ),
          if (solas.isNotEmpty) ...[
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    l.revEntraronSolas,
                    style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w600,
                      fontSize: 17,
                      color: t.tinta,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    l.revEsteMes(solas.length),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: t.tinta.withValues(alpha: 0.64),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: t.superficie,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  for (final (i, m) in solas.take(8).indexed) ...[
                    if (i > 0)
                      Container(
                        height: 1,
                        margin: const EdgeInsets.only(left: 34, right: 14),
                        color: t.tinta.withValues(alpha: 0.07),
                      ),
                    _Sola(m),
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

class _TodoEnOrden extends StatelessWidget {
  const _TodoEnOrden();

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 26),
      decoration: BoxDecoration(
        color: t.superficie,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: t.bueno.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, color: t.bueno),
          ),
          const SizedBox(height: 12),
          Text(
            l.revTodoEnOrden,
            style: TextStyle(
              fontFamily: fuenteTitular,
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: t.tinta,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l.revTodoEnOrdenTexto,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.5,
              color: t.tinta.withValues(alpha: 0.64),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pendiente extends ConsumerWidget {
  const _Pendiente(this.m);

  final Movimiento m;

  bool get _haySugerencia =>
      m.categoria.isNotEmpty && m.categoria != 'Sin clasificar';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    final tenue = t.tinta.withValues(alpha: 0.64);
    final cats = ref.watch(categoriasProvider).valueOrNull ?? const [];
    final cuentas = ref.watch(cuentasProvider).valueOrNull ?? const [];
    final cat = categoriaDe(cats, m);
    final cuenta = cuentas.where((c) => c.id == m.cuentaId).firstOrNull;
    final esIngreso = m.tipo == TipoMovimiento.ingreso;

    final meta = [
      fechaCortaL(context, m.fecha),
      if (cuenta != null)
        [
          cuenta.nombre,
          if (cuenta.ultimos4.isNotEmpty) '····${cuenta.ultimos4}'
        ].join(' ')
      else if (m.banco.isNotEmpty)
        m.banco,
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        decoration: BoxDecoration(
          color: t.superficie,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => abrirDetalleMovimiento(context, ref, m),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InsigniaCategoria(
                    color: Tokens.desdeHex(cat?.color ?? '#94A3B8'),
                    icono: cat?.icono ?? '',
                    tamano: 40,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.comercio.isEmpty ? l.actSinIdentificar : m.comercio,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: t.tinta,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(meta,
                            style: TextStyle(fontSize: 11.5, color: tenue)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${tapado ? '' : (esIngreso ? '+' : '')}'
                        '${plataQuiza(m.importe, moneda: m.moneda, tapado: tapado)}',
                        style: TextStyle(
                          fontFamily: fuenteTitular,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: esIngreso ? t.bueno : t.tinta,
                        ),
                      ),
                      if (m.moneda != 'PEN' && m.importePen > 0)
                        Text(
                          '≈ ${plataQuiza(m.importePen, tapado: tapado)}',
                          style: TextStyle(fontSize: 11, color: tenue),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
              decoration: BoxDecoration(
                color: const Color(0x2EE08B5B),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                motivoL(l, m.motivoRevision),
                style: TextStyle(fontSize: 12, height: 1.5, color: t.aviso),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  _haySugerencia ? l.revSugerida : l.revSinSugerencia,
                  style: TextStyle(fontSize: 11.5, color: tenue),
                ),
                const SizedBox(width: 8),
                if (_haySugerencia)
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: t.tinta.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(radioPastilla),
                      ),
                      child: Text(
                        [
                          if (cat?.icono.isNotEmpty ?? false) cat!.icono,
                          [
                            m.categoria,
                            if (m.subcategoria.isNotEmpty) m.subcategoria
                          ].join(' › '),
                        ].join(' '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: t.tinta,
                        ),
                      ),
                    ),
                  ),
                TextButton(
                  onPressed: () => _clasificar(context, ref, elegir: true),
                  style: TextButton.styleFrom(
                    foregroundColor: t.bueno,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(_haySugerencia ? l.revCambiar : l.revElegir),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: FilledButton(
                    onPressed: () =>
                        _clasificar(context, ref, elegir: !_haySugerencia),
                    child: Text(l.revEsMio),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: OutlinedButton(
                    onPressed: () => _descartar(context, ref),
                    child: Text(l.revNoEsMio),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Acepta la sugerida o, con [elegir], abre el selector primero. Lo que se
  /// elige se vuelve regla para el comercio.
  Future<void> _clasificar(
    BuildContext context,
    WidgetRef ref, {
    required bool elegir,
  }) async {
    var cat = m.categoria;
    var sub = m.subcategoria;
    if (elegir) {
      final r = await elegirCategoria(
        context,
        categoria: _haySugerencia ? cat : '',
        subcategoria: _haySugerencia ? sub : '',
        tipo: tipoCatalogo(m.tipo),
      );
      if (r == null) return;
      (cat, sub) = r;
    }
    await ref.read(repositorioProvider).corregirMovimiento(
          m,
          categoria: cat,
          subcategoria: sub,
        );
    ref.read(revisionProvider.notifier).refrescar();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(L10n.of(context).revClasificado(sub.isEmpty ? cat : sub)),
    ));
  }

  Future<void> _descartar(BuildContext context, WidgetRef ref) async {
    if (!await confirmarDescarte(context, m)) return;
    await ref
        .read(daoProvider)
        .anularMovimiento(m.id, motivo: 'Descartado desde revision');
    ref.read(revisionProvider.notifier).refrescar();
  }
}

/// Una fila de «Entraron solas»: lo que una regla ya clasifico.
class _Sola extends ConsumerWidget {
  const _Sola(this.m);

  final Movimiento m;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    final cats = ref.watch(categoriasProvider).valueOrNull ?? const [];
    final cat = categoriaDe(cats, m);
    final esIngreso = m.tipo == TipoMovimiento.ingreso;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => abrirDetalleMovimiento(context, ref, m),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: Tokens.desdeHex(cat?.color ?? '#94A3B8'),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.comercio.isEmpty ? l.actSinIdentificar : m.comercio,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: t.tinta,
                    ),
                  ),
                  Text(
                    m.tipo.esNeutro
                        ? nombreTipoMovimiento(l, m.tipo)
                        : [
                            m.categoria,
                            if (m.subcategoria.isNotEmpty) m.subcategoria
                          ].join(' › '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: t.tinta.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${tapado ? '' : (esIngreso ? '+' : '')}'
              '${plataQuiza(m.importe, moneda: m.moneda, tapado: tapado)}',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: esIngreso ? t.bueno : t.tinta,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
