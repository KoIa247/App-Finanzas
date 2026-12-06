import 'dart:convert';
import 'dart:math' as math;

import '../core/texto.dart';

/// Los tres pilares de Leep: todo lo que entra se reparte entre lo esencial,
/// lo que disfrutas y lo que te impulsa.
enum Pilar {
  base('base'),
  disfrute('disf'),
  impulso('imp');

  const Pilar(this.clave);

  /// La clave corta del prototipo. Es la que se guarda en `config`.
  final String clave;

  static Pilar? desde(Object? v) {
    for (final p in Pilar.values) {
      if (p.clave == v) return p;
    }
    return null;
  }
}

/// A que pilar cuenta cada gasto.
///
/// Las reglas de fabrica son las del prototipo: Suscripciones, Compras,
/// Entretenimiento y Viajes son Disfrute, igual que comer fuera, el cafe, el
/// streaming y el gimnasio. Todo lo demas es Base. Impulso no se elige: son
/// los aportes a metas e inversiones.
///
/// El usuario puede mover una subcategoria o una categoria entera. La
/// subcategoria manda sobre la categoria.
class ReglasPilar {
  const ReglasPilar([this.ajustes = const {}]);

  /// `'Categoria|Subcategoria'` o `'Categoria'` -> pilar elegido.
  final Map<String, Pilar> ajustes;

  static const _categoriasDisfrute = {
    'SUSCRIPCIONES',
    'COMPRAS',
    'ENTRETENIMIENTO',
    'VIAJES',
  };

  static const _subcategoriasDisfrute = {
    'RESTAURANTES',
    'DELIVERY',
    'CAFETERIA',
    'STREAMING',
    'GIMNASIO',
  };

  Pilar de(String categoria, String subcategoria) {
    final propio = ajustes['$categoria|$subcategoria'] ?? ajustes[categoria];
    if (propio != null) return propio;

    final c = norm(categoria);
    final s = norm(subcategoria);
    // "Gimnasio / Deporte" es la subcategoria de fabrica de esta app; el
    // prototipo la llama "Gimnasio" a secas. Se reconoce por la primera palabra.
    final sub = _subcategoriasDisfrute
        .any((x) => s == x || s.startsWith('$x ') || s.startsWith('$x/'));
    if (sub || _categoriasDisfrute.contains(c)) return Pilar.disfrute;
    return Pilar.base;
  }

  static ReglasPilar desdeConfig(String? json) {
    if (json == null || json.trim().isEmpty) return const ReglasPilar();
    try {
      final m = jsonDecode(json);
      if (m is! Map) return const ReglasPilar();
      final out = <String, Pilar>{};
      m.forEach((k, v) {
        final p = Pilar.desde(v);
        // Impulso no se asigna a mano: son los aportes.
        if (p != null && p != Pilar.impulso) out[k.toString()] = p;
      });
      return ReglasPilar(out);
    } catch (_) {
      return const ReglasPilar();
    }
  }

  /// Las mismas decisiones con un grupo renombrado: lo que se habia movido
  /// de pilar sigue al nuevo nombre.
  ReglasPilar renombrarGrupo(String antes, String nuevo) => ReglasPilar({
        for (final e in ajustes.entries)
          if (e.key == antes)
            nuevo: e.value
          else if (e.key.startsWith('$antes|'))
            '$nuevo|${e.key.substring(antes.length + 1)}': e.value
          else
            e.key: e.value,
      });

  String aConfig() => jsonEncode(ajustes.map((k, v) => MapEntry(k, v.clave)));
}

/// Como piensas repartir tu ingreso del mes. Uno por libro.
class PlanEquilibrio {
  const PlanEquilibrio({
    this.ingreso = 0,
    this.base = 50,
    this.disfrute = 30,
    this.impulso = 20,
  });

  /// El reparto que sugiere el prototipo cuando no hay nada guardado.
  static const sugerido = PlanEquilibrio();

  final double ingreso;
  final int base;
  final int disfrute;
  final int impulso;

  bool get tieneIngreso => ingreso > 0;

  int pct(Pilar p) => switch (p) {
        Pilar.base => base,
        Pilar.disfrute => disfrute,
        Pilar.impulso => impulso,
      };

  /// Cuanto del ingreso le toca a un pilar.
  double monto(Pilar p) => ingreso * pct(p) / 100;

  PlanEquilibrio copyWith({
    double? ingreso,
    int? base,
    int? disfrute,
    int? impulso,
  }) =>
      PlanEquilibrio(
        ingreso: ingreso ?? this.ingreso,
        base: base ?? this.base,
        disfrute: disfrute ?? this.disfrute,
        impulso: impulso ?? this.impulso,
      );

  /// Las claves de `config` de cada libro.
  static String claveIngreso(String moneda) => 'eq_ingreso_$moneda';
  static String clavePct(String moneda) => 'eq_pct_$moneda';

  static PlanEquilibrio desdeConfig(Map<String, String> config, String moneda) {
    final ingreso = double.tryParse(config[claveIngreso(moneda)] ?? '') ?? 0;
    final partes = (config[clavePct(moneda)] ?? '')
        .split(',')
        .map((x) => int.tryParse(x.trim()))
        .toList();
    if (partes.length == 3 &&
        partes.every((x) => x != null && x >= 0) &&
        partes.fold<int>(0, (a, x) => a + x!) == 100) {
      return PlanEquilibrio(
        ingreso: ingreso,
        base: partes[0]!,
        disfrute: partes[1]!,
        impulso: partes[2]!,
      );
    }
    return sugerido.copyWith(ingreso: ingreso);
  }

  String get pctConfig => '$base,$disfrute,$impulso';
}

