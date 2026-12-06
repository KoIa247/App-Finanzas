/// El perfil: lo que el usuario cuenta de si para que el plan se parezca a
/// su situacion. Todo es opcional y va a `config`, que es clave y valor.
abstract final class ClavesPerfil {
  static const nombre = 'perfil_nombre';
  static const nacimiento = 'perfil_nacimiento';
  static const ciudad = 'perfil_ciudad';
  static const ocupacion = 'perfil_ocupacion';
  static const ingreso = 'perfil_ingreso';
  static const tipoIngreso = 'perfil_tipo_ingreso';
  static const diaPago = 'perfil_dia_pago';
  static const hogar = 'perfil_hogar';
  static const dependientes = 'perfil_dependientes';
  static const objetivos = 'perfil_objetivos';

  /// Las nueve respuestas que cuentan para «Informacion completada», como en
  /// el v44. Los dependientes no: cero es una respuesta, no un hueco.
  static const contadas = [
    nombre,
    nacimiento,
    ciudad,
    ocupacion,
    ingreso,
    tipoIngreso,
    diaPago,
    hogar,
    objetivos,
  ];
}

/// Los valores que se guardan. Son claves estables, no textos: la pantalla
/// los traduce, y cambiar de idioma no puede dejar un perfil a medias.
const tiposIngreso = ['FIJO', 'VARIABLE', 'MIXTO'];
const hogares = ['SOLO', 'PAREJA', 'FAMILIA'];
const objetivosPerfil = ['SABER', 'AHORRAR', 'DEUDAS', 'INVERTIR', 'ANTOJOS'];

/// Lo que se guardo antes con el texto en castellano, llevado a su clave.
String normalizarOpcionPerfil(String v) => switch (v) {
      'Sueldo fijo' => 'FIJO',
      'Variable' => 'VARIABLE',
      'Mixto' => 'MIXTO',
      'Solo' => 'SOLO',
      'En pareja' => 'PAREJA',
      'Con familia' => 'FAMILIA',
      _ => v,
    };

/// Cuantas de las nueve estan respondidas.
int perfilLlenos(Map<String, String> config) => ClavesPerfil.contadas
    .where((k) => (config[k] ?? '').trim().isNotEmpty)
    .length;
