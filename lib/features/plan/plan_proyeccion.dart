import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../data/repos/vistas.dart';
import '../../domain/equilibrio.dart';
import '../../domain/proyeccion.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/async.dart';
import '../../widgets/nenufar.dart';
import '../../widgets/piezas.dart';
import 'pantalla_plan.dart';

/// «Asi cerraras tu mes»: el gasto estimado al cierre, de donde sale y que
/// pasaria si cambias algo.
class PlanProyeccion extends ConsumerStatefulWidget {
  const PlanProyeccion({super.key});

  @override
  ConsumerState<PlanProyeccion> createState() => _Estado();
}

class _Estado extends ConsumerState<PlanProyeccion> {
  /// El escenario vive solo en la pantalla: nunca se guarda.
  Escenario _e = const Escenario();
  bool _como = false;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final datos = ref.watch(proyeccionProvider);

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
            label: Text(l.proyVolver),
          ),
        ),
        const SizedBox(height: 4),
        datos.vista(
          (d) => _Contenido(
            d: d,
            p: d.calcular(_e),
            e: _e,
            como: _como,
            alEscenario: (e) => setState(() => _e = e),
            alComo: () => setState(() => _como = !_como),
          ),
          alReintentar: () => ref.invalidate(proyeccionProvider),
          altoCarga: 320,
        ),
      ],
    );
  }
}

TextStyle _tenue(BuildContext c, [double size = 12]) => TextStyle(
      fontSize: size,
      height: 1.45,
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

TextStyle _titulo(BuildContext c) => TextStyle(
      fontFamily: fuenteTitular,
      fontWeight: FontWeight.w600,
      fontSize: 17,
      letterSpacing: -0.3,
      color: c.tokens.tinta,
    );

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        decoration: BoxDecoration(
          color: context.tokens.superficie,
          borderRadius: BorderRadius.circular(26),
        ),
        child: child,
      );
}

class _Contenido extends ConsumerWidget {
  const _Contenido({
    required this.d,
    required this.p,
    required this.e,
    required this.como,
    required this.alEscenario,
    required this.alComo,
  });

