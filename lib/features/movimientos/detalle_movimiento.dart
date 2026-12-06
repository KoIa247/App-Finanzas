import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../data/repos/repositorio.dart';
import '../../domain/catalogo.dart';
import '../../domain/enums.dart';
import '../../domain/equilibrio.dart';
import '../../domain/movimiento.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/comunes.dart';
import '../../widgets/piezas.dart';
import 'editor_movimiento.dart';

/// El detalle de un movimiento, como en el v44: cuanto, donde y cuando
/// arriba; su categoria, su medio de pago y su pilar en el medio; de donde
/// vino y si ya esta verificado abajo. Editar abre el editor de siempre.
Future<void> abrirDetalleMovimiento(
  BuildContext context,
  WidgetRef ref,
  Movimiento m,
) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
        child: _Detalle(m),
      ),
    );

/// La categoria del catalogo de un movimiento: la de su subcategoria y, si
/// no hay, la primera de su categoria.
Categoria? categoriaDe(List<Categoria> cats, Movimiento m) {
  for (final c in cats) {
    if (c.categoria == m.categoria && c.subcategoria == m.subcategoria) {
      return c;
    }
  }
  for (final c in cats) {
    if (c.categoria == m.categoria) return c;
  }
  return null;
}

/// El nombre de un tipo de movimiento en el idioma de la app.
String nombreTipoMovimiento(L10n l, TipoMovimiento t) => switch (t) {
      TipoMovimiento.gasto => l.tmGasto,
      TipoMovimiento.ingreso => l.tmIngreso,
      TipoMovimiento.transferencia => l.tmTransferencia,
      TipoMovimiento.pagoTarjeta => l.tmPagoTarjeta,
      TipoMovimiento.devolucion => l.tmDevolucion,
      TipoMovimiento.retiroEfectivo => l.tmRetiroEfectivo,
      TipoMovimiento.aporteInversion => l.tmAporteInversion,
      TipoMovimiento.retiroInversion => l.tmRetiroInversion,
      TipoMovimiento.comision => l.tmComision,
    };

/// El motivo de revision en el idioma de la app. Se guarda como texto fijo
/// (ver [MotivoRevision]) y, si hay varios, unidos con « · ».
String motivoL(L10n l, String motivo) {
  if (motivo.isEmpty) return l.motRevisaDatos;
  String uno(String x) {
    if (x == MotivoRevision.confirmarTransferencia) return l.motTransferencia;
    if (x == MotivoRevision.sinCategoria) return l.motSinCategoria;
    if (x == MotivoRevision.vincularDevolucion) return l.motDevolucion;
    if (x.startsWith(MotivoRevision.sinCuenta)) {
      final resto = x.substring(MotivoRevision.sinCuenta.length).trim();
      return resto.isEmpty ? l.motSinCuenta : l.motSinCuentaDe(resto);
    }
    if (x.startsWith(MotivoRevision.entradaAjena)) {
      return l.motEntradaAjena(
          x.substring(MotivoRevision.entradaAjena.length).trim());
    }
    if (x.startsWith(MotivoRevision.salidaAjena)) {
      return l.motSalidaAjena(
          x.substring(MotivoRevision.salidaAjena.length).trim());
    }
    return x;
  }

  return motivo.split(' · ').map(uno).join(' · ');
}

class _Detalle extends ConsumerWidget {
  const _Detalle(this.m);

  final Movimiento m;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    final tenue = t.tinta.withValues(alpha: 0.64);
    final cats = ref.watch(categoriasProvider).valueOrNull ?? const [];
    final cuentas = ref.watch(cuentasProvider).valueOrNull ?? const [];
    final config = ref.watch(configProvider).valueOrNull ?? const {};
    final cat = categoriaDe(cats, m);
    final cuenta = cuentas.where((c) => c.id == m.cuentaId).firstOrNull;
    final destino = cuentas.where((c) => c.id == m.cuentaDestinoId).firstOrNull;

    final esIngreso =
        m.tipo == TipoMovimiento.ingreso || m.tipo == TipoMovimiento.devolucion;
    final esNeutro = m.tipo.esNeutro;
    final signo = tapado || esNeutro ? '' : (esIngreso ? '+' : '−');
    final correo = m.fuente == Fuente.email;
    final esGasto = !esNeutro && !esIngreso;
    final pilar = esGasto
        ? ReglasPilar.desdeConfig(config[Repositorio.clavePilares])
            .de(m.categoria, m.subcategoria)
        : null;

    // Si su comercio ya figura entre las suscripciones, sea porque se detecto
    // o porque alguien lo marco.
    final esSuscripcion = esGasto &&
        (ref.watch(suscripcionesProvider).valueOrNull ?? const [])
            .any((s) => mismoComercio(s.comercio, m.comercio));

    final medio = [
      if (cuenta != null) cuenta.nombre else if (m.banco.isNotEmpty) m.banco,
      if (cuenta != null && cuenta.ultimos4.isNotEmpty)
        '····${cuenta.ultimos4}',
      if (cuenta == null && m.medioPago.isNotEmpty)
        MedioPago.etiqueta(m.medioPago),
    ].join(' ');

