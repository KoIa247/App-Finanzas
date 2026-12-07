import 'enums.dart';
import 'movimiento.dart';

/// Los movimientos como CSV para Excel o Google Sheets.
///
/// Los montos van con signo (los gastos en negativo) para que una suma en la
/// hoja de calculo de lo mismo que la app. Los anulados no salen: para la
/// app no existen. Empieza con la marca UTF-8 que Excel necesita para leer
/// bien las tildes.
String movimientosACsv(
  List<Movimiento> movimientos, {
  required List<String> encabezados,
  required String Function(TipoMovimiento) nombreTipo,
  required String Function(String fuente) nombreFuente,
  Map<String, String> cuentas = const {},
}) {
  assert(encabezados.length == 13, 'Una columna por campo');
  final filas = [
    encabezados,
    for (final m in [...movimientos]..sort(_porFecha))
      if (m.estado != EstadoMovimiento.anulado)
        [
          m.fecha,
          m.hora,
          nombreTipo(m.tipo),
          m.comercio,
          m.categoria,
          m.subcategoria,
          _monto(_signo(m) * m.importe),
          m.moneda,
          _monto(_signo(m) * (m.importePen > 0 ? m.importePen : m.importe)),
          cuentas[m.cuentaId] ?? '',
          m.banco,
          nombreFuente(m.fuente),
          m.notas,
        ],
  ];
  return '\uFEFF${filas.map((f) => f.map(_celda).join(',')).join('\r\n')}\r\n';
}

int _porFecha(Movimiento a, Movimiento b) {
  final f = a.fecha.compareTo(b.fecha);
  return f != 0 ? f : a.hora.compareTo(b.hora);
}

/// Lo que sale de tu plata resta; lo que entra o solo se mueve, no.
double _signo(Movimiento m) => switch (m.tipo) {
      TipoMovimiento.gasto || TipoMovimiento.comision => -1,
      _ => 1,
    };

String _monto(double v) => v.toStringAsFixed(2);

/// Comillas solo cuando hacen falta, y las de adentro se duplican. Una
/// celda que empieza con = + - o @ se toma como formula en Excel: se le
/// antepone un apostrofo para que un comercio raro no se ejecute.
String _celda(String v) {
  var s = v;
  if (s.isNotEmpty && '=+-@'.contains(s[0]) && double.tryParse(s) == null) {
    s = "'$s";
  }
  final necesita = s.contains(',') ||
      s.contains('"') ||
      s.contains('\n') ||
      s.contains('\r');
  return necesita ? '"${s.replaceAll('"', '""')}"' : s;
}