  final DatosProyeccion d;
  final Proyeccion p;
  final Escenario e;
  final bool como;
  final ValueChanged<Escenario> alEscenario;
  final VoidCallback alComo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    String m(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);
    final mes = nombreMesL(context, d.periodo);
    final conPresupuesto = p.presupuesto > 0;
    final diferencia = p.frentePresupuesto;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Hero(d: d, p: p, m: m, mes: mes),
        const SizedBox(height: 12),
        _Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(l.proyDiaADia, style: _titulo(context))),
                  if (conPresupuesto)
                    Text(l.proyPresupuesto(m(p.presupuesto)),
                        style: _tenue(context, 11.5)),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 150,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _Grafico(
                    p: p,
                    real: t.bueno,
                    proy: Tokens.pilarBase.withValues(alpha: 0.7),
                    guia: t.tinta.withValues(alpha: 0.35),
                    hoy: t.tinta.withValues(alpha: 0.2),
                    exceso: Tokens.pilarExcedido,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  _Leyenda(l.proyRealHoy, t.bueno, punteado: false),
                  _Leyenda(l.proyEstimado, Tokens.pilarBase, punteado: true),
                  if (conPresupuesto)
                    _Leyenda(
                        l.proyPresupuestoCorto, t.tinta.withValues(alpha: 0.5),
                        punteado: true),
                ],
              ),
              if (p.diaExceso != null) ...[
                const SizedBox(height: 10),
                Text(
                  p.excesoYaPaso
                      ? l.proyExcediste(p.diaExceso!, mes)
                      : l.proyExcederias(p.diaExceso!, mes),
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: t.critico,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Cifra(
                  !conPresupuesto
                      ? l.proySinPresupuesto
                      : p.dentroDelPresupuesto
                          ? l.proyQuedaria
                          : l.proyExcederiasCorto,
                  conPresupuesto ? m(diferencia.abs()) : '—',
                  l.proyPresupuestoMenos,
                  color: conPresupuesto && !p.dentroDelPresupuesto
                      ? t.critico
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Cifra(
                  l.proyAhorro,
                  p.ingresos > 0
                      ? '${p.ahorro < 0 ? '−' : ''}${m(p.ahorro.abs())}'
                      : '—',
                  p.ingresos > 0
                      ? (p.aportes > 0
                          ? l.proyAhorroNotaAportes(m(p.ingresos), m(p.aportes))
                          : l.proyAhorroNota(m(p.ingresos)))
                      : l.proySinIngresos,
                  color: p.ahorro < 0 && p.ingresos > 0 ? t.critico : null,
                ),
              ),
            ],
          ),
        ),
        if (d.efectivoAlCierre != null) ...[
          const SizedBox(height: 10),
          _Cifra(l.proyEfectivo, m(d.efectivoAlCierre!), l.proyEfectivoNota),
        ],
        const SizedBox(height: 26),
        Text(l.proyEquilibrioCierre, style: _titulo(context)),
        const SizedBox(height: 12),
        _Tarjeta(
          child: Column(
            children: [
              for (final (i, c) in p.pilares.indexed) ...[
                if (i > 0) const SizedBox(height: 18),
                _PilarCierre(c: c, m: m),
              ],
            ],
          ),
        ),
        const SizedBox(height: 26),
        Text(l.proyQuePasaria, style: _titulo(context)),
        const SizedBox(height: 12),
        _Simulador(d: d, p: p, e: e, alCambiar: alEscenario),
        if (p.excesosPorCategoria.isNotEmpty) ...[
          const SizedBox(height: 26),
          Text(l.proyAtencion, style: _titulo(context)),
          const SizedBox(height: 12),
          _Tarjeta(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final x in (p.excesosPorCategoria.entries.toList()
                      ..sort((a, b) => b.value.compareTo(a.value)))
                    .take(3))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 5),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: t.critico,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.proyPosibleExceso(x.key),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: t.tinta,
                                ),
                              ),
                              Text(l.proyPosibleExcesoTexto(x.key, m(x.value)),
                                  style: _tenue(context)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        _ComoCalculamos(d: d, p: p, m: m, abierto: como, alTocar: alComo),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.d,
    required this.p,
    required this.m,
    required this.mes,
  });

  final DatosProyeccion d;
  final Proyeccion p;
  final String Function(double) m;
  final String mes;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final ink = HeroColores.tinta(context);
    final tenue = HeroColores.tenue(context);
    final escala = math.max(1.0, math.max(p.total, p.presupuesto)) * 1.04;
    final ok = p.dentroDelPresupuesto;

    Widget leyenda(String a, String b, Color c) => Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: c,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child:
                          Text(a, style: TextStyle(fontSize: 11, color: tenue)),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  b,
                  style: TextStyle(
                    fontFamily: fuenteTitular,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
        );

    return FondoHero(
      hojas: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.proyTitulo(mes).toUpperCase(),
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.4,
                color: Tokens.menta,
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                m(p.total),
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w700,
                  fontSize: 34,
                  letterSpacing: -1,
                  color: ink,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              p.rango != null
                  ? l.proyRango(m(p.rango!.$1), m(p.rango!.$2))
                  : p.preliminar
                      ? l.proyPreliminar
                      : l.proySinRango,
              style: TextStyle(fontSize: 12, height: 1.4, color: tenue),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 12,
              child: LayoutBuilder(
                builder: (_, c) {
                  final w = c.maxWidth;
                  double a(double v) => w * math.max(0, v) / escala;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: ink.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(radioPastilla),
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(radioPastilla),
                        child: Row(
                          children: [
                            Container(width: a(p.registrado), color: ink),
                            Container(
                                width: a(p.conocido),
                                color: ink.withValues(alpha: 0.55)),
                            Container(
                                width: a(p.variable),
                                color: ink.withValues(alpha: 0.3)),
                          ],
                        ),
                      ),
                      if (p.presupuesto > 0)
                        Positioned(
                          left: a(p.presupuesto) - 1,
                          top: -4,
                          bottom: -4,
                          child: Container(width: 2, color: ink),
                        ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                leyenda(l.proyRegistrado, m(p.registrado), ink),
                leyenda(l.proyConocidos, m(p.conocido),
                    ink.withValues(alpha: 0.55)),
                leyenda(
                    l.proyEstimado, m(p.variable), ink.withValues(alpha: 0.3)),
              ],
            ),
            if (p.presupuesto > 0) ...[
              Divider(color: ink.withValues(alpha: 0.12), height: 26),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.proyPresupuesto(m(p.presupuesto)),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: ok ? Tokens.menta : const Color(0xFFF2A7B8),
                    borderRadius: BorderRadius.circular(radioPastilla),
                  ),
                  child: Text(
                    p.frentePresupuesto.abs() < 0.5
                        ? l.proyEnLinea
                        : ok
                            ? l.proyDebajo(m(p.frentePresupuesto))
                            : l.proyEncima(m(-p.frentePresupuesto)),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: ok
                          ? const Color(0xFF10331F)
                          : const Color(0xFF5A0F22),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Leyenda extends StatelessWidget {
  const _Leyenda(this.texto, this.color, {required this.punteado});

  final String texto;
  final Color color;
  final bool punteado;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16,
            height: 3,
            child: punteado
                ? Row(
                    children: [
                      for (var i = 0; i < 3; i++)
                        Container(
                          width: 3,
                          margin: const EdgeInsets.only(right: 2),
                          color: color,
                        ),
                    ],
                  )
                : ColoredBox(color: color),
          ),
          const SizedBox(width: 6),
          Text(texto, style: _tenue(context, 11)),
        ],
      );
}

