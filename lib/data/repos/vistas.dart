import '../../core/fechas.dart';
import '../../domain/calendario.dart';
import '../../domain/deseo.dart';
import '../../domain/equilibrio.dart';
import '../../domain/proyeccion.dart';
import '../../domain/meta.dart';
import '../../domain/finanzas.dart';
import '../../domain/movimiento.dart';

/// Un corte de gasto por categoria, listo para el grafico.
class CorteCategoria {
  const CorteCategoria({
    required this.categoria,
    required this.monto,
    required this.color,
    this.icono = '',
    this.movimientos = 0,
  });

  final String categoria;
  final double monto;
  final String color;
  final String icono;
  final int movimientos;
}

/// Cuanto consumiste con cada tarjeta o cuenta este mes.
class ConsumoMedio {
  const ConsumoMedio({
    required this.cuentaId,
    required this.nombre,
    required this.tipo,
    required this.monto,
    this.ultimos4 = '',
    this.movimientos = 0,
    this.lineaCredito = 0,
    this.diaPago,
  });

  final String cuentaId;
  final String nombre;
  final String tipo;
  final double monto;
  final String ultimos4;
  final int movimientos;
  final double lineaCredito;
  final int? diaPago;

  bool get esTarjetaCredito => tipo == 'TARJETA_CREDITO';

  /// Cuanto de la linea llevas consumido. Solo tiene sentido en tarjetas.
  double get usoLinea =>
      lineaCredito > 0 ? (monto / lineaCredito).clamp(0.0, 1.0) : 0;
}

/// Un punto de la evolucion mensual.
class PuntoMes {
  const PuntoMes({
    required this.periodo,
    required this.ingresos,
    required this.gastos,
  });

  final String periodo;
  final double ingresos;
  final double gastos;

  double get ahorro => ingresos - gastos;
}

/// Un pago de tarjeta que se viene.
class ProximoPago {
  const ProximoPago({
    required this.cuentaId,
    required this.nombre,
    required this.diaPago,
    required this.diasRestantes,
    required this.consumoDelMes,
  });

  final String cuentaId;
  final String nombre;
  final int diaPago;
  final int diasRestantes;
  final double consumoDelMes;

  bool get urgente => diasRestantes <= 3;
}

/// Cuanta parte del mes esta cubierta por correos del banco.
///
/// Existe para ser honesto con el usuario: si un mes casi no tiene correos, sus
/// totales no estan bien y decirlo vale mas que mostrar un numero bonito.
class Cobertura {
  const Cobertura({
    required this.diasConMovimiento,
    required this.diasDelPeriodo,
    required this.movimientosPorCorreo,
    required this.movimientosManuales,
  });

  final int diasConMovimiento;
  final int diasDelPeriodo;
  final int movimientosPorCorreo;
  final int movimientosManuales;

  double get porcentaje =>
      diasDelPeriodo > 0 ? diasConMovimiento / diasDelPeriodo : 0;

  /// Por debajo de un tercio del mes, los totales no son confiables.
  bool get baja => porcentaje < 0.33 && movimientosPorCorreo < 5;
}

/// Tu posicion consolidada: lo que tienes menos lo que debes.
class PosicionConsolidada {
  const PosicionConsolidada({
    required this.fecha,
    required this.liquidezPen,
    required this.deudaPen,
    required this.inversionesPen,
    required this.neto,
    required this.tipoCambio,
    this.notas = '',
    this.hayFoto = true,
  });

  final String fecha;
  final double liquidezPen;
  final double deudaPen;
  final double inversionesPen;
  final double neto;
  final double tipoCambio;
  final String notas;

  /// Falso cuando el usuario todavia no registro ninguna foto.
  final bool hayFoto;
}

/// Todo lo que pinta el Dashboard, calculado de una sola pasada.
class DatosDashboard {
  const DatosDashboard({
    required this.periodo,
    required this.moneda,
    required this.ingresos,
    required this.gastos,
    required this.presupuestado,
    required this.porCategoria,
    required this.porMedio,
    required this.evolucion,
    required this.ultimos,
    required this.posicion,
    required this.avances,
    required this.proximosPagos,
    required this.suscripciones,
    required this.cobertura,
    required this.pendientes,
  });

  final String periodo;

