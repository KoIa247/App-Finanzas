import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../data/repos/vistas.dart';
import '../../domain/catalogo.dart';
import '../../domain/saldos.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/async.dart';
import '../../widgets/piezas.dart';
import '../inversiones/pantalla_inversiones.dart';
import '../movimientos/ficha_movimiento.dart';
import '../shell/caparazon.dart';
import 'hojas_dinero.dart';

/// Las tres caras de Mi dinero, como en el prototipo v44.
enum CaraMiDinero { cuentas, tarjetas, inversiones }

/// La cara elegida vive fuera de la pantalla para que Inicio pueda abrir Mi
/// dinero directo en Tarjetas cuando avisa de un pago.
final caraMiDineroProvider =
    NotifierProvider<CaraMiDineroNotifier, CaraMiDinero>(
        CaraMiDineroNotifier.new);

class CaraMiDineroNotifier extends Notifier<CaraMiDinero> {
  @override
  CaraMiDinero build() => CaraMiDinero.cuentas;

  void ir(CaraMiDinero c) => state = c;
}

/// Mi dinero: el patrimonio del libro, las cuentas con su saldo, las
/// tarjetas con su deuda y las inversiones.
class PantallaMiDinero extends ConsumerWidget {
  const PantallaMiDinero({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cara = ref.watch(caraMiDineroProvider);
    final datos = ref.watch(miDineroProvider);
    final l = L10n.of(context);

    // Inversiones tiene su propia lista: va debajo, sin el patrimonio.
    if (cara == CaraMiDinero.inversiones) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 4, 22, 0),
            child: _Caras(cara),
          ),
          const Expanded(child: PantallaInversiones()),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () async => ref.read(revisionProvider.notifier).refrescar(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 110),
        children: [
          datos.vista(
            (d) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeroPatrimonio(d),
                const SizedBox(height: 14),
                _Acciones(d),
                const SizedBox(height: 18),
                _Caras(cara),
                const SizedBox(height: 16),
                if (cara == CaraMiDinero.cuentas) _Cuentas(d) else _Tarjetas(d),
                if (d.ajenas > 0) ...[
                  const SizedBox(height: 14),
                  Text(
                    l.mdAjenas(d.ajenas),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: context.tokens.tinta.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ],
            ),
            alReintentar: () => ref.invalidate(miDineroProvider),
            altoCarga: 320,
          ),
        ],
      ),
    );
  }
}

class _Caras extends ConsumerWidget {
  const _Caras(this.cara);

  final CaraMiDinero cara;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    return Segmentado<CaraMiDinero>(
      valor: cara,
      opciones: {
        CaraMiDinero.cuentas: l.miDineroCuentas,
        CaraMiDinero.tarjetas: l.miDineroTarjetas,
        CaraMiDinero.inversiones: l.miDineroInversiones,
      },
      alCambiar: (c) => ref.read(caraMiDineroProvider.notifier).ir(c),
    );
  }
}

// ============================================================================
//  PATRIMONIO
// ============================================================================

class _HeroPatrimonio extends ConsumerWidget {
  const _HeroPatrimonio(this.d);