/// El gasto acumulado del mes: lo real hasta hoy, lo estimado despues y la
/// raya del presupuesto.
class _Grafico extends CustomPainter {
  _Grafico({
    required this.p,
    required this.real,
    required this.proy,
    required this.guia,
    required this.hoy,
    required this.exceso,
  });

  final Proyeccion p;
  final Color real;
  final Color proy;
  final Color guia;
  final Color hoy;
  final Color exceso;

  void _punteada(Canvas c, Offset a, Offset b, Paint pincel, double paso) {
    final largo = (b - a).distance;
    if (largo == 0) return;
    final dir = (b - a) / largo;
    for (var x = 0.0; x < largo; x += paso * 2) {
      c.drawLine(a + dir * x, a + dir * math.min(largo, x + paso), pincel);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final n = p.diasDelMes;
    final tope = [
          p.presupuesto,
          p.acumuladoProyectado.isEmpty ? 0.0 : p.acumuladoProyectado.last,
          p.acumuladoReal.isEmpty ? 0.0 : p.acumuladoReal.last,
          1.0,
        ].reduce(math.max) *
        1.1;
    double x(int dia) => (dia - 1) / math.max(1, n - 1) * size.width;
    double y(double v) => size.height - 4 - v / tope * (size.height - 8);

    // Hoy.
    final xh = x(p.dia);
    canvas.drawLine(
        Offset(xh, 0),
        Offset(xh, size.height),
        Paint()
          ..color = hoy
          ..strokeWidth = 1);

    // Presupuesto.
    if (p.presupuesto > 0) {
      _punteada(
        canvas,
        Offset(0, y(p.presupuesto)),
        Offset(size.width, y(p.presupuesto)),
        Paint()
          ..color = guia
          ..strokeWidth = 1.2,
        3,
      );
    }

    // Lo real.
    final camino = Path();
    for (final (i, v) in p.acumuladoReal.indexed) {
      final o = Offset(x(i + 1), y(v));
      i == 0 ? camino.moveTo(o.dx, o.dy) : camino.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
      camino,
      Paint()
        ..color = real
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round,
    );

    // Lo estimado, punteado.
    final pincel = Paint()
      ..color = proy
      ..strokeWidth = 2;
    for (var i = 1; i < p.acumuladoProyectado.length; i++) {
      _punteada(
        canvas,
        Offset(x(p.dia + i - 1), y(p.acumuladoProyectado[i - 1])),
        Offset(x(p.dia + i), y(p.acumuladoProyectado[i])),
        pincel,
        4,
      );
    }

    // Donde se pasa del presupuesto.
    final de = p.diaExceso;
    if (de != null) {
      final v = de <= p.acumuladoReal.length
          ? p.acumuladoReal[de - 1]
          : p.acumuladoProyectado[
              (de - p.dia).clamp(0, p.acumuladoProyectado.length - 1)];
      canvas.drawCircle(Offset(x(de), y(v)), 4.5, Paint()..color = exceso);
    }
  }

  @override
  bool shouldRepaint(_Grafico old) => old.p != p;
}

class _Cifra extends StatelessWidget {
  const _Cifra(this.etiqueta, this.valor, this.nota, {this.color});