  /// De que libro son estas cifras. No hay un total que junte los dos.
  final String moneda;

  final double ingresos;
  final double gastos;
  final double presupuestado;
  final List<CorteCategoria> porCategoria;
  final List<ConsumoMedio> porMedio;
  final List<PuntoMes> evolucion;
  final List<Movimiento> ultimos;
  final PosicionConsolidada posicion;
  final List<AvancePresupuesto> avances;
  final List<ProximoPago> proximosPagos;
  final List<Suscripcion> suscripciones;
  final Cobertura cobertura;
  final int pendientes;

  double get ahorro => ingresos - gastos;

  double get tasaAhorro => ingresos > 0 ? ahorro / ingresos : 0;

  double get presupuestoDisponible => presupuestado - gastos;

  double get consumoPresupuesto =>
      presupuestado > 0 ? gastos / presupuestado : 0;

  /// Cuanto te cuestan al anio las suscripciones que siguen activas.
  double get costoAnualSuscripciones => suscripciones
      .where((s) => s.activa)
      .fold(0.0, (a, s) => a + s.costoAnual);
}

/// Lo que pide atencion en Inicio. La interfaz arma el texto: aqui solo van
/// los datos, para que el idioma no viva en el repositorio.
enum TipoAlerta { tarjeta, excedido, revisar, suscripcion, impulso, deseo }

class AlertaInicio {
  const AlertaInicio({
    required this.tipo,
    required this.urgencia,
    this.nombre = '',
    this.monto = 0,
    this.dias = 0,
    this.cantidad = 0,
    this.nombres = const [],
    this.pct = 0,
  });

  final TipoAlerta tipo;

  /// Mas alto va primero. Las escalas son las del prototipo.
  final double urgencia;

  final String nombre;
  final double monto;
  final int dias;
  final int cantidad;
  final List<String> nombres;
  final double pct;
}

/// Todo lo que pinta Inicio, de una sola pasada.
class DatosInicio {
  const DatosInicio({
    required this.periodo,
    required this.moneda,
    required this.esActual,
    required this.dia,
    required this.diasDelMes,
    required this.equilibrio,
    required this.ingresosReales,
    required this.gastos,
    required this.ingresoSugerido,
    required this.alertas,
    required this.metaPrincipal,
    required this.hayMetas,
    required this.enBancos,
    required this.fechaBancos,
  });

  final String periodo;
  final String moneda;
  final bool esActual;

  /// Dia de hoy dentro del mes. En meses cerrados, el ultimo.
  final int dia;
  final int diasDelMes;

  final Equilibrio equilibrio;

  /// Lo que de verdad entro en el mes, para avisar si supera al plan.
  final double ingresosReales;

  /// Todo el gasto del mes, neto de devoluciones.
  final double gastos;

  /// Lo que entro el mes anterior. Es la sugerencia al fijar el ingreso.
  final double ingresoSugerido;

  final List<AlertaInicio> alertas;
  final AvanceMeta? metaPrincipal;
  final bool hayMetas;

  /// Liquidez del ultimo registro de Mi dinero en este libro. Null si nunca
  /// se registro.
  final double? enBancos;
  final String fechaBancos;

  int get diasRestantes => diasDelMes - dia + 1;

  LibreParaTi get libre => LibreParaTi.de(equilibrio);

  /// Sin ingreso planificado no hay de donde calcular nada.
  bool get sinDatos => !equilibrio.plan.tieneIngreso;
}

/// Una subcategoria dentro del plan del mes.
class SubPlan {
  const SubPlan({
    required this.subcategoria,
    required this.gastado,
    required this.pilar,
  });

  final String subcategoria;
  final double gastado;
  final Pilar pilar;
}

/// Una categoria dentro del plan del mes: lo gastado, su limite y en que
/// pilares cuenta cada subcategoria.
class CategoriaPlan {
  const CategoriaPlan({
    required this.categoria,
    required this.gastado,
    required this.limite,
    required this.subs,
    this.icono = '',
    this.color = '#A19786',
  });

  final String categoria;
  final double gastado;

  /// Cero es sin limite.
  final double limite;
  final List<SubPlan> subs;
  final String icono;
  final String color;

  bool get conLimite => limite > 0;
  bool get excedida => conLimite && gastado > limite + 0.005;
  double get disponible => limite - gastado;
  double get uso => limite > 0 ? gastado / limite : 0;

