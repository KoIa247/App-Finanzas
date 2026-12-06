import 'package:flutter_test/flutter_test.dart';
import 'package:leep/data/fx/tipo_cambio.dart';

void main() {
  test('el TC de hoy se pide a la red si lo guardado es de otro dia', () {
    expect(salirPorHoy('2026-12-01', '2026-12-06', '2026-12-06'), isTrue);
    expect(salirPorHoy('2026-12-06', '2026-12-06', '2026-12-06'), isFalse);
  });

  test('un dia pasado se valua con lo guardado, sin salir a la red', () {
    expect(salirPorHoy('2026-11-28', '2026-11-30', '2026-12-06'), isFalse);
  });
}
