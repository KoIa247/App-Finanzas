import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Un nenufar visto desde arriba: un disco con su hendidura.
///
/// Es la hoja del prototipo. En Inicio enmarca la tarjeta de «Libre para ti»
/// con la hendidura apuntando al monto, y en chico es el icono de cada pilar.
class Nenufar extends StatelessWidget {
  const Nenufar({
    super.key,
    required this.color,
    this.tamanio = 14,
    this.angulo = -0.9,
    this.hendidura = 0.6,
    this.relieve = false,
  });

  final Color color;
  final double tamanio;

  /// Hacia donde abre la hendidura, en radianes (0 = derecha, y hacia abajo
  /// positivo, como en la pantalla).
  final double angulo;

  /// Hasta donde entra la hendidura, como fraccion del radio. En 1 llega al
  /// centro.
  final double hendidura;

  /// Con sombra, nervaduras y brillo: la version grande de la portada.
  final bool relieve;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: tamanio,
      child: CustomPaint(
        painter: _PintorNenufar(
          color: color,
          angulo: angulo,
          hendidura: hendidura,
          relieve: relieve,
        ),
      ),
    );
  }
}

class _PintorNenufar extends CustomPainter {
  _PintorNenufar({
    required this.color,
    required this.angulo,
    required this.hendidura,
    required this.relieve,
  });

  final Color color;
  final double angulo;
  final double hendidura;
  final bool relieve;

  Path _hoja(Offset c, double r) {
    // Apertura de la hendidura en el borde. Angosta, como en las hojas reales:
    // la que llega al centro es casi una linea.
    // En chico (los iconos de los pilares) se abre mas para que se lea; en
    // grande, una ranura fina.
    final abre = hendidura >= 1
        ? 0.045
        : r > 30
            ? 0.07
            : 0.16;
    final punta = c + Offset.fromDirection(angulo, r * (1 - hendidura));
    return Path()
      ..moveTo(punta.dx, punta.dy)
      ..lineTo(
        c.dx + r * math.cos(angulo + abre),
        c.dy + r * math.sin(angulo + abre),
      )
      ..arcTo(
        Rect.fromCircle(center: c, radius: r),
        angulo + abre,
        2 * math.pi - 2 * abre,
        false,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final hoja = _hoja(c, r);

    if (!relieve) {
      canvas.drawPath(hoja, Paint()..color = color);
      return;
    }

    // Sombra blanda debajo, corrida hacia abajo como en el prototipo.
    canvas.drawPath(
      hoja.shift(Offset(r * 0.04, r * 0.07)),
      Paint()
        ..color = const Color(0x6603170B)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.06),
    );

    // Mas clara hacia el centro, como si le diera el sol.
    final claro = Color.lerp(color, const Color(0xFFBFE6C9), 0.16)!;
    canvas.drawPath(
      hoja,
      Paint()
        ..shader = ui.Gradient.radial(
          c + Offset(-r * 0.12, -r * 0.1),
          r * 1.05,
          [claro, color],
        ),
    );

    // Nervaduras desde el centro, salteando la hendidura.
    final nervio = Paint()
      ..color = const Color(0x1ADFF3E5)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const n = 13;
    for (var i = 1; i < n; i++) {
      final a = angulo + 2 * math.pi * i / n;
      canvas.drawLine(
        c + Offset.fromDirection(a, r * 0.12),
        c + Offset.fromDirection(a, r * 0.94),
        nervio,
      );
    }

    // Brillo en el borde de arriba a la izquierda.
    canvas.drawPath(
      hoja,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = ui.Gradient.linear(
          c - Offset(r, r),
          c,
          const [Color(0x5CE8F6EC), Color(0x00E8F6EC)],
        ),
    );
  }

  @override
  bool shouldRepaint(_PintorNenufar old) =>
      old.color != color ||
      old.angulo != angulo ||
      old.hendidura != hendidura ||
      old.relieve != relieve;
}