  double gastadoEn(Pilar p) =>
      subs.where((s) => s.pilar == p).fold(0.0, (a, s) => a + s.gastado);
}

/// Lo que ya tiene fecha este mes y todavia no paso, por pilar. Por ahora
/// son las suscripciones que faltan cobrar.
class Comprometido {
  const Comprometido({this.base = 0, this.disfrute = 0, this.impulso = 0});

  final double base;
  final double disfrute;
  final double impulso;

  double de(Pilar p) => switch (p) {
        Pilar.base => base,
        Pilar.disfrute => disfrute,
        Pilar.impulso => impulso,
      };
}

/// El resumen de suscripciones que Plan muestra en una fila.
class ResumenSuscripciones {
  const ResumenSuscripciones({
    this.activas = 0,
    this.mensual = 0,
    this.proxima = '',
    this.diasProxima = -1,
  });

  final int activas;
  final double mensual;
  final String proxima;

  /// -1 si no hay ninguna por cobrar este mes.
  final int diasProxima;
}

/// Todo lo que pinta Plan en «Este mes».
class DatosPlan {
  const DatosPlan({
    required this.periodo,
    required this.moneda,
    required this.esActual,
    required this.dia,
    required this.diasDelMes,
    required this.equilibrio,
    required this.reglas,
    required this.categorias,
    required this.comprometido,
    required this.movimientos,
    required this.sinClasificar,
    required this.suscripciones,
    required this.metas,
    required this.invertido,
    required this.gastoTotal,
    required this.hayLimitesAnteriores,
    required this.promedioGasto,
  });

  final String periodo;
  final String moneda;
  final bool esActual;
  final int dia;
  final int diasDelMes;
  final Equilibrio equilibrio;
  final ReglasPilar reglas;

  /// Todas las categorias con gasto o con limite, de mayor uso a menor.
  final List<CategoriaPlan> categorias;
  final Comprometido comprometido;

  /// Los gastos del mes, de mas reciente a mas antiguo.
  final List<Movimiento> movimientos;
  final int sinClasificar;
  final ResumenSuscripciones suscripciones;

  /// Las metas activas con lo que se les aporto este mes.
  final List<AvanceMeta> metas;

  /// Aportes a inversiones del mes.
  final double invertido;

  /// Todo lo gastado en el mes, con o sin limite.
  final double gastoTotal;

  /// Si el mes anterior tiene limites que se puedan copiar.
  final bool hayLimitesAnteriores;

  /// El gasto medio de los meses cerrados, para la fila de «Tu historia».
  final double promedioGasto;

  /// Que parte del mes ya paso. En un mes cerrado, todo.
  double get avance => dia / diasDelMes;

  Iterable<CategoriaPlan> get conLimite => categorias.where((c) => c.conLimite);
  Iterable<CategoriaPlan> get sinLimite =>
      categorias.where((c) => !c.conLimite && c.gastado > 0.004);

  double get asignado => conLimite.fold(0.0, (a, c) => a + c.limite);
  double get gastadoConLimite => conLimite.fold(0.0, (a, c) => a + c.gastado);
  double get gastadoSinLimite => sinLimite.fold(0.0, (a, c) => a + c.gastado);
  double get disponible => asignado - gastadoConLimite;

  List<CategoriaPlan> get excedidas =>
      conLimite.where((c) => c.excedida).toList();

  /// Lo que del ingreso planificado no tiene destino: ni limite ni Impulso.
  double get sinAsignar =>
      equilibrio.plan.ingreso - asignado - equilibrio.planDe(Pilar.impulso);

  /// Lo que queda de un pilar descontando tambien lo comprometido. La fila y
  /// su detalle dicen la misma cifra.
  double restoDe(Pilar p) =>
      equilibrio.planDe(p) - equilibrio.usado(p) - comprometido.de(p);

  /// Gastar mas de doce puntos por delante del avance del mes.
  bool ritmoAlto(Pilar p) =>
      esActual &&
      p != Pilar.impulso &&
      restoDe(p) >= 0 &&
      equilibrio.ejecucion(p) > avance + 0.12;

  Iterable<Movimiento> movimientosDe(Pilar p) => movimientos.where(
      (m) => p != Pilar.impulso && reglas.de(m.categoria, m.subcategoria) == p);
}

