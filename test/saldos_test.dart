import 'package:flutter_test/flutter_test.dart';
import 'package:leep/domain/catalogo.dart';
import 'package:leep/domain/enums.dart';
import 'package:leep/domain/movimiento.dart';
import 'package:leep/domain/saldos.dart';

const _cta = Cuenta(
  id: 'bcp',
  nombre: 'BCP Ahorro',
  tipo: TipoCuenta.ahorros,
  saldoInicial: 1000,
  fechaSaldoInicial: '2026-11-10 09:00:00',
);
const _visa = Cuenta(
  id: 'visa',
  nombre: 'Visa',
  tipo: TipoCuenta.tarjetaCredito,
  lineaCredito: 5000,
);

Movimiento _m(
  String id,
  TipoMovimiento t,
  double v, {
  String fecha = '2026-11-15',
  String cuenta = 'bcp',
  String destino = '',
  String creado = '2026-11-15 10:00:00',
  EstadoMovimiento estado = EstadoMovimiento.ok,
}) =>
    Movimiento(
      id: id,
      fecha: fecha,
      tipo: t,
      importe: v,
      cuentaId: cuenta,
      cuentaDestinoId: destino,
      fechaCreacion: creado,
      estado: estado,
    );

void main() {
  group('saldo de una cuenta', () {
    test('saldo inicial mas lo registrado despues', () {
      final s = calcularSaldo(_cta, [
        _m('1', TipoMovimiento.ingreso, 3250),
        _m('2', TipoMovimiento.gasto, 150),
        _m('3', TipoMovimiento.transferencia, 500, destino: 'otra'),
      ], periodo: '2026-11');
      expect(s.saldo, 1000 + 3250 - 150 - 500);
      expect(s.movimientos, 3);
    });

    test('lo anterior al saldo cuenta en su mes pero no lo mueve', () {
      final s = calcularSaldo(_cta, [
        _m('1', TipoMovimiento.gasto, 80, fecha: '2026-11-05'),
        // Mismo dia, anotado antes de confirmar: ya estaba en el saldo.
        _m('2', TipoMovimiento.gasto, 20,
            fecha: '2026-11-10', creado: '2026-11-10 08:00:00'),
        // Mismo dia, anotado despues: si lo mueve.
        _m('3', TipoMovimiento.gasto, 30,
            fecha: '2026-11-10', creado: '2026-11-10 12:00:00'),
      ], periodo: '2026-11');
      expect(s.saldo, 970);
      expect(s.anteriores, 2);
      expect(s.variacionMes, -130);
    });

    test('sin saldo inicial, el saldo es desconocido y no cero', () {
      final s = calcularSaldo(
          const Cuenta(id: 'x', nombre: 'x', tipo: TipoCuenta.ahorros),
          [_m('1', TipoMovimiento.gasto, 10, cuenta: 'x')],
          periodo: '2026-11');
      expect(s.saldo, isNull);
    });

    test('una transferencia mueve las dos cuentas', () {
      final t = _m('1', TipoMovimiento.transferencia, 500, destino: 'bcp2');
      const otra = Cuenta(
        id: 'bcp2',
        nombre: 'Otra',
        tipo: TipoCuenta.cuentaCorriente,
        fechaSaldoInicial: '2026-11-01',
      );
      expect(efectoEn(t, _cta), -500);
      expect(efectoEn(t, otra), 500);
    });

    test('lo anulado no cuenta', () {
      final s = calcularSaldo(_cta, [
        _m('1', TipoMovimiento.gasto, 99, estado: EstadoMovimiento.anulado),
      ], periodo: '2026-11');
      expect(s.saldo, 1000);
    });
  });

  group('deuda de una tarjeta', () {
    test('las compras suben la deuda; el pago y la devolucion la bajan', () {
      final s = calcularSaldo(_visa, [
        _m('1', TipoMovimiento.gasto, 300, cuenta: 'visa'),
        _m('2', TipoMovimiento.gasto, 200, cuenta: 'visa'),
        _m('3', TipoMovimiento.devolucion, 50, cuenta: 'visa'),
        _m('4', TipoMovimiento.pagoTarjeta, 250, destino: 'visa'),
      ], periodo: '2026-11');
      expect(s.saldo, 300 + 200 - 50 - 250);
      expect(s.disponibleLinea, 5000 - 200);
    });

    test('el pago sale de la cuenta y no es un gasto nuevo en la tarjeta', () {
      final pago = _m('4', TipoMovimiento.pagoTarjeta, 250, destino: 'visa');
      expect(efectoEn(pago, _cta), -250);
      expect(efectoEn(pago, _visa), -250);
    });
  });

  group('patrimonio', () {
    test('suma lo que tienes y resta lo que debes', () {
      const cts = Cuenta(
        id: 'cts',
        nombre: 'CTS',
        tipo: TiposInmovilizados.cts,
        saldoInicial: 9000,
        fechaSaldoInicial: '2026-11-01',
      );
      final saldos = [
        calcularSaldo(_cta, const [], periodo: '2026-11'),
        calcularSaldo(cts, const [], periodo: '2026-11'),
        calcularSaldo(_visa, [_m('1', TipoMovimiento.gasto, 400, cuenta: 'visa')],
            periodo: '2026-11'),
        calcularSaldo(const Cuenta(id: 'z', nombre: 'z', tipo: TipoCuenta.ahorros),
            const [], periodo: '2026-11'),
      ];
      final p = Patrimonio.de(saldos, inversiones: 2000);
      expect(p.inmediato, 1000);
      expect(p.inmovilizado, 9000);
      expect(p.deudaTarjetas, 400);
      expect(p.neto, 1000 + 9000 + 2000 - 400);
      expect(p.desconocidas, 1);
      expect(p.liquidez, closeTo(1000 / 12000, 0.0001));
    });
  });
}
