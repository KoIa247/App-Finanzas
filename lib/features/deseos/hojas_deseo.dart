import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/fechas.dart';
import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../data/repos/vistas.dart';
import '../../domain/deseo.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/piezas.dart';

// ============================================================================
//  COMUNES
// ============================================================================

Future<T?> _hoja<T>(BuildContext context, Widget hijo) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
          child: hijo,
        ),
      ),
    );

class _Titulo extends StatelessWidget {
  const _Titulo(this.titulo, [this.sub]);

  final String titulo;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: TextStyle(
            fontFamily: fuenteTitular,
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: t.tinta,
          ),
        ),
        if (sub != null) ...[
          const SizedBox(height: 4),
          Text(
            sub!,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: t.tinta.withValues(alpha: 0.66),
            ),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }
}

Widget _rotulo(BuildContext context, String s) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        s,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: context.tokens.tinta,
        ),
      ),
    );

double? _numero(String s) => double.tryParse(s.replaceAll(',', '').trim());

String _simbolo(String moneda) => switch (moneda) {
      'USD' => r'$ ',
      'EUR' => '€ ',
      _ => 'S/ ',
    };

final _soloNumero = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

// ============================================================================
//  NUEVO PRODUCTO / EDITAR
// ============================================================================

/// Alta o edicion de un deseo. Con [enlace] o [precio] llega prellenado
/// desde lo que se pego.
Future<void> abrirFormDeseo(
  BuildContext context, {
  Deseo? previo,
  EnlaceLeido? enlace,
  ({double precio, String moneda})? precio,
  required String moneda,
}) =>
    _hoja(
      context,
      _FormDeseo(
          previo: previo, enlace: enlace, precio: precio, moneda: moneda),
    );

class _FormDeseo extends ConsumerStatefulWidget {
  const _FormDeseo({
    this.previo,
    this.enlace,
    this.precio,
    required this.moneda,
  });

  final Deseo? previo;
  final EnlaceLeido? enlace;
  final ({double precio, String moneda})? precio;
  final String moneda;

  @override
  ConsumerState<_FormDeseo> createState() => _EstadoForm();
}

class _EstadoForm extends ConsumerState<_FormDeseo> {
  late final Deseo? _p = widget.previo;
  late final _nombre =
      TextEditingController(text: _p?.nombre ?? widget.enlace?.nombre ?? '');
  late final _tienda =
      TextEditingController(text: _p?.tienda ?? widget.enlace?.tienda ?? '');
  late final _marca = TextEditingController(text: _p?.marca ?? '');
  late final _variante = TextEditingController(text: _p?.variante ?? '');
  late final _url =
      TextEditingController(text: _p?.url ?? widget.enlace?.url ?? '');
  late final _precio = TextEditingController(
      text: widget.precio == null
          ? ''
          : widget.precio!.precio.toStringAsFixed(2));
  late final _objetivo = TextEditingController(
      text: _p?.objetivo == null ? '' : _p!.objetivo!.toStringAsFixed(2));
  late String _moneda = _p?.moneda ??
      widget.precio?.moneda ??
      widget.enlace?.moneda ??
      widget.moneda;
  Disponibilidad _disp = Disponibilidad.sinDato;
  bool _guardando = false;