    Widget fila(String a, Widget b, {VoidCallback? alTocar}) => InkWell(
          onTap: alTocar,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Text(a, style: TextStyle(fontSize: 13, color: tenue)),
                const SizedBox(width: 12),
                Expanded(
                  child: Align(alignment: Alignment.centerRight, child: b),
                ),
                if (alTocar != null) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right_rounded,
                      size: 16, color: t.tinta.withValues(alpha: 0.36)),
                ],
              ],
            ),
          ),
        );

    Widget valor(String s, {Color? color}) => Text(
          s,
          textAlign: TextAlign.right,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: color ?? t.tinta,
          ),
        );

    Widget tarjeta(List<Widget> hijos) => Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: t.superficie2.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(children: [
            for (final (i, h) in hijos.indexed) ...[
              if (i > 0)
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  color: t.tinta.withValues(alpha: 0.07),
                ),
              h,
            ],
          ]),
        );

    void editar() {
      Navigator.pop(context);
      abrirEditorMovimiento(context, ref, m);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.actDetalle,
          style: TextStyle(
            fontFamily: fuenteTitular,
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: t.tinta,
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: InsigniaCategoria(
            color: Tokens.desdeHex(cat?.color ?? '#94A3B8'),
            icono: cat?.icono ?? '',
            tamano: 54,
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            '$signo${plataQuiza(m.importe, moneda: m.moneda, tapado: tapado)}',
            style: TextStyle(
              fontFamily: fuenteTitular,
              fontWeight: FontWeight.w700,
              fontSize: 32,
              letterSpacing: -0.6,
              color: esIngreso ? t.bueno : t.tinta,
            ),
          ),
        ),
        if (m.moneda != 'PEN' && m.importePen > 0)
          Center(
            child: Text(
              '≈ ${plataQuiza(m.importePen, tapado: tapado)}',
              style: TextStyle(fontSize: 12, color: tenue),
            ),
          ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            m.comercio.isEmpty ? l.actSinIdentificar : m.comercio,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: t.tinta,
            ),
          ),
        ),
        Center(
          child: Text(
            [
              fechaLargaL(context, m.fecha),
              if (m.hora.isNotEmpty) m.hora,
            ].join(' · '),
            style: TextStyle(fontSize: 12, color: tenue),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            ChipEstado(correo ? l.actDelCorreo : l.actAMano, TonoChip.neutro),
            ChipEstado(nombreTipoMovimiento(l, m.tipo), TonoChip.neutro),
            if (m.necesitaRevision) ChipEstado(l.actPorRevisar, TonoChip.urge),
          ],
        ),
        const SizedBox(height: 18),
        tarjeta([
          if (!esNeutro) ...[
            fila(
              l.actCategoria,
              valor(m.categoria.isEmpty ? l.actSinCategoria : m.categoria,
                  color: m.categoria.isEmpty ? t.aviso : null),
              alTocar: editar,
            ),
            fila(
              l.actSubcategoria,
              valor(m.subcategoria.isEmpty ? '—' : m.subcategoria),
              alTocar: editar,
            ),
          ],
          fila(l.actMedioPago, valor(medio.isEmpty ? '—' : medio)),
          if (destino != null) fila(l.actHacia, valor(destino.nombre)),
          if (pilar != null)
            fila(
              l.actEnTuEquilibrio,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colorPilar(pilar),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  valor(nombrePilar(l, pilar)),
                ],
              ),
            ),
        ]),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            l.actRelaciones.toUpperCase(),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: tenue,
            ),
          ),
        ),
        tarjeta([
          fila(
            l.actVerificacion,
            valor(
              m.necesitaRevision ? l.actPorRevisar : l.actVerificado,
              color: m.necesitaRevision ? t.aviso : t.bueno,
            ),
          ),
          fila(
            l.actOrigen,
            valor(correo
                ? (m.banco.isEmpty
                    ? l.actOrigenCorreo
                    : l.actOrigenCorreoDe(m.banco))
                : l.actOrigenManual),
          ),
          if (m.nroOperacion.isNotEmpty)
            fila(l.actOperacion, valor(m.nroOperacion)),
          if (m.recurrente) fila(l.actRecurrente, valor(l.actSi)),
          if (esGasto && m.comercio.trim().isNotEmpty)
            fila(
              l.actEsSuscripcion,
              Switch(
                value: esSuscripcion,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onChanged: (v) async {
                  await ref
                      .read(repositorioProvider)
                      .marcarSuscripcion(m.comercio, esta: v);
                  ref.read(revisionProvider.notifier).refrescar();
                },
              ),
            ),
        ]),
        if (m.notas.isNotEmpty || m.motivoRevision.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: m.necesitaRevision
                  ? const Color(0x2EE08B5B)
                  : t.superficie2.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.notas.isNotEmpty ? l.actNota : l.actPorQueRevisar,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: m.necesitaRevision ? t.aviso : tenue,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  m.notas.isNotEmpty ? m.notas : motivoL(l, m.motivoRevision),
                  style: TextStyle(fontSize: 13, color: t.tinta, height: 1.45),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        FilledButton(onPressed: editar, child: Text(l.actEditar)),
      ],
    );
  }
}

bool mismoComercio(String a, String b) =>
    a.trim().toUpperCase() == b.trim().toUpperCase();
