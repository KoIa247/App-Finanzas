import 'package:flutter_test/flutter_test.dart';
import 'package:leep/data/repos/vistas.dart';
import 'package:leep/domain/equilibrio.dart';

CategoriaPlan _cat(String c, double gastado, double limite,
        {Pilar pilar = Pilar.base}) =>
    CategoriaPlan(
      categoria: c,
      gastado: gastado,
      limite: limite,
      subs: [SubPlan(subcategoria: 'x', gastado: gastado, pilar: pilar)],
    );

DatosPlan _plan({
  int dia = 21,
  bool actual = true,
  double base = 2719.60,
  Comprometido comprometido = const Comprometido(),
  List<CategoriaPlan>? categorias,
}) =>
    DatosPlan(
      periodo: '2026-11',
      moneda: 'PEN',
      esActual: actual,
      dia: dia,
      diasDelMes: 30,
      equilibrio: Equilibrio(
        plan: const PlanEquilibrio(ingreso: 5800),
        gastoBase: base,
        gastoDisfrute: 1534.90,
        aportado: 900,
      ),
      reglas: const ReglasPilar(),
      categorias: categorias ??
          [
            _cat('Alimentacion', 1284.40, 1200),
            _cat('Vivienda', 1169.90, 1200),
            _cat('Suscripciones', 358.80, 380, pilar: Pilar.disfrute),
            _cat('Transporte', 612.30, 700),
            _cat('Compras', 389.90, 500, pilar: Pilar.disfrute),
            _cat('Salud', 210, 300),
            _cat('Entretenimiento', 186, 0, pilar: Pilar.disfrute),
            _cat('Financiero', 43.20, 0),
          ],
      comprometido: comprometido,
      movimientos: const [],
      sinClasificar: 0,
      suscripciones: const ResumenSuscripciones(),
      metas: const [],
      invertido: 0,
      gastoTotal: 4254.50,
      hayLimitesAnteriores: false,
      promedioGasto: 0,
    );

void main() {
  group('presupuesto del mes', () {
    final d = _plan();

    test('reproduce las cifras del prototipo', () {
      // Asignado S/ 4,280.00, gastado S/ 4,025.30, disponible S/ 254.70.
      expect(d.asignado, closeTo(4280, 0.001));
      expect(d.gastadoConLimite, closeTo(4025.30, 0.001));
      expect(d.disponible, closeTo(254.70, 0.001));
      expect(d.gastadoSinLimite, closeTo(229.20, 0.001));
    });

    test('las excedidas son las que pasaron su limite', () {
      expect(d.excedidas.map((c) => c.categoria), ['Alimentacion']);
      expect(-d.excedidas.first.disponible, closeTo(84.40, 0.001));
    });

    test('lo que queda sin asignar descuenta limites e Impulso', () {
      // 5,800 - 4,280 - 1,160 = 360
      expect(d.sinAsignar, closeTo(360, 0.001));
    });
  });

  group('cada pilar', () {
    test('lo que queda descuenta lo comprometido', () {
      final d = _plan(comprometido: const Comprometido(disfrute: 24.90));
      // Disfrute: 1,740 - 1,534.90 - 24.90
      expect(d.restoDe(Pilar.disfrute), closeTo(180.20, 0.001));
      expect(d.restoDe(Pilar.base), closeTo(180.40, 0.001));
    });

    test('ritmo alto: mas de doce puntos por delante del mes', () {
      // Dia 21 de 30 = 70 %. Base va al 94 %.
      expect(_plan().ritmoAlto(Pilar.base), isTrue);
      // Dia 27 = 90 %: ya no va adelantado.
      expect(_plan(dia: 27).ritmoAlto(Pilar.base), isFalse);
      // En un mes cerrado no hay ritmo que vigilar.
      expect(_plan(actual: false).ritmoAlto(Pilar.base), isFalse);
      // Impulso nunca: aportar rapido no es un problema.
      expect(_plan().ritmoAlto(Pilar.impulso), isFalse);
    });

    test('un pilar excedido no avisa ritmo: ya avisa el exceso', () {
      expect(_plan(base: 3100).ritmoAlto(Pilar.base), isFalse);
      expect(_plan(base: 3100).restoDe(Pilar.base), closeTo(-200, 0.001));
    });
  });

  group('historial', () {
    const h = DatosHistorial(
      moneda: 'PEN',
      ultimos: [
        MesHistorial(periodo: '2026-08', entro: 5800, salio: 4900),
        MesHistorial(periodo: '2026-09', entro: 5800, salio: 4820),
        MesHistorial(periodo: '2026-10', entro: 6200, salio: 5220),
        MesHistorial(periodo: '2026-07', entro: 9400, salio: 5890),
      ],
      anios: [],
      atipicos: [],
    );

    test('promedios y mejor mes', () {
      expect(h.entroMedio, closeTo(6800, 0.001));
      expect(h.salioMedio, closeTo(5207.5, 0.001));
      expect(h.mejor!.periodo, '2026-07');
      expect(h.masAjustado!.periodo, '2026-08');
    });

    test('la tasa de un anio', () {
      const a = AnioHistorial(anio: 2025, meses: 12, entro: 74800, salio: 56100);
      expect(a.tasa, closeTo(0.25, 0.001));
    });
  });
}
