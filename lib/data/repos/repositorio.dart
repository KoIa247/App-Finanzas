import 'dart:convert';

import '../../core/fechas.dart';
import '../../core/numeros.dart';
import '../../core/texto.dart';
import '../../domain/catalogo.dart';
import '../../domain/enums.dart';
import '../../domain/calendario.dart';
import '../../domain/deseo.dart';
import '../../domain/equilibrio.dart';
import '../../domain/finanzas.dart';
import '../../domain/meta.dart';
import '../../domain/movimiento.dart';
import '../../domain/programado.dart';
import '../../domain/proyeccion.dart';
import '../../domain/saldos.dart';
import '../clasificador/motor_reglas.dart';
import '../clasificador/suscripciones.dart';
import '../fx/tipo_cambio.dart';
import '../parser/contexto.dart';
import 'dao.dart';
import 'vistas.dart';

/// La capa que la interfaz consume. Toma datos del [Dao] y los convierte en las
/// vistas que cada pantalla necesita.
class Repositorio {
  Repositorio(this.dao, this.fx);

  final Dao dao;
  final ServicioTipoCambio fx;

  // ==========================================================================
  //  DASHBOARD
  // ==========================================================================

  // ==========================================================================
  //  INICIO
  // ==========================================================================

  /// Inicio de un mes en un libro: tu equilibrio, «Libre para ti» y lo que
  /// necesita tu atencion.
  Future<DatosInicio> inicio(String periodo, String moneda) async {
    final m = await _mes(periodo, moneda);
    final config = m.config;
    final delMes = m.delMes;
    final metas = m.metas;
    final equilibrio = m.equilibrio;
    final actual = m.actual;
    final largo = m.largo;
    final dia = m.dia;
    final gastos = m.gastos;

    final anterior = await dao.movimientos(FiltroMovimientos(
      periodo: periodoAnterior(periodo),
      moneda: moneda,
      tipo: TipoMovimiento.ingreso,
    ));

    final alertas = actual
        ? await _alertasInicio(
            moneda: moneda,
            delMes: delMes,
            periodo: periodo,
            dia: dia,
            config: config,
            equilibrio: equilibrio,
            avanceMes: dia / largo,
          )
        : <AlertaInicio>[];

    // La caja: lo de uso inmediato con saldo conocido, la deuda de las
    // tarjetas y el ingreso programado que llega antes de fin de mes.
    final s = await saldosDe(moneda);
    final reservas = await dao.reservadoPorCuenta();
    final reservadoCtas = s.saldos
        .where((x) => !x.esTarjeta && !x.inmovilizada)
        .fold(0.0, (a, x) => a + (reservas[x.cuenta.id] ?? 0));
    final hayCaja = s.saldos.any((x) => !x.esTarjeta && !x.inmovilizada) &&
        s.saldos
            .where((x) => !x.esTarjeta && !x.inmovilizada)
            .every((x) => x.conocido);
    var porCobrar = 0.0;
    if (actual && hayCaja) {
      final cal = await calendario(moneda, dias: largo - dia);
      for (final d in cal.calendario.dias) {
        for (final e in d.eventos) {
          if (e.entra && e.cuenta) porCobrar += e.monto!;
        }
      }
    }

    final activas = metas.where((x) => x.meta.activa).toList();
    return DatosInicio(
      periodo: periodo,
      moneda: moneda,
      esActual: actual,
      dia: dia,
      diasDelMes: largo,
      equilibrio: equilibrio,
      ingresosReales: redondear(_suma(delMes, (m) => m.ingreso)),
      gastos: redondear(gastos),
      ingresoSugerido: redondear(_suma(anterior, (m) => m.ingreso)),
      alertas: alertas,
      metaPrincipal:
          activas.where((x) => !x.cumplida).firstOrNull ?? activas.firstOrNull,
      hayMetas: activas.isNotEmpty,
      enBancos: hayCaja ? redondear(s.patrimonio.inmediato) : null,
      cuentasSinSaldo: s.patrimonio.desconocidas,
      caja: hayCaja
          ? CajaLibre(
              enBancos: s.patrimonio.inmediato,
              deudaTarjetas: s.patrimonio.deudaTarjetas,
              porCobrar: redondear(porCobrar),
              reservado: redondear(reservadoCtas),
            )
          : null,
    );
  }

  /// Lo que Inicio y Plan calculan igual para un mes: el libro del mes, el
  /// equilibrio entre pilares y en que dia del mes se esta.
  Future<
      ({
        Map<String, String> config,
        ReglasPilar reglas,
        List<Movimiento> delMes,
        List<AvanceMeta> metas,
        double invertido,
        double gastos,
        Equilibrio equilibrio,
        bool actual,
        int dia,
        int largo,
      })> _mes(String periodo, String moneda) async {
    final config = await dao.config();
    final plan = PlanEquilibrio.desdeConfig(config, moneda);
    final reglas = ReglasPilar.desdeConfig(config[clavePilares]);

    final delMes = await dao.movimientos(
      FiltroMovimientos(periodo: periodo, moneda: moneda),
    );

    var base = 0.0, disfrute = 0.0, gastos = 0.0, invertido = 0.0;
    for (final m in delMes) {
      if (m.tipo == TipoMovimiento.aporteInversion && m.esVivo) {
        invertido += m.importe;
      }
      final g = m.gasto;
      if (g == 0) continue;
      gastos += g;
      if (reglas.de(m.categoria, m.subcategoria) == Pilar.disfrute) {
        disfrute += g;
      } else {
        base += g;
      }
    }

    final metas = await avancesMetas(periodo, moneda);
    final aportadoMetas = metas.fold(0.0, (a, x) => a + x.aportadoEnPeriodo);

    final hoy = hoyLima();
    final actual = periodo == periodoActual();
    final anio = int.tryParse(periodo.substring(0, 4)) ?? 2026;
    final mes = int.tryParse(periodo.substring(5, 7)) ?? 1;
    final largo = diasDelMes(anio, mes);

    return (
      config: config,
      reglas: reglas,
      delMes: delMes,
      metas: metas,
      invertido: redondear(invertido),
      gastos: redondear(gastos),
      equilibrio: Equilibrio(
        plan: plan,
        gastoBase: redondear(base),
        gastoDisfrute: redondear(disfrute),
        aportado: redondear(aportadoMetas + invertido),
      ),
      actual: actual,
      dia: actual ? (int.tryParse(hoy.substring(8, 10)) ?? 1) : largo,
      largo: largo,
    );
  }

  /// Las suscripciones activas del libro con lo que les toca este mes: si ya
  /// se cobraron y en cuantos dias viene el cobro si no.
  Future<List<({Suscripcion s, double monto, bool cobrada, int faltan})>>
      _suscripcionesDelMes(
    String moneda,
    String periodo,
    int dia,
    Map<String, String> config,
  ) async {
    final todos = await dao.movimientos(FiltroMovimientos(moneda: moneda));
    final subs = detectarSuscripciones(
      todos,
      forzadas: _lista(config['suscripciones_si']),
      excluidas: _lista(config['suscripciones_no']),
    ).where((s) => s.activa);
    return [
      for (final s in subs)
        (
          s: s,
          monto: s.monedaOriginal == moneda && s.importeOriginal > 0
              ? s.importeOriginal
              : s.importeUltimo,
          cobrada: periodoDe(s.ultimoCargo) == periodo,
          faltan: s.diaAproximado - dia,
        ),
    ];
  }

  // ==========================================================================
  //  PLAN
  // ==========================================================================

