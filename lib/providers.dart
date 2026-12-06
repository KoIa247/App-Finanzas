import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/fechas.dart';
import '../data/db/base_datos.dart';
import '../data/fx/tipo_cambio.dart';
import '../data/gmail/autenticacion.dart';
import '../data/gmail/cliente_gmail.dart';
import '../data/ingesta/servicio_ingesta.dart';
import '../data/repos/dao.dart';
import '../data/repos/repositorio.dart';
import '../data/repos/vistas.dart';
import '../domain/actividad.dart';
import '../domain/catalogo.dart';
import '../domain/finanzas.dart';
import '../domain/meta.dart';
import '../domain/movimiento.dart';

// ============================================================================
//  INFRAESTRUCTURA
// ============================================================================

final baseDatosProvider = Provider<BaseDatos>((_) => BaseDatos.instancia);

final daoProvider = Provider<Dao>((ref) => Dao(ref.watch(baseDatosProvider)));

final tipoCambioProvider = Provider<ServicioTipoCambio>(
    (ref) => ServicioTipoCambio(ref.watch(daoProvider)));

final repositorioProvider = Provider<Repositorio>(
  (ref) => Repositorio(ref.watch(daoProvider), ref.watch(tipoCambioProvider)),
);

/// El cliente de Google. El `clientId` de iOS se inyecta desde
/// `Info.plist`; en Android sale del SHA-1 configurado en Google Cloud.
final autenticacionProvider =
    Provider<AutenticacionGmail>((_) => AutenticacionGmail());

final clienteGmailProvider = Provider<ClienteGmail>(
  (ref) => ClienteGmail(ref.watch(autenticacionProvider)),
);

final ingestaProvider = Provider<ServicioIngesta>(
  (ref) => ServicioIngesta(
    dao: ref.watch(daoProvider),
    gmail: ref.watch(clienteGmailProvider),
    fx: ref.watch(tipoCambioProvider),
  ),
);

final preferenciasProvider =
    FutureProvider<SharedPreferences>((_) => SharedPreferences.getInstance());

// ============================================================================
//  ESTADO DE LA APP
// ============================================================================

/// El periodo que se esta mirando. Es global: cambiarlo en el Dashboard tiene
/// que cambiarlo tambien en Presupuesto y en Movimientos.
final periodoProvider =
    NotifierProvider<PeriodoNotifier, String>(PeriodoNotifier.new);

class PeriodoNotifier extends Notifier<String> {
  @override
  String build() => periodoActual();

  void cambiar(String periodo) => state = periodo;
}

/// Si los montos van tapados. El ojo de la barra superior lo enciende.
///
/// Es para mirar la app en un sitio con gente al lado, no para proteger nada:
/// tapa lo que se ve, no lo que esta guardado.
final privacidadProvider =
    NotifierProvider<PrivacidadNotifier, bool>(PrivacidadNotifier.new);

class PrivacidadNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void alternar() => state = !state;
}

/// El libro que se esta mirando. Como el periodo, es global: cada moneda
/// lleva su propia contabilidad y la app siempre muestra una sola.
final monedaProvider =
    NotifierProvider<MonedaNotifier, String>(MonedaNotifier.new);

class MonedaNotifier extends Notifier<String> {
  @override
  String build() => 'PEN';

  void cambiar(String moneda) => state = moneda;

  void alternar() => state = state == 'PEN' ? 'USD' : 'PEN';
}

/// Cuanto agranda el usuario la interfaz.
///
/// Multiplica a lo que ya pida el telefono, no lo reemplaza: quien ya tiene
/// el sistema en letra grande no deberia tener que configurarlo dos veces.
final escalaProvider =
    NotifierProvider<EscalaNotifier, double>(EscalaNotifier.new);

class EscalaNotifier extends Notifier<double> {
  static const _clave = 'escala_texto';

  /// Hasta 1.6: pasado eso los tableros de cifras dejan de caber y la app se
  /// vuelve menos legible, no mas.
  static const minimo = 0.9;
  static const maximo = 1.6;

  @override
  double build() {
    _cargar();
    return 1;
  }

  Future<void> _cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getDouble(_clave);
    if (v != null) state = v.clamp(minimo, maximo);
  }

  Future<void> cambiar(double v) async {
    state = v.clamp(minimo, maximo);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_clave, state);
  }
}

/// Los interruptores de Accesibilidad, como en el v44. Solo estan los que la
/// app de verdad cumple: un interruptor que no cambia nada es peor que no
/// tenerlo.
class Accesibilidad {
  const Accesibilidad({
    this.animaciones = true,
    this.etiquetas = false,
    this.toque = false,
  });

  /// Las barras y anillos crecen al entrar. Apagado se suma a lo que pida
  /// el telefono, no lo reemplaza.
  final bool animaciones;

  /// Cada movimiento dice con palabras si es gasto o ingreso.
  final bool etiquetas;

