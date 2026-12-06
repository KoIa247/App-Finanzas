import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas.dart';
import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../domain/actividad.dart';
import '../../domain/movimiento.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/async.dart';
import '../../widgets/piezas.dart';
import '../shell/caparazon.dart';
import 'ficha_movimiento.dart';

/// Actividad, como en el v44: el mes con sus flechas, lo que espera
/// revision, la busqueda con sus filtros y la lista por dia.
class PantallaMovimientos extends ConsumerStatefulWidget {
  const PantallaMovimientos({super.key});

  @override
  ConsumerState<PantallaMovimientos> createState() => _Estado();
}

class _Estado extends ConsumerState<PantallaMovimientos> {
  late final _busqueda =
      TextEditingController(text: ref.read(filtroActividadProvider).texto);
  bool _abierto = false;

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _poner(FiltroActividad f) =>
      ref.read(filtroActividadProvider.notifier).poner(f);

  @override
  Widget build(BuildContext context) {
    final movs = ref.watch(actividadProvider);
    final f = ref.watch(filtroActividadProvider);
    // Si otra pantalla limpio la busqueda, el campo la sigue.
    if (f.texto != _busqueda.text) _busqueda.text = f.texto;

    return RefreshIndicator(
      onRefresh: () async => ref.read(revisionProvider.notifier).refrescar(),
      child: movs.vista(
        (lista) => _Contenido(
          movs: lista,
          filtro: f,
          busqueda: _busqueda,
          abierto: _abierto,
          alAbrir: () => setState(() => _abierto = !_abierto),
          alFiltrar: _poner,
        ),
        alReintentar: () => ref.invalidate(actividadProvider),
        altoCarga: 300,
      ),
    );
  }
}

final _sinBorde = OutlineInputBorder(
  borderRadius: BorderRadius.circular(radioPastilla),
  borderSide: BorderSide.none,
);

class _Contenido extends ConsumerWidget {
  const _Contenido({
    required this.movs,
    required this.filtro,
    required this.busqueda,
    required this.abierto,
    required this.alAbrir,
    required this.alFiltrar,
  });

  final List<Movimiento> movs;
  final FiltroActividad filtro;
  final TextEditingController busqueda;
  final bool abierto;
  final VoidCallback alAbrir;
  final ValueChanged<FiltroActividad> alFiltrar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final hoy = hoyLima();
    final periodo = ref.watch(periodoProvider);
    final esActual = periodo == periodoActual();
    final pendientes = (ref.watch(pendientesProvider).valueOrNull ?? const [])
        .where((m) => m.moneda == ref.watch(monedaProvider))
        .length;

    // Fuera del mes en curso, «hoy» y «7 dias» no tienen sentido.
    final f = esActual ? filtro : filtro.copyWith(fecha: FechaActividad.mes);
    final dups = posiblesDuplicados(movs);
    final vis = filtrarActividad(movs, f, hoy: hoy, duplicados: dups);
    final dias = agruparPorDia(vis);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
      children: [
        const _PasoMes(),
        if (pendientes > 0) ...[
          const SizedBox(height: 12),
          _TarjetaRevisar(pendientes),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: busqueda,
                onChanged: (v) => alFiltrar(f.copyWith(texto: v)),
                textInputAction: TextInputAction.search,
                style: TextStyle(fontSize: 14, color: t.tinta),
                decoration: InputDecoration(
                  hintText: l.actBuscar,
                  isDense: true,
                  filled: true,
                  fillColor: t.superficie,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  prefixIcon: Icon(Icons.search_rounded,
                      size: 19, color: t.tinta.withValues(alpha: 0.6)),
                  suffixIcon: busqueda.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l.actLimpiarBusqueda,
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            busqueda.clear();
                            alFiltrar(f.copyWith(texto: ''));
                          },
                        ),
                  border: _sinBorde,
                  enabledBorder: _sinBorde,
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(radioPastilla),
                    borderSide: BorderSide(color: t.bueno, width: 1.4),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _BotonFiltros(
              activos: f.activos,
              abierto: abierto,
              alTocar: alAbrir,
            ),
          ],
        ),
        if (abierto) ...[
          const SizedBox(height: 10),
          _Panel(
            filtro: f,
            esActual: esActual,
            fuentes: contarFuentes(movs),
            categorias: categoriasDe(movs),
            alFiltrar: alFiltrar,
          ),
        ],
        if (dups.isNotEmpty) ...[
          const SizedBox(height: 10),
          _Duplicados(
            n: dups.length,
            activo: f.soloDuplicados,
            alTocar: () =>
                alFiltrar(f.copyWith(soloDuplicados: !f.soloDuplicados)),
          ),
        ],
        if (f.hayAlgo) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  l.actResultados(vis.length),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: t.tinta.withValues(alpha: 0.66),
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  busqueda.clear();
                  ref.read(filtroActividadProvider.notifier).limpiar();
                },
                style: TextButton.styleFrom(foregroundColor: t.bueno),
                child: Text(l.actQuitarFiltros),
              ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        if (dias.isEmpty)
          _Vacio(
            titulo: movs.isEmpty ? l.actVacioMesTitulo : l.actVacioTitulo,
            texto: movs.isEmpty ? l.actVacioMesTexto : l.actVacioTexto,
          )
        else
          for (final d in dias) _Dia(d, hoy: hoy, duplicados: dups),
      ],
    );
  }
}

