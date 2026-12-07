import 'package:flutter_test/flutter_test.dart';
import 'package:leep/domain/enums.dart';
import 'package:leep/domain/exportar.dart';
import 'package:leep/domain/movimiento.dart';

const _enc = [
  'Fecha',
  'Hora',
  'Tipo',
  'Comercio',
  'Categoria',
  'Subcategoria',
  'Monto',
  'Moneda',
  'Monto en soles',
  'Cuenta',
  'Banco',
  'Origen',
  'Notas',
];

String _csv(List<Movimiento> movs) => movimientosACsv(
      movs,
      encabezados: _enc,
      nombreTipo: (t) => t.valor,
      nombreFuente: (f) => f,
      cuentas: const {'c1': 'BCP Visa'},
    );

void main() {
  test('los gastos restan, se ordena por fecha y los anulados no salen', () {
    final csv = _csv([
      const Movimiento(
          id: '2',
          fecha: '2026-12-05',
          tipo: TipoMovimiento.ingreso,
          importe: 3250,
          comercio: 'Sueldo'),
      const Movimiento(
          id: '1',
          fecha: '2026-12-01',
          tipo: TipoMovimiento.gasto,
          importe: 44.9,
          comercio: 'NETFLIX',
          cuentaId: 'c1'),
      const Movimiento(
          id: '3',
          fecha: '2026-12-02',
          tipo: TipoMovimiento.gasto,
          importe: 10,
          comercio: 'X',
          estado: EstadoMovimiento.anulado),
    ]);
    final filas = csv.substring(1).trim().split('\r\n');
    expect(csv.startsWith('\uFEFF'), isTrue);
    expect(filas, hasLength(3));
    expect(filas[1], contains('NETFLIX'));
    expect(filas[1], contains(',-44.90,'));
    expect(filas[1], contains('BCP Visa'));
    expect(filas[2], contains(',3250.00,'));
  });

  test('comas, comillas y formulas no rompen la hoja', () {
    final csv = _csv([
      const Movimiento(
          id: '1',
          fecha: '2026-12-01',
          tipo: TipoMovimiento.gasto,
          importe: 1,
          comercio: 'Tambo, "Larco"',
          notas: '=HYPERLINK("x")'),
    ]);
    expect(csv, contains('"Tambo, ""Larco"""'));
    expect(csv, contains('"\'=HYPERLINK(""x"")"'));
  });
}
