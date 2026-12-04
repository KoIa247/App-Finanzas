import 'dart:math' as math;

import '../core/texto.dart';
import 'equilibrio.dart';

/// Un gasto ya registrado en el mes: su dia, su categoria y su monto. Las
/// devoluciones van en negativo.
class GastoDelMes {
  const GastoDelMes({
    required this.dia,
    required this.categoria,
    required this.subcategoria,
    required this.monto,
    this.nombre = '',
  });

  final int dia;
  final String categoria;
  final String subcategoria;
  final double monto;
  final String nombre;
}

/// Algo que se sabe que se va a pagar antes de fin de mes: una suscripcion o
/// un gasto programado. Sin monto no se proyecta.
class PagoConocido {
  const PagoConocido({
    required this.dia,
    required this.titulo,
    required this.categoria,
    this.subcategoria = '',
    this.monto,
  });

  final int dia;
  final String titulo;
  final String categoria;
  final String subcategoria;
  final double? monto;
}

/// «¿Que pasaria si…?»: ajustes de mentira que no tocan nada guardado.
class Escenario {
  const Escenario({
    this.gasto = 0,
    this.gastoEn = Pilar.disfrute,
    this.recorte = 0,
    this.ingreso = 0,
    this.aporte = 0,
  });

  final double gasto;
  final Pilar gastoEn;
  final double recorte;
  final double ingreso;
  final double aporte;

  bool get activo => gasto + recorte + ingreso + aporte > 0;

  Escenario copyWith({
    double? gasto,
    Pilar? gastoEn,
    double? recorte,
    double? ingreso,
    double? aporte,
  }) =>
      Escenario(
        gasto: gasto ?? this.gasto,
        gastoEn: gastoEn ?? this.gastoEn,
        recorte: recorte ?? this.recorte,
        ingreso: ingreso ?? this.ingreso,
        aporte: aporte ?? this.aporte,
      );
}

/// Lo que se estima por categoria para lo que queda del mes.
class EstimadoCategoria {
  const EstimadoCategoria({
    required this.categoria,
    required this.estimado,
    required this.porDia,
  });

  final String categoria;
  final double estimado;
  final double porDia;
}

/// Como cerraria un pilar.
class CierrePilar {
  const CierrePilar({
    required this.pilar,
    required this.plan,
    required this.actual,
    required this.proyectado,
  });

  final Pilar pilar;
  final double plan;
  final double actual;
  final double proyectado;

  double get diferencia => plan - proyectado;
}

/// «Asi cerraras tu mes»: el gasto estimado al cierre y de donde sale.
///
/// Es `proyVals` del prototipo:
/// - Lo registrado cuenta tal cual. Lo conocido (suscripciones y gastos
///   programados que faltan) se suma en su dia.
/// - Lo variable de lo que queda se estima por categoria con el ritmo de lo
///   registrado. Las primeras dos semanas el ritmo se mezcla con el
///   presupuesto restante, porque con pocos dias un almuerzo caro parece un
///   habito.
/// - Un gasto de mas de tres veces el tipico no se proyecta: es
///   extraordinario.
/// - El rango sale de cuanto varia el gasto de un dia a otro.
class Proyeccion {
  Proyeccion._({
    required this.dia,
    required this.diasDelMes,
    required this.registrado,
    required this.conocido,
    required this.variable,
    required this.presupuesto,
    required this.preliminar,
    required this.rango,
    required this.sigma,
    required this.ingresos,
    required this.aportes,
    required this.pilares,
    required this.estimados,
    required this.extraordinarios,
    required this.mediana,
    required this.peso,
    required this.acumuladoReal,
    required this.acumuladoProyectado,
    required this.diaExceso,
    required this.excesoYaPaso,
    required this.excesosPorCategoria,
    required this.recorteAplicado,
    required this.categorias,
  });