/// Un mes del historial: lo que entro contra lo que salio.
class MesHistorial {
  const MesHistorial({
    required this.periodo,
    required this.entro,
    required this.salio,
    this.ingresosPorTipo = const {},
  });

  final String periodo;
  final double entro;
  final double salio;

  /// Ingresos del mes por subcategoria, para nombrar los meses atipicos.
  final Map<String, double> ingresosPorTipo;

  double get quedo => entro - salio;
}

/// Un anio del historial.
class AnioHistorial {
  const AnioHistorial({
    required this.anio,
    required this.meses,
    required this.entro,
    required this.salio,
  });

  final int anio;

  /// Cuantos meses cerrados tiene. Doce es un anio completo.
  final int meses;
  final double entro;
  final double salio;

  double get quedo => entro - salio;
  double get tasa => entro > 0 ? quedo / entro : 0;
}

/// «Historial» de Plan: solo meses cerrados.
class DatosHistorial {
  const DatosHistorial({
    required this.moneda,
    required this.ultimos,
    required this.anios,
    required this.atipicos,
  });

  final String moneda;

  /// Los ultimos doce meses cerrados con movimientos, del mas viejo al mas
  /// nuevo.
  final List<MesHistorial> ultimos;
  final List<AnioHistorial> anios;

  /// Meses en que entro bastante mas de lo normal. En Peru casi siempre son
  /// la gratificacion y la CTS.
  final List<MesHistorial> atipicos;

  bool get vacio => ultimos.isEmpty;

  double get entroMedio =>
      vacio ? 0 : ultimos.fold(0.0, (a, m) => a + m.entro) / ultimos.length;
  double get salioMedio =>
      vacio ? 0 : ultimos.fold(0.0, (a, m) => a + m.salio) / ultimos.length;
  double get quedoMedio => entroMedio - salioMedio;
  double get tasaMedia => entroMedio > 0 ? quedoMedio / entroMedio : 0;

  MesHistorial? get mejor =>
      vacio ? null : ultimos.reduce((a, b) => b.quedo > a.quedo ? b : a);
  MesHistorial? get masAjustado =>
      vacio ? null : ultimos.reduce((a, b) => b.quedo < a.quedo ? b : a);
}

/// El Calendario de Plan: los proximos treinta dias de un libro.
class DatosCalendario {
  const DatosCalendario({
    required this.moneda,
    required this.calendario,
    required this.fechaSaldo,
    required this.pendientes,
    required this.metas,
  });

  final String moneda;
  final Calendario calendario;

  /// De cuando es el saldo inicial: el ultimo registro de Mi dinero. Vacio
  /// si no hay saldo.
  final String fechaSaldo;

  /// Movimientos del correo por revisar en este libro.
  final int pendientes;

  /// Las metas activas del libro, id -> nombre, para programar aportes.
  final Map<String, String> metas;
}

/// Lo que «Asi cerraras tu mes» necesita para calcular, con o sin escenario.
class DatosProyeccion {
  const DatosProyeccion({
    required this.periodo,
    required this.moneda,
    required this.dia,
    required this.diasDelMes,
    required this.gastos,
    required this.conocidos,
    required this.limites,
    required this.plan,
    required this.reglas,
    required this.ingresosReales,
    required this.ingresosFuturos,
    required this.aportesReales,
    required this.aportesFuturos,
    required this.fijos,
    required this.efectivoAlCierre,
    required this.sinImporte,
    required this.pendientes,
  });

  final String periodo;
  final String moneda;
  final int dia;
  final int diasDelMes;
  final List<GastoDelMes> gastos;
  final List<PagoConocido> conocidos;
  final Map<String, double> limites;
  final PlanEquilibrio plan;
  final ReglasPilar reglas;
  final double ingresosReales;
  final double ingresosFuturos;
  final double aportesReales;
  final double aportesFuturos;
  final Set<String> fijos;

  /// Saldo de hoy mas lo programado hasta fin de mes. Null sin saldo.
  final double? efectivoAlCierre;

  /// Pagos programados sin importe que no entran en la cuenta.
  final int sinImporte;
  final int pendientes;