  @override
  void dispose() {
    for (final c in [
      _nombre,
      _tienda,
      _marca,
      _variante,
      _url,
      _precio,
      _objetivo
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    final l = L10n.of(context);
    setState(() => _guardando = true);
    final repo = ref.read(repositorioProvider);
    final objetivo = _numero(_objetivo.text);
    final base = _p ??
        Deseo(
          id: 'de_${DateTime.now().microsecondsSinceEpoch}',
          nombre: '',
          creado: ahoraLima(),
        );
    final d = base.copyWith(
      nombre: _nombre.text.trim(),
      tienda: _tienda.text.trim(),
      marca: _marca.text.trim(),
      variante: _variante.text.trim(),
      url: _url.text.trim(),
      moneda: _moneda,
      objetivo: objetivo,
      quitarObjetivo: objetivo == null,
    );
    await repo.guardarDeseo(d);
    final precio = _numero(_precio.text);
    if (precio != null && precio > 0) {
      await repo.registrarPrecio(d.id, precio, disponibilidad: _disp);
    }
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_p == null ? l.desGuardado : l.desActualizado),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    InputDecoration dec(String label, [String? hint]) =>
        InputDecoration(labelText: label, hintText: hint);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Titulo(_p == null ? l.desNuevo : l.desEditar, l.desNuevoSub),
        TextField(
          controller: _nombre,
          onChanged: (_) => setState(() {}),
          textCapitalization: TextCapitalization.sentences,
          decoration: dec(l.desNombre, l.desNombreHint),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _tienda,
                decoration: dec(l.desTienda, l.desTiendaHint),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _marca,
                decoration: dec(l.desMarca, l.desOpcional),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _variante,
          decoration: dec(l.desVariante, l.desVarianteHint),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _url,
          keyboardType: TextInputType.url,
          decoration: dec(l.desEnlace, l.desOpcional),
        ),
        _rotulo(context, l.desMoneda),
        Segmentado<String>(
          valor: _moneda,
          relleno: true,
          opciones: const {'PEN': 'S/ PEN', 'USD': r'$ USD', 'EUR': '€ EUR'},
          alCambiar: (v) => setState(() => _moneda = v),
        ),
        if (_p == null) ...[
          _rotulo(context, l.desPrecioVisto),
          TextField(
            controller: _precio,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: _soloNumero,
            decoration: InputDecoration(prefixText: _simbolo(_moneda)),
          ),
          _rotulo(context, l.desDisponibilidad),
          Segmentado<Disponibilidad>(
            valor: _disp,
            relleno: true,
            opciones: {
              Disponibilidad.disponible: l.desDisponible,
              Disponibilidad.agotado: l.desAgotado,
              Disponibilidad.sinDato: l.desSinDato,
            },
            alCambiar: (v) => setState(() => _disp = v),
          ),
        ],
        _rotulo(context, l.desObjetivo),
        TextField(
          controller: _objetivo,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _soloNumero,
          decoration: InputDecoration(
            prefixText: _simbolo(_moneda),
            helperText: l.desObjetivoAyuda,
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed:
              _nombre.text.trim().isEmpty || _guardando ? null : _guardar,
          child:
              Text(_nombre.text.trim().isEmpty ? l.progPonleNombre : l.guardar),
        ),
      ],
    );
  }
}

// ============================================================================
//  REGISTRAR PRECIO
// ============================================================================

Future<void> abrirRegistrarPrecio(BuildContext context, Deseo d) =>
    _hoja(context, _RegistrarPrecio(d));

class _RegistrarPrecio extends ConsumerStatefulWidget {
  const _RegistrarPrecio(this.d);

  final Deseo d;

  @override
  ConsumerState<_RegistrarPrecio> createState() => _EstadoPrecio();
}

class _EstadoPrecio extends ConsumerState<_RegistrarPrecio> {
  final _precio = TextEditingController();
  Disponibilidad _disp = Disponibilidad.disponible;

  @override
  void dispose() {
    _precio.dispose();
    super.dispose();
  }

  Future<void> _guardar(double v) async {
    final l = L10n.of(context);
    await ref
        .read(repositorioProvider)
        .registrarPrecio(widget.d.id, v, disponibilidad: _disp);
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.desPrecioGuardado)));
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final v = _numero(_precio.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Titulo(l.desRegistrarPrecio, l.desRegistrarPrecioSub(widget.d.nombre)),
        TextField(
          controller: _precio,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _soloNumero,
          decoration: InputDecoration(prefixText: _simbolo(widget.d.moneda)),
        ),
        _rotulo(context, l.desDisponibilidad),
        Segmentado<Disponibilidad>(
          valor: _disp,
          relleno: true,
          opciones: {
            Disponibilidad.disponible: l.desDisponible,
            Disponibilidad.agotado: l.desAgotado,
            Disponibilidad.sinDato: l.desSinDato,
          },
          alCambiar: (x) => setState(() => _disp = x),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: v == null || v <= 0 ? null : () => _guardar(v),
          child: Text(l.guardar),
        ),
      ],
    );
  }
}

// ============================================================================
//  PLAN DE COMPRA
// ============================================================================

Future<void> abrirPlanCompra(BuildContext context, Deseo d) =>
    _hoja(context, _PlanCompra(d));