  /// Plan de un mes: limites por categoria, el equilibrio con su detalle por
  /// pilar y lo comprometido.
  Future<DatosPlan> plan(String periodo, String moneda) async {
    final m = await _mes(periodo, moneda);
    final reglas = m.reglas;

    final limites = <String, double>{};
    for (final l in await dao.presupuesto(periodo, moneda)) {
      limites[l.categoria] = (limites[l.categoria] ?? 0) + l.monto;
    }

    final estilo = <String, Categoria>{};
    for (final c in await dao.categorias(soloActivas: false)) {
      estilo.putIfAbsent(c.categoria, () => c);
    }

    final porCat = <String, double>{};
    final porSub = <String, Map<String, double>>{};
    final gastos = <Movimiento>[];
    var sinClasificar = 0;
    for (final x in m.delMes) {
      final g = x.gasto;
      if (g == 0) continue;
      if (g > 0) gastos.add(x);
      final cat = x.categoria.isEmpty ? 'Sin clasificar' : x.categoria;
      if (g > 0 && norm(cat) == 'SIN CLASIFICAR') sinClasificar++;
      porCat[cat] = (porCat[cat] ?? 0) + g;
      final subs = porSub.putIfAbsent(cat, () => {});
      subs[x.subcategoria] = (subs[x.subcategoria] ?? 0) + g;
    }

    final categorias = {...porCat.keys, ...limites.keys}.map((cat) {
      final subs = (porSub[cat] ?? {})
          .entries
          .where((e) => e.value.abs() > 0.004)
          .map((e) => SubPlan(
                subcategoria: e.key,
                gastado: redondear(e.value),
                pilar: reglas.de(cat, e.key),
              ))
          .toList()
        ..sort((a, b) => b.gastado.compareTo(a.gastado));
      return CategoriaPlan(
        categoria: cat,
        gastado: redondear(porCat[cat] ?? 0),
        limite: redondear(limites[cat] ?? 0),
        subs: subs,
        icono: estilo[cat]?.icono ?? '',
        color: estilo[cat]?.color ?? '#A19786',
      );
    }).toList()
      ..sort((a, b) {
        if (a.conLimite != b.conLimite) return a.conLimite ? -1 : 1;
        return a.conLimite
            ? b.uso.compareTo(a.uso)
            : b.gastado.compareTo(a.gastado);
      });

    // Lo comprometido: las suscripciones que este mes aun no se cobraron.
    // Solo tiene sentido en el mes en curso.
    final subsMes =
        await _suscripcionesDelMes(moneda, periodo, m.dia, m.config);
    var cBase = 0.0, cDisf = 0.0;
    var proxima = '';
    var diasProxima = -1;
    for (final x in subsMes) {
      if (!m.actual || x.cobrada || x.faltan < 0) continue;
      if (reglas.de(x.s.categoria, x.s.subcategoria) == Pilar.disfrute) {
        cDisf += x.monto;
      } else {
        cBase += x.monto;
      }
      if (diasProxima < 0 || x.faltan < diasProxima) {
        diasProxima = x.faltan;
        proxima = x.s.comercio;
      }
    }

    // Y lo programado en el Calendario que cae entre hoy y fin de mes. Un
    // ingreso no se compromete: es lo que llega.
    var cImp = 0.0;
    if (m.actual) {
      final hoy = DateTime.parse(hoyLima());
      final quedan = m.largo - m.dia;
      for (final x in await dao.programados(moneda)) {
        if (!x.conMonto || x.tipo == TipoProgramado.ingreso) continue;
        final veces = x.ocurrencias(hoy, quedan).length;
        if (veces == 0) continue;
        final monto = x.monto! * veces;
        if (x.tipo == TipoProgramado.aporte) {
          cImp += monto;
        } else if (reglas.de(x.categoria, x.subcategoria) == Pilar.disfrute) {
          cDisf += monto;
        } else {
          cBase += monto;
        }
      }
    }

    // El gasto medio de los meses cerrados, para «Tu historia».
    final todos = await dao.movimientos(FiltroMovimientos(moneda: moneda));
    final gastoMes = <String, double>{};
    for (final x in todos) {
      if (x.periodo.compareTo(periodoActual()) >= 0) continue;
      final g = x.gasto;
      if (g != 0) gastoMes[x.periodo] = (gastoMes[x.periodo] ?? 0) + g;
    }
    final cerrados = (gastoMes.keys.toList()..sort()).reversed.take(12);
    final promedio = cerrados.isEmpty
        ? 0.0
        : cerrados.fold(0.0, (a, k) => a + gastoMes[k]!) / cerrados.length;

    return DatosPlan(
      periodo: periodo,
      moneda: moneda,
      esActual: m.actual,
      dia: m.dia,
      diasDelMes: m.largo,
      equilibrio: m.equilibrio,
      reglas: reglas,
      categorias: categorias,
      comprometido: Comprometido(
        base: redondear(cBase),
        disfrute: redondear(cDisf),
        impulso: redondear(cImp),
      ),
      movimientos: gastos,
      sinClasificar: sinClasificar,
      suscripciones: ResumenSuscripciones(
        activas: subsMes.length,
        mensual: redondear(subsMes.fold(0.0, (a, x) => a + x.monto)),
        proxima: proxima,
        diasProxima: diasProxima,
      ),
      metas: m.metas.where((x) => x.meta.activa).toList(),
      invertido: m.invertido,
      gastoTotal: m.gastos,
      hayLimitesAnteriores:
          (await dao.presupuesto(periodoAnterior(periodo), moneda)).isNotEmpty,
      promedioGasto: redondear(promedio),
    );
  }

  // ==========================================================================
  //  CALENDARIO
  // ==========================================================================

  /// Los proximos [dias] de un libro: lo programado, las suscripciones y los
  /// pagos de tarjeta.
  Future<DatosCalendario> calendario(String moneda, {int dias = 30}) async {
    final config = await dao.config();
    final hoy = DateTime.parse(hoyLima());
    final periodo = periodoActual();
    final dia = hoy.day;
    final eventos = <EventoCalendario>[];

    final metas = {for (final x in await dao.metas(moneda)) x.id: x.nombre};
    final programados = await dao.programados(moneda);
    for (final x in programados) {
      final tipo = switch (x.tipo) {
        TipoProgramado.ingreso => TipoEvento.ingreso,
        TipoProgramado.gasto => TipoEvento.gasto,
        TipoProgramado.aporte => TipoEvento.aporte,
      };
      for (final f in x.ocurrencias(hoy, dias)) {
        eventos.add(EventoCalendario(
          fecha: f,
          tipo: tipo,
          titulo: x.nombre,
          monto: x.conMonto ? x.monto : null,
          recurrencia: x.recurrencia,
          programado: x,
          detalle: metas[x.metaId] ?? '',
        ));
      }
    }

    // Suscripciones: su dia de cada mes, salvo la de este mes si ya se cobro.
    final fin = hoy.add(Duration(days: dias));
    for (final x in await _suscripcionesDelMes(moneda, periodo, dia, config)) {
      for (final k in [0, 1, 2]) {
        if (k == 0 && x.cobrada) continue;
        final ultimo = DateTime(hoy.year, hoy.month + k + 1, 0).day;
        final f = DateTime(
            hoy.year, hoy.month + k, x.s.diaAproximado.clamp(1, ultimo));
        if (f.isBefore(hoy) || f.isAfter(fin)) continue;
        eventos.add(EventoCalendario(
          fecha: f,
          tipo: TipoEvento.suscripcion,
          titulo: x.s.comercio,
          monto: x.monto,
        ));
      }
    }

    // Pagos de tarjeta: la fecha se sabe, el monto es el del estado de cuenta
    // y esta app todavia no lo calcula. Se muestran sin importe.
    final cuentas = await dao.cuentas();
    final delMes = await dao
        .movimientos(FiltroMovimientos(periodo: periodo, moneda: moneda));
    final deEsteLibro =
        cuentas.where((c) => c.moneda == moneda).map((c) => c.id).toSet();
    for (final p in _proximosPagos(cuentas, delMes)) {
      if (!deEsteLibro.contains(p.cuentaId) || p.diasRestantes > dias) continue;
      eventos.add(EventoCalendario(
        fecha: hoy.add(Duration(days: p.diasRestantes)),
        tipo: TipoEvento.tarjeta,
        titulo: p.nombre,
      ));
    }

    final s = await saldosDe(moneda);
    final usables =
        s.saldos.where((x) => !x.esTarjeta && !x.inmovilizada).toList();
    final saldo = usables.isNotEmpty && usables.every((x) => x.conocido)
        ? redondear(s.patrimonio.inmediato)
        : null;

    return DatosCalendario(
      moneda: moneda,
      calendario: Calendario.armar(eventos, saldoInicial: saldo),
      fechaSaldo: saldo == null ? '' : hoyLima(),
      pendientes: (await dao.pendientesRevision())
          .where((x) => x.moneda == moneda)
          .length,
      metas: metas,
    );
  }

