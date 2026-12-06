import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../domain/enums.dart';
import '../../domain/movimiento.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/comunes.dart';
import 'detalle_movimiento.dart';
import 'selector_categoria.dart';

/// Abre el editor de un movimiento.
Future<void> abrirEditorMovimiento(
  BuildContext context,
  WidgetRef ref,
  Movimiento m,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _Editor(m),
  );
}

/// El `tipo_aplicable` del catalogo que corresponde a un tipo de movimiento.
String tipoCatalogo(TipoMovimiento t) => switch (t) {
      TipoMovimiento.ingreso => 'INGRESO',
      _ when t.esNeutro => 'NEUTRO',
      _ => 'GASTO',
    };

class _Editor extends ConsumerStatefulWidget {
  const _Editor(this.m);

  final Movimiento m;

  @override
  ConsumerState<_Editor> createState() => _EstadoEditor();
}

class _EstadoEditor extends ConsumerState<_Editor> {
  late final TextEditingController _comercio =
      TextEditingController(text: widget.m.comercio);
  late final TextEditingController _importe =
      TextEditingController(text: widget.m.importe.toStringAsFixed(2));
  late final TextEditingController _notas =
      TextEditingController(text: widget.m.notas);

  late String _categoria =
      widget.m.categoria == 'Sin clasificar' ? '' : widget.m.categoria;
  late String _subcategoria = _categoria.isEmpty ? '' : widget.m.subcategoria;
  late TipoMovimiento _tipo = widget.m.tipo;
  late bool _recurrente = widget.m.recurrente;
  bool _aprender = true;
  bool _guardando = false;

  @override
  void dispose() {
    _comercio.dispose();
    _importe.dispose();
    _notas.dispose();
    super.dispose();
  }

