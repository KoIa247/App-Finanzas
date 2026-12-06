import 'package:flutter_test/flutter_test.dart';
import 'package:leep/domain/finanzas.dart';
import 'package:leep/features/suscripciones/pantalla_suscripciones.dart';

void main() {
  test('cada suscripcion se muestra en la moneda en que se cobra', () {
    const netflix = Suscripcion(comercio: 'Netflix', importePromedio: 44.9);
    const spotify = Suscripcion(
      comercio: 'Spotify',
      importePromedio: 40,
      monedaOriginal: 'USD',
      importeOriginal: 10.99,
    );
    expect(mensualDe(netflix), 44.9);
    expect(mensualDe(spotify), 10.99);
  });

  test('la proxima es la que viene antes, dando la vuelta al mes', () {
    const a = Suscripcion(comercio: 'A', diaAproximado: 5);
    const b = Suscripcion(comercio: 'B', diaAproximado: 20);
    expect(proximaSuscripcion([a, b], 10)?.comercio, 'B');
    expect(proximaSuscripcion([a, b], 20)?.comercio, 'B');
    expect(proximaSuscripcion([a, b], 25)?.comercio, 'A');
    expect(proximaSuscripcion(const [], 25), isNull);
  });
}
