import 'programado.dart';

/// De donde sale un evento del Calendario. Ordena los del mismo dia: primero
/// lo que entra, despues lo que sale.
enum TipoEvento { ingreso, tarjeta, gasto, aporte, suscripcion }

/// Algo que va a pasar en los proximos dias.
class EventoCalendario {
  const EventoCalendario({
    required this.fecha,
    required this.tipo,
    required this.titulo,
    this.monto,
    this.recurrencia,
    this.programado,
    this.detalle = '',
  });

  final DateTime fecha;
  final TipoEvento tipo;
  final String titulo;

  /// Null cuando no hay importe confirmado: se muestra y no se cuenta.
  final double? monto;
  final Recurrencia? recurrencia;

  /// El programado del que sale, para poder editarlo.
  final Programado? programado;

  /// Un dato mas para la fila: la meta de un aporte, la tarjeta de un pago.
  final String detalle;

  bool get entra => tipo == TipoEvento.ingreso;
  bool get cuenta => monto != null && monto! > 0;
  double get efecto => !cuenta ? 0 : (entra ? monto! : -monto!);
}

/// Los eventos de un dia y lo que quedaria al terminarlo.
class DiaCalendario {
  const DiaCalendario({
    required this.fecha,
    required this.eventos,
    required this.saldo,
  });

  final DateTime fecha;
  final List<EventoCalendario> eventos;

  /// Saldo inicial mas todo lo confirmado hasta este dia. Sin saldo inicial,
  /// es lo que cambio desde hoy.
  final double saldo;
}

/// Los proximos dias, como los arma el prototipo.
class Calendario {
  Calendario._({
    required this.dias,
    required this.entra,
    required this.sale,
    required this.saldoInicial,
    required this.sinImporte,
    required this.falta,
  });

  /// Ordena los eventos, los agrupa por dia y lleva la cuenta.
  ///
  /// [saldoInicial] es lo que hay hoy en las cuentas. Puede ser null: el
  /// Calendario igual muestra lo que entra y sale, pero no inventa un saldo.
  factory Calendario.armar(
    List<EventoCalendario> eventos, {
    double? saldoInicial,
  }) {
    final ordenados = [...eventos]..sort((a, b) {
        final f = a.fecha.compareTo(b.fecha);
        return f != 0 ? f : a.tipo.index.compareTo(b.tipo.index);
      });

    var s = saldoInicial ?? 0;
    var entra = 0.0, sale = 0.0;
    var sinImporte = 0;
    ({DateTime fecha, double monto})? falta;
    final dias = <DiaCalendario>[];
    var actual = <EventoCalendario>[];
    DateTime? fechaActual;

    void cerrar() {
      if (fechaActual != null) {
        dias.add(DiaCalendario(fecha: fechaActual, eventos: actual, saldo: s));
      }
    }

    for (final e in ordenados) {
      if (fechaActual == null || e.fecha != fechaActual) {
        cerrar();
        fechaActual = e.fecha;
        actual = [];
      }
      actual.add(e);
      if (!e.cuenta) {
        sinImporte++;
        continue;
      }
      s += e.efecto;
      if (e.entra) {
        entra += e.monto!;
      } else {
        sale += e.monto!;
      }
      // El primer dia en que no alcanzaria. Solo con un saldo de verdad.
      if (saldoInicial != null && s < 0 && falta == null) {
        falta = (fecha: e.fecha, monto: -s);
      }
    }
    cerrar();

    return Calendario._(
      dias: dias,
      entra: entra,
      sale: sale,
      saldoInicial: saldoInicial,
      sinImporte: sinImporte,
      falta: falta,
    );
  }

  final List<DiaCalendario> dias;
  final double entra;
  final double sale;
  final double? saldoInicial;

  /// Cuantos eventos no tienen importe confirmado.
  final int sinImporte;

  /// Si en algun momento no alcanza: el dia y cuanto faltaria.
  final ({DateTime fecha, double monto})? falta;

  bool get vacio => dias.isEmpty;

  /// Al final del periodo, si todo sale como esta programado.
  double? get saldoFinal =>
      saldoInicial == null ? null : saldoInicial! + entra - sale;

  bool get hayIngresos =>
      dias.any((d) => d.eventos.any((e) => e.entra && e.cuenta));
}