class _PlanCompra extends ConsumerStatefulWidget {
  const _PlanCompra(this.d);

  final Deseo d;

  @override
  ConsumerState<_PlanCompra> createState() => _EstadoPlan();
}

class _EstadoPlan extends ConsumerState<_PlanCompra> {
  late String _fecha = widget.d.planFecha;
  late MedioCompra _medio = widget.d.planMedio;
  late String _cat =
      widget.d.planCategoria.isNotEmpty ? widget.d.planCategoria : 'Compras';
  late final _max = TextEditingController(
    text: widget.d.planMax == null ? '' : widget.d.planMax!.toStringAsFixed(2),
  );

  @override
  void dispose() {
    _max.dispose();
    super.dispose();
  }

  DateTime get _hoy => DateTime.parse(hoyLima());

  Future<void> _guardar({bool quitar = false}) async {
    final l = L10n.of(context);
    final max = _numero(_max.text);
    final d = quitar
        ? widget.d.copyWith(
            planFecha: '',
            quitarPlanMax: true,
            planMedio: MedioCompra.sinDecidir)
        : widget.d.copyWith(
            planFecha: _fecha,
            planMax: max,
            quitarPlanMax: max == null,
            planMedio: _medio,
            planCategoria: _cat,
          );
    await ref.read(repositorioProvider).guardarDeseo(d);
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(quitar ? l.desPlanQuitado : l.desPlanGuardado),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final hoy = _hoy;
    final finMes = DateTime(hoy.year, hoy.month + 1, 0);
    final opciones = <(String, DateTime)>[
      (l.desEsteMes, finMes),
      (l.desProximoMes, DateTime(hoy.year, hoy.month + 2, 0)),
      (l.desEn3Meses, DateTime(hoy.year, hoy.month + 4, 0)),
    ];
    final ultimo = widget.d.ultimo?.precio;
    final categorias = (ref.watch(categoriasProvider).valueOrNull ?? const [])
        .where((c) => c.tipoAplicable == 'GASTO')
        .map((c) => c.categoria)
        .toSet()
        .toList();
    if (!categorias.contains(_cat)) categorias.insert(0, _cat);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Titulo(l.desPlanCompra, l.desPlanCompraSub),
        _rotulo(context, l.desCuando),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (txt, f) in opciones)
              ChoiceChip(
                label: Text(txt),
                selected: _fecha == _iso(f),
                onSelected: (_) => setState(() => _fecha = _iso(f)),
              ),
            ActionChip(
              avatar: const Icon(Icons.event_outlined, size: 16),
              label: Text(
                  _fecha.isEmpty || opciones.any((o) => _iso(o.$2) == _fecha)
                      ? l.desElegirFecha
                      : fechaCortaL(context, _fecha)),
              onPressed: () async {
                final f = await showDatePicker(
                  context: context,
                  initialDate: DateTime.tryParse(_fecha) ?? hoy,
                  firstDate: hoy,
                  lastDate: DateTime(hoy.year + 3),
                );
                if (f != null) setState(() => _fecha = _iso(f));
              },
            ),
          ],
        ),
        _rotulo(context, l.desHasta),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _max,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: _soloNumero,
                decoration:
                    InputDecoration(prefixText: _simbolo(widget.d.moneda)),
              ),
            ),
            if (ultimo != null) ...[
              const SizedBox(width: 10),
              TextButton(
                onPressed: () =>
                    setState(() => _max.text = ultimo.toStringAsFixed(2)),
                child: Text(
                    l.desUsarUltimo(plata(ultimo, moneda: widget.d.moneda))),
              ),
            ],
          ],
        ),
        _rotulo(context, l.desComo),
        Segmentado<MedioCompra>(
          valor: _medio,
          relleno: true,
          opciones: {
            MedioCompra.contado: l.desContado,
            MedioCompra.tarjeta: l.desTarjeta,
            MedioCompra.sinDecidir: l.desAunNoSe,
          },
          alCambiar: (v) => setState(() => _medio = v),
        ),
        _rotulo(context, l.desAsignacion),
        InputDecorator(
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _cat,
              items: [
                for (final c in categorias)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setState(() => _cat = v ?? _cat),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l.desAsignacionNota,
          style:
              TextStyle(fontSize: 11.5, color: t.tinta.withValues(alpha: 0.6)),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _fecha.isEmpty ? null : _guardar,
          child: Text(_fecha.isEmpty ? l.desEligeCuando : l.guardar),
        ),
        if (widget.d.planificado)
          TextButton(
            onPressed: () => _guardar(quitar: true),
            style: TextButton.styleFrom(foregroundColor: t.critico),
            child: Text(l.desQuitarPlan),
          ),
      ],
    );
  }
}