  Proyeccion calcular([Escenario e = const Escenario()]) => Proyeccion.calcular(
        dia: dia,
        diasDelMes: diasDelMes,
        gastos: gastos,
        conocidos: conocidos,
        limites: limites,
        plan: plan,
        reglas: reglas,
        ingresosReales: ingresosReales,
        ingresosFuturos: ingresosFuturos,
        aportesReales: aportesReales,
        aportesFuturos: aportesFuturos,
        fijos: fijos,
        escenario: e,
      );

  /// Categorias con gasto y sin limite: cuentan contra el presupuesto total.
  List<String> get sinLimite => {
        for (final g in gastos)
          if (!limites.containsKey(g.categoria) &&
              g.categoria != 'Suscripciones')
            g.categoria,
      }.toList();
}

/// Lo que leen los Insights. Se generan en la interfaz, en su idioma.
class DatosInsights {
  const DatosInsights({
    required this.plan,
    required this.proyeccion,
    required this.calendario,
    required this.historial,
    required this.suscripciones,
    required this.vistos,
    required this.descartados,
  });

  final DatosPlan plan;
  final DatosProyeccion proyeccion;
  final DatosCalendario calendario;
  final DatosHistorial historial;

  /// Las suscripciones activas del libro con su monto en este libro.
  final List<({Suscripcion s, double monto})> suscripciones;

  /// id -> firma de lo ultimo que se vio o se descarto.
  final Map<String, String> vistos;
  final Map<String, String> descartados;
}

/// La lista de deseos y lo que ya se vio de cada uno.
class DatosDeseos {
  const DatosDeseos({required this.deseos, required this.vistos});

  final List<Deseo> deseos;

  /// id -> firma de la ultima novedad vista.
  final Map<String, String> vistos;

  List<Deseo> get activos => deseos.where((d) => !d.comprado).toList();
  List<Deseo> get planificados => deseos.where((d) => d.planificado).toList();
  List<Deseo> get comprados => deseos.where((d) => d.comprado).toList();

  /// Bajas o llegadas al objetivo que todavia no se vieron.
  List<Deseo> get novedades => activos
      .where((d) => d.hayNovedad && vistos[d.id] != d.firmaNovedad)
      .toList();

  List<Deseo> planificadosEn(String periodo, String moneda) => planificados
      .where((d) => d.moneda == moneda && periodoDe(d.planFecha) == periodo)
      .toList();
}

/// Lo que una compra le haria al plan de un mes. Es una simulacion: no
/// escribe nada.
class ImpactoDeseo {
  const ImpactoDeseo({
    required this.periodo,
    required this.moneda,
    required this.categoria,
    required this.limite,
    required this.limitePrestado,
    required this.gastado,
    required this.comprometido,
    required this.otrosPlanificados,
    required this.precio,
    required this.pilar,
    required this.restoPilar,
    required this.libre,
  });

  final String periodo;
  final String moneda;
  final String categoria;

  /// Cero si la categoria no tiene limite.
  final double limite;

  /// El limite es el del mes en curso porque ese mes aun no tiene uno.
  final bool limitePrestado;
  final double gastado;
  final double comprometido;
  final double otrosPlanificados;
  final double precio;
  final Pilar pilar;

  /// Lo que queda del pilar antes de la compra. Null sin ingreso planificado.
  final double? restoPilar;

  /// «Libre para ti» antes de la compra. Solo en el mes en curso.
  final double? libre;

  bool get conLimite => limite > 0;

  /// Lo que quedaria del limite despues de comprar.
  double get disponibleTras =>
      limite - gastado - comprometido - otrosPlanificados - precio;

  double? get pilarTras => restoPilar == null ? null : restoPilar! - precio;
  double? get libreTras => libre == null ? null : libre! - precio;

  /// El mensaje que manda, en el orden del prototipo: presupuesto, Libre
  /// para ti, pilar, cabe.
  VeredictoDeseo get veredicto {
    if (conLimite && disponibleTras < -0.005) return VeredictoDeseo.presupuesto;
    if (libreTras != null && libreTras! < -0.005) return VeredictoDeseo.libre;
    if (pilarTras != null && pilarTras! < -0.005) return VeredictoDeseo.pilar;
    return VeredictoDeseo.cabe;
  }
}

enum VeredictoDeseo { presupuesto, libre, pilar, cabe }
