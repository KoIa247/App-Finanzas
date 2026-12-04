import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/repos/vistas.dart';
import '../../domain/equilibrio.dart';
import '../../domain/movimiento.dart';
import '../../l10n/app_localizations.dart';

/// En que filtro del centro de Insights cae cada uno.
enum TipoInsight { gastos, presupuesto, ahorro, oportunidades, alertas }

/// El color del insight: algo salio mal, ojo, un dato, una oportunidad o
/// una buena noticia.
enum TonoInsight { mal, ojo, info, op, bien }

/// A donde lleva el boton del insight.
enum DestinoInsight { plan, proyeccion, calendario, suscripciones, metas }

/// Un insight ya escrito en el idioma de la app.
class Insight {
  const Insight({
    required this.id,
    required this.firma,
    required this.tipo,
    required this.tono,
    required this.icono,
    required this.score,
    required this.kicker,
    required this.titulo,
    required this.texto,
    required this.dato,
    required this.filas,
    required this.regla,
    required this.accion,
    required this.destino,
    this.movimientos = const [],
    this.categoria,
    this.pilar,
    this.nuevo = false,
  });

  final String id;

  /// Lo que identifica sus datos. Si cambia, un insight descartado vuelve y
  /// uno visto se marca como nuevo.
  final String firma;
  final TipoInsight tipo;
  final TonoInsight tono;
  final IconData icono;

  /// Mas alto va primero.
  final double score;
  final String kicker;
  final String titulo;
  final String texto;

  /// La cifra corta de la derecha.
  final String dato;

  /// «¿Por que veo esto?»: los numeros de la cuenta.
  final List<(String, String)> filas;
  final String regla;
  final String accion;
  final DestinoInsight destino;

  /// La evidencia: los movimientos que lo explican.
  final List<Movimiento> movimientos;
  final String? categoria;
  final Pilar? pilar;
  final bool nuevo;

  Insight comoNuevo(bool v) => Insight(
        id: id,
        firma: firma,
        tipo: tipo,
        tono: tono,
        icono: icono,
        score: score + (v ? 5 : 0),
        kicker: kicker,
        titulo: titulo,
        texto: texto,
        dato: dato,
        filas: filas,
        regla: regla,
        accion: accion,
        destino: destino,
        movimientos: movimientos,
        categoria: categoria,
        pilar: pilar,
        nuevo: v,
      );
}

/// Los umbrales del prototipo (`INS_UMBRAL`).
class UmbralesInsight {
  static const cerca = 0.85;
  static const cambio = 0.1;
  static const pesoSuscripciones = 0.08;
  static const frecuenteVeces = 3;
  static const frecuentePct = 0.05;
}

