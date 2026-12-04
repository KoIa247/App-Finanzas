import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/fechas.dart';
import '../../core/tema.dart';
import '../../domain/programado.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/piezas.dart';

/// «Programar un movimiento»: algo que todavia no pasa pero ya tiene fecha.
/// Con [previo] edita uno que ya existe.
Future<void> abrirProgramado(
  BuildContext context, {
  required String moneda,
  required Map<String, String> metas,
  Programado? previo,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        _HojaProgramado(moneda: moneda, metas: metas, previo: previo),
  );
}

class _HojaProgramado extends ConsumerStatefulWidget {
  const _HojaProgramado({
    required this.moneda,
    required this.metas,
    this.previo,
  });

  final String moneda;
  final Map<String, String> metas;
  final Programado? previo;

  @override
  ConsumerState<_HojaProgramado> createState() => _Estado();
}

class _Estado extends ConsumerState<_HojaProgramado> {
  late TipoProgramado _tipo = widget.previo?.tipo ?? TipoProgramado.gasto;
  late Recurrencia _rec = widget.previo?.recurrencia ?? Recurrencia.mensual;
  late String? _meta = widget.previo?.metaId.isNotEmpty == true
      ? widget.previo!.metaId
      : widget.metas.keys.firstOrNull;
  late String _categoria = widget.previo?.categoria ?? '';
  late final _nombre = TextEditingController(text: widget.previo?.nombre ?? '');
  late final _monto = TextEditingController(
    text: widget.previo?.conMonto == true
        ? widget.previo!.monto!.toStringAsFixed(2)
        : '',
  );
  late final _dia = TextEditingController(
    text: '${widget.previo?.dia ?? DateTime.parse(hoyLima()).day}',
  );
  bool _guardando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _monto.dispose();
    _dia.dispose();
    super.dispose();
  }

  int get _diaN => (int.tryParse(_dia.text) ?? 1).clamp(1, 31);

  /// Si no le pones nombre a un aporte, se llama como su meta.
  String _nombreFinal(L10n l) {
    final n = _nombre.text.trim();
    if (n.isNotEmpty) return n;
    if (_tipo == TipoProgramado.aporte && _meta != null) {
      return l.progAporteA(widget.metas[_meta] ?? '');
    }
    return '';
  }

  String? _falta(L10n l) {
    if (_tipo == TipoProgramado.aporte && widget.metas.isEmpty) {
      return l.progPrimeroMeta;
    }
    if (_nombreFinal(l).isEmpty) return l.progPonleNombre;
    return null;
  }

  Future<void> _guardar() async {
    final l = L10n.of(context);
    setState(() => _guardando = true);
    final monto = double.tryParse(_monto.text.replaceAll(',', ''));
    final previo = widget.previo;
    final p = Programado(
      id: previo?.id ?? 'pg_${DateTime.now().microsecondsSinceEpoch}',
      tipo: _tipo,
      nombre: _nombreFinal(l),
      fecha: Programado.desdeDia(DateTime.parse(hoyLima()), _diaN),
      monto: monto != null && monto > 0 ? monto : null,
      moneda: previo?.moneda ?? widget.moneda,
      recurrencia: _rec,
      metaId: _tipo == TipoProgramado.aporte ? (_meta ?? '') : '',
      categoria: _tipo == TipoProgramado.gasto ? _categoria : '',
      fechaCreacion: previo?.fechaCreacion ?? hoyLima(),
    );
    await ref.read(repositorioProvider).guardarProgramado(p);
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(previo == null ? l.progAgregado : l.progActualizado),
    ));
  }

  Future<void> _quitar() async {
    final l = L10n.of(context);
    await ref.read(repositorioProvider).borrarProgramado(widget.previo!.id);
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.progQuitado)));
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final idioma = Localizations.localeOf(context).languageCode;
    final fecha =
        DateTime.parse(Programado.desdeDia(DateTime.parse(hoyLima()), _diaN));
    final cuando = DateFormat(idioma == 'en' ? 'MMMM d' : "d 'de' MMMM", idioma)
        .format(fecha);
    final falta = _falta(l);
    final categorias = (ref.watch(categoriasProvider).valueOrNull ?? const [])
        .where((c) => c.tipoAplicable == 'GASTO')
        .map((c) => c.categoria)
        .toSet()
        .toList();
    final tenue = TextStyle(
      fontSize: 12,
      height: 1.4,
      color: t.tinta.withValues(alpha: 0.66),
    );

    Widget rotulo(String s) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 8),
          child: Text(
            s,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: t.tinta,
            ),
          ),
        );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.previo == null ? l.progTitulo : l.progTituloEditar,
              style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w600,
                fontSize: 20,
                color: t.tinta,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.moneda == 'USD' ? l.progSubUsd : l.progSubPen,
              style: tenue,
            ),
            const SizedBox(height: 16),
            Segmentado<TipoProgramado>(
              valor: _tipo,
              relleno: true,
              opciones: {
                TipoProgramado.ingreso: l.progIngreso,
                TipoProgramado.gasto: l.progGasto,
                TipoProgramado.aporte: l.progAporte,
              },
              alCambiar: (v) => setState(() => _tipo = v),
            ),
            if (_tipo == TipoProgramado.aporte) ...[
              rotulo(l.progMeta),
              if (widget.metas.isEmpty)
                Text(l.progSinMetas, style: tenue)
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in widget.metas.entries)
                      ChoiceChip(
                        label: Text(e.value),
                        selected: _meta == e.key,
                        onSelected: (_) => setState(() => _meta = e.key),
                      ),
                  ],
                ),
            ],
            rotulo(l.progNombre),
            TextField(
              controller: _nombre,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: switch (_tipo) {
                  TipoProgramado.ingreso => l.progNombreIngreso,
                  TipoProgramado.gasto => l.progNombreGasto,
                  TipoProgramado.aporte => l.progNombreAporte,
                },
              ),
            ),
            rotulo(l.progMonto),
            TextField(
              controller: _monto,
              onChanged: (_) => setState(() {}),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: InputDecoration(
                prefixText: widget.moneda == 'USD' ? r'$ ' : 'S/ ',
              ),
            ),
            if ((double.tryParse(_monto.text.replaceAll(',', '')) ?? 0) <= 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l.progMontoNota, style: tenue),
              ),
            if (_tipo == TipoProgramado.gasto && categorias.isNotEmpty) ...[
              rotulo(l.progCategoria),
              InputDecorator(
                decoration: const InputDecoration(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: categorias.contains(_categoria) ? _categoria : '',
                    items: [
                      DropdownMenuItem(
                          value: '', child: Text(l.progSinCategoria)),
                      for (final c in categorias)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (v) => setState(() => _categoria = v ?? ''),
                  ),
                ),
              ),
            ],
            rotulo(l.progCadaCuanto),
            Segmentado<Recurrencia>(
              valor: _rec,
              relleno: true,
              opciones: {
                Recurrencia.una: l.progUna,
                Recurrencia.mensual: l.progMensual,
                Recurrencia.quincenal: l.progQuincenal,
                Recurrencia.anual: l.progAnual,
              },
              alCambiar: (v) => setState(() => _rec = v),
            ),
            rotulo(l.progDia),
            Row(
              children: [
                SizedBox(
                  width: 90,
                  child: TextField(
                    controller: _dia,
                    onChanged: (_) => setState(() {}),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    _rec == Recurrencia.una
                        ? l.progSeraEl(cuando)
                        : l.progProximoCae(cuando),
                    style: tenue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: falta != null || _guardando ? null : _guardar,
              child: Text(falta ??
                  (widget.previo == null ? l.progProgramar : l.progGuardar)),
            ),
            if (widget.previo != null) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: _guardando ? null : _quitar,
                style: TextButton.styleFrom(foregroundColor: t.critico),
                child: Text(l.progQuitar),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