  // ==========================================================================
  //  PROYECCION
  // ==========================================================================

  /// Lo que necesita «Asi cerraras tu mes». Solo el mes en curso: un mes
  /// cerrado ya no se proyecta, se mira en el historial.
  Future<DatosProyeccion> proyeccion(String moneda) async {
    final periodo = periodoActual();
    final m = await _mes(periodo, moneda);

    final gastos = <GastoDelMes>[];
    var ingresos = 0.0;
    for (final x in m.delMes) {
      ingresos += x.ingreso;
      final g = x.gasto;
      if (g == 0) continue;
      gastos.add(GastoDelMes(
        dia: int.tryParse(
                x.fecha.length >= 10 ? x.fecha.substring(8, 10) : '') ??
            m.dia,
        categoria: x.categoria.isEmpty ? 'Sin clasificar' : x.categoria,
        subcategoria: x.subcategoria,
        monto: g,
        nombre: x.comercio.isNotEmpty ? x.comercio : x.descripcion,
      ));
    }

    final limites = <String, double>{};
    for (final l in await dao.presupuesto(periodo, moneda)) {
      limites[l.categoria] = (limites[l.categoria] ?? 0) + l.monto;
    }

    // Lo que viene de aqui a fin de mes sale del mismo Calendario.
    final cal = await calendario(moneda, dias: m.largo - m.dia);
    final conocidos = <PagoConocido>[];
    var ingresosFuturos = 0.0, aportesFuturos = 0.0, sinImporte = 0;
    final fijos = <String>{};
    for (final dia in cal.calendario.dias) {
      for (final e in dia.eventos) {
        if (e.tipo == TipoEvento.tarjeta) continue;
        if (!e.cuenta) sinImporte++;
        switch (e.tipo) {
          case TipoEvento.ingreso:
            ingresosFuturos += e.cuenta ? e.monto! : 0;
          case TipoEvento.aporte:
            aportesFuturos += e.cuenta ? e.monto! : 0;
          case TipoEvento.suscripcion:
          case TipoEvento.gasto:
            final p = e.programado;
            final cat = e.tipo == TipoEvento.suscripcion
                ? 'Suscripciones'
                : (p?.categoria.isNotEmpty == true ? p!.categoria : 'Otros');
            conocidos.add(PagoConocido(
              dia: e.fecha.day,
              titulo: e.titulo,
              categoria: cat,
              subcategoria: p?.subcategoria ?? '',
              monto: e.cuenta ? e.monto : null,
            ));
          case TipoEvento.tarjeta:
            break;
        }
      }
    }
    // Lo que tiene un pago programado es fijo: no marca ritmo.
    for (final x in await dao.programados(moneda)) {
      if (x.tipo != TipoProgramado.gasto || x.categoria.isEmpty) continue;
      fijos.add(x.subcategoria.isEmpty
          ? x.categoria
          : '${x.categoria}|${x.subcategoria}');
    }

    final saldo = cal.calendario.saldoInicial;
    return DatosProyeccion(
      periodo: periodo,
      moneda: moneda,
      dia: m.dia,
      diasDelMes: m.largo,
      gastos: gastos,
      conocidos: conocidos,
      limites: limites,
      plan: m.equilibrio.plan,
      reglas: m.reglas,
      ingresosReales: redondear(ingresos),
      ingresosFuturos: redondear(ingresosFuturos),
      aportesReales: m.equilibrio.aportado,
      aportesFuturos: redondear(aportesFuturos),
      fijos: fijos,
      efectivoAlCierre:
          saldo == null ? null : redondear(cal.calendario.saldoFinal!),
      sinImporte: sinImporte,
      pendientes: cal.pendientes,
    );
  }

  // ==========================================================================
  //  INSIGHTS
  // ==========================================================================

  static const claveInsightsVistos = 'insights_vistos';
  static const claveInsightsDescartados = 'insights_descartados';

  /// Todo lo que los Insights leen: el plan y la proyeccion del mes en
  /// curso, el calendario, el historial y las suscripciones.
  Future<DatosInsights> insights(String moneda) async {
    final periodo = periodoActual();
    final config = await dao.config();
    final hoy = DateTime.parse(hoyLima());
    final subs = await _suscripcionesDelMes(moneda, periodo, hoy.day, config);
    return DatosInsights(
      plan: await plan(periodo, moneda),
      proyeccion: await proyeccion(moneda),
      calendario: await calendario(moneda),
      historial: await historial(moneda),
      suscripciones: [for (final x in subs) (s: x.s, monto: x.monto)],
      vistos: _mapa(config[claveInsightsVistos]),
      descartados: _mapa(config[claveInsightsDescartados]),
    );
  }

  Map<String, String> _mapa(String? json) {
    if (json == null || json.isEmpty) return {};
    try {
      final m = jsonDecode(json);
      return m is Map ? m.map((k, v) => MapEntry('$k', '$v')) : {};
    } catch (_) {
      return {};
    }
  }

  Future<void> _guardarMapa(String clave, Map<String, String> m) =>
      dao.guardarConfig(clave, jsonEncode(m));

  /// Guarda la firma de lo que el usuario ya vio: lo que cambia vuelve a
  /// marcarse como nuevo.
  Future<void> marcarInsightsVistos(Map<String, String> firmas) async {
    final config = await dao.config();
    final m = _mapa(config[claveInsightsVistos])..addAll(firmas);
    await _guardarMapa(claveInsightsVistos, m);
  }

  /// Un insight descartado vuelve solo si sus datos cambian (otra firma).
  Future<void> descartarInsight(String id, String firma) async {
    final config = await dao.config();
    final m = _mapa(config[claveInsightsDescartados])..[id] = firma;
    await _guardarMapa(claveInsightsDescartados, m);
  }

  Future<void> restaurarInsight(String id) async {
    final config = await dao.config();
    final m = _mapa(config[claveInsightsDescartados])..remove(id);
    await _guardarMapa(claveInsightsDescartados, m);
  }

  // ==========================================================================
  //  LISTA DE DESEOS
  // ==========================================================================

  static const claveDeseosVistos = 'deseos_vistos';

  Future<DatosDeseos> deseos() async {
    final config = await dao.config();
    return DatosDeseos(
      deseos: await dao.deseos(),
      vistos: _mapa(config[claveDeseosVistos]),
    );
  }

  Future<void> guardarDeseo(Deseo d) => dao.guardarDeseo(d);

  Future<void> borrarDeseo(String id) => dao.borrarDeseo(id);

  Future<void> registrarPrecio(
    String deseoId,
    double precio, {
    Disponibilidad disponibilidad = Disponibilidad.sinDato,
    String? fecha,
  }) =>
      dao.guardarPrecio(PrecioDeseo(
        id: 'pr_${DateTime.now().microsecondsSinceEpoch}',
        deseoId: deseoId,
        fecha: fecha ?? hoyLima(),
        precio: redondear(precio),
        disponibilidad: disponibilidad,
      ));

  Future<void> borrarPrecio(String id) => dao.borrarPrecio(id);

  /// Lo que ya se vio de cada deseo: una novedad vista no vuelve a avisar
  /// hasta que llegue otro precio.
  Future<void> marcarDeseosVistos(Map<String, String> firmas) async {
    final config = await dao.config();
    final m = _mapa(config[claveDeseosVistos])..addAll(firmas);
    await _guardarMapa(claveDeseosVistos, m);
  }

  /// «Ya lo compre». Si [registrarGasto], crea el movimiento real con su
  /// categoria; si no, solo marca el deseo. Lo demas nunca mueve plata.
  Future<void> comprarDeseo(
    Deseo d, {
    required double monto,
    required String fecha,
    required bool registrarGasto,
    String categoria = '',
  }) async {
    var movId = '';
    if (registrarGasto) {
      final m = await crearMovimiento(
        tipo: TipoMovimiento.gasto,
        importe: monto,
        comercio: d.tienda.isNotEmpty ? d.tienda : d.nombre,
        descripcion: d.nombre,
        moneda: d.moneda,
        categoria: categoria,
        fecha: fecha,
      );
      movId = m.id;
    }
    await dao.guardarDeseo(d.copyWith(
      compradoFecha: fecha,
      compradoMonto: redondear(monto),
      compradoMovimiento: movId,
      planCategoria: categoria.isNotEmpty ? categoria : d.planCategoria,
    ));
  }