  final DatosMiDinero d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final tapado = ref.watch(privacidadProvider);
    final ink = HeroColores.tinta(context);
    final tenue = HeroColores.tenue(context);
    final pt = d.patrimonio;
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);

    final filas = <(Color, String, double)>[
      (Tokens.menta, l.mdInmediato, pt.inmediato),
      (const Color(0xFFF0E2C8), l.mdInmovilizado, pt.inmovilizado),
      (Tokens.pilarImpulso, l.miDineroInversiones, pt.inversiones),
    ];

    return FondoHero(
      hojas: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.mdPatrimonio.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: Tokens.menta,
                    ),
                  ),
                ),
                const BotonOjoHero(),
              ],
            ),
            const SizedBox(height: 6),
            CifraGrande(monto: pt.neto, moneda: d.moneda, tapado: tapado),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
              decoration: BoxDecoration(
                color: ink.withValues(alpha: 0.075),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: ink.withValues(alpha: 0.1)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        for (final (c, txt, v) in filas)
                          _FilaHero(color: c, texto: txt, valor: p(v)),
                        Divider(color: ink.withValues(alpha: 0.12), height: 14),
                        _FilaHero(
                          icono: Icons.credit_card_rounded,
                          texto: l.mdDeudaTarjetas,
                          valor: pt.deudaTarjetas > 0
                              ? '−${p(pt.deudaTarjetas)}'
                              : p(0),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 76,
                    height: 76,
                    child: CustomPaint(
                      painter: _Anillo(
                        [for (final (c, _, v) in filas) (c, math.max(0.0, v))],
                        fondo: ink.withValues(alpha: 0.12),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${(pt.liquidez * 100).round()}%',
                              style: const TextStyle(
                                fontFamily: fuenteTitular,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: Tokens.menta,
                              ),
                            ),
                            SizedBox(
                              width: 50,
                              child: Text(
                                l.mdParaUsarHoy,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 8.5, height: 1.1, color: tenue),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (pt.desconocidas > 0) ...[
              const SizedBox(height: 10),
              Text(
                l.mdDesconocidas(pt.desconocidas),
                style: TextStyle(fontSize: 11.5, height: 1.4, color: tenue),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilaHero extends StatelessWidget {
  const _FilaHero({
    required this.texto,
    required this.valor,
    this.color,
    this.icono,
  });

  final String texto;
  final String valor;
  final Color? color;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final ink = HeroColores.tinta(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          if (icono != null)
            Icon(icono, size: 11, color: ink.withValues(alpha: 0.8))
          else
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  TextStyle(fontSize: 11.5, color: ink.withValues(alpha: 0.85)),
            ),
          ),
          Text(
            valor,
            style: TextStyle(
              fontFamily: fuenteTitular,
              fontWeight: FontWeight.w700,
              fontSize: 11.5,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// El anillo de lo que tienes: de uso inmediato, inmovilizado e inversiones.
class _Anillo extends CustomPainter {
  _Anillo(this.partes, {required this.fondo});

  final List<(Color, double)> partes;
  final Color fondo;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromCircle(
        center: size.center(Offset.zero), radius: size.shortestSide / 2 - 5);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, 2 * math.pi, false, base..color = fondo);
    final total = partes.fold(0.0, (a, x) => a + x.$2);
    if (total <= 0) return;
    var inicio = -math.pi / 2;
    for (final (c, v) in partes) {
      if (v <= 0) continue;
      final barrido = 2 * math.pi * v / total;
      canvas.drawArc(r, inicio + 0.06, math.max(0.01, barrido - 0.12), false,
          base..color = c);
      inicio += barrido;
    }
  }

  @override
  bool shouldRepaint(_Anillo old) => true;
}

class _Acciones extends ConsumerWidget {
  const _Acciones(this.d);

  final DatosMiDinero d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    Widget accion(IconData i, String txt, VoidCallback? f) => Expanded(
          child: Column(
            children: [
              Material(
                color: t.superficie,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: f,
                  child: SizedBox.square(
                    dimension: 52,
                    child: Icon(i,
                        size: 21,
                        color: f == null
                            ? t.tinta.withValues(alpha: 0.3)
                            : t.tinta),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                txt,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: t.tinta,
                ),
              ),
            ],
          ),
        );
    final cuentas = d.cuentas;
    return Row(
      children: [
        accion(Icons.swap_horiz_rounded, l.mdTransferir,
            cuentas.length < 2 ? null : () => abrirTransferir(context, d)),
        accion(
            Icons.credit_card_rounded,
            l.mdPagarTarjeta,
            d.tarjetas.isEmpty || cuentas.isEmpty
                ? null
                : () => abrirPagoTarjeta(context, d)),
        accion(Icons.flag_outlined, l.mdAportar,
            () => ref.read(seccionProvider.notifier).ir(Seccion.metas)),
        accion(Icons.add_rounded, l.mdAnadir,
            () => abrirFormCuenta(context, moneda: d.moneda)),
      ],
    );
  }
}

// ============================================================================
//  CUENTAS
// ============================================================================

/// El cuadrito del banco, con sus siglas y su color.
class InsigniaBanco extends StatelessWidget {
  const InsigniaBanco(this.cuenta, {super.key, this.tamanio = 40});

  final Cuenta cuenta;
  final double tamanio;

  static (String, Color) estilo(Cuenta c) {
    final b = c.banco.toUpperCase();
    if (b.contains('BCP')) return ('BCP', const Color(0xFF1F4FA0));
    if (b.contains('INTERBANK') || b == 'IBK') {
      return ('IBK', const Color(0xFF1E8C57));
    }
    if (b.contains('BBVA')) return ('BBVA', const Color(0xFF072146));
    if (b.contains('SCOTIA')) return ('SCO', const Color(0xFFC8102E));
    if (b.contains('BANBIF')) return ('BIF', const Color(0xFF0060A9));
    if (b.contains('PICHINCHA')) return ('PCH', const Color(0xFFB8900C));
    if (b.contains('YAPE')) return ('YAPE', const Color(0xFF742284));
    final s = b.replaceAll(RegExp(r'[^A-Z]'), '');
    return (
      s.isEmpty ? '•' : s.substring(0, math.min(3, s.length)),
      const Color(0xFF33383A)
    );
  }

  @override
  Widget build(BuildContext context) {
    final (txt, color) = estilo(cuenta);
    return Container(
      width: tamanio,
      height: tamanio,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, Colors.white, 0.12)!, color],
        ),
        borderRadius: BorderRadius.circular(tamanio * 0.3),
      ),
      child: Text(
        txt,
        style: TextStyle(
          fontSize: tamanio * 0.24,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}

String etiquetaTipo(L10n l, String tipo) => switch (tipo) {
      TiposInmovilizados.cts => 'CTS',
      TiposInmovilizados.plazoFijo => l.mdPlazoFijo,
      'CUENTA_CORRIENTE' => l.mdCorriente,
      'AHORROS' => l.mdAhorro,
      'EFECTIVO' => l.mdEfectivo,
      'INVERSION' => l.miDineroInversiones,
      'TARJETA_CREDITO' => l.mdCredito,
      'TARJETA_DEBITO' => l.mdDebito,
      _ => tipo,
    };

class _Cuentas extends ConsumerWidget {
  const _Cuentas(this.d);

  final DatosMiDinero d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);

    Widget grupo(String titulo, IconData? icono, List<SaldoCuenta> xs) {
      final total =
          xs.where((x) => x.conocido).fold(0.0, (a, x) => a + x.saldo!);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
            child: Row(
              children: [
                if (icono != null) ...[
                  Icon(icono, size: 15, color: t.tinta.withValues(alpha: 0.7)),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    titulo,
                    style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: t.tinta,
                    ),
                  ),
                ),
                Text(
                  p(total),
                  style: TextStyle(
                    fontFamily: fuenteTitular,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: t.tinta,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: t.superficie,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                for (final (i, s) in xs.indexed) ...[
                  if (i > 0) const DivisorLista(),
                  _FilaCuenta(s,
                      moneda: d.moneda,
                      reservado: d.reservado[s.cuenta.id] ?? 0),
                ],
              ],
            ),
          ),
        ],
      );
    }

    if (d.cuentas.isEmpty) {
      return _Vacio(
        texto: l.mdSinCuentas,
        boton: l.mdAnadirCuenta,
        alTocar: () => abrirFormCuenta(context, moneda: d.moneda),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (d.inmediatas.isNotEmpty) grupo(l.mdParaUsar, null, d.inmediatas),
        if (d.inmovilizadas.isNotEmpty) ...[
          const SizedBox(height: 20),
          grupo(l.mdGuardado, Icons.lock_outline_rounded, d.inmovilizadas),
        ],
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => abrirFormCuenta(context, moneda: d.moneda),
            style: TextButton.styleFrom(foregroundColor: t.bueno),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(l.mdAnadirCuenta),
          ),
        ),
      ],
    );
  }
}