/// Los insights de [d]: los activos, ordenados, y los descartados.
///
/// Es `insVals` del prototipo. Cada regla mira los mismos datos que el resto
/// de la app (Plan, la proyeccion, el Calendario, el historial) para que un
/// insight nunca diga una cifra distinta de la pantalla a la que lleva.
({List<Insight> activos, List<Insight> descartados}) generarInsights(
  L10n l,
  DatosInsights d, {
  required String Function(double) plata,
  required String Function(String periodo) mesAnio,
  required String Function(DateTime fecha) fecha,
}) {
  final out = <Insight>[];
  final plan = d.plan;
  final proy = d.proyeccion.calcular();
  final e = plan.equilibrio;
  final dia = plan.dia;
  final resto = plan.diasDelMes - dia;
  final avance = plan.avance;
  String p(double v) => plata(v);
  String pa(double v) => plata(v.abs());
  String pc(double v) => '${(v * 100).round()}%';
  final periodo = l.insPeriodo(dia);

  List<Movimiento> movs(bool Function(Movimiento) f) =>
      (plan.movimientos.where(f).toList()
            ..sort((a, b) => b.gasto.compareTo(a.gasto)))
          .take(6)
          .toList();

  // --------------------------------------------------------------------------
  // Presupuesto por categoria: excedido, cerca del limite o exceso proyectado.
  for (final c in plan.conLimite) {
    final u = c.gastado / c.limite;
    final cierre = proy.cierreDe(c.categoria);
    final evidencia = movs((m) => m.categoria == c.categoria);
    final base = <(String, String)>[
      (l.insFilaPeriodo, periodo),
      (l.insFilaGastadoEn(c.categoria), p(c.gastado)),
      (l.insFilaTuLimite, p(c.limite)),
      (l.insFilaGastadoPct, pc(u)),
    ];
    final fijo = d.proyeccion.fijos.contains(c.categoria);
    if (u > 1) {
      final exceso = c.gastado - c.limite;
      out.add(Insight(
        id: 'presu.excedido.${c.categoria}',
        firma: '${(u * 10).round()}',
        tipo: TipoInsight.presupuesto,
        tono: TonoInsight.mal,
        icono: Icons.bar_chart_rounded,
        score: 88 + math.min(10, (u - 1) * 20),
        kicker: l.insKickerPresupuesto,
        titulo: l.insExcedidoTitulo(c.categoria),
        texto: l.insExcedidoTexto(
            p(c.gastado), c.categoria, pa(exceso), p(c.limite)),
        dato: '+${pa(exceso)}',
        filas: [...base, (l.insFilaExceso, pa(exceso))],
        regla: l.insExcedidoRegla,
        accion: l.insVerPresupuesto,
        destino: DestinoInsight.plan,
        movimientos: evidencia,
        categoria: c.categoria,
      ));
    } else if (u >= UmbralesInsight.cerca && resto > 0 && !fijo) {
      out.add(Insight(
        id: 'presu.cerca.${c.categoria}',
        firma: '${(u * 20).round()}',
        tipo: TipoInsight.presupuesto,
        tono: TonoInsight.ojo,
        icono: Icons.bar_chart_rounded,
        score: 68 + (u - UmbralesInsight.cerca) * 40,
        kicker: l.insKickerPresupuesto,
        titulo: l.insCercaTitulo,
        texto: l.insCercaTexto(pc(u), c.categoria, resto),
        dato: l.insPctGastado(pc(u)),
        filas: [...base, (l.insFilaQuedan, l.insDias(resto))],
        regla: l.insCercaRegla(pc(UmbralesInsight.cerca)),
        accion: l.insVerPresupuesto,
        destino: DestinoInsight.plan,
        movimientos: evidencia,
        categoria: c.categoria,
      ));
    } else if (u < UmbralesInsight.cerca &&
        cierre > c.limite + 0.5 &&
        resto > 0) {
      final x = proy.categorias[c.categoria];
      out.add(Insight(
        id: 'presu.proy.${c.categoria}',
        firma: '${(cierre / c.limite * 10).round()}',
        tipo: TipoInsight.presupuesto,
        tono: TonoInsight.info,
        icono: Icons.trending_up_rounded,
        score: proy.preliminar ? 42 : 56,
        kicker: l.insKickerEstimacion,
        titulo: l.insProyTitulo(c.categoria),
        texto: l.insProyTexto(c.categoria, p(cierre), pa(cierre - c.limite)) +
            (proy.preliminar ? ' ${l.insPreliminar}' : ''),
        dato: '+${pa(cierre - c.limite)}',
        filas: [
          (l.insFilaPeriodo, l.insPeriodoMasEstimados(periodo, resto)),
          (l.planGastado, p(x?.real ?? 0)),
          (l.proyConocidos, p(x?.conocido ?? 0)),
          (l.proyEstimado, p(x?.estimado ?? 0)),
          (l.insFilaAlCierre, p(cierre)),
          (l.insFilaTuLimite, p(c.limite)),
        ],
        regla: l.insProyRegla,
        accion: l.insVerProyeccion,
        destino: DestinoInsight.proyeccion,
        movimientos: evidencia,
        categoria: c.categoria,
      ));
    }
  }

  // --------------------------------------------------------------------------
  // Tu equilibrio: Base solo si se pasa; Disfrute desde el umbral.
  for (final k in [Pilar.base, Pilar.disfrute]) {
    final pl = e.planDe(k);
    if (pl <= 0) continue;
    final u = e.usado(k) / pl;
    if ((k == Pilar.base && u <= 1) || u < UmbralesInsight.cerca) continue;
    final nombre = k == Pilar.base ? l.pilarBase : l.pilarDisfrute;
    out.add(Insight(
      id: 'pilar.${k.clave}',
      firma: '${(u * 20).round()}',
      tipo: TipoInsight.presupuesto,
      tono: u > 1 ? TonoInsight.mal : TonoInsight.ojo,
      icono: Icons.bar_chart_rounded,
      score: u > 1 ? 84 : 72,
      kicker: l.tuEquilibrio,
      titulo: u > 1 ? l.insPilarExcedido(nombre) : l.insPilarCerca(nombre),
      texto: resto > 0
          ? l.insPilarTexto(pc(u), nombre, resto)
          : l.insPilarTextoFin(pc(u), nombre),
      dato: pc(u),
      filas: [
        (l.insFilaPeriodo, periodo),
        (l.insFilaGastadoEn(nombre), p(e.usado(k))),
        (
          l.insFilaAsignado,
          l.insAsignadoDe(p(pl), e.plan.pct(k), p(e.plan.ingreso)),
        ),
        (l.insFilaGastadoPct, pc(u)),
      ],
      regla: k == Pilar.disfrute
          ? l.insPilarReglaDisfrute(nombre, pc(UmbralesInsight.cerca))
          : l.insPilarReglaBase(nombre),
      accion: l.insVerPilar(nombre),
      destino: DestinoInsight.plan,
      movimientos: plan.movimientosDe(k).toList()
        ..sort((a, b) => b.gasto.compareTo(a.gasto)),
      pilar: k,
    ));
  }

  // --------------------------------------------------------------------------
  // Liquidez: el mismo aviso del Calendario.
  final cal = d.calendario.calendario;
  final falta = cal.falta;
  if (falta != null) {
    out.add(Insight(
      id: 'liquidez',
      firma: '${(falta.monto / 50).round()}',
      tipo: TipoInsight.alertas,
      tono: TonoInsight.mal,
      icono: Icons.warning_amber_rounded,
      score: 96,
      kicker: l.insKickerLiquidez,
      titulo: l.insLiquidezTitulo,
      texto: l.insLiquidezTexto(fecha(falta.fecha), pa(falta.monto)),
      dato: '−${pa(falta.monto)}',
      filas: [
        (l.calSaldoHoy, p(cal.saldoInicial ?? 0)),
        (l.insFilaPrimerDia, fecha(falta.fecha)),
        (l.insFilaFaltaria, pa(falta.monto)),
      ],
      regla: l.insLiquidezRegla,
      accion: l.insVerCalendario,
      destino: DestinoInsight.calendario,
    ));
  }

  // --------------------------------------------------------------------------
  // Suscripciones: la que subio y cuanto pesan todas juntas.
  for (final x in d.suscripciones) {
    final s = x.s;
    // El promedio se lleva en soles: solo se compara en ese libro.
    if (d.plan.moneda != 'PEN' || s.cargos < 2) continue;
    final prom = s.importePromedio, ult = s.importeUltimo;
    if (prom <= 0 || ult <= prom * 1.01 + 0.5) continue;
    final dif = ult - prom;
    out.add(Insight(
      id: 'subs.sube.${s.comercio}',
      firma: '${(ult * 100).round()}',
      tipo: TipoInsight.gastos,
      tono: TonoInsight.ojo,
      icono: Icons.autorenew_rounded,
      score: 50 + math.min(10, dif / prom * 50),
      kicker: l.secSuscripciones,
      titulo: l.insSubeTitulo(s.comercio),
      texto: l.insSubeTexto(p(ult), p(prom), pa(dif * 12)),
      dato: '+${(dif / prom * 100).toStringAsFixed(1)}%',
      filas: [
        (l.insFilaPromedio, p(prom)),
        (l.insFilaUltimo, p(ult)),
        (l.insFilaDiferencia, '+${pa(dif)}'),
        (l.insFilaEn12, '+${pa(dif * 12)}'),
      ],
      regla: l.insSubeRegla,
      accion: l.insVerSuscripciones,
      destino: DestinoInsight.suscripciones,
    ));
  }
  final subMes = d.suscripciones.fold(0.0, (a, x) => a + x.monto);
  if (e.plan.ingreso > 0 &&
      d.suscripciones.isNotEmpty &&
      subMes / e.plan.ingreso >= UmbralesInsight.pesoSuscripciones) {
    out.add(Insight(
      id: 'subs.peso',
      firma: '${(subMes / 10).round()}',
      tipo: TipoInsight.oportunidades,
      tono: TonoInsight.op,
      icono: Icons.autorenew_rounded,
      score: 34,
      kicker: l.secSuscripciones,
      titulo: l.insPesoTitulo,
      texto: l.insPesoTexto(
          d.suscripciones.length, p(subMes), pc(subMes / e.plan.ingreso)),
      dato: l.insAlMes(p(subMes)),
      filas: [
        (l.insFilaActivas, '${d.suscripciones.length}'),
        (l.insFilaAlMes, p(subMes)),
        (l.eqIngresoPlanificado, p(e.plan.ingreso)),
        (l.insFilaProporcion, pc(subMes / e.plan.ingreso)),
      ],
      regla: l.insPesoRegla(pc(UmbralesInsight.pesoSuscripciones)),
      accion: l.insVerSuscripciones,
      destino: DestinoInsight.suscripciones,
    ));
  }

  // --------------------------------------------------------------------------
  // Impulso.
  final planImp = e.planDe(Pilar.impulso);
  final apo = e.aportado;
  if (planImp > 0 && (apo > 0 || avance >= 0.4)) {
    final u = apo / planImp;
    final atras = u < 1 && u < avance - 0.2;
    out.add(Insight(
      id: 'ahorro.impulso',
      firma: '${(u * 10).round()}',
      tipo: TipoInsight.ahorro,
      tono: u >= 1
          ? TonoInsight.bien
          : atras
              ? TonoInsight.ojo
              : TonoInsight.info,
      icono: Icons.savings_outlined,
      score: u >= 1
          ? 38
          : atras
              ? 52
              : 28,
      kicker: l.pilarImpulso,
      titulo: u >= 1 ? l.insImpCompleto : l.insImpAsiVa,
      texto: u >= 1
          ? l.insImpCompletoTexto(p(apo), p(planImp))
          : l.insImpAsiVaTexto(pc(u), p(apo), p(planImp)),
      dato: pc(u),
      filas: [
        (l.insFilaPeriodo, periodo),
        (l.insFilaAportado, p(apo)),
        (
          l.planPlanificado,
          l.insAsignadoDe(p(planImp), e.plan.impulso, p(e.plan.ingreso)),
        ),
        (l.insFilaCumplido, pc(u)),
        (l.insFilaAvanceMes, pc(avance)),
      ],
      regla: l.insImpRegla,
      accion: l.insVerMetas,
      destino: DestinoInsight.metas,
    ));
  }

  // --------------------------------------------------------------------------
  // Metas: casi completas, o el aporte que hace falta para llegar a tiempo.
  for (final m in plan.metas) {
    if (m.cumplida) continue;
    if (m.porcentaje >= 0.9) {
      out.add(Insight(
        id: 'metas.cerca.${m.meta.id}',
        firma: '${(m.porcentaje * 100).round()}',
        tipo: TipoInsight.ahorro,
        tono: TonoInsight.bien,
        icono: Icons.flag_outlined,
        score: 48,
        kicker: l.navMetas,
        titulo: l.insMetaCasi(m.meta.nombre),
        texto: l.insMetaCasiTexto(p(m.falta), p(m.meta.objetivo)),
        dato: pc(m.porcentaje),
        filas: [
          (l.insFilaAhorrado, p(m.ahorrado)),
          (l.insFilaObjetivo, p(m.meta.objetivo)),
          (l.insFilaPendiente, p(m.falta)),
        ],
        regla: l.insMetaCasiRegla,
        accion: l.insVerMetas,
        destino: DestinoInsight.metas,
      ));
      continue;
    }
    final porMes = m.porMes;
    if (porMes == null || porMes <= 0) continue;
    final atras = m.aportadoEnPeriodo < porMes;
    final cuando = mesAnio(m.meta.fechaLimite);
    out.add(Insight(
      id: 'metas.ritmo.${m.meta.id}',
      firma: '${(m.aportadoEnPeriodo / 10).round()}|${porMes.round()}',
      tipo: TipoInsight.ahorro,
      tono: atras ? TonoInsight.info : TonoInsight.bien,
      icono: Icons.flag_outlined,
      score: atras ? 46 : 22,
      kicker: l.navMetas,
      titulo: atras
          ? l.insMetaATiempo(m.meta.nombre)
          : l.insMetaAlDia(m.meta.nombre),
      texto: l.insMetaRitmoTexto(cuando, p(porMes), p(m.aportadoEnPeriodo)),
      dato: l.insAlMes(p(porMes)),
      filas: [
        (l.insFilaAhorrado, p(m.ahorrado)),
        (l.insFilaObjetivo, p(m.meta.objetivo)),
        (l.insFilaFecha, cuando),
        (l.insFilaNecesario, l.insAlMes(p(porMes))),
        (l.insFilaAportadoMes, p(m.aportadoEnPeriodo)),
      ],
      regla: l.insMetaRitmoRegla,
      accion: l.insVerMetas,
      destino: DestinoInsight.metas,
    ));
  }

  // --------------------------------------------------------------------------
  // Contra los tres meses cerrados anteriores.
  final hist = d.historial.ultimos;
  if (hist.length >= 3) {
    final tres = hist.sublist(hist.length - 3);
    final avgG = tres.fold(0.0, (a, x) => a + x.salio) / 3;
    final dG = proy.total - avgG;
    if (!proy.preliminar &&
        avgG > 0 &&
        dG.abs() / avgG >= UmbralesInsight.cambio) {
      final extra = proy.extraordinarios.firstOrNull;
      out.add(Insight(
        id: 'gasto.mes',
        firma: '${(dG / avgG * 20).round()}',
        tipo: TipoInsight.gastos,
        tono: dG > 0 ? TonoInsight.info : TonoInsight.bien,
        icono: Icons.trending_up_rounded,
        score: dG > 0 ? 44 : 26,
        kicker: l.insKickerEstimacion,
        titulo: dG > 0 ? l.insGastoArriba : l.insGastoAbajo,
        texto: (dG > 0
                ? l.insGastoArribaTexto(pa(dG))
                : l.insGastoAbajoTexto(pa(dG))) +
            (extra != null
                ? ' ${l.insGastoExtra(extra.nombre.isEmpty ? extra.categoria : extra.nombre, p(extra.monto))}'
                : ''),
        dato:
            '${dG > 0 ? '+' : '−'}${(dG.abs() / avgG * 100).toStringAsFixed(1)}%',
        filas: [
          for (final x in tres) (mesAnio(x.periodo), p(x.salio)),
          (l.insFilaPromedio, p(avgG)),
          (l.insFilaEstimadoCierre, p(proy.total)),
          (l.insFilaDiferencia, '${dG > 0 ? '+' : '−'}${pa(dG)}'),
        ],
        regla: l.insGastoRegla(pc(UmbralesInsight.cambio)),
        accion: l.insVerProyeccion,
        destino: DestinoInsight.proyeccion,
      ));
    }
    final avgI = tres.fold(0.0, (a, x) => a + x.entro) / 3;
    final ing = d.proyeccion.ingresosReales;
    final dI = ing - avgI;
    if (avgI > 0 && dI >= avgI * UmbralesInsight.cambio) {
      out.add(Insight(
        id: 'ingresos.sube',
        firma: '${(dI / 50).round()}',
        tipo: TipoInsight.ahorro,
        tono: TonoInsight.bien,
        icono: Icons.savings_outlined,
        score: 30,
        kicker: l.insKickerIngresos,
        titulo: l.insIngresoTitulo,
        texto: l.insIngresoTexto(p(dI)),
        dato: '+${pa(dI)}',
        filas: [
          for (final x in tres) (mesAnio(x.periodo), p(x.entro)),
          (l.insFilaPromedio, p(avgI)),
          (l.insFilaRegistradoMes, p(ing)),
          (l.insFilaDiferencia, '+${pa(dI)}'),
        ],
        regla: l.insIngresoRegla,
        accion: l.insVerProyeccion,
        destino: DestinoInsight.proyeccion,
      ));
    }
  }

  // --------------------------------------------------------------------------
  // Oportunidad: una subcategoria de Disfrute que se repite mucho.
  final planD = e.planDe(Pilar.disfrute);
  final grupos = <String, ({String cat, String sub, int n, double v})>{};
  for (final m in plan.movimientos) {
    if (m.categoria == 'Suscripciones') continue;
    if (plan.reglas.de(m.categoria, m.subcategoria) != Pilar.disfrute) continue;
    final k = '${m.categoria}|${m.subcategoria}';
    final g = grupos[k];
    grupos[k] = (
      cat: m.categoria,
      sub: m.subcategoria.isEmpty ? m.categoria : m.subcategoria,
      n: (g?.n ?? 0) + 1,
      v: (g?.v ?? 0) + m.gasto,
    );
  }
  final frecuentes = grupos.values
      .where((g) =>
          g.n >= UmbralesInsight.frecuenteVeces &&
          planD > 0 &&
          g.v >= planD * UmbralesInsight.frecuentePct)
      .toList()
    ..sort((a, b) => b.v.compareTo(a.v));
  if (frecuentes.isNotEmpty) {
    final g = frecuentes.first;
    final paso = d.plan.moneda == 'USD' ? 5.0 : 10.0;
    final red = math.max(paso, (g.v * 0.3 / 10).round() * 10.0);
    out.add(Insight(
      id: 'op.${g.cat}.${g.sub}',
      firma: '${g.n}|${(g.v / 20).round()}',
      tipo: TipoInsight.oportunidades,
      tono: TonoInsight.op,
      icono: Icons.lightbulb_outline_rounded,
      score: 36,
      kicker: l.insKickerOportunidad,
      titulo: l.insOpTitulo(g.sub, g.n),
      texto: l.insOpTexto(g.n, g.sub, p(g.v), p(red), p(red * 12)),
      dato: p(g.v),
      filas: [
        (l.insFilaPeriodo, periodo),
        (l.insFilaMovimientos, '${g.n}'),
        (l.insFilaTotal, p(g.v)),
        (l.insFilaSimulacion, l.insSimulacion(p(red), p(red * 12))),
      ],
      regla: l.insOpRegla(
          UmbralesInsight.frecuenteVeces, pc(UmbralesInsight.frecuentePct)),
      accion: l.insVerProyeccion,
      destino: DestinoInsight.proyeccion,
      movimientos: movs((m) =>
          m.categoria == g.cat &&
          (m.subcategoria.isEmpty ? m.categoria : m.subcategoria) == g.sub),
    ));
  }

  // --------------------------------------------------------------------------
  // Lo nuevo sube un poco; lo descartado no vuelve mientras no cambie.
  final todos = out.map((i) => i.copyFirma()).toList();
  return (
    activos: todos
        .where((i) => d.descartados[i.id] != i.firma)
        .map((i) => i.comoNuevo(d.vistos[i.id] != i.firma))
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score)),
    descartados: todos.where((i) => d.descartados[i.id] == i.firma).toList(),
  );
}

extension on Insight {
  /// La firma incluye el id: dos insights con el mismo numero no se pisan.
  Insight copyFirma() => Insight(
        id: id,
        firma: '$id#$firma',
        tipo: tipo,
        tono: tono,
        icono: icono,
        score: score,
        kicker: kicker,
        titulo: titulo,
        texto: texto,
        dato: dato,
        filas: filas,
        regla: regla,
        accion: accion,
        destino: destino,
        movimientos: movimientos,
        categoria: categoria,
        pilar: pilar,
      );
}
