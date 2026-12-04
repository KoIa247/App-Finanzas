import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas.dart';
import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../domain/deseo.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/marca.dart';
import '../../widgets/piezas.dart';
import 'hojas_deseo.dart';
import 'plan_deseos.dart';

/// La ficha de un deseo: su precio, el seguimiento y el plan de compra.
class PantallaDeseo extends ConsumerStatefulWidget {
  const PantallaDeseo(this.id, {super.key});

  final String id;

  @override
  ConsumerState<PantallaDeseo> createState() => _Estado();
}

class _Estado extends ConsumerState<PantallaDeseo> {
  bool _historial = false;
  bool _marcado = false;

  /// Abrir la ficha da por vista su novedad.
  void _marcarVisto(Deseo d) {
    if (_marcado || !d.hayNovedad) return;
    _marcado = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await ref
            .read(repositorioProvider)
            .marcarDeseosVistos({d.id: d.firmaNovedad});
        ref.read(revisionProvider.notifier).refrescar();
      } catch (_) {}
    });
  }

  Future<void> _guardar(Deseo d) async {
    await ref.read(repositorioProvider).guardarDeseo(d);
    ref.read(revisionProvider.notifier).refrescar();
  }

  Future<void> _borrar(Deseo d) async {
    final l = L10n.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.desBorrarTitulo),
        content: Text(d.comprado ? l.desBorrarComprado : l.desBorrarTexto),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false), child: Text(l.cerrar)),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(l.desBorrar)),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(repositorioProvider).borrarDeseo(d.id);
    ref.read(revisionProvider.notifier).refrescar();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final datos = ref.watch(deseosProvider).valueOrNull;
    final d = datos?.deseos.where((x) => x.id == widget.id).firstOrNull;
    final tapado = ref.watch(privacidadProvider);

    if (d == null) {
      return Scaffold(
        appBar: AppBar(),
        body: datos == null
            ? const Center(child: RanaCargando(tamanio: 30))
            : Center(child: Text(l.desNoExiste)),
      );
    }
    _marcarVisto(d);
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);
    final ultimo = d.ultimo;
    final tenue = t.tinta.withValues(alpha: 0.66);

    Widget tarjeta(Widget hijo) => Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            color: t.superficie,
            borderRadius: BorderRadius.circular(24),
          ),
          child: hijo,
        );

    Widget fila(String a, String b) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              Expanded(
                  child: Text(a, style: TextStyle(fontSize: 13, color: tenue))),
              Flexible(
                child: Text(
                  b,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: t.tinta,
                  ),
                ),
              ),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          d.tienda.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: tenue,
          ),
        ),
        actions: [
          IconButton(
            tooltip: l.desEditar,
            onPressed: () =>
                abrirFormDeseo(context, previo: d, moneda: d.moneda),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: l.desBorrar,
            onPressed: () => _borrar(d),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 40),
        children: [
          FotoDeseo(d, radio: 28),
          const SizedBox(height: 16),
          Text(
            d.nombre,
            style: TextStyle(
              fontFamily: fuenteTitular,
              fontWeight: FontWeight.w600,
              fontSize: 21,
              height: 1.25,
              color: t.tinta,
            ),
          ),
          if (d.marca.isNotEmpty || d.variante.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                [d.marca, d.variante].where((x) => x.isNotEmpty).join(' · '),
                style: TextStyle(fontSize: 13, color: tenue),
              ),
            ),
          if (d.url.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: t.bueno,
                  padding: EdgeInsets.zero,
                ),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: d.url));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l.desEnlaceCopiado)));
                },
                icon: const Icon(Icons.copy_rounded, size: 14),
                label: Text(Uri.tryParse(d.url)?.host ?? d.url),
              ),
            ),
          if (d.comprado)
            tarjeta(Row(
              children: [
                Icon(Icons.check_circle_rounded, color: t.bueno),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.desCompradoDetalle(
                      p(d.compradoMonto ?? 0),
                      fechaCortaL(context, d.compradoFecha),
                    ),
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: t.tinta),
                  ),
                ),
              ],
            )),
          // El precio.
          tarjeta(Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.desUltimoPrecio.toUpperCase(),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: tenue,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ultimo == null ? l.desSinPrecio : p(ultimo.precio),
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w700,
                  fontSize: 28,
                  letterSpacing: -0.6,
                  color: t.tinta,
                ),
              ),
              if (ultimo != null)
                Text(
                  [
                    l.desRegistradoPorTi(_hace(l, ultimo.fecha)),
                    switch (ultimo.disponibilidad) {
                      Disponibilidad.disponible => l.desDisponible,
                      Disponibilidad.agotado => l.desAgotado,
                      Disponibilidad.sinDato => '',
                    },
                  ].where((x) => x.isNotEmpty).join(' · '),
                  style: TextStyle(fontSize: 12, color: tenue),
                ),
              if (d.precios.length > 1 || d.objetivo != null) ...[
                Divider(color: t.tinta.withValues(alpha: 0.08), height: 26),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (d.primero != null)
                      Expanded(
                        child: _Mini(
                          l.desAlGuardarlo,
                          p(d.primero!.precio),
                          fechaCortaL(context, d.primero!.fecha),
                        ),
                      ),
                    if (d.objetivo != null)
                      Expanded(
                        child: _Mini(
                          l.desTuObjetivo,
                          p(d.objetivo!),
                          ultimo != null && ultimo.precio > d.objetivo!
                              ? l.desFaltan(p(ultimo.precio - d.objetivo!))
                              : l.desLlegaste,
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () => abrirRegistrarPrecio(context, d),
                    child: Text(l.desRegistrarPrecio),
                  ),
                  if (d.precios.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(() => _historial = !_historial),
                      style: TextButton.styleFrom(foregroundColor: t.bueno),
                      child: Text(l.desHistorialPrecios(d.precios.length)),
                    ),
                ],
              ),
              if (_historial)
                for (final x in d.precios.reversed)
                  Row(
                    children: [
                      Expanded(
                        child: Text(fechaCortaL(context, x.fecha),
                            style: TextStyle(fontSize: 12.5, color: tenue)),
                      ),
                      Text(p(x.precio),
                          style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: x == d.minimo ? t.bueno : t.tinta)),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.close_rounded, size: 16, color: tenue),
                        onPressed: () async {
                          await ref
                              .read(repositorioProvider)
                              .borrarPrecio(x.id);
                          ref.read(revisionProvider.notifier).refrescar();
                        },
                      ),
                    ],
                  ),
            ],
          )),
          // Atento al precio.
          if (!d.comprado || d.seguir)
            tarjeta(Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.desAtento,
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: t.tinta)),
                          Text(l.desAtentoSub,
                              style: TextStyle(fontSize: 11.5, color: tenue)),
                        ],
                      ),
                    ),
                    Switch(
                      value: d.seguir,
                      onChanged: (v) => _guardar(d.copyWith(seguir: v)),
                    ),
                  ],
                ),
                if (d.seguir) ...[
                  const SizedBox(height: 10),
                  Segmentado<AvisoPrecio>(
                    valor: d.aviso,
                    opciones: {
                      AvisoPrecio.baja: l.desAvisoBaja,
                      AvisoPrecio.objetivo: l.desAvisoObjetivo,
                    },
                    alCambiar: (v) => _guardar(d.copyWith(aviso: v)),
                  ),
                  if (d.objetivo == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(l.desSinObjetivo,
                          style: TextStyle(fontSize: 11.5, color: tenue)),
                    ),
                ],
              ],
            )),
          // Plan de compra.
          if (!d.comprado)
            tarjeta(Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(l.desPlanCompra,
                          style: TextStyle(
                              fontFamily: fuenteTitular,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: t.tinta)),
                    ),
                    TextButton(
                      onPressed: () => abrirPlanCompra(context, d),
                      style: TextButton.styleFrom(foregroundColor: t.bueno),
                      child:
                          Text(d.planificado ? l.planEditar : l.desPlanificar),
                    ),
                  ],
                ),
                if (d.planificado) ...[
                  fila(l.desCuando, fechaCortaL(context, d.planFecha)),
                  if (d.planMax != null) fila(l.desHasta, p(d.planMax!)),
                  fila(
                    l.desComo,
                    switch (d.planMedio) {
                      MedioCompra.contado => l.desContado,
                      MedioCompra.tarjeta => l.desTarjeta,
                      MedioCompra.sinDecidir => l.desAunNoSe,
                    },
                  ),
                  fila(l.desAsignacion,
                      d.planCategoria.isEmpty ? 'Compras' : d.planCategoria),
                ] else
                  Text(l.desSinPlan,
                      style: TextStyle(fontSize: 12.5, color: tenue)),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => abrirImpacto(context, d),
                  icon: const Icon(Icons.insights_rounded, size: 18),
                  label: Text(l.desVerImpacto),
                ),
              ],
            )),
          if (!d.comprado) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => abrirCompra(context, d),
              icon: const Icon(Icons.check_rounded, size: 18),
              label: Text(l.desYaLoCompre),
            ),
          ],
          const SizedBox(height: 14),
          Text(l.desNadaMueve,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: tenue)),
        ],
      ),
    );
  }

  String _hace(L10n l, String fecha) {
    final n = diasEntre(fecha, hoyLima());
    return n == 0 ? l.cuandoHoy : l.desHaceDias(n);
  }
}

class _Mini extends StatelessWidget {
  const _Mini(this.a, this.b, this.c);

  final String a, b, c;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tenue = t.tinta.withValues(alpha: 0.66);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(a, style: TextStyle(fontSize: 11, color: tenue)),
        Text(b,
            style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: t.tinta)),
        Text(c, style: TextStyle(fontSize: 11, color: tenue)),
      ],
    );
  }
}
