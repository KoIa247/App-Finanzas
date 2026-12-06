import 'package:flutter_test/flutter_test.dart';
import 'package:leep/domain/actividad.dart';
import 'package:leep/domain/enums.dart';
import 'package:leep/domain/movimiento.dart';

/// Los filtros de Actividad: lo que se ve con cada uno y lo que se marca como
/// posible duplicado.
void main() {
  Movimiento mov(
    String id,
    String fecha, {
    String comercio = 'WONG',
    double importe = 148.70,
    TipoMovimiento tipo = TipoMovimiento.gasto,
    String categoria = 'Alimentación',
    String sub = 'Supermercado',
    String fuente = Fuente.email,
  }) =>
      Movimiento(
        id: id,
        fecha: fecha,
        comercio: comercio,
        importe: importe,
        tipo: tipo,
        categoria: categoria,
        subcategoria: sub,
        fuente: fuente,
      );

  const hoy = '2026-11-21';
  final movs = [
    mov('a', '2026-11-21'),
    mov('b', '2026-11-20',
        comercio: 'PRIMAX',
        importe: 96,
        categoria: 'Transporte',
        sub: 'Combustible'),
    mov('c', '2026-11-15',
        comercio: 'Sueldo',
        importe: 3250,
        tipo: TipoMovimiento.ingreso,
        categoria: '',
        sub: '',
        fuente: Fuente.manual),
    mov('d', '2026-11-10',
        comercio: 'Ahorro',
        importe: 500,
        tipo: TipoMovimiento.transferencia,
        categoria: '',
        sub: ''),
    mov('e', '2026-11-03',
        comercio: 'Café',
        importe: 12,
        categoria: '',
        sub: '',
        fuente: Fuente.manual),
  ];

  List<String> ids(FiltroActividad f) =>
      [for (final m in filtrarActividad(movs, f, hoy: hoy)) m.id];

  group('filtros', () {
    test('sin filtros se ve todo el mes', () {
      expect(ids(const FiltroActividad()), ['a', 'b', 'c', 'd', 'e']);
      expect(const FiltroActividad().activos, 0);
      expect(const FiltroActividad().hayAlgo, isFalse);
    });

    test('hoy y los ultimos 7 dias', () {
      expect(ids(const FiltroActividad(fecha: FechaActividad.hoy)), ['a']);
      expect(ids(const FiltroActividad(fecha: FechaActividad.semana)),
          ['a', 'b', 'c']);
    });

    test('gastos, ingresos y transferencias no se mezclan', () {
      expect(ids(const FiltroActividad(tipo: TipoActividad.gastos)),
          ['a', 'b', 'e']);
      expect(ids(const FiltroActividad(tipo: TipoActividad.ingresos)), ['c']);
      expect(ids(const FiltroActividad(tipo: TipoActividad.transferencias)),
          ['d']);
    });

    test('del correo o a mano', () {
      expect(ids(const FiltroActividad(fuente: FuenteActividad.aMano)),
          ['c', 'e']);
      expect(contarFuentes(movs), {
        FuenteActividad.todo: 5,
        FuenteActividad.correo: 3,
        FuenteActividad.aMano: 2,
      });
    });

    test('sin categoria es «Sin clasificar», como en Plan', () {
      expect(ids(const FiltroActividad(categoria: sinClasificar)), ['c', 'e']);
      // Las transferencias no ofrecen categoria.
      expect(categoriasDe(movs), ['Alimentación', 'Transporte', sinClasificar]);
    });

    test('cuenta los filtros del panel, no la busqueda', () {
      const f = FiltroActividad(
        texto: 'wong',
        tipo: TipoActividad.gastos,
        categoria: 'Transporte',
      );
      expect(f.activos, 2);
      expect(f.hayAlgo, isTrue);
    });
  });

  group('busqueda', () {
    test('por comercio, sin importar mayusculas ni tildes', () {
      expect(ids(const FiltroActividad(texto: 'primax')), ['b']);
      expect(ids(const FiltroActividad(texto: 'cafe')), ['e']);
      expect(ids(const FiltroActividad(texto: 'alimentacion')), ['a']);
    });

    test('por monto, con punto o con coma', () {
      expect(ids(const FiltroActividad(texto: '148.7')), ['a']);
      expect(ids(const FiltroActividad(texto: '148,70')), ['a']);
      expect(ids(const FiltroActividad(texto: '96')), ['b']);
    });
  });

  group('posibles duplicados', () {
    test('mismo comercio y monto en dias seguidos', () {
      final xs = [
        mov('a', '2026-11-21'),
        mov('b', '2026-11-20'),
        mov('c', '2026-11-12'),
      ];
      expect(posiblesDuplicados(xs), {'a', 'b'});
    });

    test('las transferencias y los montos distintos no cuentan', () {
      final xs = [
        mov('a', '2026-11-21', importe: 10),
        mov('b', '2026-11-21', importe: 11),
        mov('c', '2026-11-21', tipo: TipoMovimiento.transferencia),
        mov('d', '2026-11-21', tipo: TipoMovimiento.transferencia),
      ];
      expect(posiblesDuplicados(xs), isEmpty);
    });

    test('solo duplicados filtra a los marcados', () {
      final xs = [
        mov('a', '2026-11-21'),
        mov('b', '2026-11-21'),
        mov('x', '2026-11-21', comercio: 'PRIMAX', importe: 96),
      ];
      final d = posiblesDuplicados(xs);
      final vis = filtrarActividad(
        xs,
        const FiltroActividad(soloDuplicados: true),
        hoy: hoy,
        duplicados: d,
      );
      expect([for (final m in vis) m.id], ['a', 'b']);
    });
  });

  test('agrupa por dia, del mas reciente, con lo neto del dia', () {
    final dias = agruparPorDia([movs[4], movs[0], movs[2], movs[3]]);
    expect([for (final d in dias) d.fecha],
        ['2026-11-21', '2026-11-15', '2026-11-10', '2026-11-03']);
    expect(dias[0].neto, closeTo(-148.70, 0.001));
    expect(dias[1].neto, closeTo(3250, 0.001));
    // Una transferencia no es ni gasto ni ingreso.
    expect(dias[2].neto, 0);
  });
}
