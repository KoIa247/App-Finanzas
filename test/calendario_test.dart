import 'package:flutter_test/flutter_test.dart';
import 'package:leep/domain/calendario.dart';
import 'package:leep/domain/programado.dart';

final _hoy = DateTime(2026, 11, 21);

Programado _p(String fecha, Recurrencia r,
        {TipoProgramado tipo = TipoProgramado.gasto, double? monto = 100}) =>
    Programado(
      id: fecha,
      tipo: tipo,
      nombre: 'x',
      fecha: fecha,
      recurrencia: r,
      monto: monto,
    );

void main() {
  group('cuando ocurre un programado', () {
    test('mensual: cada mes en su dia, dentro de los 30 dias', () {
      final f = _p('2026-12-01', Recurrencia.mensual).ocurrencias(_hoy, 30);
      expect(f, [DateTime(2026, 12, 1)]);
    });

    test('quincenal: su dia y quince dias despues, incluida la otra mitad', () {
      // El prototipo: sueldo programado para el 10 dic cae tambien el 25 nov.
      final f = _p('2026-12-10', Recurrencia.quincenal).ocurrencias(_hoy, 30);
      expect(f, [DateTime(2026, 11, 25), DateTime(2026, 12, 10)]);
    });

    test('no ocurre antes de su primera fecha', () {
      final f = _p('2027-01-05', Recurrencia.mensual).ocurrencias(_hoy, 30);
      expect(f, isEmpty);
    });

    test('una vez', () {
      expect(_p('2026-11-30', Recurrencia.una).ocurrencias(_hoy, 30),
          [DateTime(2026, 11, 30)]);
      expect(_p('2026-11-20', Recurrencia.una).ocurrencias(_hoy, 30), isEmpty);
    });

    test('anual: su mes y su dia', () {
      final f = _p('2025-12-15', Recurrencia.anual).ocurrencias(_hoy, 30);
      expect(f, [DateTime(2026, 12, 15)]);
    });

    test('el 31 cae el ultimo dia de los meses cortos', () {
      final f = _p('2026-10-31', Recurrencia.mensual)
          .ocurrencias(DateTime(2027, 2, 1), 60);
      expect(f, [DateTime(2027, 2, 28), DateTime(2027, 3, 31)]);
    });

    test('la fecha que se guarda al programar por dia del mes', () {
      expect(Programado.desdeDia(_hoy, 25), '2026-11-25');
      expect(Programado.desdeDia(_hoy, 10), '2026-12-10');
      expect(Programado.desdeDia(_hoy, 21), '2026-11-21');
    });
  });

  group('el calendario', () {
    EventoCalendario ev(int dia, TipoEvento t, double? monto) =>
        EventoCalendario(
          fecha: DateTime(2026, 11, dia),
          tipo: t,
          titulo: '$t',
          monto: monto,
        );

    test('lleva el saldo dia por dia, con lo que entra antes que lo que sale',
        () {
      final c = Calendario.armar([
        ev(25, TipoEvento.gasto, 1200),
        ev(25, TipoEvento.ingreso, 3250),
        ev(27, TipoEvento.suscripcion, 24.90),
      ], saldoInicial: 15630.70);
      expect(c.dias.length, 2);
      expect(c.dias.first.eventos.first.tipo, TipoEvento.ingreso);
      expect(c.dias.first.saldo, closeTo(17680.70, 0.001));
      expect(c.dias.last.saldo, closeTo(17655.80, 0.001));
      expect(c.entra, 3250);
      expect(c.sale, closeTo(1224.90, 0.001));
      expect(c.saldoFinal, closeTo(17655.80, 0.001));
    });

    test('lo que no tiene importe se muestra pero no se cuenta', () {
      final c = Calendario.armar([
        ev(25, TipoEvento.gasto, null),
        ev(26, TipoEvento.gasto, 50),
      ], saldoInicial: 100);
      expect(c.sinImporte, 1);
      expect(c.saldoFinal, 50);
    });

    test('avisa el primer dia en que no alcanzaria', () {
      final c = Calendario.armar([
        ev(23, TipoEvento.gasto, 80),
        ev(25, TipoEvento.gasto, 70),
        ev(26, TipoEvento.gasto, 70),
      ], saldoInicial: 100);
      expect(c.falta!.fecha, DateTime(2026, 11, 25));
      expect(c.falta!.monto, closeTo(50, 0.001));
    });

    test('sin saldo inicial no hay saldo final ni aviso, solo el neto', () {
      final c = Calendario.armar([ev(23, TipoEvento.gasto, 500)]);
      expect(c.saldoFinal, isNull);
      expect(c.falta, isNull);
      expect(c.dias.single.saldo, -500);
    });
  });
}