  /// Que haria la compra de [d] a [precio] en el mes [periodo], sin escribir
  /// nada: el presupuesto de su categoria, su pilar y, en el mes en curso,
  /// «Libre para ti».
  Future<ImpactoDeseo> impactoDeseo(
    Deseo d,
    String periodo,
    double precio,
  ) async {
    final moneda = d.moneda;
    final p = await plan(periodo, moneda);
    final actual = periodo == periodoActual();
    final cat = d.planCategoria.isNotEmpty ? d.planCategoria : 'Compras';
    final c = p.categorias.where((x) => x.categoria == cat).firstOrNull;

    // Un mes que todavia no llega no tiene limites propios: se toman los del
    // mes en curso, y se dice.
    var limite = c?.limite ?? 0;
    var prestado = false;
    if (limite <= 0 && !actual) {
      final hoy = await plan(periodoActual(), moneda);
      limite =
          hoy.categorias.where((x) => x.categoria == cat).firstOrNull?.limite ??
              0;
      prestado = limite > 0;
    }

    // Otras compras planificadas para ese mes y esa categoria.
    final otros = (await dao.deseos())
        .where((x) =>
            x.id != d.id &&
            x.planificado &&
            x.moneda == moneda &&
            periodoDe(x.planFecha) == periodo &&
            (x.planCategoria.isNotEmpty ? x.planCategoria : 'Compras') == cat)
        .fold(0.0, (a, x) => a + (x.precioEstimado ?? 0));

    final pilar = p.reglas.de(cat, '');
    double? libre;
    if (actual) libre = (await inicio(periodo, moneda)).libre.libre;

    return ImpactoDeseo(
      periodo: periodo,
      moneda: moneda,
      categoria: cat,
      limite: limite,
      limitePrestado: prestado,
      gastado: actual ? (c?.gastado ?? 0) : (c?.gastado ?? 0),
      comprometido: actual ? p.comprometido.de(pilar) : 0,
      otrosPlanificados: redondear(otros),
      precio: precio,
      pilar: pilar,
      restoPilar: p.equilibrio.plan.tieneIngreso ? p.restoDe(pilar) : null,
      libre: libre,
    );
  }

  // ==========================================================================
  //  MI DINERO
  // ==========================================================================

  /// El saldo de cada cuenta del libro y el patrimonio que suman.
  Future<({List<SaldoCuenta> saldos, Patrimonio patrimonio})> saldosDe(
    String moneda,
  ) async {
    final periodo = periodoActual();
    final cuentas = (await dao.cuentas())
        .where((c) => c.moneda == moneda && llevaSaldo(c))
        .toList();
    final movs = await dao.movimientos();
    final porCuenta = <String, List<Movimiento>>{};
    for (final m in movs) {
      porCuenta.putIfAbsent(m.cuentaId, () => []).add(m);
      if (m.cuentaDestinoId.isNotEmpty && m.cuentaDestinoId != m.cuentaId) {
        porCuenta.putIfAbsent(m.cuentaDestinoId, () => []).add(m);
      }
    }
    final saldos = [
      for (final c in cuentas)
        calcularSaldo(c, porCuenta[c.id] ?? const [], periodo: periodo),
    ];
    final inversiones = (await posiciones())
        .where((p) => p.moneda == moneda)
        .fold(0.0, (a, p) => a + p.valorActual);
    return (
      saldos: saldos,
      patrimonio: Patrimonio.de(saldos, inversiones: redondear(inversiones)),
    );
  }

  /// Mi dinero: patrimonio, cuentas, tarjetas con su ciclo.
  Future<DatosMiDinero> miDinero(String moneda) async {
    final s = await saldosDe(moneda);
    final hoy = DateTime.parse(hoyLima());
    final todas = await dao.cuentas();
    final movs = await dao.movimientos(FiltroMovimientos(moneda: moneda));
    final ciclos = <String, CicloTarjeta>{};
    for (final t in s.saldos.where((x) => x.esTarjeta)) {
      final c = t.cuenta;
      DateTime? cierre;
      if ((c.diaCierre ?? 0) > 0) {
        var f = DateTime(hoy.year, hoy.month, c.diaCierre!.clamp(1, 28));
        if (!f.isBefore(hoy)) f = DateTime(hoy.year, hoy.month - 1, f.day);
        cierre = f;
      }
      DateTime? pago;
      if ((c.diaPago ?? 0) > 0) {
        var f = DateTime(hoy.year, hoy.month, c.diaPago!.clamp(1, 28));
        if (f.isBefore(hoy)) f = DateTime(hoy.year, hoy.month + 1, f.day);
        pago = f;
      }
      final desde = cierre == null
          ? '${periodoActual()}-01'
          : '${cierre.year.toString().padLeft(4, '0')}-${cierre.month.toString().padLeft(2, '0')}-${cierre.day.toString().padLeft(2, '0')}';
      ciclos[c.id] = CicloTarjeta(
        ultimoCierre: cierre,
        proximoPago: pago,
        movimientos: movs
            .where((m) =>
                (m.cuentaId == c.id || m.cuentaDestinoId == c.id) &&
                m.fecha.compareTo(desde) > 0 &&
                efectoEn(m, c) != 0)
            .toList(),
      );
    }
    return DatosMiDinero(
      moneda: moneda,
      saldos: s.saldos,
      patrimonio: s.patrimonio,
      ciclos: ciclos,
      debito: todas
          .where((c) =>
              c.moneda == moneda &&
              c.activa &&
              c.tipo == TipoCuenta.tarjetaDebito)
          .toList(),
      ajenas: todas.where((c) => !c.esPropia && c.activa).length,
      reservado: await dao.reservadoPorCuenta(),
    );
  }

  /// «Confirmar saldo»: lo que ves en tu banco pasa a ser el punto de
  /// partida. Lo que registres despues con fecha anterior ya no lo mueve.
  Future<void> confirmarSaldo(Cuenta c, double saldo) => dao.guardarCuenta(
        c.copyWith(
          saldoInicial: redondear(saldo),
          fechaSaldoInicial: ahoraLima(),
        ),
      );

  /// Una transferencia entre tus cuentas: no es ingreso ni gasto.
  Future<Movimiento> transferir({
    required Cuenta origen,
    required Cuenta destino,
    required double monto,
    String? fecha,
  }) =>
      crearMovimiento(
        tipo: TipoMovimiento.transferencia,
        importe: monto,
        comercio: destino.nombre,
        descripcion: '${origen.nombre} → ${destino.nombre}',
        moneda: origen.moneda,
        categoria: 'Movimientos internos',
        subcategoria: 'Transferencia entre cuentas',
        cuentaId: origen.id,
        cuentaDestinoId: destino.id,
        medioPago: MedioPago.transferencia,
        fecha: fecha,
      );

  /// El pago de una tarjeta: baja la deuda y la cuenta de origen. No es un
  /// gasto nuevo: las compras ya contaron al hacerse.
  Future<void> pagarTarjeta({
    required Cuenta origen,
    required Cuenta tarjeta,
    required double monto,
    String? fecha,
  }) =>
      crearMovimiento(
        tipo: TipoMovimiento.pagoTarjeta,
        importe: monto,
        comercio: tarjeta.nombre,
        descripcion: '${origen.nombre} → ${tarjeta.nombre}',
        moneda: tarjeta.moneda,
        categoria: 'Movimientos internos',
        subcategoria: 'Pago de tarjeta',
        cuentaId: origen.id,
        cuentaDestinoId: tarjeta.id,
        medioPago: MedioPago.transferencia,
        fecha: fecha,
      );

  Future<void> guardarProgramado(Programado p) => dao.guardarProgramado(p);

  Future<void> borrarProgramado(String id) => dao.borrarProgramado(id);