  final String etiqueta;
  final String valor;
  final String nota;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: context.tokens.superficie,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(etiqueta, style: _tenue(context, 11.5)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(valor, style: _cifra(context, 19, color)),
            ),
            const SizedBox(height: 4),
            Text(nota, style: _tenue(context, 10.5)),
          ],
        ),
      );
}

class _PilarCierre extends StatelessWidget {
  const _PilarCierre({required this.c, required this.m});

  final CierrePilar c;
  final String Function(double) m;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final esImp = c.pilar == Pilar.impulso;
    final dif = c.diferencia;
    final escala =
        math.max(1.0, [c.plan, c.proyectado, c.actual].reduce(math.max));
    final color = colorPilar(c.pilar);
    final (texto, tinta) = switch (c.pilar) {
      Pilar.base => dif >= 0
          ? (l.proyBaseBien(m(dif)), t.bueno)
          : (l.proyBaseMal(m(-dif)), t.critico),
      Pilar.disfrute => dif >= 0
          ? (l.proyDisfBien(m(dif)), t.bueno)
          : (l.proyDisfMal(m(-dif)), t.critico),
      Pilar.impulso => dif > 0.5
          ? (l.proyImpFalta(m(c.actual), m(c.proyectado), m(dif)), t.impulso)
          : (l.proyImpBien, t.impulso),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Nenufar(color: color, tamanio: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                nombrePilar(l, c.pilar),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: t.tinta,
                ),
              ),
            ),
            Text(l.proyPlan(m(c.plan)), style: _tenue(context, 11.5)),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 10,
          child: LayoutBuilder(
            builder: (_, k) {
              final w = k.maxWidth;
              final actual = w * math.min(c.actual, c.proyectado) / escala;
              final extra = w * math.max(0, c.proyectado - c.actual) / escala;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(radioPastilla),
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(radioPastilla),
                    child: Row(
                      children: [
                        Container(width: actual, color: color),
                        Container(
                            width: extra, color: color.withValues(alpha: 0.45)),
                      ],
                    ),
                  ),
                  if (c.plan > 0)
                    Positioned(
                      left: w * c.plan / escala - 1,
                      top: -3,
                      bottom: -3,
                      child: Container(width: 2, color: t.tinta),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${esImp ? l.planAportado : l.planGastado} ${m(c.actual)}'
          '   ${l.proyAlCierre(m(c.proyectado))}',
          style: _tenue(context, 11.5),
        ),
        const SizedBox(height: 4),
        Text(
          texto,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.4,
            fontWeight: FontWeight.w600,
            color: tinta,
          ),
        ),
      ],
    );
  }
}

class _Simulador extends StatelessWidget {
  const _Simulador({
    required this.d,
    required this.p,
    required this.e,
    required this.alCambiar,
  });

  final DatosProyeccion d;
  final Proyeccion p;
  final Escenario e;
  final ValueChanged<Escenario> alCambiar;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final usd = d.moneda == 'USD';
    final max = usd ? 300.0 : 1000.0;
    final paso = usd ? 5.0 : 10.0;
    String m(double v) => plata(v, moneda: d.moneda);