class _FilaCuenta extends ConsumerWidget {
  const _FilaCuenta(this.s, {required this.moneda, this.reservado = 0});

  final SaldoCuenta s;
  final String moneda;

  /// Lo reservado para metas en esta cuenta.
  final double reservado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    final c = s.cuenta;
    final partes = partirMonto(plata(s.saldo ?? 0, moneda: moneda));
    final v = s.variacionMes;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => abrirCuenta(context, s),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
        child: Row(
          children: [
            InsigniaBanco(c),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: t.tinta,
                    ),
                  ),
                  Text(
                    [
                      etiquetaTipo(l, c.tipo),
                      if (c.ultimos4.isNotEmpty) '····${c.ultimos4}',
                    ].join(' · '),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: t.tinta.withValues(alpha: 0.6),
                    ),
                  ),
                  if (reservado > 0.004)
                    Row(
                      children: [
                        Icon(Icons.lock_outline_rounded,
                            size: 11, color: t.impulso),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            l.mdReservado(plataQuiza(reservado,
                                moneda: moneda, tapado: tapado)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, color: t.impulso),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            if (!s.conocido)
              Text(
                l.mdSinSaldo,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: t.aviso,
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  tapado
                      ? Text(plataTapada(0, moneda: moneda))
                      : Text.rich(
                          TextSpan(children: [
                            TextSpan(
                              text: '${partes.simbolo} ',
                              style: const TextStyle(fontSize: 11),
                            ),
                            TextSpan(text: partes.entero),
                            TextSpan(
                              text: partes.centavos,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ]),
                          style: TextStyle(
                            fontFamily: fuenteTitular,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: t.tinta,
                          ),
                        ),
                  if (v.abs() > 0.004)
                    Text(
                      '${v > 0 ? '+' : '−'}${plataQuiza(v.abs(), moneda: moneda, tapado: tapado)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: v > 0 ? t.bueno : t.tinta.withValues(alpha: 0.6),
                      ),
                    ),
                ],
              ),
            Icon(Icons.chevron_right_rounded,
                size: 16, color: t.tinta.withValues(alpha: 0.36)),
          ],
        ),
      ),
    );
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio(
      {required this.texto, required this.boton, required this.alTocar});

  final String texto;
  final String boton;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: t.superficie,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            texto,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: t.tinta.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(onPressed: alTocar, child: Text(boton)),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
