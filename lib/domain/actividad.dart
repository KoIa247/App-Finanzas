import 'enums.dart';
import 'movimiento.dart';

/// Que fechas del mes se miran en Actividad.
enum FechaActividad { mes, semana, hoy }

/// Que clase de movimiento se mira.
enum TipoActividad { todo, gastos, ingresos, transferencias }

/// De donde vino el movimiento.
enum FuenteActividad { todo, correo, aMano }

/// Los filtros de Actividad. Se aplican sobre el mes ya cargado: son pocos
/// cientos de filas y asi cada toque responde al instante.
class FiltroActividad {
  const FiltroActividad({
    this.texto = '',
    this.fecha = FechaActividad.mes,
    this.tipo = TipoActividad.todo,
    this.fuente = FuenteActividad.todo,
    this.categoria = '',
    this.soloDuplicados = false,
  });

  final String texto;
  final FechaActividad fecha;
  final TipoActividad tipo;
  final FuenteActividad fuente;
  final String categoria;

  /// Ver solo los movimientos que parecen repetidos.
  final bool soloDuplicados;

  /// Cuantos filtros del panel estan puestos. La busqueda no cuenta: se ve.
  int get activos =>
      (fecha != FechaActividad.mes ? 1 : 0) +
      (tipo != TipoActividad.todo ? 1 : 0) +
      (fuente != FuenteActividad.todo ? 1 : 0) +
      (categoria.isNotEmpty ? 1 : 0);

  bool get hayAlgo => activos > 0 || texto.trim().isNotEmpty || soloDuplicados;

  FiltroActividad copyWith({
    String? texto,
    FechaActividad? fecha,
    TipoActividad? tipo,
    FuenteActividad? fuente,
    String? categoria,
    bool? soloDuplicados,
  }) =>
      FiltroActividad(
        texto: texto ?? this.texto,
        fecha: fecha ?? this.fecha,
        tipo: tipo ?? this.tipo,
        fuente: fuente ?? this.fuente,
        categoria: categoria ?? this.categoria,
        soloDuplicados: soloDuplicados ?? this.soloDuplicados,
      );
}

bool _delCorreo(Movimiento m) => m.fuente == Fuente.email;

/// La categoria con la que se filtra: sin categoria es «Sin clasificar», como
/// en Plan.
String categoriaDeActividad(Movimiento m) =>
    m.categoria.isEmpty ? sinClasificar : m.categoria;

const sinClasificar = 'Sin clasificar';

bool _esIngreso(Movimiento m) =>
    m.tipo == TipoMovimiento.ingreso || m.tipo == TipoMovimiento.devolucion;

/// Si un movimiento coincide con lo que se escribio: comercio, categoria,
/// subcategoria, notas o monto. "148.7", "148,70" y "148" encuentran
/// S/ 148.70.
bool coincideBusqueda(Movimiento m, String texto) {
  final q = _sinTildes(texto.trim().toLowerCase());
  if (q.isEmpty) return true;
  final campos = [
    m.comercio,
    m.categoria,
    m.subcategoria,
    m.notas,
    m.descripcion
  ].map((x) => _sinTildes(x.toLowerCase()));
  if (campos.any((c) => c.contains(q))) return true;

  final numero = q.replaceAll(',', '.').replaceAll(RegExp(r'[^0-9.]'), '');
  if (numero.isEmpty || double.tryParse(numero) == null) return false;
  final monto = m.importe.toStringAsFixed(2);
  if (monto.startsWith(numero)) return true;
  // "148.7" contra "148.70".
  final valor = double.parse(numero);
  return (m.importe - valor).abs() < 0.005;
}

String _sinTildes(String s) => s
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ñ', 'n');

/// Lo que se ve con estos filtros. [hoy] es `yyyy-MM-dd` en Lima.
List<Movimiento> filtrarActividad(
  List<Movimiento> movs,
  FiltroActividad f, {
  required String hoy,
  Set<String> duplicados = const {},
}) {
  final h = DateTime.parse(hoy);
  final desdeSemana = h.subtract(const Duration(days: 6));
  return [
    for (final m in movs)
      if (_pasa(m, f, hoy, desdeSemana, duplicados)) m,
  ];
}

