import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/tema.dart';
import '../../widgets/marca.dart';
import '../../widgets/nenufar.dart';

/// El camino de nenufares de una meta: cinco hojas, una por cada cuarta
/// parte del objetivo. Las alcanzadas se pintan, la rana se sienta en la
/// ultima alcanzada, la siguiente lleva su porcentaje y la final, una flor.
class CaminoNenufares extends StatelessWidget {
  const CaminoNenufares({
    super.key,
    required this.porcentaje,
    this.alto = 130,
  });

  /// De 0 a 1.
  final double porcentaje;
  final double alto;

  static const _hitos = [0.0, 0.25, 0.5, 0.75, 1.0];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final lleno = oscuro ? const Color(0xFF4F8F62) : const Color(0xFF5FA273);
    final vacio = oscuro ? const Color(0xFF2B3B30) : const Color(0xFFCFE5D3);
    final p = porcentaje.clamp(0.0, 1.0);
    final actual = _hitos.lastIndexWhere((h) => p >= h - 0.0001);
    final siguiente = actual + 1 < _hitos.length ? actual + 1 : null;

    return SizedBox(
      height: alto,
      child: LayoutBuilder(
        builder: (_, c) {
          final w = c.maxWidth;
          // De abajo a la izquierda hacia arriba a la derecha, achicandose
          // como si se alejaran.
          Offset centro(int i) {
            final k = i / (_hitos.length - 1);
            return Offset(
              w * (0.12 + 0.76 * k),
              alto * (0.78 - 0.5 * k + 0.08 * math.sin(k * math.pi)),
            );
          }

          double ancho(int i) => w * (0.2 - 0.025 * i);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _Ruta(
                    puntos: [for (var i = 0; i < _hitos.length; i++) centro(i)],
                    hasta: actual,
                    lleno: lleno,
                    vacio: t.tinta.withValues(alpha: 0.25),
                  ),
                ),
              ),
              for (var i = 0; i < _hitos.length; i++)
                Positioned(
                  left: centro(i).dx - ancho(i) / 2,
                  top: centro(i).dy - ancho(i) * 0.24,
                  child: Transform(
                    alignment: Alignment.topCenter,
                    transform: Matrix4.diagonal3Values(1, 0.48, 1),
                    child: Nenufar(
                      color: i <= actual ? lleno : vacio,
                      tamanio: ancho(i),
                      angulo: -0.9 + i * 0.4,
                      hendidura: 0.55,
                    ),
                  ),
                ),
              // La flor de la ultima hoja.
              Positioned(
                left: centro(4).dx - 4,
                top: centro(4).dy - 22,
                child: Column(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE39AAC),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(width: 1.5, height: 12, color: lleno),
                  ],
                ),
              ),
              // La rana, en la ultima hoja alcanzada.
              Positioned(
                left: centro(actual).dx - 15,
                top: centro(actual).dy - 30,
                child: MarcaLeep(tamanio: 30, color: t.bueno, conBoca: true),
              ),
              if (siguiente != null)
                Positioned(
                  left: centro(siguiente).dx - 20,
                  top: centro(siguiente).dy - 30,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: t.marca,
                      borderRadius: BorderRadius.circular(radioPastilla),
                    ),
                    child: Text(
                      '${(_hitos[siguiente] * 100).round()}%',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: t.marcaTinta,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Ruta extends CustomPainter {
  _Ruta({
    required this.puntos,
    required this.hasta,
    required this.lleno,
    required this.vacio,
  });

  final List<Offset> puntos;
  final int hasta;
  final Color lleno;
  final Color vacio;

  @override
  void paint(Canvas canvas, Size size) {
    final solido = Paint()
      ..color = lleno
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final punteado = Paint()
      ..color = vacio
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (var i = 1; i < puntos.length; i++) {
      final a = puntos[i - 1], b = puntos[i];
      if (i <= hasta) {
        canvas.drawLine(a, b, solido);
      } else {
        final largo = (b - a).distance;
        final dir = (b - a) / largo;
        for (var x = 0.0; x < largo; x += 6) {
          canvas.drawCircle(a + dir * x, 0.9, punteado);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Ruta old) => old.hasta != hasta || old.lleno != lleno;
}