//  TARJETAS
// ============================================================================

class _Tarjetas extends ConsumerWidget {
  const _Tarjetas(this.d);

  final DatosMiDinero d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    if (d.tarjetas.isEmpty && d.debito.isEmpty) {
      return _Vacio(
        texto: l.mdSinTarjetas,
        boton: l.mdAnadirTarjeta,
        alTocar: () =>
            abrirFormCuenta(context, moneda: d.moneda, tarjeta: true),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in d.tarjetas) ...[
          _TarjetaCredito(s, d: d),
          const SizedBox(height: 18),
        ],
        if (d.debito.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(
              l.mdDebitoTitulo,
              style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: t.tinta,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: t.superficie,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                for (final c in d.debito)
                  ListTile(
                    leading: InsigniaBanco(c),
                    title: Text(c.nombre),
                    subtitle: Text('${l.mdDebito}'
                        '${c.ultimos4.isNotEmpty ? ' · ····${c.ultimos4}' : ''}'),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                    onTap: () =>
                        abrirFormCuenta(context, previa: c, moneda: c.moneda),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(l.mdDebitoNota,
              style: TextStyle(
                  fontSize: 11.5, color: t.tinta.withValues(alpha: 0.6))),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () =>
                abrirFormCuenta(context, moneda: d.moneda, tarjeta: true),
            style: TextButton.styleFrom(foregroundColor: t.bueno),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(l.mdAnadirTarjeta),
          ),
        ),
      ],
    );
  }
}

class _TarjetaCredito extends ConsumerWidget {
  const _TarjetaCredito(this.s, {required this.d});

  final SaldoCuenta s;
  final DatosMiDinero d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    final c = s.cuenta;
    final (_, color) = InsigniaBanco.estilo(c);
    final ciclo = d.ciclos[c.id];
    final deuda = s.saldo ?? 0;
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);
    final uso =
        c.lineaCredito > 0 ? (deuda / c.lineaCredito).clamp(0.0, 1.0) : 0.0;
    final pago = ciclo?.proximoPago;
    final hoy = DateTime.now();
    final dias =
        pago?.difference(DateTime(hoy.year, hoy.month, hoy.day)).inDays;
    const crema = Color(0xFFF5EAD8);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color.lerp(color, Colors.white, 0.1)!, color],
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 12),
                spreadRadius: -12,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      InsigniaBanco.estilo(c).$1,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.nombre,
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white)),
                        Text(
                          '${l.mdCredito}${c.ultimos4.isNotEmpty ? ' · ····${c.ultimos4}' : ''}',
                          style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.7)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                l.mdDebesHoy.toUpperCase(),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: Colors.white.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  p(deuda),
                  style: const TextStyle(
                    fontFamily: fuenteTitular,
                    fontWeight: FontWeight.w700,
                    fontSize: 30,
                    letterSpacing: -0.6,
                    color: Colors.white,
                  ),
                ),
              ),
              if (c.lineaCredito > 0) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(radioPastilla),
                  child: LinearProgressIndicator(
                    value: uso,
                    minHeight: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.18),
                    valueColor: const AlwaysStoppedAnimation(crema),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.mdLineaLibre(p(c.lineaCredito - deuda), p(c.lineaCredito)),
                  style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.white.withValues(alpha: 0.75)),
                ),
              ],
              if (pago != null) ...[
                const SizedBox(height: 6),
                Text(
                  l.mdPagasEl(
                    fechaCortaL(context,
                        '${pago.year}-${pago.month.toString().padLeft(2, '0')}-${pago.day.toString().padLeft(2, '0')}'),
                    dias ?? 0,
                  ),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: d.cuentas.isEmpty
                          ? null
                          : () => abrirPagoTarjeta(context, d, tarjeta: c),
                      style: FilledButton.styleFrom(
                        backgroundColor: crema,
                        foregroundColor: color,
                      ),
                      child: Text(l.mdRegistrarPago),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => abrirCuenta(context, s),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.45)),
                      ),
                      child: Text(l.mdVerDetalle),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if ((ciclo?.movimientos ?? const []).isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
            child: Text(
              l.mdCicloEnCurso,
              style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: t.tinta,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: t.superficie,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                for (final m in ciclo!.movimientos.take(5)) FichaMovimiento(m),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