  /// Mueve una subcategoria, o una categoria entera si [subcategoria] es
  /// null, a otro pilar. Mover la categoria entera borra lo que se habia
  /// decidido para cada una de sus subcategorias.
  Future<void> moverAPilar(
    String categoria,
    String? subcategoria,
    Pilar destino,
  ) async {
    final config = await dao.config();
    final ajustes =
        Map.of(ReglasPilar.desdeConfig(config[clavePilares]).ajustes);
    if (subcategoria == null) {
      ajustes.removeWhere((k, _) => k.startsWith('$categoria|'));
      ajustes[categoria] = destino;
    } else {
      ajustes['$categoria|$subcategoria'] = destino;
    }
    await dao.guardarConfig(clavePilares, ReglasPilar(ajustes).aConfig());
  }

  // ==========================================================================
  //  HISTORIAL
  // ==========================================================================

  /// Los meses cerrados de un libro: lo que entro contra lo que salio.
  Future<DatosHistorial> historial(String moneda) async {
    final todos = await dao.movimientos(FiltroMovimientos(moneda: moneda));
    final actual = periodoActual();
    final entro = <String, double>{};
    final salio = <String, double>{};
    final tipos = <String, Map<String, double>>{};
    for (final x in todos) {
      final p = x.periodo;
      if (p.compareTo(actual) >= 0) continue;
      if (x.ingreso > 0) {
        entro[p] = (entro[p] ?? 0) + x.ingreso;
        final t = tipos.putIfAbsent(p, () => {});
        final k = x.subcategoria.isEmpty ? 'Otros' : x.subcategoria;
        t[k] = (t[k] ?? 0) + x.ingreso;
      }
      final g = x.gasto;
      if (g != 0) salio[p] = (salio[p] ?? 0) + g;
    }

    final meses = ({...entro.keys, ...salio.keys}.toList()..sort())
        .map((p) => MesHistorial(
              periodo: p,
              entro: redondear(entro[p] ?? 0),
              salio: redondear(salio[p] ?? 0),
              ingresosPorTipo: tipos[p] ?? const {},
            ))
        .toList();
    final ultimos =
        meses.length > 12 ? meses.sublist(meses.length - 12) : meses;

    final porAnio = <int, List<MesHistorial>>{};
    for (final x in meses) {
      porAnio
          .putIfAbsent(int.parse(x.periodo.substring(0, 4)), () => [])
          .add(x);
    }
    final anios = porAnio.entries
        .map((e) => AnioHistorial(
              anio: e.key,
              meses: e.value.length,
              entro: redondear(e.value.fold(0.0, (a, x) => a + x.entro)),
              salio: redondear(e.value.fold(0.0, (a, x) => a + x.salio)),
            ))
        .toList()
      ..sort((a, b) => a.anio.compareTo(b.anio));

    // Atipico: entro al menos un 30 % mas que la mediana de los ultimos meses.
    final ordenados = ultimos.map((x) => x.entro).toList()..sort();
    final mediana = ordenados.isEmpty ? 0.0 : ordenados[ordenados.length ~/ 2];
    final atipicos = ultimos.length < 4
        ? <MesHistorial>[]
        : ultimos.where((x) => x.entro > mediana * 1.3 + 1).toList();

    return DatosHistorial(
      moneda: moneda,
      ultimos: ultimos,
      anios: anios,
      atipicos: atipicos,
    );
  }

  /// La clave de `config` donde se guardan los pilares que el usuario movio.
  static const clavePilares = 'pilares';

  /// Renombra un grupo de categorias y le cambia el color. Lo que el
  /// usuario habia decidido sobre sus pilares sigue al nuevo nombre.
  Future<void> renombrarGrupo({
    required String antes,
    required String nuevo,
    required String color,
  }) async {
    await dao.renombrarGrupo(antes: antes, nuevo: nuevo, color: color);
    if (antes == nuevo) return;
    final config = await dao.config();
    final reglas = ReglasPilar.desdeConfig(config[clavePilares]);
    if (reglas.ajustes.isEmpty) return;
    await dao.guardarConfig(
        clavePilares, reglas.renombrarGrupo(antes, nuevo).aConfig());
  }

  Future<void> guardarPlanEquilibrio(String moneda, PlanEquilibrio p) async {
    await dao.guardarConfig(
        PlanEquilibrio.claveIngreso(moneda), redondear(p.ingreso).toString());
    await dao.guardarConfig(PlanEquilibrio.clavePct(moneda), p.pctConfig);
  }

  /// Lo que pide atencion hoy, de lo mas urgente a lo menos. Las urgencias
  /// son las del prototipo, para que el orden se sienta igual.
  Future<List<AlertaInicio>> _alertasInicio({
    required String moneda,
    required String periodo,
    required List<Movimiento> delMes,
    required int dia,
    required Map<String, String> config,
    required Equilibrio equilibrio,
    required double avanceMes,
  }) async {
    final out = <AlertaInicio>[];
    final cuentas = await dao.cuentas();

    // Tarjetas con pago en los proximos diez dias y consumo en este libro.
    final deEsteLibro =
        cuentas.where((c) => c.moneda == moneda).map((c) => c.id).toSet();
    for (final p in _proximosPagos(cuentas, delMes)) {
      if (p.diasRestantes > 10 || p.consumoDelMes <= 0.005) continue;
      if (!deEsteLibro.contains(p.cuentaId)) continue;
      out.add(AlertaInicio(
        tipo: TipoAlerta.tarjeta,
        urgencia: p.diasRestantes <= 0 ? 100 : 92 - p.diasRestantes * 3.0,
        nombre: p.nombre,
        monto: p.consumoDelMes,
        dias: p.diasRestantes,
      ));
    }

    final excedidos =
        (await avancesPresupuesto(periodo, moneda)).where((a) => a.excedido);
    if (excedidos.isNotEmpty) {
      out.add(AlertaInicio(
        tipo: TipoAlerta.excedido,
        urgencia: 86,
        cantidad: excedidos.length,
        nombres: excedidos.map((a) => a.etiqueta).toList(),
        monto: redondear(
            excedidos.fold(0.0, (s, a) => s + a.gastado - a.presupuestado)),
      ));
    }

    final pendientes = (await dao.pendientesRevision())
        .where((m) => m.moneda == moneda)
        .length;
    if (pendientes > 0) {
      out.add(AlertaInicio(
        tipo: TipoAlerta.revisar,
        urgencia: 80,
        cantidad: pendientes,
      ));
    }

    // Suscripciones que se cobran en los proximos siete dias y que este mes
    // todavia no pasaron.
    final proximas = <AlertaInicio>[];
    for (final x in await _suscripcionesDelMes(moneda, periodo, dia, config)) {
      if (x.cobrada || x.faltan < 0 || x.faltan > 7) continue;
      proximas.add(AlertaInicio(
        tipo: TipoAlerta.suscripcion,
        urgencia: 62 - x.faltan * 4.0,
        nombre: x.s.comercio,
        monto: x.monto,
        dias: x.faltan,
      ));
    }
    proximas.sort((a, b) => a.dias.compareTo(b.dias));
    out.addAll(proximas.take(3));

    // Lista de deseos: un precio que bajo o llego al objetivo y no se vio.
    final des = await deseos();
    final nov = des.novedades.where((d) => d.moneda == moneda).toList();
    if (nov.isNotEmpty) {
      out.add(AlertaInicio(
        tipo: TipoAlerta.deseo,
        urgencia: 40,
        nombre: nov.first.nombre,
        cantidad: nov.length,
        monto: nov.first.ultimo?.precio ?? 0,
        pct: nov.first.baja,
        nombres: [nov.first.id],
      ));
    }

    // Impulso pendiente, solo pasada la mitad del mes: antes es normal.
    final pendiente = equilibrio.impulsoPendiente;
    if (equilibrio.plan.tieneIngreso && pendiente > 0.005 && avanceMes >= 0.5) {
      final plan = equilibrio.planDe(Pilar.impulso);
      out.add(AlertaInicio(
        tipo: TipoAlerta.impulso,
        urgencia: 34,
        monto: redondear(pendiente),
        pct: plan > 0 ? equilibrio.aportado / plan : 0,
      ));
    }

    out.sort((a, b) => b.urgencia.compareTo(a.urgencia));
    return out;
  }

