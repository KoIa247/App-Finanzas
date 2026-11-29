import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../data/repos/vistas.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/animaciones.dart';
import '../../widgets/async.dart';
import '../../widgets/piezas.dart';

enum _Corte { meses, anios }

/// El historial de Plan: solo meses cerrados, nada que cambie el plan de
/// este mes.
class PlanHistorial extends ConsumerStatefulWidget {
  const PlanHistorial({super.key});

  @override
  ConsumerState<PlanHistorial> createState() => _Estado();
}

class _Estado extends ConsumerState<PlanHistorial> {
  _Corte _corte = _Corte.meses;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final datos = ref.watch(historialProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 110),
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: t.tinta.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(radioPastilla),
              ),
              child: Text(
                l.histChip.toUpperCase(),
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: t.tinta.withValues(alpha: 0.7),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l.histChipTexto,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.4,
                  color: t.tinta.withValues(alpha: 0.66),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: 190,
          child: Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 190,
              child: Segmentado<_Corte>(
                valor: _corte,
                opciones: {
                  _Corte.meses: l.hist12Meses,
                  _Corte.anios: l.histPorAnio,
                },
                alCambiar: (c) => setState(() => _corte = c),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        datos.vista(
          (d) => d.vacio
              ? _Tarjeta(
                  child: Text(l.histVacio,
                      style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: t.tinta.withValues(alpha: 0.7))),
                )
              : _corte == _Corte.meses
                  ? _DoceMeses(d)
                  : _PorAnio(d),
          alReintentar: () => ref.invalidate(historialProvider),
          altoCarga: 300,
        ),
      ],
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
        decoration: BoxDecoration(
          color: color ?? context.tokens.superficie,
          borderRadius: BorderRadius.circular(28),
        ),
        child: child,
      );
}

TextStyle _rotulo(BuildContext c) => TextStyle(
      fontSize: 10.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.1,
      color: c.tokens.tinta.withValues(alpha: 0.62),
    );

TextStyle _tenue(BuildContext c, [double size = 11.5]) => TextStyle(
      fontSize: size,
      height: 1.4,
      color: c.tokens.tinta.withValues(alpha: 0.66),
    );

TextStyle _cifra(BuildContext c, double size, [Color? color]) => TextStyle(
      fontFamily: fuenteTitular,
      fontWeight: FontWeight.w700,
      fontSize: size,
      letterSpacing: -0.4,
      color: color ?? c.tokens.tinta,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

String _mesCorto(BuildContext c, String periodo, {bool anio = false}) {
  final d = DateTime(
      int.parse(periodo.substring(0, 4)), int.parse(periodo.substring(5, 7)));
  final idioma = Localizations.localeOf(c).languageCode;
  final m = DateFormat.MMM(idioma).format(d).replaceAll('.', '');
  if (!anio) return m.toLowerCase();
  return '${m[0].toUpperCase()}${m.substring(1)} ${periodo.substring(2, 4)}';
}

class _DoceMeses extends ConsumerWidget {
  const _DoceMeses(this.d);

  final DatosHistorial d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);
    final n = d.ultimos.length;
    final mejor = d.mejor!;
    final ajustado = d.masAjustado!;

    Widget mini(String a, String b, String c, Color color) => Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: t.superficie.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a, style: _tenue(context, 11)),
                const SizedBox(height: 4),
                Text(b,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: t.tinta)),
                Text(c, style: _cifra(context, 13, color)),
              ],
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.histDoceMeses,
                  style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w600,
                      fontSize: 17,
                      color: t.tinta)),
              const SizedBox(height: 4),
              Text(
                d.moneda == 'USD'
                    ? l.histDoceMesesTextoUsd
                    : l.histDoceMesesTextoPen,
                style: _tenue(context),
              ),
              const SizedBox(height: 18),
              _Barras(d.ultimos),
              const SizedBox(height: 14),
              Divider(color: t.tinta.withValues(alpha: 0.08), height: 1),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Punto(Tokens.pilarBase, l.histEntro),
                  const SizedBox(width: 18),
                  _Punto(Tokens.pilarDisfrute, l.histSalio),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Promedio(
                    l.histEntroAlMes, p(d.entroMedio), l.histPromedio(n),
                    color: t.bueno),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Promedio(
                    l.histSalioAlMes, p(d.salioMedio), l.histPromedio(n)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Tarjeta(
          color: Tokens.pilarBase.withValues(alpha: 0.16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                (d.quedoMedio >= 0 ? l.histGuardaste : l.histTeFalto)
                    .toUpperCase(),
                style: _rotulo(context).copyWith(color: t.bueno),
              ),
              const SizedBox(height: 6),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 8,
                children: [
                  Text(p(d.quedoMedio.abs()), style: _cifra(context, 30)),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      l.histDeLoQueEntro((d.tasaMedia * 100).round()),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: t.bueno,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  mini(
                      l.histMejorMes,
                      _mesCorto(context, mejor.periodo, anio: true),
                      p(mejor.quedo),
                      t.bueno),
                  const SizedBox(width: 10),
                  mini(
                      l.histMasAjustado,
                      _mesCorto(context, ajustado.periodo, anio: true),
                      p(ajustado.quedo),
                      t.aviso),
                ],
              ),
            ],
          ),
        ),
        if (d.atipicos.isNotEmpty) ...[
          const SizedBox(height: 12),
          _Tarjeta(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.histAtipicos,
                    style: TextStyle(
                        fontFamily: fuenteTitular,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: t.tinta)),
                const SizedBox(height: 4),
                Text(l.histAtipicosTexto, style: _tenue(context)),
                const SizedBox(height: 8),
                for (final (i, m) in d.atipicos.indexed) ...[
                  if (i > 0)
                    Divider(color: t.tinta.withValues(alpha: 0.08), height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 62,
                          child: Text(
                            _mesCorto(context, m.periodo, anio: true),
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: t.tinta),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_motivo(l, m), style: _tenue(context, 12.5)),
                              Text(
                                l.histEntroMas,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: t.bueno),
                              ),
                            ],
                          ),
                        ),
                        Text(p(m.entro), style: _cifra(context, 14)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// Los dos ingresos mas grandes del mes, que son los que lo sacaron de la
  /// curva: "Gratificacion y CTS".
  String _motivo(L10n l, MesHistorial m) {
    // El sueldo de siempre no es lo que saco al mes de la curva: se nombra
    // lo extra, salvo que no haya otra cosa.
    const deSiempre = {'Sueldo', 'Quincena'};
    final todos = m.ingresosPorTipo.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final extra = todos.where((e) => !deSiempre.contains(e.key)).toList();
    final tipos = extra.isEmpty ? todos : extra;
    final nombres = tipos.take(2).map((e) => e.key).toList();
    if (nombres.length < 2) return nombres.firstOrNull ?? l.histIngresos;
    return l.histYTambien(nombres[0], nombres[1]);
  }
}

