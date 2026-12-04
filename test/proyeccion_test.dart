import 'package:flutter_test/flutter_test.dart';
import 'package:leep/domain/equilibrio.dart';
import 'package:leep/domain/proyeccion.dart';

GastoDelMes _g(int dia, String cat, double v,
        {String sub = '', String n = ''}) =>
    GastoDelMes(
        dia: dia, categoria: cat, subcategoria: sub, monto: v, nombre: n);

const _plan = PlanEquilibrio(ingreso: 5800);
const _reglas = ReglasPilar();

/// Veinte dias de supermercado a S/ 30 diarios, de un mes de 30.
List<GastoDelMes> _ritmoParejo() => [
      for (var d = 1; d <= 20; d++)
        _g(d, 'Alimentacion', 30, sub: 'Supermercado'),
    ];

void main() {
  test('con ritmo de sobra, proyecta el ritmo de cada categoria', () {
    final p = Proyeccion.calcular(
      dia: 20,
      diasDelMes: 30,
      gastos: _ritmoParejo(),
      conocidos: const [],
      limites: const {'Alimentacion': 1200},
      plan: _plan,
      reglas: _reglas,
    );
    // Dia 20: el ritmo ya pesa todo. 30 por dia x 10 dias.
    expect(p.peso, 1);
    expect(p.registrado, 600);
    expect(p.variable, closeTo(300, 0.001));
    expect(p.total, closeTo(900, 0.001));
    expect(p.preliminar, isFalse);
    expect(p.frentePresupuesto, closeTo(300, 0.001));
    // Gasto identico cada dia: no hay variacion, el rango es un punto.
    expect(p.rango!.$1, closeTo(900, 0.001));
  });

  test('al principio del mes mezcla el ritmo con el presupuesto restante', () {
    final p = Proyeccion.calcular(
      dia: 7,
      diasDelMes: 28,
      gastos: [for (var d = 1; d <= 7; d++) _g(d, 'Alimentacion', 10)],
      conocidos: const [],
      limites: const {'Alimentacion': 560},
      plan: _plan,
      reglas: _reglas,
    );
    // w = 7/14 = 0.5; ritmo 10/dia x 21 = 210; presupuesto 560 x 21/28 = 420.
    expect(p.peso, 0.5);
    expect(p.variable, closeTo(0.5 * 210 + 0.5 * 420, 0.001));
  });

  test('lo conocido entra en su dia y no infla el ritmo', () {
    final p = Proyeccion.calcular(
      dia: 20,
      diasDelMes: 30,
      gastos: [
        ..._ritmoParejo(),
        _g(5, 'Suscripciones', 44.9, sub: 'Streaming')
      ],
      conocidos: const [
        PagoConocido(
            dia: 27, titulo: 'MAX', categoria: 'Suscripciones', monto: 24.9),
        PagoConocido(dia: 28, titulo: 'Luz', categoria: 'Vivienda'),
      ],
      limites: const {},
      plan: _plan,
      reglas: _reglas,
    );
    expect(p.conocido, closeTo(24.9, 0.001));
    expect(p.variable, closeTo(300, 0.001));
    expect(p.total, closeTo(600 + 44.9 + 24.9 + 300, 0.001));
    // La curva sube el dia 27 por el cobro.
    final d26 = p.acumuladoProyectado[26 - 20];
    final d27 = p.acumuladoProyectado[27 - 20];
    expect(d27 - d26, closeTo(30 + 24.9, 0.001));
  });

  test('un gasto de mas de tres veces el tipico no se proyecta', () {
    final p = Proyeccion.calcular(
      dia: 20,
      diasDelMes: 30,
      gastos: [..._ritmoParejo(), _g(10, 'Compras', 900, n: 'Laptop')],
      conocidos: const [],
      limites: const {},
      plan: _plan,
      reglas: _reglas,
    );
    expect(p.extraordinarios.single.nombre, 'Laptop');
    expect(p.variable, closeTo(300, 0.001));
    expect(p.registrado, 1500);
  });

  test('sin gastos variables, no estima mas que lo que queda del presupuesto',
      () {
    final p = Proyeccion.calcular(
      dia: 3,
      diasDelMes: 30,
      gastos: const [],
      conocidos: const [],
      limites: const {'Alimentacion': 300},
      plan: _plan,
      reglas: _reglas,
    );
    expect(p.preliminar, isTrue);
    expect(p.total, lessThanOrEqualTo(300 + 0.001));
  });

  test('avisa el dia en que se pasaria el presupuesto', () {
    final p = Proyeccion.calcular(
      dia: 20,
      diasDelMes: 30,
      gastos: _ritmoParejo(),
      conocidos: const [],
      limites: const {'Alimentacion': 750},
      plan: _plan,
      reglas: _reglas,
    );
    // 600 al dia 20, +30 por dia: 780 el 26, primer dia por encima de 750.
    expect(p.diaExceso, 26);
    expect(p.excesoYaPaso, isFalse);
    expect(p.excesosPorCategoria['Alimentacion'], closeTo(150, 0.001));
    expect(p.dentroDelPresupuesto, isFalse);
  });

  test('el escenario mueve el cierre sin pasar de lo que queda en Disfrute',
      () {
    final base = [
      for (var d = 1; d <= 20; d++)
        _g(d, 'Alimentacion', 20, sub: 'Restaurantes'),
    ];
    final p = Proyeccion.calcular(
      dia: 20,
      diasDelMes: 30,
      gastos: base,
      conocidos: const [],
      limites: const {},
      plan: _plan,
      reglas: _reglas,
      ingresosReales: 5800,
      escenario: const Escenario(recorte: 1000, ingreso: 500, aporte: 200),
    );
    // Lo que queda en Disfrute es 200 (20 por dia x 10): el recorte topa ahi.
    expect(p.recorteAplicado, closeTo(200, 0.001));
    expect(p.variable, closeTo(0, 0.001));
    expect(p.ingresos, 6300);
    expect(p.aportes, 200);
    final disf = p.pilares.firstWhere((x) => x.pilar == Pilar.disfrute);
    expect(disf.proyectado, closeTo(400, 0.001));
  });
}