  double _suma(List<Movimiento> movs, double Function(Movimiento) f) =>
      movs.fold(0.0, (a, m) => a + f(m));

  List<String> _lista(String? v) => (v ?? '')
      .split(',')
      .map((x) => x.trim())
      .where((x) => x.isNotEmpty)
      .toList();

  /// Los pagos de tarjeta que se vienen, ordenados por cercania.
  List<ProximoPago> _proximosPagos(
    List<Cuenta> cuentas,
    List<Movimiento> delMes,
  ) {
    final hoy = hoyLima();
    final dia = int.tryParse(hoy.substring(8, 10)) ?? 1;
    final anio = int.tryParse(hoy.substring(0, 4)) ?? 2026;
    final mes = int.tryParse(hoy.substring(5, 7)) ?? 1;
    final largoMes = diasDelMes(anio, mes);

    final consumo = <String, double>{};
    for (final m in delMes) {
      if (m.gasto <= 0 || m.cuentaId.isEmpty) continue;
      consumo[m.cuentaId] = (consumo[m.cuentaId] ?? 0) + m.gasto;
    }

    final out = cuentas
        .where((c) => c.esTarjetaCredito && c.activa && (c.diaPago ?? 0) > 0)
        .map((c) {
      final diaPago = c.diaPago!;
      // Si el dia de pago de este mes ya paso, el proximo es el del mes que
      // viene: se cuentan los dias que faltan para cerrar el mes mas ese dia.
      final faltan =
          diaPago >= dia ? diaPago - dia : (largoMes - dia) + diaPago;
      return ProximoPago(
        cuentaId: c.id,
        nombre: c.nombre,
        diaPago: diaPago,
        diasRestantes: faltan,
        consumoDelMes: redondear(consumo[c.id] ?? 0),
      );
    }).toList()
      ..sort((a, b) => a.diasRestantes.compareTo(b.diasRestantes));
    return out;
  }

  /// Arma un presupuesto con el promedio de los ultimos meses.
  ///
  /// Es lo que el onboarding ofrece de entrada: un presupuesto sacado de lo
  /// que uno ya gasta pesa mas que uno inventado, porque no hay que adivinar
  /// cifras y la primera comparacion ya tiene sentido.
  ///
  /// Devuelve cuantas lineas escribio. Cero significa que no habia historial
  /// suficiente, y entonces no se inventa nada.
  Future<int> presupuestoDesdeHistorial({
    required String periodo,
    required String moneda,
    int meses = 3,
  }) async {
    final periodos = <String>[];
    var p = periodoAnterior(periodo);
    for (var i = 0; i < meses; i++) {
      periodos.add(p);
      p = periodoAnterior(p);
    }

    final gastos = <String, double>{};
    final vistos = <String, Set<String>>{};
    for (final per in periodos) {
      final movs = await dao.movimientos(
        FiltroMovimientos(periodo: per, moneda: moneda),
      );
      for (final m in movs) {
        final g = m.gasto;
        if (g <= 0 || m.categoria.isEmpty) continue;
        gastos[m.categoria] = (gastos[m.categoria] ?? 0) + g;
        vistos.putIfAbsent(m.categoria, () => {}).add(per);
      }
    }
    if (gastos.isEmpty) return 0;

    final lineas = <LineaPresupuesto>[];
    gastos.forEach((cat, total) {
      // Se divide entre los meses en que esa categoria aparecio, no entre
      // todos: una categoria que solo existe desde el mes pasado no deberia
      // salir con un tercio de su gasto real.
      final n = vistos[cat]?.length ?? 1;
      final promedio = redondear(total / n);
      if (promedio > 0) {
        lineas.add(LineaPresupuesto(
          periodo: periodo,
          categoria: cat,
          moneda: moneda,
          monto: promedio,
          notas: 'Sugerido con tus ultimos $n mes(es)',
        ));
      }
    });

    if (lineas.isEmpty) return 0;
    await dao.guardarPresupuesto(periodo, moneda, lineas);
    return lineas.length;
  }

  // ==========================================================================
  //  SUSCRIPCIONES
  // ==========================================================================

  /// Las suscripciones detectadas en un libro.
  ///
  /// No se guardan en ninguna tabla: salen de mirar el historial cada vez. Un
  /// cargo que se repite cada mes con el mismo monto y cerca del mismo dia es
  /// una suscripcion aunque nadie la haya declarado, y si deja de repetirse
  /// deja de serlo sola.
  Future<List<Suscripcion>> suscripciones(String moneda) async {
    final config = await dao.config();
    final movs = await dao.movimientos(FiltroMovimientos(moneda: moneda));
    return detectarSuscripciones(
      movs,
      forzadas: _lista(config['suscripciones_si']),
      excluidas: _lista(config['suscripciones_no']),
    );
  }

  /// Marca un comercio como suscripcion o como algo que no lo es.
  ///
  /// Se guarda en config y no en el movimiento: la decision es sobre el
  /// comercio entero, no sobre el cargo de un mes.
  Future<void> marcarSuscripcion(String comercio, {required bool esta}) async {
    final config = await dao.config();
    final si = _lista(config['suscripciones_si']).toSet();
    final no = _lista(config['suscripciones_no']).toSet();
    final c = comercio.trim();
    if (c.isEmpty) return;

    if (esta) {
      si.add(c);
      no.remove(c);
    } else {
      no.add(c);
      si.remove(c);
    }
    await dao.guardarConfig('suscripciones_si', si.join(','));
    await dao.guardarConfig('suscripciones_no', no.join(','));
  }

  // ==========================================================================
  //  METAS
  // ==========================================================================

  /// Las metas de un libro con sus cuentas hechas.
  Future<List<AvanceMeta>> avancesMetas(String periodo, String moneda) async {
    final metas = await dao.metas(moneda);
    if (metas.isEmpty) return const [];
    final aportes = await dao.aportesPorMeta(moneda, periodo);

    final out = metas
        .map((m) => AvanceMeta(
              meta: m,
              ahorrado: redondear(aportes.total[m.id] ?? 0),
              aportadoEnPeriodo: redondear(aportes.periodo[m.id] ?? 0),
              reservado: redondear(aportes.reservado[m.id] ?? 0),
            ))
        .toList();

    // Las cumplidas bajan: lo que importa es lo que todavia falta.
    out.sort((a, b) {
      if (a.cumplida != b.cumplida) return a.cumplida ? 1 : -1;
      return a.meta.orden.compareTo(b.meta.orden);
    });
    return out;
  }

  /// Anota un aporte. No toca el presupuesto: sale del ahorro del mes.
  ///
  /// Tres maneras, como en el prototipo:
  /// - [reservaEn]: la plata se queda en esa cuenta, apartada. No cambia el
  ///   saldo ni el patrimonio; deja de contar como libre.
  /// - [desde] y [hacia]: se movio a otra cuenta tuya. Se registra la
  ///   transferencia.
  /// - Sin cuenta: solo se anota, como antes.
  Future<void> aportarAMeta({
    required String metaId,
    required double importe,
    required String moneda,
    String? fecha,
    String notas = '',
    Cuenta? reservaEn,
    Cuenta? desde,
    Cuenta? hacia,
  }) async {
    final f = fecha ?? hoyLima();
    var movId = '';
    if (desde != null && hacia != null) {
      final m = await transferir(
          origen: desde, destino: hacia, monto: importe, fecha: f);
      movId = m.id;
    }
    await dao.aportarAMeta(AporteMeta(
      id: 'ap_${DateTime.now().microsecondsSinceEpoch}',
      metaId: metaId,
      fecha: f,
      importe: redondear(importe),
      moneda: moneda,
      notas: notas,
      tipo: reservaEn != null ? TipoAporte.reserva : TipoAporte.aporte,
      cuentaId: reservaEn?.id ?? desde?.id ?? '',
      movimientoId: movId,
    ));
  }

  /// Libera una reserva: la plata vuelve a estar libre en su cuenta y deja
  /// de contar para la meta. Un aporte movido no se deshace aqui: la
  /// transferencia fue real.
  Future<void> borrarAporte(String id) => dao.borrarAporte(id);