bool _pasa(
  Movimiento m,
  FiltroActividad f,
  String hoy,
  DateTime desdeSemana,
  Set<String> duplicados,
) {
  if (f.soloDuplicados && !duplicados.contains(m.id)) return false;
  switch (f.fecha) {
    case FechaActividad.mes:
      break;
    case FechaActividad.hoy:
      if (m.fecha != hoy) return false;
    case FechaActividad.semana:
      final d = DateTime.tryParse(m.fecha);
      if (d == null || d.isBefore(desdeSemana)) return false;
  }
  switch (f.tipo) {
    case TipoActividad.todo:
      break;
    case TipoActividad.gastos:
      if (m.tipo.esNeutro || _esIngreso(m)) return false;
    case TipoActividad.ingresos:
      if (!_esIngreso(m)) return false;
    case TipoActividad.transferencias:
      if (!m.tipo.esNeutro) return false;
  }
  switch (f.fuente) {
    case FuenteActividad.todo:
      break;
    case FuenteActividad.correo:
      if (!_delCorreo(m)) return false;
    case FuenteActividad.aMano:
      if (_delCorreo(m)) return false;
  }
  // Las transferencias no tienen categoria: no entran en ninguna.
  if (f.categoria.isNotEmpty &&
      (m.tipo.esNeutro || categoriaDeActividad(m) != f.categoria)) {
    return false;
  }
  return coincideBusqueda(m, f.texto);
}

/// Cuantos movimientos de cada fuente hay, para los chips del panel.
Map<FuenteActividad, int> contarFuentes(List<Movimiento> movs) {
  final correo = movs.where(_delCorreo).length;
  return {
    FuenteActividad.todo: movs.length,
    FuenteActividad.correo: correo,
    FuenteActividad.aMano: movs.length - correo,
  };
}

/// Las categorias que aparecen en el mes, en orden de aparicion. Las
/// transferencias no tienen categoria que filtrar.
List<String> categoriasDe(List<Movimiento> movs) {
  final out = <String>[];
  for (final m in movs) {
    if (m.tipo.esNeutro) continue;
    final c = categoriaDeActividad(m);
    if (!out.contains(c)) out.add(c);
  }
  return out;
}

/// Los movimientos que parecen cargados dos veces: mismo comercio y mismo
/// monto, en el mismo dia o en dias seguidos. No se borra nada solo: se
/// muestran para que decidas.
Set<String> posiblesDuplicados(List<Movimiento> movs) {
  final out = <String>{};
  final grupos = <String, List<Movimiento>>{};
  for (final m in movs) {
    if (m.tipo.esNeutro || m.comercio.trim().isEmpty) continue;
    final k = '${m.comercio.trim().toUpperCase()}|'
        '${m.moneda}|${m.importe.toStringAsFixed(2)}';
    grupos.putIfAbsent(k, () => []).add(m);
  }
  for (final g in grupos.values) {
    if (g.length < 2) continue;
    for (var i = 0; i < g.length; i++) {
      for (var j = i + 1; j < g.length; j++) {
        final a = DateTime.tryParse(g[i].fecha);
        final b = DateTime.tryParse(g[j].fecha);
        if (a == null || b == null) continue;
        if (a.difference(b).inDays.abs() <= 1) {
          out
            ..add(g[i].id)
            ..add(g[j].id);
        }
      }
    }
  }
  return out;
}

/// Un dia de la lista de Actividad.
class DiaActividad {
  const DiaActividad({required this.fecha, required this.movimientos});

  /// `yyyy-MM-dd`.
  final String fecha;
  final List<Movimiento> movimientos;

  /// Lo que entro menos lo que salio ese dia. Las transferencias no cuentan.
  double get neto => movimientos.fold(0.0, (a, m) => a + m.ingreso - m.gasto);
}

/// Agrupa por dia, del mas reciente al mas antiguo.
List<DiaActividad> agruparPorDia(List<Movimiento> movs) {
  final porDia = <String, List<Movimiento>>{};
  for (final m in movs) {
    porDia.putIfAbsent(m.fecha, () => []).add(m);
  }
  final dias = porDia.keys.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final d in dias) DiaActividad(fecha: d, movimientos: porDia[d]!),
  ];
}
