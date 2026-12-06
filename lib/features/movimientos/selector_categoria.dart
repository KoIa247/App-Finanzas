import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema.dart';
import '../../domain/catalogo.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/comunes.dart';

/// Elige categoria y subcategoria en una hoja: las categorias con su
/// insignia, y al tocar una, sus subcategorias. Devuelve null si se cierra
/// sin elegir.
///
/// [tipo] es el `tipo_aplicable` del catalogo (GASTO o INGRESO): un ingreso
/// no ofrece Supermercado.
Future<(String, String)?> elegirCategoria(
  BuildContext context, {
  String categoria = '',
  String subcategoria = '',
  String tipo = 'GASTO',
}) =>
    showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scroll) => _Selector(
          scroll: scroll,
          categoria: categoria,
          subcategoria: subcategoria,
          tipo: tipo,
        ),
      ),
    );

class _Selector extends ConsumerStatefulWidget {
  const _Selector({
    required this.scroll,
    required this.categoria,
    required this.subcategoria,
    required this.tipo,
  });

  final ScrollController scroll;
  final String categoria;
  final String subcategoria;
  final String tipo;

  @override
  ConsumerState<_Selector> createState() => _EstadoSelector();
}

class _EstadoSelector extends ConsumerState<_Selector> {
  late String _abierta = widget.categoria;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final todas = ref.watch(categoriasProvider).valueOrNull ?? const [];
    final cats = todas
        .where((c) =>
            c.activa &&
            (c.tipoAplicable.isEmpty ||
                c.tipoAplicable == widget.tipo ||
                c.tipoAplicable == 'AMBOS'))
        .toList();
    // Si el filtro por tipo deja todo vacio, mejor ofrecer el catalogo
    // entero que una hoja en blanco.
    final lista = cats.isEmpty ? todas : cats;

    final grupos = <String, List<Categoria>>{};
    for (final c in lista) {
      grupos.putIfAbsent(c.categoria, () => []).add(c);
    }

    return ListView(
      controller: widget.scroll,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      children: [
        Text(
          l.selTitulo,
          style: TextStyle(
            fontFamily: fuenteTitular,
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: t.tinta,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l.selTexto,
          style:
              TextStyle(fontSize: 12.5, color: t.tinta.withValues(alpha: 0.64)),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: t.superficie2.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              for (final (i, e) in grupos.entries.indexed) ...[
                if (i > 0)
                  Container(
                    height: 1,
                    margin: const EdgeInsets.only(left: 58, right: 14),
                    color: t.tinta.withValues(alpha: 0.07),
                  ),
                _Grupo(
                  nombre: e.key,
                  subs: e.value,
                  abierta: _abierta == e.key,
                  actual:
                      e.key == widget.categoria ? widget.subcategoria : null,
                  alAbrir: () =>
                      setState(() => _abierta = _abierta == e.key ? '' : e.key),
                  alElegir: (s) => Navigator.pop(context, (e.key, s)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Grupo extends StatelessWidget {
  const _Grupo({
    required this.nombre,
    required this.subs,
    required this.abierta,
    required this.actual,
    required this.alAbrir,
    required this.alElegir,
  });

  final String nombre;
  final List<Categoria> subs;
  final bool abierta;

  /// La subcategoria elegida hoy, si esta es su categoria.
  final String? actual;
  final VoidCallback alAbrir;
  final ValueChanged<String> alElegir;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final primera = subs.first;
    final soloUna = subs.length == 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: soloUna ? () => alElegir(primera.subcategoria) : alAbrir,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            child: Row(
              children: [
                InsigniaCategoria(
                  color: Tokens.desdeHex(primera.color),
                  icono: primera.icono,
                  tamano: 36,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    nombre,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: actual != null ? t.bueno : t.tinta,
                    ),
                  ),
                ),
                if (actual != null && !abierta)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Text(
                      actual!,
                      style: TextStyle(fontSize: 12, color: t.bueno),
                    ),
                  ),
                Icon(
                  soloUna
                      ? Icons.chevron_right_rounded
                      : (abierta
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded),
                  size: 18,
                  color: t.tinta.withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ),
        if (abierta && !soloUna)
          Padding(
            padding: const EdgeInsets.fromLTRB(58, 0, 10, 12),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in subs)
                  Material(
                    color: s.subcategoria == actual
                        ? t.marca
                        : t.tinta.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(radioPastilla),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(radioPastilla),
                      onTap: () => alElegir(s.subcategoria),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        child: Text(
                          [
                            if (s.icono.isNotEmpty) s.icono,
                            s.subcategoria,
                          ].join(' '),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: s.subcategoria == actual
                                ? t.marcaTinta
                                : t.tinta,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