  Future<void> _elegir() async {
    final r = await elegirCategoria(
      context,
      categoria: _categoria,
      subcategoria: _subcategoria,
      tipo: tipoCatalogo(_tipo),
    );
    if (r == null) return;
    setState(() {
      _categoria = r.$1;
      _subcategoria = r.$2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final m = widget.m;
    final tenue = t.tinta.withValues(alpha: 0.64);
    final comercio = _comercio.text.trim();

    Widget interruptor(
      bool v,
      ValueChanged<bool> alCambiar,
      String titulo,
      String texto,
    ) =>
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => alCambiar(!v),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: t.tinta,
                        ),
                      ),
                      Text(texto,
                          style: TextStyle(fontSize: 11.5, color: tenue)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Switch(value: v, onChanged: alCambiar),
              ],
            ),
          ),
        );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.actEditar,
              style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: t.tinta,
              ),
            ),
            Text(
              [
                fechaLargaL(context, m.fecha),
                if (m.hora.isNotEmpty) m.hora,
                if (m.banco.isNotEmpty) m.banco,
              ].join(' · '),
              style: TextStyle(fontSize: 12, color: tenue),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _comercio,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.edComercio),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _importe,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
              ],
              decoration: InputDecoration(
                labelText: l.edMonto,
                prefixText: m.moneda == 'USD' ? r'$ ' : 'S/ ',
              ),
            ),
            if (m.moneda != 'PEN') ...[
              const SizedBox(height: 6),
              Text(
                l.edEquivale(
                  plata(m.importePen),
                  m.tipoCambio?.toStringAsFixed(3) ?? '—',
                ),
                style: TextStyle(fontSize: 11.5, color: tenue),
              ),
            ],
            const SizedBox(height: 12),
            InputDecorator(
              decoration: InputDecoration(labelText: l.actTipo),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<TipoMovimiento>(
                  value: _tipo,
                  isDense: true,
                  isExpanded: true,
                  items: [
                    for (final x in TipoMovimiento.values)
                      DropdownMenuItem(
                        value: x,
                        child: Text(nombreTipoMovimiento(l, x)),
                      ),
                  ],
                  onChanged: (v) => setState(() {
                    if (v == null) return;
                    // Cambiar de gasto a ingreso deja la categoria fuera de
                    // lugar: mejor elegirla de nuevo.
                    if (tipoCatalogo(v) != tipoCatalogo(_tipo)) {
                      _categoria = '';
                      _subcategoria = '';
                    }
                    _tipo = v;
                  }),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _CampoCategoria(
              categoria: _categoria,
              subcategoria: _subcategoria,
              alTocar: _elegir,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notas,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: l.actNota,
                hintText: l.edOpcional,
              ),
            ),
            const SizedBox(height: 8),
            interruptor(
              _recurrente,
              (v) => setState(() => _recurrente = v),
              l.edSuscripcion,
              l.edSuscripcionTexto,
            ),
            interruptor(
              _aprender,
              (v) => setState(() => _aprender = v),
              l.edRecordar,
              comercio.isEmpty
                  ? l.edRecordarTextoSin
                  : l.edRecordarTexto(comercio),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _guardando ? null : _descartar,
                    child: Text(l.edDescartar),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _guardando ? null : _guardar,
                    child: _guardando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          )
                        : Text(l.edGuardar),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    final l = L10n.of(context);
    // Una transferencia no necesita categoria.
    if (_categoria.isEmpty && !_tipo.esNeutro) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.edElige)));
      return;
    }
    setState(() => _guardando = true);

    final importe =
        double.tryParse(_importe.text.replaceAll(',', '.')) ?? widget.m.importe;

    await ref.read(repositorioProvider).corregirMovimiento(
          widget.m,
          // Una transferencia sin categoria conserva la que tenia.
          categoria: _categoria.isEmpty ? widget.m.categoria : _categoria,
          subcategoria:
              _categoria.isEmpty ? widget.m.subcategoria : _subcategoria,
          tipo: _tipo,
          recurrente: _recurrente,
          comercio: _comercio.text.trim(),
          importe: importe,
          notas: _notas.text.trim(),
          // Sin categoria no hay regla que aprender.
          aprender: _aprender && _categoria.isNotEmpty,
        );

    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _descartar() async {
    final ok = await confirmarDescarte(context, widget.m);
    if (!ok) return;
    await ref
        .read(daoProvider)
        .anularMovimiento(widget.m.id, motivo: 'Descartado por el usuario');
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    Navigator.pop(context);
  }
}

/// Pregunta antes de descartar: el movimiento sale de los totales, pero se
/// guarda para que el mismo correo no vuelva a entrar.
Future<bool> confirmarDescarte(BuildContext context, Movimiento m) async {
  final l = L10n.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(l.edDescartarTitulo),
      content: Text(
        '${l.edDescartarTexto}\n\n'
        '${m.comercio} · ${plata(m.importe, moneda: m.moneda)}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.edCancelar),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.edDescartar),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Un campo que muestra la categoria elegida y abre el selector.
class _CampoCategoria extends ConsumerWidget {
  const _CampoCategoria({
    required this.categoria,
    required this.subcategoria,
    required this.alTocar,
  });

  final String categoria;
  final String subcategoria;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final cats = ref.watch(categoriasProvider).valueOrNull ?? const [];
    final cat = cats
            .where((c) =>
                c.categoria == categoria && c.subcategoria == subcategoria)
            .firstOrNull ??
        cats.where((c) => c.categoria == categoria).firstOrNull;
    final vacio = categoria.isEmpty;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: alTocar,
      child: InputDecorator(
        decoration: InputDecoration(labelText: l.actCategoria),
        child: Row(
          children: [
            if (!vacio) ...[
              InsigniaCategoria(
                color: Tokens.desdeHex(cat?.color ?? '#94A3B8'),
                icono: cat?.icono ?? '',
                tamano: 26,
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                vacio
                    ? l.edEligeCategoria
                    : [categoria, if (subcategoria.isNotEmpty) subcategoria]
                        .join(' › '),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: vacio ? t.aviso : t.tinta,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                size: 18, color: t.tinta.withValues(alpha: 0.4)),
          ],
        ),
      ),
    );
  }
}