  Future<List<AporteMeta>> aportesDe(String metaId) => dao.aportesDe(metaId);

  /// La meta pasa a ser «tu proximo salto»: la primera de la lista.
  Future<void> hacerPrincipal(Meta m, List<Meta> todas) async {
    final minimo =
        todas.fold<int>(m.orden, (a, x) => x.orden < a ? x.orden : a);
    await dao.guardarMeta(m.copyWith(orden: minimo - 1));
  }

  Future<void> guardarMeta(Meta m) => dao.guardarMeta(m);

  Future<void> archivarMeta(String id) => dao.archivarMeta(id);

  Future<Meta> crearMeta({
    required String nombre,
    required double objetivo,
    required String moneda,
    String fechaLimite = '',
    double aporteSugerido = 0,
    String icono = '',
    String color = '#1E5A37',
  }) async {
    final m = Meta(
      id: 'meta_${DateTime.now().microsecondsSinceEpoch}',
      nombre: nombre.trim(),
      objetivo: redondear(objetivo),
      moneda: moneda,
      fechaLimite: fechaLimite,
      aporteSugerido: redondear(aporteSugerido),
      icono: icono,
      color: color,
      fechaCreacion: hoyLima(),
    );
    await dao.guardarMeta(m);
    return m;
  }

  // ==========================================================================
  //  PRESUPUESTO
  // ==========================================================================

  Future<List<AvancePresupuesto>> avancesPresupuesto(
    String periodo,
    String moneda,
  ) async {
    final lineas = await dao.presupuesto(periodo, moneda);
    final movs = await dao.movimientos(
      FiltroMovimientos(periodo: periodo, moneda: moneda),
    );
    final categorias = await dao.categorias();

    // La primera subcategoria por orden es la que le presta cara a la
    // categoria. Con un mapa por comprension ganaba la ultima, asi que
    // Vivienda salia con la caja de herramientas de Mantenimiento y
    // Transporte con su llave inglesa. El Resumen ya tomaba la primera: esto
    // lo deja igual en las dos pantallas.
    final estilo = <String, Categoria>{};
    for (final c in categorias) {
      estilo.putIfAbsent(c.categoria, () => c);
    }

    // El gasto se acumula por categoria y tambien por categoria+subcategoria,
    // porque una linea de presupuesto puede apuntar a cualquiera de las dos.
    final porCategoria = <String, double>{};
    final porSub = <String, double>{};
    for (final m in movs) {
      final g = m.gasto;
      if (g == 0) continue;
      porCategoria[m.categoria] = (porCategoria[m.categoria] ?? 0) + g;
      porSub['${m.categoria}|${m.subcategoria}'] =
          (porSub['${m.categoria}|${m.subcategoria}'] ?? 0) + g;
    }

    return lineas.map((l) {
      final gastado = l.subcategoria.isEmpty
          ? (porCategoria[l.categoria] ?? 0)
          : (porSub[l.clave] ?? 0);
      final c = estilo[l.categoria];
      return AvancePresupuesto(
        categoria: l.categoria,
        subcategoria: l.subcategoria,
        presupuestado: l.monto,
        gastado: redondear(gastado),
        icono: c?.icono ?? '',
        color: c?.color ?? '#94A3B8',
      );
    }).toList()
      ..sort((a, b) => b.porcentaje.compareTo(a.porcentaje));
  }

  /// Registra un ingreso a partir de una plantilla.
  Future<Movimiento> registrarIngreso({
    required PlantillaIngreso plantilla,
    required double monto,
    String? fecha,
    String notas = '',
  }) async {
    final config = await dao.config();
    final respaldoTc =
        double.tryParse(config['tc_por_defecto'] ?? '3.75') ?? 3.75;
    final f = fecha ?? hoyLima();
    final n = await dao.ultimoNumeroMovimiento() + 1;

    final mov = Movimiento(
      id: 'MOV-${pad(n, 6)}',
      fecha: f,
      hora: horaLima(),
      tipo: TipoMovimiento.ingreso,
      importe: redondear(monto),
      moneda: plantilla.moneda,
      comercio: plantilla.nombre,
      descripcion: 'Ingreso registrado desde la app',
      categoria: plantilla.categoria,
      subcategoria: plantilla.subcategoria,
      cuentaId: plantilla.cuentaId,
      medioPago: MedioPago.transferencia,
      importePen: redondear(await fx.aSoles(monto, plantilla.moneda,
          fecha: f, respaldo: respaldoTc)),
      fuente: Fuente.manual,
      notas: notas,
      fechaCreacion: ahoraLima(),
      fechaModificacion: ahoraLima(),
      modificadoPor: 'USUARIO',
    );

    await dao.guardarMovimiento(mov);
    return mov;
  }

  // ==========================================================================
  //  MOVIMIENTOS MANUALES
  // ==========================================================================

  /// Crea un movimiento a mano (el gasto en efectivo es el caso tipico).
  Future<Movimiento> crearMovimiento({
    required TipoMovimiento tipo,
    required double importe,
    required String comercio,
    String moneda = 'PEN',
    String categoria = '',
    String subcategoria = '',
    String cuentaId = '',
    String cuentaDestinoId = '',
    String medioPago = MedioPago.efectivo,
    String descripcion = '',
    String notas = '',
    String? fecha,
  }) async {
    final config = await dao.config();
    final respaldoTc =
        double.tryParse(config['tc_por_defecto'] ?? '3.75') ?? 3.75;
    final f = fecha ?? hoyLima();
    final n = await dao.ultimoNumeroMovimiento() + 1;

    // Un gasto manual sin categoria pasa igual por las reglas: si escribiste
    // "Wong" no tiene sentido preguntarte de que categoria es.
    var cat = categoria;
    var sub = subcategoria;
    if (cat.isEmpty) {
      final motor = MotorReglas(await dao.reglas());
      final crudo = MovimientoCrudo(
        comercio: comercio,
        descripcion: descripcion,
        tipo: tipo,
        importe: importe,
        moneda: moneda,
        medioPago: medioPago,
        cuentaId: cuentaId,
      );
      motor.aplicar(crudo);
      aplicarCategoriaPorTipo(crudo);
      cat = crudo.categoria;
      sub = crudo.subcategoria;
    }

    final mov = Movimiento(
      id: 'MOV-${pad(n, 6)}',
      fecha: f,
      hora: horaLima(),
      tipo: tipo,
      importe: redondear(importe),
      moneda: moneda,
      comercio: comercio,
      descripcion: descripcion,
      categoria: cat,
      subcategoria: sub,
      cuentaId: cuentaId,
      cuentaDestinoId: cuentaDestinoId,
      medioPago: medioPago,
      importePen: redondear(
          await fx.aSoles(importe, moneda, fecha: f, respaldo: respaldoTc)),
      fuente: Fuente.manual,
      notas: notas,
      fechaCreacion: ahoraLima(),
      fechaModificacion: ahoraLima(),
      modificadoPor: 'USUARIO',
    );

    await dao.guardarMovimiento(mov);
    return mov;
  }

  /// Guarda una correccion del usuario y aprende de ella.
  ///
  /// Este es el ciclo que hace que el sistema mejore solo: corriges una vez la
  /// categoria de un comercio y la proxima vez ya llega bien clasificado.
  Future<void> corregirMovimiento(
    Movimiento original, {
    required String categoria,
    required String subcategoria,
    TipoMovimiento? tipo,
    bool? recurrente,
    String? comercio,
    double? importe,
    String? notas,
    bool aprender = true,
  }) async {
    final config = await dao.config();
    final respaldoTc =
        double.tryParse(config['tc_por_defecto'] ?? '3.75') ?? 3.75;

    final nuevoImporte = importe ?? original.importe;
    final actualizado = original.copyWith(
      categoria: categoria,
      subcategoria: subcategoria,
      tipo: tipo ?? original.tipo,
      recurrente: recurrente ?? original.recurrente,
      comercio: comercio ?? original.comercio,
      importe: redondear(nuevoImporte),
      importePen: redondear(await fx.aSoles(nuevoImporte, original.moneda,
          fecha: original.fecha,
          tipoCambio: original.tipoCambio,
          respaldo: respaldoTc)),
      notas: notas ?? original.notas,
      // Corregir la categoria resuelve justamente la duda que lo trajo a la
      // bandeja, asi que el movimiento sale de revision.
      estado: EstadoMovimiento.ok,
      motivoRevision: '',
      fechaModificacion: ahoraLima(),
      modificadoPor: 'USUARIO',
    );

    await dao.guardarMovimiento(actualizado);
    if (aprender) {
      await aprenderDeCorreccion(actualizado);
    }
  }