  /// Filas y botones mas altos.
  final bool toque;

  Accesibilidad copyWith({bool? animaciones, bool? etiquetas, bool? toque}) =>
      Accesibilidad(
        animaciones: animaciones ?? this.animaciones,
        etiquetas: etiquetas ?? this.etiquetas,
        toque: toque ?? this.toque,
      );
}

final accesibilidadProvider =
    NotifierProvider<AccesibilidadNotifier, Accesibilidad>(
        AccesibilidadNotifier.new);

class AccesibilidadNotifier extends Notifier<Accesibilidad> {
  static const _animaciones = 'a11y_animaciones';
  static const _etiquetas = 'a11y_etiquetas';
  static const _toque = 'a11y_toque';

  @override
  Accesibilidad build() {
    _cargar();
    return const Accesibilidad();
  }

  Future<void> _cargar() async {
    final prefs = await SharedPreferences.getInstance();
    state = Accesibilidad(
      animaciones: prefs.getBool(_animaciones) ?? true,
      etiquetas: prefs.getBool(_etiquetas) ?? false,
      toque: prefs.getBool(_toque) ?? false,
    );
  }

  Future<void> poner(Accesibilidad a) async {
    state = a;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_animaciones, a.animaciones);
    await prefs.setBool(_etiquetas, a.etiquetas);
    await prefs.setBool(_toque, a.toque);
  }
}

final temaProvider =
    NotifierProvider<TemaNotifier, ThemeMode>(TemaNotifier.new);

class TemaNotifier extends Notifier<ThemeMode> {
  static const _clave = 'tema';

  /// Automatico de fabrica, como el prototipo v44 (`tema: 'auto'`): sigue
  /// al telefono. Quien prefiera otra cosa la elige en el cajon.
  @override
  ThemeMode build() {
    _cargar();
    return ThemeMode.system;
  }

  Future<void> _cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString(_clave);
    if (v == null) return;
    state = ThemeMode.values.firstWhere(
      (m) => m.name == v,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> cambiar(ThemeMode modo) async {
    state = modo;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_clave, modo.name);
  }
}

/// El idioma de la app. Castellano de fabrica: la app esta pensada para
/// Peru. El ingles es para quien lo prefiera, no una traduccion del telefono.
final idiomaProvider =
    NotifierProvider<IdiomaNotifier, Locale>(IdiomaNotifier.new);

class IdiomaNotifier extends Notifier<Locale> {
  static const _clave = 'idioma';
  static const espanol = Locale('es', 'PE');
  static const ingles = Locale('en');

  @override
  Locale build() {
    _cargar();
    return espanol;
  }

  Future<void> _cargar() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_clave) == 'en') state = ingles;
  }

  Future<void> cambiar(Locale l) async {
    state = l.languageCode == 'en' ? ingles : espanol;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_clave, state.languageCode);
  }
}

/// Estado de la sesion de Google.
final sesionProvider =
    AsyncNotifierProvider<SesionNotifier, bool>(SesionNotifier.new);

class SesionNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async => ref.watch(autenticacionProvider).reconectar();

  Future<void> entrar() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(autenticacionProvider).entrar(),
    );
  }

  Future<void> salir() async {
    await ref.read(autenticacionProvider).salir();
    state = const AsyncValue.data(false);
  }

  Future<void> desconectar() async {
    await ref.read(autenticacionProvider).desconectar();
    state = const AsyncValue.data(false);
  }
}

/// Se incrementa cada vez que algo cambia en la base. Las pantallas lo miran
/// para recargarse: es mas simple y mas confiable que invalidar a mano cada
/// provider desde cada formulario.
final revisionProvider =
    NotifierProvider<RevisionNotifier, int>(RevisionNotifier.new);

class RevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void refrescar() => state++;
}

// ============================================================================
//  DATOS DERIVADOS
// ============================================================================

final inicioProvider = FutureProvider<DatosInicio>((ref) {
  ref.watch(revisionProvider);
  return ref
      .watch(repositorioProvider)
      .inicio(ref.watch(periodoProvider), ref.watch(monedaProvider));
});

final planProvider = FutureProvider<DatosPlan>((ref) {
  ref.watch(revisionProvider);
  return ref
      .watch(repositorioProvider)
      .plan(ref.watch(periodoProvider), ref.watch(monedaProvider));
});

final calendarioProvider = FutureProvider<DatosCalendario>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(repositorioProvider).calendario(ref.watch(monedaProvider));
});

final proyeccionProvider = FutureProvider<DatosProyeccion>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(repositorioProvider).proyeccion(ref.watch(monedaProvider));
});

final miDineroProvider = FutureProvider<DatosMiDinero>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(repositorioProvider).miDinero(ref.watch(monedaProvider));
});

final deseosProvider = FutureProvider<DatosDeseos>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(repositorioProvider).deseos();
});

