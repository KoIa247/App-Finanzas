import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../domain/deseo.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/async.dart';
import '../../widgets/nenufar.dart';
import '../plan/pantalla_plan.dart';
import 'hojas_deseo.dart';
import 'pantalla_deseo.dart';

enum _Filtro { activos, planificados, comprados }

/// La lista de deseos: lo que quieres comprar, sus precios y su plan.
class PlanDeseos extends ConsumerStatefulWidget {
  const PlanDeseos({super.key});

  @override
  ConsumerState<PlanDeseos> createState() => _Estado();
}

class _Estado extends ConsumerState<PlanDeseos> {
  final _pegado = TextEditingController();
  _Filtro _filtro = _Filtro.activos;

  @override
  void dispose() {
    _pegado.dispose();
    super.dispose();
  }

  /// Lo pegado puede ser un enlace, un texto compartido con precio, o los
  /// dos. Se lee lo que se pueda y el resto lo completa el usuario.
  void _anadir() {
    final l = L10n.of(context);
    final texto = _pegado.text.trim();
    final enlace = leerEnlace(texto);
    final precio = leerPrecio(texto);
    if (texto.isNotEmpty && enlace == null && precio == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.desNoSeLeyo)));
    }
    _pegado.clear();
    abrirFormDeseo(
      context,
      enlace: enlace,
      precio: precio,
      moneda: ref.read(monedaProvider),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final datos = ref.watch(deseosProvider);
    final tapado = ref.watch(privacidadProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 110),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () =>
                ref.read(vistaPlanProvider.notifier).ir(VistaPlan.mes),
            style: TextButton.styleFrom(
              foregroundColor: t.bueno,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              textStyle: const TextStyle(
                fontFamily: fuenteTexto,
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
            ),
            icon: const Icon(Icons.chevron_left_rounded, size: 18),
            label: Text(l.navPlan),
          ),
        ),
        Text(
          l.desTitulo,
          style: TextStyle(
            fontFamily: fuenteTitular,
            fontWeight: FontWeight.w600,
            fontSize: 24,
            letterSpacing: -0.5,
            color: t.tinta,
          ),
        ),
        datos.vista(
          (d) {
            final porMoneda = <String, double>{};
            for (final x in d.activos) {
              final v = x.precioEstimado;
              if (v != null) {
                porMoneda[x.moneda] = (porMoneda[x.moneda] ?? 0) + v;
              }
            }
            final libro = ref.watch(monedaProvider);
            final otras = d.activos.where((x) => x.moneda != libro).length;
            final lista = switch (_filtro) {
              _Filtro.activos => d.activos,
              _Filtro.planificados => d.planificados,
              _Filtro.comprados => d.comprados,
            };
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 4),
                Text(
                  [
                    l.desResumenProductos(d.activos.length),
                    if ((porMoneda[libro] ?? 0) > 0)
                      l.desResumenTotal(plataQuiza(porMoneda[libro]!,
                          moneda: libro, tapado: tapado)),
                    if (otras > 0) l.desResumenOtras(otras),
                  ].join(' · '),
                  style: TextStyle(
                    fontSize: 12,
                    color: t.tinta.withValues(alpha: 0.66),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                  decoration: BoxDecoration(
                    color: t.superficie,
                    borderRadius: BorderRadius.circular(radioPastilla),
                    border: Border.all(color: t.tinta.withValues(alpha: 0.08)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.link_rounded,
                          size: 18, color: t.tinta.withValues(alpha: 0.5)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _pegado,
                          onSubmitted: (_) => _anadir(),
                          decoration: InputDecoration(
                            hintText: l.desPegaHint,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                      FilledButton(
                          onPressed: _anadir, child: Text(l.desAnadir)),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => abrirFormDeseo(context,
                        moneda: ref.read(monedaProvider)),
                    style: TextButton.styleFrom(foregroundColor: t.tinta),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l.desAnadirMano),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final (f, txt, n) in [
                      (_Filtro.activos, l.desEnTuLista, d.activos.length),
                      (
                        _Filtro.planificados,
                        l.desPlanificados,
                        d.planificados.length
                      ),
                      if (d.comprados.isNotEmpty)
                        (_Filtro.comprados, l.desComprados, d.comprados.length),
                    ])
                      ChoiceChip(
                        label: Text('$txt  $n'),
                        selected: _filtro == f,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _filtro = f),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                if (lista.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: t.superficie,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      _filtro == _Filtro.activos
                          ? l.desVacio
                          : l.desVacioFiltro,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: t.tinta.withValues(alpha: 0.7),
                      ),
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (_, c) {
                      final ancho = (c.maxWidth - 12) / 2;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 16,
                        children: [
                          for (final x in lista)
                            SizedBox(
                              width: ancho,
                              child: TarjetaDeseo(
                                x,
                                novedad: d.novedades.contains(x),
                                alTocar: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => PantallaDeseo(x.id),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 14, color: t.tinta.withValues(alpha: 0.55)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l.desPie,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: t.tinta.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
          alReintentar: () => ref.invalidate(deseosProvider),
          altoCarga: 300,
        ),
      ],
    );
  }
}

/// El nenufar con la inicial: la foto de un deseo que no tiene foto.
class FotoDeseo extends StatelessWidget {
  const FotoDeseo(this.d, {super.key, this.radio = 22});

  final Deseo d;
  final double radio;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final hoja = oscuro ? const Color(0xFF2D3A2F) : const Color(0xFFDDE5D3);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radio),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          color: t.superficie2.withValues(alpha: 0.6),
          child: LayoutBuilder(
            builder: (_, c) => Stack(
              alignment: Alignment.center,
              children: [
                Nenufar(
                  color: hoja,
                  tamanio: c.maxWidth * 0.82,
                  angulo: -1.1,
                  hendidura: 0.55,
                ),
                Text(
                  d.inicial,
                  style: TextStyle(
                    fontFamily: fuenteTitular,
                    fontWeight: FontWeight.w600,
                    fontSize: c.maxWidth * 0.22,
                    color: t.tinta.withValues(alpha: 0.35),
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

class TarjetaDeseo extends ConsumerWidget {
  const TarjetaDeseo(
    this.d, {
    super.key,
    required this.alTocar,
    this.novedad = false,
  });

  final Deseo d;
  final VoidCallback alTocar;
  final bool novedad;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    final precio = d.ultimo?.precio;
    final etiqueta = d.agotado
        ? (l.desAgotado, t.aviso)
        : d.baja >= 0.03
            ? (l.desBajo((d.baja * 100).round()), t.bueno)
            : null;
    final pie = d.comprado
        ? l.desCompradoEl(fechaCortaL(context, d.compradoFecha))
        : d.planificado
            ? l.desPlanificadoEl(fechaCortaL(context, d.planFecha))
            : d.objetivo != null
                ? l.desObjetivoCorto(
                    plataQuiza(d.objetivo!, moneda: d.moneda, tapado: tapado))
                : '';

    return GestureDetector(
      onTap: alTocar,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              FotoDeseo(d),
              if (etiqueta != null)
                Positioned(
                  left: 10,
                  top: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: t.superficie,
                      borderRadius: BorderRadius.circular(radioPastilla),
                    ),
                    child: Text(
                      etiqueta.$1,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: etiqueta.$2,
                      ),
                    ),
                  ),
                ),
              if (novedad)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Tokens.menta,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (d.tienda.isNotEmpty)
            Text(
              d.tienda.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: t.tinta.withValues(alpha: 0.6),
              ),
            ),
          const SizedBox(height: 2),
          Text(
            d.nombre,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              height: 1.25,
              color: t.tinta,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            precio == null
                ? l.desSinPrecio
                : plataQuiza(precio, moneda: d.moneda, tapado: tapado),
            style: TextStyle(
              fontFamily: fuenteTitular,
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: precio == null ? t.tinta.withValues(alpha: 0.5) : t.tinta,
            ),
          ),
          if (pie.isNotEmpty) ...[
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(
                  d.planificado
                      ? Icons.event_outlined
                      : Icons.notifications_none_rounded,
                  size: 13,
                  color: t.tinta.withValues(alpha: 0.55),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    pie,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: t.tinta.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