  factory Proyeccion.calcular({
    required int dia,
    required int diasDelMes,
    required List<GastoDelMes> gastos,
    required List<PagoConocido> conocidos,
    required Map<String, double> limites,
    required PlanEquilibrio plan,
    required ReglasPilar reglas,
    double ingresosReales = 0,
    double ingresosFuturos = 0,
    double aportesReales = 0,
    double aportesFuturos = 0,
    Set<String> fijos = const {},
    Escenario escenario = const Escenario(),
  }) {
    final d = dia.clamp(1, diasDelMes);
    final n = diasDelMes;
    final resto = n - d;

    // Lo fijo (suscripciones y lo que ya tiene un pago programado) no marca
    // ritmo: no se repite por estar gastando mas.
    bool esFijo(GastoDelMes g) =>
        norm(g.categoria) == 'SUSCRIPCIONES' ||
        fijos.contains('${g.categoria}|${g.subcategoria}') ||
        fijos.contains(g.categoria);
    final variables = gastos.where((g) => !esFijo(g)).toList();
    final montos = variables.map((g) => g.monto).toList()..sort();
    final mediana = montos.isEmpty
        ? 0.0
        : montos.length.isOdd
            ? montos[montos.length ~/ 2]
            : (montos[montos.length ~/ 2 - 1] + montos[montos.length ~/ 2]) / 2;
    final extra = montos.length >= 5
        ? variables.where((g) => g.monto >= 3 * mediana && mediana > 0).toList()
        : <GastoDelMes>[];
    final ritmo = variables.where((g) => !extra.contains(g)).toList();
    final preliminar = d < 7 || ritmo.length < 5;
    final w = ritmo.isEmpty ? 0.0 : math.min(1.0, d / 14);

    // Por categoria.
    final real = <String, double>{};
    final ritmoCat = <String, double>{};
    final subs = <String, Map<String, double>>{};
    final conocidoCat = <String, double>{};
    final fijoCat = <String, double>{};
    for (final g in gastos) {
      real[g.categoria] = (real[g.categoria] ?? 0) + g.monto;
      if (esFijo(g) && norm(g.categoria) != 'SUSCRIPCIONES') {
        fijoCat[g.categoria] = (fijoCat[g.categoria] ?? 0) + g.monto;
      }
    }
    for (final g in ritmo) {
      ritmoCat[g.categoria] = (ritmoCat[g.categoria] ?? 0) + g.monto;
      final s = subs.putIfAbsent(g.categoria, () => {});
      s[g.subcategoria] = (s[g.subcategoria] ?? 0) + g.monto;
    }
    final conocidosConMonto = conocidos.where((c) => c.monto != null).toList();
    for (final c in conocidosConMonto) {
      conocidoCat[c.categoria] = (conocidoCat[c.categoria] ?? 0) + c.monto!;
    }

    final cats = {...real.keys, ...limites.keys, ...ritmoCat.keys}
        .where((c) => norm(c) != 'SUSCRIPCIONES');
    final est = <String, double>{};
    final porDia = <String, double>{};
    for (final c in cats) {
      porDia[c] = (ritmoCat[c] ?? 0) / d;
      final limVar = math.max(
          0.0, (limites[c] ?? 0) - (conocidoCat[c] ?? 0) - (fijoCat[c] ?? 0));
      est[c] = w * porDia[c]! * resto + (1 - w) * limVar * resto / n;
    }

    final registrado = gastos.fold(0.0, (a, g) => a + g.monto);
    final conocido = conocidosConMonto.fold(0.0, (a, c) => a + c.monto!);
    final presupuesto = limites.values.fold(0.0, (a, v) => a + v);

    // Sin ningun gasto variable no hay ritmo: la referencia es usar lo que
    // queda del presupuesto, nunca mas que eso.
    if (ritmo.isEmpty && presupuesto > 0) {
      final v0 = est.values.fold(0.0, (a, v) => a + v);
      final tope = math.max(0.0, presupuesto - registrado - conocido);
      if (v0 > tope + 0.005) {
        final f = v0 > 0 ? tope / v0 : 0.0;
        est.updateAll((_, v) => v * f);
      }
    }
    final v0 = est.values.fold(0.0, (a, v) => a + v);

    // Por pilar: lo real y lo que viene.
    final pReal = {Pilar.base: 0.0, Pilar.disfrute: 0.0};
    final pFut = {Pilar.base: 0.0, Pilar.disfrute: 0.0};
    Pilar p(String c, String s) {
      final x = reglas.de(c, s);
      return x == Pilar.impulso ? Pilar.base : x;
    }

    for (final g in gastos) {
      pReal[p(g.categoria, g.subcategoria)] =
          pReal[p(g.categoria, g.subcategoria)]! + g.monto;
    }
    for (final c in conocidosConMonto) {
      pFut[p(c.categoria, c.subcategoria)] =
          pFut[p(c.categoria, c.subcategoria)]! + c.monto!;
    }
    est.forEach((c, e) {
      if (e == 0) return;
      final s = subs[c] ?? {};
      final tot = s.values.fold(0.0, (a, v) => a + v);
      if (tot > 0) {
        s.forEach((sub, v) => pFut[p(c, sub)] = pFut[p(c, sub)]! + e * v / tot);
      } else {
        pFut[p(c, '')] = pFut[p(c, '')]! + e;
      }
    });

    // El escenario: un gasto mas, un recorte de Disfrute, un ingreso, un
    // aporte. El recorte nunca puede pasar de lo que queda por gastar ahi.
    final recorte =
        math.min(escenario.recorte, math.max(0.0, pFut[Pilar.disfrute]!));
    final destino =
        escenario.gastoEn == Pilar.impulso ? Pilar.disfrute : escenario.gastoEn;
    pFut[destino] = pFut[destino]! + escenario.gasto;
    pFut[Pilar.disfrute] = pFut[Pilar.disfrute]! - recorte;
    final variable = v0 + escenario.gasto - recorte;
    final total = registrado + conocido + variable;

    // El rango: cuanto varia el gasto variable de un dia a otro.
    (double, double)? rango;
    var sigma = 0.0;
    if (!preliminar && resto > 0 && d > 1) {
      final porDiaReal = List<double>.filled(d, 0);
      for (final g in ritmo) {
        porDiaReal[g.dia.clamp(1, d) - 1] += g.monto;
      }
      final mu = porDiaReal.fold(0.0, (a, v) => a + v) / d;
      sigma = math.sqrt(
          porDiaReal.fold(0.0, (a, v) => a + (v - mu) * (v - mu)) / (d - 1));
      final medio = w * sigma * math.sqrt(resto.toDouble());
      rango = (math.max(registrado + conocido, total - medio), total + medio);
    }

    // Las dos curvas del grafico: lo real hasta hoy y lo proyectado despues.
    final real0 = <double>[];
    var acc = 0.0;
    for (var i = 1; i <= d; i++) {
      acc += gastos
          .where((g) => g.dia.clamp(1, d) == i)
          .fold(0.0, (a, g) => a + g.monto);
      real0.add(acc);
    }
    double conocidoDia(int j) => conocidosConMonto
        .where((c) => c.dia == j)
        .fold(0.0, (a, c) => a + c.monto!);
    final tasa = resto > 0 ? variable / resto : 0.0;
    final proy = <double>[acc + conocidoDia(d)];
    for (var j = d + 1; j <= n; j++) {
      proy.add(proy.last + tasa + conocidoDia(j));
    }

    int? diaExceso;
    var yaPaso = false;
    if (presupuesto > 0) {
      for (var i = 0; i < real0.length; i++) {
        if (real0[i] > presupuesto) {
          diaExceso = i + 1;
          yaPaso = true;
          break;
        }
      }
      if (diaExceso == null) {
        for (var i = 0; i < proy.length; i++) {
          if (proy[i] > presupuesto + 0.5) {
            diaExceso = d + i;
            break;
          }
        }
      }
    }

    // Categorias que, a este ritmo, pasarian su limite.
    final excesos = <String, double>{};
    limites.forEach((c, lim) {
      final cierre = (real[c] ?? 0) + (conocidoCat[c] ?? 0) + (est[c] ?? 0);
      if (cierre - lim > 0.5) excesos[c] = cierre - lim;
    });

    final ingresos = ingresosReales + ingresosFuturos + escenario.ingreso;
    final aportes = aportesReales + aportesFuturos + escenario.aporte;

    return Proyeccion._(
      dia: d,
      diasDelMes: n,
      registrado: registrado,
      conocido: conocido,
      variable: variable,
      presupuesto: presupuesto,
      preliminar: preliminar,
      rango: rango,
      sigma: sigma,
      ingresos: ingresos,
      aportes: aportes,
      pilares: [
        for (final x in [Pilar.base, Pilar.disfrute])
          CierrePilar(
            pilar: x,
            plan: plan.monto(x),
            actual: pReal[x]!,
            proyectado: pReal[x]! + pFut[x]!,
          ),
        CierrePilar(
          pilar: Pilar.impulso,
          plan: plan.monto(Pilar.impulso),
          actual: aportesReales,
          proyectado: aportes,
        ),
      ],
      estimados: [
        for (final e in est.entries)
          if (e.value >= 1)
            EstimadoCategoria(
              categoria: e.key,
              estimado: e.value,
              porDia: porDia[e.key] ?? 0,
            ),
      ]..sort((a, b) => b.estimado.compareTo(a.estimado)),
      extraordinarios: extra,
      mediana: mediana,
      peso: w,
      acumuladoReal: real0,
      acumuladoProyectado: proy,
      diaExceso: diaExceso,
      excesoYaPaso: yaPaso,
      excesosPorCategoria: excesos,
      recorteAplicado: recorte,
      categorias: {
        for (final c in {...real.keys, ...conocidoCat.keys, ...est.keys})
          c: (
            real: real[c] ?? 0,
            conocido: conocidoCat[c] ?? 0,
            estimado: est[c] ?? 0,
          ),
      },
    );
  }