/// «‹ Noviembre 2026 · este mes ›». Va hacia atras hasta el primer mes con
/// movimientos y hacia adelante hasta el mes en curso.
class _PasoMes extends ConsumerWidget {
  const _PasoMes();

  static String _mover(String periodo, int k) {
    final p = periodo.split('-').map(int.parse).toList();
    final d = DateTime(p[0], p[1] + k);
    return '${d.year}-${d.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final periodo = ref.watch(periodoProvider);
    final actual = periodoActual();
    final periodos = ref.watch(periodosProvider).valueOrNull ?? const [];
    final primero = periodos.fold(
        actual, (String a, String p) => p.compareTo(a) < 0 ? p : a);
    final ant = _mover(periodo, -1);
    final sig = _mover(periodo, 1);
    final hayAnt = ant.compareTo(primero) >= 0;
    final haySig = sig.compareTo(actual) <= 0;
    void ir(String p) {
      ref.read(periodoProvider.notifier).cambiar(p);
      // Cambiar de mes devuelve la fecha a «todo el mes».
      final f = ref.read(filtroActividadProvider);
      ref
          .read(filtroActividadProvider.notifier)
          .poner(f.copyWith(fecha: FechaActividad.mes));
    }

    Widget flecha(IconData i, String tip, bool activa, String destino) =>
        IconButton(
          tooltip: tip,
          onPressed: activa ? () => ir(destino) : null,
          icon: Icon(i, size: 20),
          color: t.tinta,
          disabledColor: t.tinta.withValues(alpha: 0.25),
        );

    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: t.superficie,
        borderRadius: BorderRadius.circular(radioPastilla),
      ),
      child: Row(
        children: [
          flecha(Icons.chevron_left_rounded, l.actMesAnterior, hayAnt, ant),
          Expanded(
            child: GestureDetector(
              onTap: periodo == actual ? null : () => ir(actual),
              child: Text(
                periodo == actual
                    ? l.actMesEste(periodoLargoL(context, periodo))
                    : periodoLargoL(context, periodo),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: t.tinta,
                ),
              ),
            ),
          ),
          flecha(Icons.chevron_right_rounded, l.actMesSiguiente, haySig, sig),
        ],
      ),
    );
  }
}

class _TarjetaRevisar extends ConsumerWidget {
  const _TarjetaRevisar(this.n);

  final int n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    return Material(
      color: const Color(0x2EE08B5B),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => ref.read(seccionProvider.notifier).ir(Seccion.revision),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0xFF9E4420),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.mail_outline_rounded,
                    size: 17, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.actPorRevisarN(n),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: t.aviso,
                      ),
                    ),
                    Text(
                      l.actPorRevisarTexto,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: t.tinta.withValues(alpha: 0.66),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: t.aviso),
            ],
          ),
        ),
      ),
    );
  }
}

class _BotonFiltros extends StatelessWidget {
  const _BotonFiltros({
    required this.activos,
    required this.abierto,
    required this.alTocar,
  });

  final int activos;
  final bool abierto;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final lleno = activos > 0;
    return Material(
      color: lleno ? t.marca : t.superficie,
      borderRadius: BorderRadius.circular(radioPastilla),
      child: InkWell(
        borderRadius: BorderRadius.circular(radioPastilla),
        onTap: alTocar,
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.tune_rounded,
                  size: 17, color: lleno ? t.marcaTinta : t.tinta),
              const SizedBox(width: 7),
              Text(
                lleno ? l.actFiltrosN(activos) : l.actFiltros,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: lleno ? t.marcaTinta : t.tinta,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.filtro,
    required this.esActual,
    required this.fuentes,
    required this.categorias,
    required this.alFiltrar,
  });

  final FiltroActividad filtro;
  final bool esActual;
  final Map<FuenteActividad, int> fuentes;
  final List<String> categorias;
  final ValueChanged<FiltroActividad> alFiltrar;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final f = filtro;