// ============================================================================
//  IMPACTO
// ============================================================================

final _impactoProvider = FutureProvider.autoDispose
    .family<ImpactoDeseo, (String, String, double)>((ref, k) async {
  ref.watch(revisionProvider);
  final d = (await ref.watch(deseosProvider.future))
      .deseos
      .firstWhere((x) => x.id == k.$1);
  return ref.watch(repositorioProvider).impactoDeseo(d, k.$2, k.$3);
});

/// «Impacto de compra»: lo que la compra le haria al plan, ahora o despues.
/// Es una simulacion: nada se escribe.
Future<void> abrirImpacto(BuildContext context, Deseo d) =>
    _hoja(context, _Impacto(d));

class _Impacto extends ConsumerStatefulWidget {
  const _Impacto(this.d);

  final Deseo d;

  @override
  ConsumerState<_Impacto> createState() => _EstadoImpacto();
}

class _EstadoImpacto extends ConsumerState<_Impacto> {
  late String _periodo =
      widget.d.planificado ? periodoDe(widget.d.planFecha) : periodoActual();

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final d = widget.d;
    final precio = d.precioEstimado;
    final actual = periodoActual();
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);
    String mes(String per) => nombreMesL(context, per);

    final opciones = <(String, String)>{
      (l.desHoy, actual),
      if (d.planificado)
        (
          l.desTuFecha(fechaCortaL(context, d.planFecha)),
          periodoDe(d.planFecha)
        ),
      (l.desEn1Mes, periodoSumar(actual, 1)),
      (l.desEn3Meses, periodoSumar(actual, 3)),
    }.toList();

    if (precio == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Titulo(l.desImpacto, d.nombre),
          Text(l.desImpactoSinPrecio),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              abrirRegistrarPrecio(context, d);
            },
            child: Text(l.desRegistrarPrecio),
          ),
        ],
      );
    }

    final ahora = ref.watch(_impactoProvider((d.id, actual, precio)));
    final elegido = ref.watch(_impactoProvider((d.id, _periodo, precio)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.desImpacto.toUpperCase(),
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            color: t.tinta.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          d.nombre,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: fuenteTitular,
            fontWeight: FontWeight.w600,
            fontSize: 17,
            color: t.tinta,
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (txt, per) in opciones)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(txt),
                    selected: _periodo == per,
                    onSelected: (_) => setState(() => _periodo = per),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        elegido.when(
          skipLoadingOnReload: true,
          loading: () => const SizedBox(
              height: 140, child: Center(child: CircularProgressIndicator())),
          error: (e, _) => Text('$e'),
          data: (i) {
            final v = i.veredicto;
            final malo = v != VeredictoDeseo.cabe;
            final (titulo, monto, nota) = switch (v) {
              VeredictoDeseo.presupuesto => (
                  l.desNoCabeEn(i.categoria),
                  -i.disponibleTras,
                  l.desPorEncimaDe(i.categoria, mes(i.periodo)),
                ),
              VeredictoDeseo.libre => (
                  l.desNoCabeLibre,
                  -i.libreTras!,
                  l.desPorEncimaLibre,
                ),
              VeredictoDeseo.pilar => (
                  l.desNoCabePilar(_pilar(l, i)),
                  -i.pilarTras!,
                  l.desPorEncimaDe(_pilar(l, i), mes(i.periodo)),
                ),
              VeredictoDeseo.cabe => (
                  l.desCabe,
                  i.conLimite
                      ? i.disponibleTras
                      : (i.libreTras ?? i.pilarTras ?? 0),
                  i.conLimite
                      ? l.desQuedanEn(i.categoria, mes(i.periodo))
                      : i.libreTras != null
                          ? l.desQuedanLibre
                          : l.desQuedanEn(_pilar(l, i), mes(i.periodo)),
                ),
            };
            final (fondo, tinta) = malo
                ? (const Color(0x24C2566F), t.critico)
                : (const Color(0x3386C79A), t.bueno);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  decoration: BoxDecoration(
                    color: fondo,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_periodo == actual ? l.desHoyMinus : mes(_periodo)} · '
                        '${switch (d.planMedio) {
                          MedioCompra.tarjeta => l.desConTarjeta,
                          MedioCompra.contado => l.desAlContado,
                          MedioCompra.sinDecidir => l.desMedioSinDecidir,
                        }}',
                        style: TextStyle(
                            fontSize: 11.5,
                            color: t.tinta.withValues(alpha: 0.66)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        titulo,
                        style: TextStyle(
                          fontFamily: fuenteTitular,
                          fontWeight: FontWeight.w600,
                          fontSize: 17,
                          color: tinta,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        p(monto.abs()),
                        style: TextStyle(
                          fontFamily: fuenteTitular,
                          fontWeight: FontWeight.w700,
                          fontSize: 28,
                          letterSpacing: -0.6,
                          color: t.tinta,
                        ),
                      ),
                      Text(nota,
                          style: TextStyle(
                              fontSize: 12,
                              color: t.tinta.withValues(alpha: 0.66))),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(l.desPrecioEstimado,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: t.tinta)),
                    ),
                    Text(
                      p(precio),
                      style: TextStyle(
                        fontFamily: fuenteTitular,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: t.tinta,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    d.ultimo != null
                        ? l.desSupuestoUltimo(
                            fechaCortaL(context, d.ultimo!.fecha))
                        : l.desSupuestoMax,
                    l.desSupuestoEnvio,
                    if (i.limitePrestado) l.desSupuestoLimite,
                    if (i.otrosPlanificados > 0)
                      l.desSupuestoOtros(p(i.otrosPlanificados)),
                    if (d.planMedio == MedioCompra.tarjeta)
                      l.desSupuestoTarjeta,
                  ].join(' · '),
                  style: TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      color: t.tinta.withValues(alpha: 0.6)),
                ),
                const SizedBox(height: 18),
                Text(
                  l.desAhoraODespues.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: t.tinta.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 8),
                ahora.maybeWhen(
                  data: (a) => _Tabla(
                    a: a,
                    b: i,
                    colA: l.desHoy,
                    colB: _periodo == actual ? l.desHoy : mes(_periodo),
                    p: p,
                  ),
                  orElse: () => const SizedBox(height: 60),
                ),
                const SizedBox(height: 14),
                Text(
                  l.desSimulacion,
                  style: TextStyle(
                      fontSize: 11.5, color: t.tinta.withValues(alpha: 0.6)),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  String _pilar(L10n l, ImpactoDeseo i) => nombrePilar(l, i.pilar);
}

