import 'package:flutter_test/flutter_test.dart';
import 'package:leep/data/repos/vistas.dart';
import 'package:leep/domain/calendario.dart';
import 'package:leep/domain/equilibrio.dart';
import 'package:leep/domain/meta.dart';
import 'package:leep/features/insights/generador.dart';
import 'package:leep/l10n/app_localizations_es.dart';

CategoriaPlan _cat(String c, double gastado, double limite,
        {Pilar pilar = Pilar.base}) =>
    CategoriaPlan(
      categoria: c,
      gastado: gastado,
      limite: limite,
      subs: [SubPlan(subcategoria: 'x', gastado: gastado, pilar: pilar)],
    );

/// El mes de la demostracion del prototipo, dia 21 de 30.
DatosInsights _demo({
  Map<String, String> vistos = const {},
  Map<String, String> descartados = const {},
  double? saldo,
  List<EventoCalendario> eventos = const [],
  List<AvanceMeta> metas = const [],
}) {
  const plan = PlanEquilibrio(ingreso: 5800);
  final datosPlan = DatosPlan(
    periodo: '2026-11',
    moneda: 'PEN',
    esActual: true,
    dia: 21,
    diasDelMes: 30,
    equilibrio: const Equilibrio(
      plan: plan,
      gastoBase: 2719.60,
      gastoDisfrute: 1534.90,
      aportado: 900,
    ),
    reglas: const ReglasPilar(),
    categorias: [
      _cat('Alimentacion', 1284.40, 1200),
      _cat('Vivienda', 1169.90, 1200),
      _cat('Suscripciones', 358.80, 380, pilar: Pilar.disfrute),
      _cat('Transporte', 612.30, 700),
      _cat('Compras', 389.90, 500, pilar: Pilar.disfrute),
      _cat('Salud', 210, 300),
    ],
    comprometido: const Comprometido(),
    movimientos: const [],
    sinClasificar: 0,
    suscripciones: const ResumenSuscripciones(),
    metas: metas,
    invertido: 0,
    gastoTotal: 4254.50,
    hayLimitesAnteriores: false,
    promedioGasto: 0,
  );
  return DatosInsights(
    plan: datosPlan,
    proyeccion: const DatosProyeccion(
      periodo: '2026-11',
      moneda: 'PEN',
      dia: 21,
      diasDelMes: 30,
      gastos: const [],
      conocidos: const [],
      limites: const {},
      plan: plan,
      reglas: const ReglasPilar(),
      ingresosReales: 0,
      ingresosFuturos: 0,
      aportesReales: 900,
      aportesFuturos: 0,
      fijos: const {'Vivienda'},
      efectivoAlCierre: null,
      sinImporte: 0,
      pendientes: 0,
    ),
    calendario: DatosCalendario(
      moneda: 'PEN',
      calendario: Calendario.armar(eventos, saldoInicial: saldo),
      fechaSaldo: '',
      pendientes: 0,
      metas: const {},
    ),
    historial: const DatosHistorial(
        moneda: 'PEN', ultimos: [], anios: [], atipicos: []),
    suscripciones: const [],
    vistos: vistos,
    descartados: descartados,
  );
}

({List<Insight> activos, List<Insight> descartados}) _generar(DatosInsights d) =>
    generarInsights(
      L10nEs(),
      d,
      plata: (v) => 'S/ ${v.toStringAsFixed(2)}',
      mesAnio: (p) => p,
      fecha: (f) => '${f.day}/${f.month}',
    );

void main() {
  test('reproduce los insights de presupuesto del prototipo', () {
    final r = _generar(_demo());
    final ids = r.activos.map((i) => i.id).toList();
    // Alimentacion se paso; Suscripciones (94 %) y Transporte (87 %) se
    // acercan; Compras (78 %) y Salud (70 %) no.
    expect(ids, contains('presu.excedido.Alimentacion'));
    expect(ids, contains('presu.cerca.Suscripciones'));
    expect(ids, contains('presu.cerca.Transporte'));
    expect(ids.where((x) => x.contains('Compras') || x.contains('Salud')),
        isEmpty);
    final exc = r.activos.firstWhere((i) => i.id == 'presu.excedido.Alimentacion');
    expect(exc.dato, '+S/ 84.40');
    expect(exc.titulo, 'Excediste tu límite de Alimentacion');
  });

  test('una categoria con pago programado no avisa que se acerca', () {
    // Vivienda va al 97 %, pero es el alquiler programado: ya lo cumplio.
    final ids = _generar(_demo()).activos.map((i) => i.id);
    expect(ids, isNot(contains('presu.cerca.Vivienda')));
  });

  test('Disfrute avisa desde el 85 %; Base solo si se pasa', () {
    final ids = _generar(_demo()).activos.map((i) => i.id);
    expect(ids, contains('pilar.disf'));
    expect(ids, isNot(contains('pilar.base')));
  });

  test('lo mas grave va primero', () {
    final r = _generar(_demo());
    expect(r.activos.first.id, 'presu.excedido.Alimentacion');
    for (var i = 1; i < r.activos.length; i++) {
      expect(r.activos[i - 1].score, greaterThanOrEqualTo(r.activos[i].score));
    }
  });

  test('un descartado no vuelve mientras sus datos no cambien', () {
    final firma = _generar(_demo())
        .activos
        .firstWhere((i) => i.id == 'presu.excedido.Alimentacion')
        .firma;
    final r = _generar(
        _demo(descartados: {'presu.excedido.Alimentacion': firma}));
    expect(r.activos.map((i) => i.id),
        isNot(contains('presu.excedido.Alimentacion')));
    expect(r.descartados.single.id, 'presu.excedido.Alimentacion');

    // Con otra firma (el exceso crecio), vuelve.
    final otra = _generar(
        _demo(descartados: {'presu.excedido.Alimentacion': 'vieja'}));
    expect(otra.activos.map((i) => i.id),
        contains('presu.excedido.Alimentacion'));
  });

  test('lo ya visto deja de ser nuevo', () {
    final todos = _generar(_demo()).activos;
    expect(todos.every((i) => i.nuevo), isTrue);
    final vistos = {for (final i in todos) i.id: i.firma};
    expect(_generar(_demo(vistos: vistos)).activos.any((i) => i.nuevo),
        isFalse);
  });

  test('liquidez: el primer dia en que no alcanzaria', () {
    final r = _generar(_demo(saldo: 100, eventos: [
      EventoCalendario(
        fecha: DateTime(2026, 11, 25),
        tipo: TipoEvento.gasto,
        titulo: 'Alquiler',
        monto: 1200,
      ),
    ]));
    final i = r.activos.first;
    expect(i.id, 'liquidez');
    expect(i.dato, '−S/ 1100.00');
  });

  test('una meta casi completa', () {
    final r = _generar(_demo(metas: const [
      AvanceMeta(
        meta: Meta(id: 'm', nombre: 'Viaje', objetivo: 1000),
        ahorrado: 950,
        aportadoEnPeriodo: 50,
      ),
    ]));
    expect(r.activos.map((i) => i.id), contains('metas.cerca.m'));
  });
}