    Widget fila(String etiqueta, double valor, String signo,
            ValueChanged<double> alMover,
            {Widget? extra}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      etiqueta,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: t.tinta,
                      ),
                    ),
                  ),
                  Text(
                    valor > 0 ? '$signo${m(valor)}' : '—',
                    style: _cifra(context, 13),
                  ),
                ],
              ),
              Slider(
                value: valor.clamp(0, max),
                max: max,
                divisions: (max / paso).round(),
                onChanged: alMover,
              ),
              if (extra != null) extra,
            ],
          ),
        );

    return _Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          fila(
            l.proySimGasto,
            e.gasto,
            '+',
            (v) => alCambiar(e.copyWith(gasto: v)),
            extra: Row(
              children: [
                Text(l.proySimCuentaEn, style: _tenue(context, 11.5)),
                const SizedBox(width: 8),
                for (final x in [Pilar.base, Pilar.disfrute])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(nombrePilar(l, x)),
                      selected: e.gastoEn == x,
                      onSelected: (_) => alCambiar(e.copyWith(gastoEn: x)),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),
          fila(l.proySimRecorte, p.recorteAplicado, '−',
              (v) => alCambiar(e.copyWith(recorte: v))),
          fila(l.proySimIngreso, e.ingreso, '+',
              (v) => alCambiar(e.copyWith(ingreso: v))),
          fila(l.proySimAporte, e.aporte, '+',
              (v) => alCambiar(e.copyWith(aporte: v))),
          Text(l.proySimNota, style: _tenue(context, 11.5)),
          if (e.activo)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => alCambiar(const Escenario()),
                style: TextButton.styleFrom(
                  foregroundColor: t.bueno,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                child: Text(l.proySimLimpiar),
              ),
            ),
        ],
      ),
    );
  }
}

class _ComoCalculamos extends StatelessWidget {
  const _ComoCalculamos({
    required this.d,
    required this.p,
    required this.m,
    required this.abierto,
    required this.alTocar,
  });

  final DatosProyeccion d;
  final Proyeccion p;
  final String Function(double) m;
  final bool abierto;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final mes = nombreMesL(context, d.periodo);
    final pesoPct = (p.peso * 100).round();

    final faltan = <String>[
      if (p.preliminar)
        p.estimados.every((x) => x.porDia == 0)
            ? l.proyFaltaSinRitmo
            : l.proyFaltaPreliminar,
      if (d.ingresosFuturos == 0) l.proyFaltaIngresos,
      if (d.sinImporte > 0) l.proyFaltaImporte(d.sinImporte),
      if (d.pendientes > 0) l.calPendientes(d.pendientes),
      if (d.sinLimite.isNotEmpty)
        l.proyFaltaLimite(d.sinLimite.take(3).join(', ')),
    ];

    Widget parrafo(String s) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(s, style: _tenue(context, 12)),
        );

    return Container(
      decoration: BoxDecoration(
        color: t.superficie,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: alTocar,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.proyComo,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: t.tinta,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: abierto ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down_rounded,
                        color: t.tinta.withValues(alpha: 0.6)),
                  ),
                ],
              ),
            ),
          ),
          if (abierto)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  parrafo(p.diasRestantes == 0
                      ? l.proyComoUltimo(mes)
                      : l.proyComoDias(
                          p.diasRestantes, mes, p.dia, p.diasDelMes)),
                  parrafo(
                      l.proyComoRegistrado(m(p.registrado), d.gastos.length)),
                  parrafo(d.conocidos.isEmpty
                      ? l.proyComoSinConocidos
                      : l.proyComoConocidos(d.conocidos
                          .map((c) =>
                              '${c.titulo} (${c.monto == null ? l.calSinImporteCorto : m(c.monto!)})')
                          .join(', '))),
                  if (p.estimados.isEmpty)
                    parrafo(l.proyComoSinEstimado)
                  else
                    for (final x in p.estimados.take(3))
                      parrafo(p.peso > 0 && x.porDia > 0
                          ? (p.peso < 1
                              ? l.proyComoEstimadoMezcla(m(x.estimado),
                                  x.categoria, m(x.porDia), pesoPct)
                              : l.proyComoEstimado(m(x.estimado), x.categoria,
                                  m(x.porDia), p.diasRestantes))
                          : l.proyComoEstimadoPresupuesto(
                              m(x.estimado), x.categoria)),
                  for (final g in p.extraordinarios)
                    parrafo(l.proyComoExtra(
                        g.nombre.isEmpty ? g.categoria : g.nombre,
                        m(g.monto),
                        m(p.mediana))),
                  parrafo(p.rango != null
                      ? l.proyComoRango(m(p.sigma), p.diasRestantes)
                      : l.proyComoSinRango),
                  if (faltan.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      l.proyComoFalta,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: t.tinta,
                      ),
                    ),
                    for (final f in faltan) parrafo('· $f'),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
