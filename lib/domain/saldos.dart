import 'catalogo.dart';
import 'enums.dart';
import 'movimiento.dart';

/// Tipos de cuenta que no se usan de inmediato: la CTS y los depositos a
/// plazo. Cuentan en el patrimonio, no en lo que tienes para gastar.
class TiposInmovilizados {
  static const cts = 'CTS';
  static const plazoFijo = 'PLAZO_FIJO';
  static const todos = {cts, plazoFijo, TipoCuenta.inversion};
}

/// El saldo de una cuenta, o la deuda de una tarjeta, y de donde sale.
class SaldoCuenta {
  const SaldoCuenta({
    required this.cuenta,
    required this.saldo,
    required this.inicial,
    required this.desde,
    required this.movido,
    required this.movimientos,
    required this.variacionMes,
    required this.anteriores,
  });

  final Cuenta cuenta;

  /// Null si no se sabe: una cuenta sin saldo inicial no se inventa en cero.
  /// En una tarjeta es la deuda: positivo es lo que debes.
  final double? saldo;
  final double inicial;

  /// Desde cuando cuenta lo registrado: la fecha (y hora) del saldo inicial
  /// o de la ultima confirmacion. Vacio si no hay.
  final String desde;

  /// Lo que cambio desde ese corte.
  final double movido;

  /// Cuantos movimientos lo movieron.
  final int movimientos;

  /// Lo que cambio en el mes que se mira, para la fila de la lista.
  final double variacionMes;

  /// Registros con fecha anterior al corte: cuentan en su mes, no mueven el
  /// saldo.
  final int anteriores;

  bool get esTarjeta => cuenta.esTarjetaCredito;
  bool get conocido => saldo != null;
  bool get inmovilizada => TiposInmovilizados.todos.contains(cuenta.tipo);

  /// Cuanto de la linea queda libre. Solo en tarjetas con linea.
  double? get disponibleLinea => esTarjeta && cuenta.lineaCredito > 0
      ? cuenta.lineaCredito - (saldo ?? 0)
      : null;
}

/// Las cuentas que llevan saldo propio. Las tarjetas de debito no: su plata
/// es la de la cuenta a la que estan atadas.
bool llevaSaldo(Cuenta c) =>
    c.activa && c.esPropia && c.tipo != TipoCuenta.tarjetaDebito;

/// El monto de [m] en la moneda de la cuenta. Sin un tipo de cambio que
/// sirva, null: no se mezclan libros.
double? _monto(Movimiento m, Cuenta c) {
  if (m.moneda == c.moneda) return m.importe;
  if (c.moneda == 'PEN' && m.importePen != 0) return m.importePen;
  return null;
}

/// Cuanto mueve [m] el saldo de [c]. En una tarjeta, cuanto mueve su deuda.
double efectoEn(Movimiento m, Cuenta c) {
  if (!m.esVivo) return 0;
  final v = _monto(m, c);
  if (v == null) return 0;
  final t = m.tipo;
  final sale = m.cuentaId == c.id;
  final entra = m.cuentaDestinoId == c.id && m.cuentaId != c.id;

  if (c.esTarjetaCredito) {
    if (sale) {
      return switch (t) {
        TipoMovimiento.gasto ||
        TipoMovimiento.comision ||
        TipoMovimiento.retiroEfectivo ||
        TipoMovimiento.transferencia =>
          v,
        TipoMovimiento.devolucion || TipoMovimiento.ingreso => -v,
        _ => 0,
      };
    }
    if (entra &&
        (t == TipoMovimiento.pagoTarjeta || t == TipoMovimiento.transferencia)) {
      return -v;
    }
    return 0;
  }

  if (sale) {
    return switch (t) {
      TipoMovimiento.ingreso ||
      TipoMovimiento.devolucion ||
      TipoMovimiento.retiroInversion =>
        v,
      _ => -v,
    };
  }
  if (entra &&
      (t == TipoMovimiento.transferencia ||
          t == TipoMovimiento.retiroEfectivo)) {
    return v;
  }
  return 0;
}

/// Si [m] ya estaba incluido en el saldo de corte [desde].
///
/// Es la regla del prototipo (v42 y v43): el saldo que escribes ya incluye
/// todo lo ocurrido hasta ese momento. Un registro anotado despues con una
/// fecha anterior cuenta en su mes, pero no vuelve a mover el saldo. Del
/// mismo dia cuenta solo lo anotado despues de confirmar.
bool antesDelCorte(Movimiento m, String desde) {
  if (desde.isEmpty) return false;
  final dia = desde.length >= 10 ? desde.substring(0, 10) : desde;
  if (m.fecha.compareTo(dia) < 0) return true;
  if (m.fecha.compareTo(dia) > 0) return false;
  // Mismo dia: si el corte no tiene hora, el dia entero va despues.
  if (desde.length <= 10) return false;
  return m.fechaCreacion.compareTo(desde) <= 0;
}

/// El saldo de [c] a partir de todos sus movimientos.
///
/// Una cuenta sin saldo inicial no tiene saldo conocido. Una tarjeta sin
/// deuda inicial arranca en cero y suma todo: sus compras y pagos llegan por
/// el correo del banco.
SaldoCuenta calcularSaldo(
  Cuenta c,
  List<Movimiento> movs, {
  required String periodo,
}) {
  final desde = c.fechaSaldoInicial;
  final tarjeta = c.esTarjetaCredito;
  var movido = 0.0, mes = 0.0;
  var n = 0, anteriores = 0;
  for (final m in movs) {
    final e = efectoEn(m, c);
    if (e == 0) continue;
    if (m.periodo == periodo) mes += e;
    if (antesDelCorte(m, desde)) {
      anteriores++;
      continue;
    }
    movido += e;
    n++;
  }
  final conocido = tarjeta || desde.isNotEmpty;
  return SaldoCuenta(
    cuenta: c,
    saldo: conocido ? c.saldoInicial + movido : null,
    inicial: c.saldoInicial,
    desde: desde,
    movido: movido,
    movimientos: n,
    variacionMes: mes,
    anteriores: anteriores,
  );
}

/// Lo que tienes menos lo que debes, en un libro.
class Patrimonio {
  const Patrimonio({
    required this.inmediato,
    required this.inmovilizado,
    required this.inversiones,
    required this.deudaTarjetas,
    required this.desconocidas,
  });

  factory Patrimonio.de(List<SaldoCuenta> saldos, {double inversiones = 0}) {
    var inm = 0.0, inmov = 0.0, deuda = 0.0;
    var desconocidas = 0;
    for (final s in saldos) {
      if (!s.conocido) {
        desconocidas++;
        continue;
      }
      if (s.esTarjeta) {
        deuda += s.saldo!;
      } else if (s.inmovilizada) {
        inmov += s.saldo!;
      } else {
        inm += s.saldo!;
      }
    }
    return Patrimonio(
      inmediato: inm,
      inmovilizado: inmov,
      inversiones: inversiones,
      deudaTarjetas: deuda,
      desconocidas: desconocidas,
    );
  }

  /// En cuentas que puedes usar hoy.
  final double inmediato;

  /// CTS y depositos a plazo.
  final double inmovilizado;
  final double inversiones;

  /// Lo que debes en tarjetas. Positivo.
  final double deudaTarjetas;

  /// Cuentas sin saldo conocido: no suman.
  final int desconocidas;

  double get activos => inmediato + inmovilizado + inversiones;
  double get neto => activos - deudaTarjetas;

  /// Que parte de lo que tienes puedes usar hoy.
  double get liquidez => activos > 0 ? inmediato / activos : 0;
}