    Widget grupo(String titulo, List<Widget> chips) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo.toUpperCase(),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: t.tinta.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 7),
              Wrap(spacing: 6, runSpacing: 6, children: chips),
            ],
          ),
        );

    Widget chip(String s, bool on, VoidCallback alTocar) => Material(
          color: on ? t.marca : t.tinta.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(radioPastilla),
          child: InkWell(
            borderRadius: BorderRadius.circular(radioPastilla),
            onTap: alTocar,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Text(
                s,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: on ? t.marcaTinta : t.tinta,
                ),
              ),
            ),
          ),
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      decoration: BoxDecoration(
        color: t.superficie,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          grupo(l.actFecha, [
            for (final (k, s) in [
              (FechaActividad.mes, l.actTodoElMes),
              if (esActual) (FechaActividad.semana, l.actUltimos7),
              if (esActual) (FechaActividad.hoy, l.actHoy),
            ])
              chip(s, f.fecha == k, () => alFiltrar(f.copyWith(fecha: k))),
          ]),
          grupo(l.actTipo, [
            for (final (k, s) in [
              (TipoActividad.todo, l.actTodo),
              (TipoActividad.gastos, l.actGastos),
              (TipoActividad.ingresos, l.actIngresos),
              (TipoActividad.transferencias, l.actTransferencias),
            ])
              chip(s, f.tipo == k, () => alFiltrar(f.copyWith(tipo: k))),
          ]),
          grupo(l.actFuente, [
            for (final (k, s) in [
              (FuenteActividad.todo, l.actTodo),
              (FuenteActividad.correo, l.actDelCorreo),
              (FuenteActividad.aMano, l.actAMano),
            ])
              chip('$s · ${fuentes[k] ?? 0}', f.fuente == k,
                  () => alFiltrar(f.copyWith(fuente: k))),
          ]),
          if (categorias.isNotEmpty)
            grupo(l.actCategoria, [
              chip(l.actTodas, f.categoria.isEmpty,
                  () => alFiltrar(f.copyWith(categoria: ''))),
              for (final c in categorias)
                chip(
                  c == sinClasificar ? l.actSinCategoria : c,
                  f.categoria == c,
                  () => alFiltrar(
                      f.copyWith(categoria: f.categoria == c ? '' : c)),
                ),
            ]),
        ],
      ),
    );
  }
}

class _Duplicados extends StatelessWidget {
  const _Duplicados({
    required this.n,
    required this.activo,
    required this.alTocar,
  });

  final int n;
  final bool activo;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    return Material(
      color: activo ? t.aviso.withValues(alpha: 0.16) : t.superficie,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: t.aviso.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '2×',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: t.aviso,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activo ? l.actViendoDuplicados : l.actParecidos(n),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: t.tinta,
                      ),
                    ),
                    Text(
                      activo ? l.actVolverLista : l.actParecidosTexto,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: t.tinta.withValues(alpha: 0.64),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dia extends ConsumerWidget {
  const _Dia(this.d, {required this.hoy, required this.duplicados});

  final DiaActividad d;
  final String hoy;
  final Set<String> duplicados;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    final moneda = ref.watch(monedaProvider);
    final ayer = DateTime.parse(hoy).subtract(const Duration(days: 1));
    final esAyer = d.fecha ==
        '${ayer.year}-${ayer.month.toString().padLeft(2, '0')}-'
            '${ayer.day.toString().padLeft(2, '0')}';
    final titulo = d.fecha == hoy
        ? l.actHoy
        : esAyer
            ? l.actAyer
            : diaCortoL(context, d.fecha);
    final neto = d.neto;

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 7),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    titulo,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: t.tinta.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                if (neto.abs() > 0.004)
                  Text(
                    '${tapado ? '' : (neto > 0 ? '+' : '−')}'
                    '${plataQuiza(neto.abs(), moneda: moneda, tapado: tapado)}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color:
                          neto > 0 ? t.bueno : t.tinta.withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: t.superficie,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                for (final (i, m) in d.movimientos.indexed) ...[
                  if (i > 0) const DivisorLista(),
                  FichaMovimiento(
                    m,
                    mostrarFecha: false,
                    posibleDuplicado: duplicados.contains(m.id),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio({required this.titulo, required this.texto});

  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded,
              size: 30, color: t.tinta.withValues(alpha: 0.35)),
          const SizedBox(height: 10),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: fuenteTitular,
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: t.tinta,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            texto,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: t.tinta.withValues(alpha: 0.64),
            ),
          ),
        ],
      ),
    );
  }
}