class _Promedio extends StatelessWidget {
  const _Promedio(this.etiqueta, this.valor, this.nota, {this.color});

  final String etiqueta;
  final String valor;
  final String nota;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        decoration: BoxDecoration(
          color: context.tokens.superficie,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(etiqueta.toUpperCase(), style: _rotulo(context)),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(valor, style: _cifra(context, 21, color)),
            ),
            const SizedBox(height: 4),
            Text(nota, style: _tenue(context, 11)),
          ],
        ),
      );
}

class _Punto extends StatelessWidget {
  const _Punto(this.color, this.texto);

  final Color color;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(texto, style: _tenue(context, 12)),
        ],
      );
}

/// Las barras pareadas de cada mes: lo que entro y lo que salio.
class _Barras extends StatelessWidget {
  const _Barras(this.meses);

  final List<MesHistorial> meses;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tope =
        meses.fold(1.0, (a, m) => math.max(a, math.max(m.entro, m.salio)));
    const alto = 128.0;
    return SizedBox(
      height: alto + 22,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, m) in meses.indexed)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final (v, c) in [
                        (m.entro, Tokens.pilarBase),
                        (m.salio, Tokens.pilarDisfrute),
                      ])
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: v / tope),
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 600),
                            curve: curvaLeep,
                            builder: (_, f, __) => Container(
                              width: 8,
                              height: math.max(2, alto * f),
                              decoration: BoxDecoration(
                                color: c,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(3)),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _mesCorto(context, m.periodo),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: i == meses.length - 1
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: t.tinta.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PorAnio extends ConsumerWidget {
  const _PorAnio(this.d);

  final DatosHistorial d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);
    final tope =
        d.anios.fold(1.0, (a, x) => math.max(a, math.max(x.entro, x.salio)));
    final ultimo = d.anios.last;

    Widget barra(String etiqueta, double v, Color c) => Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(etiqueta, style: _tenue(context, 12))),
                  Text(p(v), style: _cifra(context, 13.5)),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(radioPastilla),
                child: Container(
                  height: 8,
                  color: t.tinta.withValues(alpha: 0.08),
                  child: CrecerX(
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: (v / tope).clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: c,
                          borderRadius: BorderRadius.circular(radioPastilla),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, a) in d.anios.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          _Tarjeta(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('${a.anio}', style: _cifra(context, 26)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        a.meses >= 12
                            ? l.histAnioCompleto
                            : l.histMesesCorridos(a.meses),
                        style: _tenue(context, 12),
                      ),
                    ),
                    ChipEstado(
                      l.histGuardado((a.tasa * 100).round()),
                      TonoChip.neutro,
                    ),
                  ],
                ),
                barra(l.histEntro, a.entro, Tokens.pilarBase),
                barra(l.histSalio, a.salio, Tokens.pilarDisfrute),
                Divider(color: t.tinta.withValues(alpha: 0.08), height: 28),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.histQuedo, style: _tenue(context, 11.5)),
                          Text(p(a.quedo),
                              style: _cifra(
                                  context, 18, a.quedo < 0 ? t.critico : null)),
                        ],
                      ),
                    ),
                    Text(
                      i == 0
                          ? l.histPrimerAnio
                          : l.histPuntos(_puntos(a, d.anios[i - 1])),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: i == 0
                            ? t.tinta.withValues(alpha: 0.7)
                            : _puntos(a, d.anios[i - 1]).startsWith('−')
                                ? t.critico
                                : t.bueno,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (ultimo.meses < 12) ...[
          const SizedBox(height: 12),
          _Tarjeta(
            child: Text(
              l.histNotaParcial(ultimo.anio, ultimo.meses),
              style: _tenue(context, 12.5),
            ),
          ),
        ],
      ],
    );
  }

  String _puntos(AnioHistorial a, AnioHistorial antes) {
    final v = ((a.tasa - antes.tasa) * 100).round();
    return v >= 0 ? '+$v' : '−${-v}';
  }
}
