import 'package:flutter_test/flutter_test.dart';
import 'package:leep/domain/perfil.dart';

void main() {
  test('se cuentan las nueve respuestas, no los dependientes', () {
    expect(perfilLlenos(const {}), 0);
    expect(
      perfilLlenos(const {
        ClavesPerfil.nombre: 'Ana',
        ClavesPerfil.ciudad: ' ',
        ClavesPerfil.dependientes: '2',
        ClavesPerfil.objetivos: 'AHORRAR',
      }),
      2,
    );
  });

  test('lo guardado en castellano se lleva a su clave', () {
    expect(normalizarOpcionPerfil('Sueldo fijo'), 'FIJO');
    expect(normalizarOpcionPerfil('Con familia'), 'FAMILIA');
    expect(normalizarOpcionPerfil('MIXTO'), 'MIXTO');
  });
}