/// El plan contra lo que de verdad paso en el mes.
class Equilibrio {
  const Equilibrio({
    required this.plan,
    this.gastoBase = 0,
    this.gastoDisfrute = 0,
    this.aportado = 0,
  });

  final PlanEquilibrio plan;

  /// Gasto neto de devoluciones que cuenta en Base.
  final double gastoBase;

  /// Gasto neto de devoluciones que cuenta en Disfrute.
  final double gastoDisfrute;

  /// Aportes a metas e inversiones del mes: es lo que llena Impulso.
  final double aportado;

  double usado(Pilar p) => switch (p) {
        Pilar.base => gastoBase,
        Pilar.disfrute => gastoDisfrute,
        Pilar.impulso => aportado,
      };

  double planDe(Pilar p) => plan.monto(p);

  /// Cuanto del plan del pilar ya se uso. Puede pasar de 1.
  double ejecucion(Pilar p) {
    final pl = planDe(p);
    return pl > 0 ? usado(p) / pl : 0;
  }

  /// Gastar de mas en Base o Disfrute es exceder. Aportar de mas a Impulso no.
  bool excedido(Pilar p) => p != Pilar.impulso && usado(p) > planDe(p) + 0.005;

  /// Lo que falta aportar para cumplir Impulso. Nunca negativo.
  double get impulsoPendiente => math.max(0, planDe(Pilar.impulso) - aportado);
}

/// Lo que hay en caja para limitar «Libre para ti».
class CajaLibre {
  const CajaLibre({
    required this.enBancos,
    this.deudaTarjetas = 0,
    this.porCobrar = 0,
    this.reservado = 0,
  });

  /// En cuentas de uso inmediato.
  final double enBancos;
  final double deudaTarjetas;

  /// Ingreso programado entre hoy y fin de mes.
  final double porCobrar;

  /// Lo reservado para metas en esas cuentas: sigue ahi, pero ya tiene
  /// destino.
  final double reservado;
}

/// Por que «Libre para ti» quedo en rojo. Se nombra la causa mas grande.
enum CausaDeficit { base, impulso, disfrute }

/// «Libre para ti»: lo que puedes gastar sin tocar lo esencial ni lo que
/// planeas aportar.
///
/// Es la formula del prototipo (`librePlan`): del ingreso planificado se
/// reserva lo mayor entre el plan y lo ya usado de Base e Impulso, y se resta
/// lo que ya se gasto en Disfrute.
///
/// Y la limita por la caja (`libreCaja`): lo que hay en tus cuentas, mas el
/// ingreso programado que llega antes de fin de mes, menos la deuda de las
/// tarjetas y lo que falta de Base e Impulso. Manda la menor de las dos.
/// Sin saldos conocidos, solo vale el plan.
class LibreParaTi {
  const LibreParaTi._({
    required this.libre,
    required this.librePlan,
    required this.libreCaja,
    required this.porCobrar,
    required this.baseReservado,
    required this.impulsoReservado,
    required this.gastadoDisfrute,
    required this.causa,
    required this.exceso,
  });

  factory LibreParaTi.de(Equilibrio e, {CajaLibre? caja}) {
    final ing = e.plan.ingreso;
    final basePlan = e.planDe(Pilar.base);
    final impPlan = e.planDe(Pilar.impulso);
    final baseRes = math.max(basePlan, e.gastoBase);
    final impRes = math.max(impPlan, e.aportado);
    final librePlan = ing - baseRes - impRes - e.gastoDisfrute;

    double? libreCaja;
    if (caja != null) {
      final baseRest = math.max(0.0, basePlan - e.gastoBase);
      final impRest = math.max(0.0, impPlan - e.aportado);
      libreCaja = caja.enBancos +
          caja.porCobrar -
          caja.reservado -
          caja.deudaTarjetas -
          baseRest -
          impRest;
    }
    final libre =
        libreCaja != null && libreCaja < librePlan ? libreCaja : librePlan;

    CausaDeficit? causa;
    var exceso = 0.0;
    if (libre < 0) {
      final exB = math.max(0.0, e.gastoBase - basePlan);
      final exI = math.max(0.0, e.aportado - impPlan);
      final exD = math.max(0.0, e.gastoDisfrute - (ing - basePlan - impPlan));
      if (exB >= exI && exB >= exD && exB > 0) {
        causa = CausaDeficit.base;
        exceso = exB;
      } else if (exI >= exD && exI > 0) {
        causa = CausaDeficit.impulso;
        exceso = exI;
      } else {
        causa = CausaDeficit.disfrute;
        exceso = exD;
      }
    }

    return LibreParaTi._(
      libre: libre,
      librePlan: librePlan,
      libreCaja: libreCaja,
      porCobrar: caja?.porCobrar ?? 0,
      baseReservado: baseRes,
      impulsoReservado: impRes,
      gastadoDisfrute: e.gastoDisfrute,
      causa: causa,
      exceso: exceso,
    );
  }

  final double libre;

  /// Lo que deja el plan.
  final double librePlan;

  /// Lo que deja la caja. Null sin saldos conocidos.
  final double? libreCaja;

  /// Ingreso programado que todavia no llega este mes.
  final double porCobrar;

  /// Si la cifra la puso la caja y no el plan.
  bool get porCaja => libreCaja != null && libreCaja! < librePlan;
  final double baseReservado;
  final double impulsoReservado;
  final double gastadoDisfrute;

  /// Solo cuando [libre] es negativo.
  final CausaDeficit? causa;
  final double exceso;

  bool get excedido => libre < 0;

  double get reservado => baseReservado + impulsoReservado;

  /// Lo libre repartido entre los dias que quedan, hoy incluido.
  double porDia(int diasRestantes) => libre / math.max(1, diasRestantes);
}