class _Tabla extends StatelessWidget {
  const _Tabla({
    required this.a,
    required this.b,
    required this.colA,
    required this.colB,
    required this.p,
  });

  final ImpactoDeseo a;
  final ImpactoDeseo b;
  final String colA;
  final String colB;
  final String Function(double) p;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;

    Widget celda(double? v, String nota) => SizedBox(
          width: 104,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                v == null ? '—' : '${v < 0 ? '−' : ''}${p(v.abs())}',
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: v != null && v < 0 ? t.critico : t.tinta,
                ),
              ),
              Text(
                v == null ? nota : (v < 0 ? l.desExcede : l.desDisponibleCorto),
                style: TextStyle(
                    fontSize: 10.5, color: t.tinta.withValues(alpha: 0.6)),
              ),
            ],
          ),
        );

    Widget fila(String nombre, String sub, double? va, double? vb,
            [String notaA = '', String notaB = '']) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nombre,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: t.tinta)),
                    Text(sub,
                        style: TextStyle(
                            fontSize: 10.5,
                            color: t.tinta.withValues(alpha: 0.6))),
                  ],
                ),
              ),
              celda(va, notaA),
              celda(vb, notaB),
            ],
          ),
        );

    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: SizedBox()),
            for (final c in [colA, colB])
              SizedBox(
                width: 104,
                child: Text(
                  c,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: t.tinta),
                ),
              ),
          ],
        ),
        Divider(color: t.tinta.withValues(alpha: 0.08)),
        if (a.conLimite || b.conLimite)
          fila(
              a.categoria,
              l.desTrasCompra,
              a.conLimite ? a.disponibleTras : null,
              b.conLimite ? b.disponibleTras : null,
              l.desSinLimite,
              l.desSinLimite),
        fila(nombrePilar(l, a.pilar), l.desTrasCompra, a.pilarTras, b.pilarTras,
            l.desSinPlan, l.desSinPlan),
        fila(l.libreKicker, l.desTrasCompra, a.libreTras, b.libreTras,
            l.desSoloEsteMes, l.desSoloEsteMes),
      ],
    );
  }
}