  /// Crea o actualiza la regla del comercio corregido.
  Future<String?> aprenderDeCorreccion(Movimiento m) async {
    final patron = patronAprendido(m.comercio);
    if (patron.isEmpty) return null;

    final existentes = await dao.reglas();
    for (final r in existentes) {
      if (norm(r.campo) == 'COMERCIO' && norm(r.valor) == patron) {
        await dao.guardarRegla(r.copyWith(
          categoria: m.categoria,
          subcategoria: m.subcategoria,
          recurrente: m.recurrente,
          activa: true,
        ));
        return r.id;
      }
    }

    final id = await dao.siguienteIdRegla();
    await dao.guardarRegla(Regla(
      id: id,
      // Prioridad 1: lo que tu corregiste manda sobre cualquier regla de fabrica.
      prioridad: 1,
      campo: 'comercio',
      operador: 'contiene',
      valor: patron,
      categoria: m.categoria,
      subcategoria: m.subcategoria,
      recurrente: m.recurrente,
      origen: 'APRENDIDA',
      fechaCreacion: ahoraLima(),
    ));
    return id;
  }

  /// Reaplica las reglas a lo que quedo sin clasificar o esperando confirmacion.
  ///
  /// Devuelve cuantos movimientos cambiaron.
  Future<int> reclasificar() async {
    final motor = MotorReglas(await dao.reglas());
    final pendientes = await dao.movimientos();
    var cambios = 0;
    final actualizados = <Movimiento>[];

    for (final m in pendientes) {
      final sinCategoria =
          m.categoria.isEmpty || m.categoria == 'Sin clasificar';
      // Tambien se reprocesa lo que quedo esperando que confirmes si una
      // transferencia fue gasto: si desde entonces creaste una regla para ese
      // beneficiario, esta pasada la resuelve. Sin esto la bandeja nunca se
      // vaciaba.
      final esperandoConfirmar = m.estado == EstadoMovimiento.revisar &&
          m.motivoRevision == MotivoRevision.confirmarTransferencia &&
          m.cuentaId.isNotEmpty;
      if (!sinCategoria && !esperandoConfirmar) continue;

      final crudo = MovimientoCrudo(
        comercio: m.comercio,
        descripcion: m.descripcion,
        tipo: m.tipo,
        cuentaId: m.cuentaId,
        medioPago: m.medioPago,
        moneda: m.moneda,
        importe: m.importe,
        banco: m.banco,
      );
      final c = motor.clasificar(crudo);
      if (c == null || c.categoria.isEmpty) continue;

      final resuelto = m.estado == EstadoMovimiento.revisar &&
          (m.motivoRevision.startsWith('Sin categoria') || esperandoConfirmar);

      actualizados.add(m.copyWith(
        categoria: c.categoria,
        subcategoria: c.subcategoria,
        tipo: c.tipo.isEmpty ? m.tipo : TipoMovimiento.desde(c.tipo),
        recurrente: c.recurrente || m.recurrente,
        estado: resuelto ? EstadoMovimiento.ok : m.estado,
        motivoRevision: resuelto ? '' : m.motivoRevision,
        fechaModificacion: ahoraLima(),
        modificadoPor: 'REGLA:${c.reglaId}',
      ));
      cambios++;
    }

    await dao.guardarMovimientos(actualizados);
    await dao.registrar(
        'INFO', 'reclasificar', '$cambios movimientos actualizados');
    return cambios;
  }

  /// Divide un movimiento en varias partes (una compra que fue de dos rubros).
  Future<void> dividirMovimiento(
    Movimiento original,
    List<({double importe, String categoria, String subcategoria})> partes,
  ) async {
    if (partes.isEmpty) return;
    final suma = partes.fold(0.0, (a, p) => a + p.importe);
    if ((suma - original.importe).abs() > 0.05) {
      throw ArgumentError(
        'Las partes suman ${suma.toStringAsFixed(2)} y el movimiento es '
        '${original.importe.toStringAsFixed(2)}.',
      );
    }

    var n = await dao.ultimoNumeroMovimiento();
    final proporcion =
        original.importe > 0 ? original.importePen / original.importe : 1;
    final nuevos = <Movimiento>[];

    for (final p in partes) {
      n++;
      nuevos.add(original.copyWith(
        id: 'MOV-${pad(n, 6)}',
        importe: redondear(p.importe),
        importePen: redondear(p.importe * proporcion),
        categoria: p.categoria,
        subcategoria: p.subcategoria,
        movimientoRel: original.id,
        estado: EstadoMovimiento.ok,
        motivoRevision: '',
        descripcion: '${original.descripcion} (parte de ${original.id})',
        fechaModificacion: ahoraLima(),
        modificadoPor: 'USUARIO',
      ));
    }

    await dao.guardarMovimientos(nuevos);
    await dao.anularMovimiento(original.id,
        motivo: 'Dividido en ${partes.length} partes');
  }

  // ==========================================================================
  //  INVERSIONES
  // ==========================================================================

  /// Consolida las operaciones en posiciones por activo.
  Future<List<PosicionInversion>> posiciones() async {
    final ops = await dao.inversiones();
    if (ops.isEmpty) return const [];
    final activos = {for (final a in await dao.activos()) a.simbolo: a};

    final cantidades = <String, double>{};
    final costos = <String, double>{};

    for (final o in ops) {
      final signo = o.tipo == 'VENTA' ? -1.0 : 1.0;
      cantidades[o.activo] = (cantidades[o.activo] ?? 0) + signo * o.cantidad;
      costos[o.activo] =
          (costos[o.activo] ?? 0) + signo * (o.importe + o.comision);
    }

    final out = <PosicionInversion>[];
    cantidades.forEach((simbolo, cantidad) {
      if (cantidad.abs() < 0.000001) return;
      final a = activos[simbolo];
      final precio = a?.precioActual ?? 0;
      out.add(PosicionInversion(
        simbolo: simbolo,
        nombre: a?.nombre ?? simbolo,
        cantidad: cantidad,
        costoTotal: redondear(costos[simbolo] ?? 0),
        // Sin precio actual se usa el costo: mostrar cero haria ver una perdida
        // total que no existe.
        valorActual:
            redondear(precio > 0 ? cantidad * precio : (costos[simbolo] ?? 0)),
        moneda: a?.moneda ?? 'USD',
      ));
    });

    out.sort((a, b) => b.valorActual.compareTo(a.valorActual));
    return out;
  }

  /// Registra la posicion que ya tenias, sin reconstruir cada compra.
  Future<void> posicionInicial({
    required String simbolo,
    required String nombre,
    required double invertido,
    required double valorHoy,
    String moneda = 'USD',
    String cuentaId = '',
  }) async {
    final f = hoyLima();
    // La cantidad es sintetica: se toma 1 "unidad" cuyo precio es el valor de
    // hoy. Asi el rendimiento sale exacto sin inventar un numero de acciones.
    await dao.guardarActivo(ActivoInversion(
      simbolo: simbolo,
      nombre: nombre,
      moneda: moneda,
      precioActual: valorHoy,
      fechaPrecio: f,
      fuentePrecio: 'MANUAL',
    ));
    await dao.guardarInversion(Inversion(
      id: 'INV-${DateTime.now().millisecondsSinceEpoch}',
      fecha: f,
      tipo: 'POSICION_INICIAL',
      activo: simbolo,
      cuentaId: cuentaId,
      cantidad: 1,
      precioUnitario: invertido,
      importe: invertido,
      moneda: moneda,
      notas: 'Posicion que ya tenias al empezar a usar la app',
      fechaCreacion: ahoraLima(),
    ));
  }
}
