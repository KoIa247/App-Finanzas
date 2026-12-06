import 'package:flutter_test/flutter_test.dart';
import 'package:leep/domain/equilibrio.dart';

void main() {
  group('a que pilar cuenta un gasto', () {
    const r = ReglasPilar();

    test('lo esencial es Base', () {
      expect(r.de('Vivienda', 'Alquiler'), Pilar.base);
      expect(r.de('Alimentacion', 'Supermercado'), Pilar.base);
      expect(r.de('Transporte', 'Combustible'), Pilar.base);
    });

    test('comer fuera, el cafe y el gimnasio son Disfrute', () {
      expect(r.de('Alimentacion', 'Restaurantes'), Pilar.disfrute);
      expect(r.de('Alimentacion', 'Delivery'), Pilar.disfrute);
      expect(r.de('Alimentacion', 'Cafeteria'), Pilar.disfrute);
      expect(r.de('Alimentacion', 'Cafetería'), Pilar.disfrute);
      expect(r.de('Salud', 'Gimnasio / Deporte'), Pilar.disfrute);
    });

    test('categorias enteras de Disfrute', () {
      expect(r.de('Suscripciones', 'Software / IA'), Pilar.disfrute);
      expect(r.de('Compras', 'Ropa'), Pilar.disfrute);
      expect(r.de('Entretenimiento', 'Salidas'), Pilar.disfrute);
    });

    test('la subcategoria del usuario manda sobre su categoria', () {
      const propio = ReglasPilar({
        'Compras': Pilar.base,
        'Compras|Ropa': Pilar.disfrute,
      });
      expect(propio.de('Compras', 'Hogar'), Pilar.base);
      expect(propio.de('Compras', 'Ropa'), Pilar.disfrute);
    });

    test('se guarda y se lee de config, sin dejar pasar Impulso', () {
      const r1 = ReglasPilar({'Compras|Hogar': Pilar.base});
      final r2 = ReglasPilar.desdeConfig(r1.aConfig());
      expect(r2.de('Compras', 'Hogar'), Pilar.base);
      expect(ReglasPilar.desdeConfig('{"Vivienda":"imp"}').ajustes, isEmpty);
      expect(ReglasPilar.desdeConfig('no es json').ajustes, isEmpty);
    });
  });

  group('plan', () {
    test('sin nada guardado, 50 · 30 · 20 y sin ingreso', () {
      final p = PlanEquilibrio.desdeConfig({}, 'PEN');
      expect([p.base, p.disfrute, p.impulso], [50, 30, 20]);
      expect(p.tieneIngreso, isFalse);
    });

    test('cada libro tiene el suyo', () {
      final config = {
        'eq_ingreso_PEN': '5800',
        'eq_pct_PEN': '60,25,15',
        'eq_ingreso_USD': '900',
      };
      final pen = PlanEquilibrio.desdeConfig(config, 'PEN');
      final usd = PlanEquilibrio.desdeConfig(config, 'USD');
      expect(pen.ingreso, 5800);
      expect(pen.base, 60);
      expect(usd.ingreso, 900);
      expect(usd.base, 50);
    });

    test('un reparto que no suma 100 vuelve al sugerido', () {
      final p = PlanEquilibrio.desdeConfig({'eq_pct_PEN': '60,30,20'}, 'PEN');
      expect(p.base, 50);
    });
  });

  group('Libre para ti', () {
    // Las cifras de la demostracion del prototipo: S/ 5,800 planificados,
    // Base 94 %, Disfrute 88 %, Impulso 78 %, y S/ 205.10 libres.
    const plan = PlanEquilibrio(ingreso: 5800);
    const e = Equilibrio(
      plan: plan,
      gastoBase: 2726,
      gastoDisfrute: 1534.90,
      aportado: 900,
    );

    test('reserva el plan de Base e Impulso y resta lo gastado en Disfrute',
        () {
      final l = LibreParaTi.de(e);
      expect(l.libre, closeTo(205.10, 0.001));
      expect(l.reservado, closeTo(2900 + 1160, 0.001));
      expect(l.excedido, isFalse);
      expect(l.porDia(10), closeTo(20.51, 0.001));
    });

    test('la ejecucion de cada pilar', () {
      expect(e.ejecucion(Pilar.base), closeTo(0.94, 0.001));
      expect(e.ejecucion(Pilar.impulso), closeTo(900 / 1160, 0.001));
      expect(e.impulsoPendiente, closeTo(260, 0.001));
      expect(e.excedido(Pilar.base), isFalse);
    });

    test('si Base se pasa, reserva lo gastado y lo nombra como causa', () {
      const e2 = Equilibrio(
        plan: plan,
        gastoBase: 3500,
        gastoDisfrute: 1500,
        aportado: 1160,
      );
      final l = LibreParaTi.de(e2);
      expect(l.libre, closeTo(5800 - 3500 - 1160 - 1500, 0.001));
      expect(l.excedido, isTrue);
      expect(l.causa, CausaDeficit.base);
      expect(l.exceso, closeTo(600, 0.001));
      expect(e2.excedido(Pilar.base), isTrue);
    });

    test('aportar de mas a Impulso no es exceder, pero si resta', () {
      const e3 = Equilibrio(plan: plan, aportado: 3000, gastoDisfrute: 1740);
      final l = LibreParaTi.de(e3);
      expect(e3.excedido(Pilar.impulso), isFalse);
      expect(l.libre, closeTo(5800 - 2900 - 3000 - 1740, 0.001));
      expect(l.causa, CausaDeficit.impulso);
    });

    test('lo reservado para metas deja de estar libre en la caja', () {
      // Base pide 174 mas e Impulso 260 mas: la caja deja 1000 - 434.
      final sin = LibreParaTi.de(e, caja: const CajaLibre(enBancos: 1000));
      expect(sin.libreCaja, closeTo(566, 0.001));
      expect(sin.libre, closeTo(205.10, 0.001));
      expect(sin.porCaja, isFalse);

      // Con 500 reservados, la caja manda.
      final con = LibreParaTi.de(
        e,
        caja: const CajaLibre(enBancos: 1000, reservado: 500),
      );
      expect(con.libre, closeTo(66, 0.001));
      expect(con.porCaja, isTrue);
    });

    test('dias restantes nunca divide por cero', () {
      expect(LibreParaTi.de(e).porDia(0), closeTo(205.10, 0.001));
    });
  });

  test('renombrar un grupo conserva lo que se movio de pilar', () {
    const r = ReglasPilar({
      'Comida': Pilar.disfrute,
      'Comida|Menu': Pilar.base,
      'Comidas|Otro': Pilar.impulso,
    });
    final n = r.renombrarGrupo('Comida', 'Alimentacion');
    expect(n.ajustes, {
      'Alimentacion': Pilar.disfrute,
      'Alimentacion|Menu': Pilar.base,
      'Comidas|Otro': Pilar.impulso,
    });
  });
}