final insightsProvider = FutureProvider<DatosInsights>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(repositorioProvider).insights(ref.watch(monedaProvider));
});

final historialProvider = FutureProvider<DatosHistorial>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(repositorioProvider).historial(ref.watch(monedaProvider));
});

final cuentasProvider = FutureProvider<List<Cuenta>>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(daoProvider).cuentas();
});

final categoriasProvider = FutureProvider<List<Categoria>>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(daoProvider).categorias();
});

final reglasProvider = FutureProvider<List<Regla>>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(daoProvider).reglas();
});

/// La ultima cotizacion guardada, para mostrar en Fuentes de donde sale.
final ultimoTipoCambioProvider = FutureProvider((ref) {
  ref.watch(revisionProvider);
  return ref.watch(daoProvider).ultimoTipoCambio();
});

/// La ultima vez que se leyo el correo.
final ultimaLecturaCorreoProvider = FutureProvider((ref) {
  ref.watch(revisionProvider);
  return ref.watch(daoProvider).ultimaVez('sincronizar');
});

final remitentesProvider = FutureProvider<List<Remitente>>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(daoProvider).remitentes();
});

final periodosProvider = FutureProvider<List<String>>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(daoProvider).periodosDisponibles();
});

final pendientesProvider = FutureProvider<List<Movimiento>>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(daoProvider).pendientesRevision();
});

final configProvider = FutureProvider<Map<String, String>>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(daoProvider).config();
});

final plantillasProvider = FutureProvider<List<PlantillaIngreso>>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(daoProvider).plantillas();
});

final suscripcionesProvider = FutureProvider<List<Suscripcion>>((ref) {
  ref.watch(revisionProvider);
  return ref
      .watch(repositorioProvider)
      .suscripciones(ref.watch(monedaProvider));
});

final metasProvider = FutureProvider<List<AvanceMeta>>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(repositorioProvider).avancesMetas(
        ref.watch(periodoProvider),
        ref.watch(monedaProvider),
      );
});

final posicionesProvider = FutureProvider<List<PosicionInversion>>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(repositorioProvider).posiciones();
});

/// Los filtros de Actividad. Plan e Insights pueden dejar uno puesto antes de
/// llevarte ahi.
final filtroActividadProvider =
    NotifierProvider<FiltroActividadNotifier, FiltroActividad>(
        FiltroActividadNotifier.new);

class FiltroActividadNotifier extends Notifier<FiltroActividad> {
  @override
  FiltroActividad build() => const FiltroActividad();

  void poner(FiltroActividad f) => state = f;

  void limpiar() => state = const FiltroActividad();
}

/// Todo el mes del libro, sin filtrar: Actividad filtra en memoria.
final actividadProvider = FutureProvider<List<Movimiento>>((ref) {
  ref.watch(revisionProvider);
  return ref.watch(daoProvider).movimientos(FiltroMovimientos(
        periodo: ref.watch(periodoProvider),
        moneda: ref.watch(monedaProvider),
      ));
});

// ============================================================================
//  SINCRONIZACION
// ============================================================================

/// Lo que esta pasando con la sincronizacion, para que la interfaz lo muestre.
sealed class EstadoSync {
  const EstadoSync();
}

class SyncQuieto extends EstadoSync {
  const SyncQuieto();
}

class SyncCorriendo extends EstadoSync {
  const SyncCorriendo(this.mensaje);

  final String mensaje;
}

class SyncListo extends EstadoSync {
  const SyncListo(this.resultado);

  final ResultadoSync resultado;
}

class SyncFallo extends EstadoSync {
  const SyncFallo(this.mensaje);

  final String mensaje;
}

final syncProvider =
    NotifierProvider<SyncNotifier, EstadoSync>(SyncNotifier.new);

class SyncNotifier extends Notifier<EstadoSync> {
  @override
  EstadoSync build() => const SyncQuieto();

  Future<void> sincronizar({int? dias}) async {
    if (state is SyncCorriendo) return;
    state = const SyncCorriendo('Leyendo tus correos...');
    try {
      final r = await ref.read(ingestaProvider).sincronizar(dias: dias);
      state = r.error != null ? SyncFallo(r.error!) : SyncListo(r);
      if (r.huboAlgo) ref.read(revisionProvider.notifier).refrescar();
    } catch (e) {
      state = SyncFallo(e.toString());
    }
  }

  Future<void> historico(DateTime desde, DateTime hasta) async {
    if (state is SyncCorriendo) return;
    state = const SyncCorriendo('Procesando el historico...');
    try {
      final r =
          await ref.read(ingestaProvider).sincronizarHistorico(desde, hasta);
      state = r.error != null ? SyncFallo(r.error!) : SyncListo(r);
      ref.read(revisionProvider.notifier).refrescar();
    } catch (e) {
      state = SyncFallo(e.toString());
    }
  }

  void limpiar() => state = const SyncQuieto();
}