  final int dia;
  final int diasDelMes;

  /// Lo ya gastado.
  final double registrado;

  /// Lo que se sabe que viene: suscripciones y gastos programados.
  final double conocido;

  /// Lo variable que se estima para lo que queda, con el escenario.
  final double variable;

  /// La suma de los limites por categoria.
  final double presupuesto;

  /// Pocos dias o pocos gastos: la cifra se apoya mas en el presupuesto.
  final bool preliminar;
  final (double, double)? rango;
  final double sigma;

  /// Ingresos del mes: los que llegaron, los programados y los del escenario.
  final double ingresos;

  /// Aportes del mes, igual.
  final double aportes;
  final List<CierrePilar> pilares;

  /// De mayor a menor.
  final List<EstimadoCategoria> estimados;
  final List<GastoDelMes> extraordinarios;
  final double mediana;

  /// Cuanto pesa el ritmo frente al presupuesto: de 0 a 1.
  final double peso;

  /// Gasto acumulado al final de cada dia, del 1 a hoy.
  final List<double> acumuladoReal;

  /// Gasto acumulado proyectado, de hoy a fin de mes.
  final List<double> acumuladoProyectado;

  /// El dia en que se pasa (o se pasaria) el presupuesto.
  final int? diaExceso;
  final bool excesoYaPaso;
  final Map<String, double> excesosPorCategoria;
  final double recorteAplicado;

  /// Por categoria: lo gastado, lo conocido que falta y lo estimado.
  final Map<String, ({double real, double conocido, double estimado})>
      categorias;

  /// Como cerraria una categoria.
  double cierreDe(String categoria) {
    final c = categorias[categoria];
    return c == null ? 0 : c.real + c.conocido + c.estimado;
  }

  int get diasRestantes => diasDelMes - dia;

  /// El gasto estimado al cierre.
  double get total => registrado + conocido + variable;

  /// Positivo si sobraria presupuesto.
  double get frentePresupuesto => presupuesto - total;

  bool get dentroDelPresupuesto =>
      presupuesto <= 0 || frentePresupuesto >= -0.5;

  /// Lo que quedaria de lo que entra, despues de gastar.
  double get ahorro => ingresos - total;
}
