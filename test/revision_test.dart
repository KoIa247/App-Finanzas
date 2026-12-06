import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leep/domain/enums.dart';
import 'package:leep/features/movimientos/detalle_movimiento.dart';
import 'package:leep/features/movimientos/editor_movimiento.dart';
import 'package:leep/l10n/app_localizations.dart';

/// Los motivos de revision se guardan como texto fijo en castellano: la
/// pantalla los traduce sin perder lo que viene detras (la tarjeta, el
/// nombre de la otra persona).
void main() {
  final en = lookupL10n(const Locale('en'));

  test('cada motivo conocido sale en el idioma de la app', () {
    expect(motivoL(en, MotivoRevision.sinCategoria), en.motSinCategoria);
    expect(motivoL(en, MotivoRevision.confirmarTransferencia),
        en.motTransferencia);
    expect(motivoL(en, ''), en.motRevisaDatos);
  });

  test('conserva lo que va detras del motivo', () {
    expect(motivoL(en, '${MotivoRevision.sinCuenta} ****7731'),
        en.motSinCuentaDe('****7731'));
    expect(motivoL(en, '${MotivoRevision.entradaAjena}JUAN PEREZ'),
        en.motEntradaAjena('JUAN PEREZ'));
  });

  test('varios motivos juntos se traducen uno por uno', () {
    const dos = '${MotivoRevision.sinCuenta} · ${MotivoRevision.sinCategoria}';
    expect(motivoL(en, dos), '${en.motSinCuenta} · ${en.motSinCategoria}');
  });

  test('un motivo desconocido se muestra tal cual', () {
    expect(motivoL(en, 'Algo nuevo'), 'Algo nuevo');
  });

  test('el catalogo que toca a cada tipo', () {
    expect(tipoCatalogo(TipoMovimiento.gasto), 'GASTO');
    expect(tipoCatalogo(TipoMovimiento.ingreso), 'INGRESO');
    expect(tipoCatalogo(TipoMovimiento.transferencia), 'NEUTRO');
    expect(tipoCatalogo(TipoMovimiento.devolucion), 'GASTO');
  });
}
