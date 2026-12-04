import 'dart:math' as math;

/// Que mueve un programado: plata que entra, que sale, o que pasa a una meta.
enum TipoProgramado {
  ingreso('INGRESO'),
  gasto('GASTO'),
  aporte('APORTE');

  const TipoProgramado(this.valor);

  final String valor;

  static TipoProgramado desde(Object? v) => TipoProgramado.values.firstWhere(
        (t) => t.valor == v,
        orElse: () => TipoProgramado.gasto,
      );
}

/// Cada cuanto se repite. Son las cuatro del prototipo.
enum Recurrencia {
  una('UNA'),
  mensual('MENSUAL'),
  quincenal('QUINCENAL'),
  anual('ANUAL');

  const Recurrencia(this.valor);

  final String valor;

  static Recurrencia desde(Object? v) => Recurrencia.values.firstWhere(
        (r) => r.valor == v,
        orElse: () => Recurrencia.mensual,
      );
}

/// Un movimiento que todavia no ocurre pero ya tiene fecha: el sueldo de
/// cada quincena, el alquiler, el aporte a una meta.
///
/// No crea ningun movimiento: es lo que el Calendario proyecta y lo que Plan
/// cuenta como comprometido. Cuando el sueldo llega, se registra como
/// siempre.
class Programado {
  const Programado({
    required this.id,
    required this.tipo,
    required this.nombre,
    required this.fecha,
    this.monto,
    this.moneda = 'PEN',
    this.recurrencia = Recurrencia.mensual,
    this.metaId = '',
    this.categoria = '',
    this.subcategoria = '',
    this.fechaCreacion = '',
  });

  final String id;
  final TipoProgramado tipo;
  final String nombre;

  /// La primera vez que ocurre, `yyyy-MM-dd`. De aqui salen el dia del mes y,
  /// en los anuales, el mes.
  final String fecha;

  /// Null si todavia no se sabe cuanto: el recibo de luz. Se muestra pero no
  /// entra en ninguna cuenta.
  final double? monto;
  final String moneda;
  final Recurrencia recurrencia;
  final String metaId;
  final String categoria;
  final String subcategoria;
  final String fechaCreacion;

  bool get conMonto => monto != null && monto! > 0;

  int get dia =>
      int.tryParse(fecha.length >= 10 ? fecha.substring(8, 10) : '') ?? 1;

  Map<String, Object?> toMap() => {
        'id': id,
        'tipo': tipo.valor,
        'nombre': nombre,
        'fecha': fecha,
        'monto': monto,
        'moneda': moneda,
        'recurrencia': recurrencia.valor,
        'meta_id': metaId,
        'categoria': categoria,
        'subcategoria': subcategoria,
        'fecha_creacion': fechaCreacion,
      };

  factory Programado.fromMap(Map<String, Object?> m) => Programado(
        id: (m['id'] ?? '') as String,
        tipo: TipoProgramado.desde(m['tipo']),
        nombre: (m['nombre'] ?? '') as String,
        fecha: (m['fecha'] ?? '') as String,
        monto: (m['monto'] as num?)?.toDouble(),
        moneda: (m['moneda'] ?? 'PEN') as String,
        recurrencia: Recurrencia.desde(m['recurrencia']),
        metaId: (m['meta_id'] ?? '') as String,
        categoria: (m['categoria'] ?? '') as String,
        subcategoria: (m['subcategoria'] ?? '') as String,
        fechaCreacion: (m['fecha_creacion'] ?? '') as String,
      );

  /// Las fechas en que ocurre entre [hoy] y [hoy] + [dias], las dos
  /// incluidas.
  ///
  /// Es `calOcurr` del prototipo. Un dia 31 cae el ultimo dia de los meses
  /// cortos. La quincena cae en su dia y quince dias despues (o antes), y
  /// puede caer antes de la primera fecha guardada si es su otra mitad.
  List<DateTime> ocurrencias(DateTime hoy, int dias) {
    final h = DateTime(hoy.year, hoy.month, hoy.day);
    final fin = h.add(Duration(days: dias));
    final p = DateTime.tryParse(fecha);
    if (p == null) return const [];
    final d0 = p.day;
    final base = recurrencia == Recurrencia.quincenal
        ? DateTime(p.year, p.month, p.day - 16)
        : DateTime(p.year, p.month, p.day);
    final out = <DateTime>[];
    void add(DateTime f) {
      if (!f.isBefore(h) &&
          !f.isAfter(fin) &&
          !f.isBefore(base) &&
          !out.contains(f)) {
        out.add(f);
      }
    }

    DateTime dm(int y, int m, int d) {
      final ultimo = DateTime(y, m + 1, 0).day;
      return DateTime(y, m, math.min(d, ultimo));
    }

    switch (recurrencia) {
      case Recurrencia.una:
        add(base);
      case Recurrencia.anual:
        for (final k in [0, 1]) {
          add(dm(h.year + k, base.month, d0));
        }
      case Recurrencia.mensual:
      case Recurrencia.quincenal:
        for (final k in [0, 1, 2]) {
          final m = h.month + k;
          add(dm(h.year, m, d0));
          if (recurrencia == Recurrencia.quincenal) {
            add(dm(h.year, m, d0 > 15 ? d0 - 15 : d0 + 15));
          }
        }
    }
    out.sort();
    return out;
  }

  /// La proxima fecha que cae en ese dia del mes, desde hoy. Si ya paso este
  /// mes, el que viene. Es como el prototipo arma la fecha al programar.
  static String desdeDia(DateTime hoy, int dia) {
    final h = DateTime(hoy.year, hoy.month, hoy.day);
    DateTime en(int y, int m) {
      final ultimo = DateTime(y, m + 1, 0).day;
      return DateTime(y, m, math.min(dia, ultimo));
    }

    var f = en(h.year, h.month);
    if (f.isBefore(h)) f = en(h.year, h.month + 1);
    return '${f.year.toString().padLeft(4, '0')}-'
        '${f.month.toString().padLeft(2, '0')}-'
        '${f.day.toString().padLeft(2, '0')}';
  }
}