// ============================================================================
//  YA LO COMPRE
// ============================================================================

Future<void> abrirCompra(BuildContext context, Deseo d) =>
    _hoja(context, _Compra(d));

class _Compra extends ConsumerStatefulWidget {
  const _Compra(this.d);

  final Deseo d;

  @override
  ConsumerState<_Compra> createState() => _EstadoCompra();
}

class _EstadoCompra extends ConsumerState<_Compra> {
  late final _monto = TextEditingController(
    text: widget.d.precioEstimado?.toStringAsFixed(2) ?? '',
  );
  String _fecha = hoyLima();
  bool _registrar = true;
  bool _guardando = false;

  @override
  void dispose() {
    _monto.dispose();
    super.dispose();
  }

  Future<void> _guardar(double monto) async {
    final l = L10n.of(context);
    setState(() => _guardando = true);
    final d = widget.d;
    await ref.read(repositorioProvider).comprarDeseo(
          d,
          monto: monto,
          fecha: _fecha,
          registrarGasto: _registrar,
          categoria: d.planCategoria.isNotEmpty ? d.planCategoria : 'Compras',
        );
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_registrar ? l.desCompradoConGasto : l.desComprado),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final monto = _numero(_monto.text);
    final idioma = Localizations.localeOf(context).languageCode;
    final hoy = DateTime.parse(hoyLima());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Titulo(l.desYaLoCompre, widget.d.nombre),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _monto,
                onChanged: (_) => setState(() {}),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: _soloNumero,
                decoration: InputDecoration(
                  labelText: l.desPagado,
                  prefixText: _simbolo(widget.d.moneda),
                ),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.event_outlined, size: 16),
              label: Text(DateFormat(idioma == 'en' ? 'MMM d' : 'd MMM', idioma)
                  .format(DateTime.parse(_fecha))
                  .replaceAll('.', '')),
              onPressed: () async {
                final f = await showDatePicker(
                  context: context,
                  initialDate: DateTime.parse(_fecha),
                  firstDate: DateTime(hoy.year - 1),
                  lastDate: hoy,
                );
                if (f != null) setState(() => _fecha = _iso(f));
              },
            ),
          ],
        ),
        const SizedBox(height: 14),
        _Opcion(
          activa: _registrar,
          titulo: l.desRegistrarAhora,
          sub: l.desRegistrarAhoraSub(widget.d.planCategoria.isNotEmpty
              ? widget.d.planCategoria
              : 'Compras'),
          alTocar: () => setState(() => _registrar = true),
        ),
        _Opcion(
          activa: !_registrar,
          titulo: l.desSinMovimiento,
          sub: l.desSinMovimientoSub,
          alTocar: () => setState(() => _registrar = false),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: monto == null || monto <= 0 || _guardando
              ? null
              : () => _guardar(monto),
          child: Text(l.desMarcarComprado),
        ),
        const SizedBox(height: 6),
        Text(
          l.desCompradoNota,
          style:
              TextStyle(fontSize: 11.5, color: t.tinta.withValues(alpha: 0.6)),
        ),
      ],
    );
  }
}

class _Opcion extends StatelessWidget {
  const _Opcion({
    required this.activa,
    required this.titulo,
    required this.sub,
    required this.alTocar,
  });

  final bool activa;
  final String titulo;
  final String sub;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      selected: activa,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                activa
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: activa ? t.marca : t.tinta.withValues(alpha: 0.4),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo,
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: t.tinta)),
                    Text(sub,
                        style: TextStyle(
                            fontSize: 12,
                            color: t.tinta.withValues(alpha: 0.66))),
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
