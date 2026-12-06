import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema.dart';
import '../../domain/catalogo.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/async.dart';
import '../../widgets/comunes.dart';

/// Categorias, como en el v44: los grupos con sus partes, y «Crear» para
/// abrir un grupo nuevo o sumar una parte a uno que ya existe.
///
/// La parte util no es poder crear, sino poder arreglar lo que el
/// clasificador eligio mal. Por eso renombrar arrastra el cambio a los
/// movimientos, las reglas y el presupuesto que ya lo usaban.
class PantallaCategorias extends ConsumerStatefulWidget {
  const PantallaCategorias({super.key});

  @override
  ConsumerState<PantallaCategorias> createState() => _Estado();
}

/// Un grupo del catalogo: su nombre y sus partes.
typedef _Grupo = ({String nombre, List<Categoria> partes});

List<_Grupo> _agrupar(List<Categoria> cats) {
  final m = <String, List<Categoria>>{};
  for (final c in cats) {
    m.putIfAbsent(c.categoria, () => []).add(c);
  }
  return [for (final e in m.entries) (nombre: e.key, partes: e.value)];
}

/// Los colores que se ofrecen. Todos salen de la marca, asi ningun grafico
/// se desarma: seis a la vista y seis mas a pedido.
const _colores = [
  '#1E5A37',
  '#0A6360',
  '#9E4420',
  '#93122E',
  '#22306B',
  '#33383A',
  '#3F8A5A',
  '#C87A3E',
  '#E08B5B',
  '#264A6A',
  '#7AA7C7',
  '#B4887A',
];

class _Estado extends ConsumerState<PantallaCategorias> {
  String _abierto = '';

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    return ref.watch(categoriasProvider).vista((cats) {
      final grupos = _agrupar(cats);
      return RefreshIndicator(
        onRefresh: () async => ref.read(revisionProvider.notifier).refrescar(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
          children: [
            Text(
              l.catIntro(grupos.length),
              style: TextStyle(
                fontSize: 13,
                height: 1.6,
                color: t.tinta.withValues(alpha: 0.64),
              ),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: () => _crear(context, grupos),
                icon: const Icon(Icons.add_rounded, size: 19),
                label: Text(l.catCrear),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: t.superficie,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  for (final (i, g) in grupos.indexed) ...[
                    if (i > 0)
                      Container(
                        height: 1,
                        margin: const EdgeInsets.only(left: 62, right: 14),
                        color: t.tinta.withValues(alpha: 0.07),
                      ),
                    _FilaGrupo(
                      g,
                      abierto: _abierto == g.nombre,
                      alTocar: () => setState(() =>
                          _abierto = _abierto == g.nombre ? '' : g.nombre),
                      alNuevaSub: () =>
                          _abrirSub(context, grupos, grupo: g.nombre),
                      alEditarSub: (c) =>
                          _abrirSub(context, grupos, original: c),
                      alEditar: () => _abrirGrupo(context, original: g),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l.catNotaReglas,
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: t.tinta.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _crear(BuildContext context, List<_Grupo> grupos) async {
    final l = L10n.of(context);
    final t = context.tokens;
    final que = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (ctx) {
        Widget opcion(
                String clave, String icono, String titulo, String texto) =>
            Material(
              color: t.superficie2.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.pop(ctx, clave),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Text(icono, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              titulo,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: t.tinta,
                              ),
                            ),
                            Text(
                              texto,
                              style: TextStyle(
                                fontSize: 12,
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
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.catQueCrear,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: t.tinta,
                ),
              ),
              const SizedBox(height: 14),
              opcion('grupo', '📁', l.catPrincipal, l.catPrincipalTexto),
              const SizedBox(height: 8),
              opcion('sub', '🏷', l.catSub, l.catSubTexto),
            ],
          ),
        );
      },
    );
    if (!context.mounted) return;
    if (que == 'grupo') {
      await _abrirGrupo(context);
    } else if (que == 'sub') {
      await _abrirSub(context, grupos);
    }
  }

  Future<void> _abrirSub(
    BuildContext context,
    List<_Grupo> grupos, {
    String? grupo,
    Categoria? original,
  }) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _FormSub(
          grupos: grupos,
          grupo: original?.categoria ?? grupo,
          original: original,
        ),
      );

  Future<void> _abrirGrupo(BuildContext context, {_Grupo? original}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _FormGrupo(original: original),
      );
}

class _FilaGrupo extends StatelessWidget {
  const _FilaGrupo(
    this.g, {
    required this.abierto,
    required this.alTocar,
    required this.alNuevaSub,
    required this.alEditarSub,
    required this.alEditar,
  });

  final _Grupo g;
  final bool abierto;
  final VoidCallback alTocar;
  final VoidCallback alNuevaSub;
  final ValueChanged<Categoria> alEditarSub;
  final VoidCallback alEditar;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final cabeza = g.partes.first;
    // Un grupo recien creado tiene una sola parte con su mismo nombre: no
    // tiene partes de verdad todavia.
    final partes = g.partes.where((p) => p.subcategoria != g.nombre).toList();

    Widget chip(String s, VoidCallback alTocar, {bool resaltado = false}) =>
        Material(
          color: resaltado
              ? t.bueno.withValues(alpha: 0.12)
              : t.tinta.withValues(alpha: 0.06),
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
                  color: resaltado ? t.bueno : t.tinta,
                ),
              ),
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: alTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                InsigniaCategoria(
                  color: Tokens.desdeHex(cabeza.color, respaldo: t.marca),
                  icono: cabeza.icono,
                  tamano: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    g.nombre,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: t.tinta,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: t.tinta.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(radioPastilla),
                  ),
                  child: Text(
                    l.catPartes(partes.length),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.tinta.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  abierto
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  size: 18,
                  color: t.tinta.withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ),
        if (abierto)
          Padding(
            padding: const EdgeInsets.fromLTRB(62, 0, 12, 14),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final p in partes)
                  chip(
                    [if (p.icono.isNotEmpty) p.icono, p.subcategoria].join(' '),
                    () => alEditarSub(p),
                  ),
                if (partes.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Text(
                      l.catSinPartes,
                      style: TextStyle(
                        fontSize: 12,
                        color: t.tinta.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                chip('+ ${l.catSub}', alNuevaSub, resaltado: true),
                chip(l.catEditarGrupo, alEditar, resaltado: true),
              ],
            ),
          ),
      ],
    );
  }
}

/// El circulo del emoji: se toca y se escribe el que se quiera.
class _CampoEmoji extends StatelessWidget {
  const _CampoEmoji({
    required this.controlador,
    required this.color,
    required this.alCambiar,
  });

  final TextEditingController controlador;
  final Color color;
  final VoidCallback alCambiar;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    return Row(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: TextField(
            controller: controlador,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24),
            onChanged: (v) {
              // Se queda solo con el ultimo emoji que se escribio.
              final c = v.characters;
              if (c.length > 1) {
                controlador.text = c.last;
                controlador.selection =
                    TextSelection.collapsed(offset: controlador.text.length);
              }
              alCambiar();
            },
            decoration: const InputDecoration(
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            l.catEmojiTexto,
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              color: t.tinta.withValues(alpha: 0.64),
            ),
          ),
        ),
      ],
    );
  }
}

Widget _rotulo(BuildContext context, String s) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        s,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: context.tokens.tinta.withValues(alpha: 0.7),
        ),
      ),
    );

Widget _encabezado(
  BuildContext context, {
  required String icono,
  required Color color,
  required String nombre,
  required String nota,
}) {
  final t = context.tokens;
  return Row(
    children: [
      InsigniaCategoria(color: color, icono: icono, tamano: 46),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              nombre,
              style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: t.tinta,
              ),
            ),
            Text(
              nota,
              style: TextStyle(
                  fontSize: 12, color: t.tinta.withValues(alpha: 0.64)),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Crear o editar una subcategoria: a que grupo pertenece, como se llama y
/// su emoji. El color lo pone el grupo.
class _FormSub extends ConsumerStatefulWidget {
  const _FormSub({required this.grupos, this.grupo, this.original});

  final List<_Grupo> grupos;
  final String? grupo;
  final Categoria? original;

  @override
  ConsumerState<_FormSub> createState() => _EstadoSub();
}

class _EstadoSub extends ConsumerState<_FormSub> {
  late String _grupo = widget.grupo ?? '';
  late final _nombre =
      TextEditingController(text: widget.original?.subcategoria ?? '');
  late final _icono =
      TextEditingController(text: widget.original?.icono ?? '🏷');

  @override
  void dispose() {
    _nombre.dispose();
    _icono.dispose();
    super.dispose();
  }

  Categoria? get _cabeza =>
      widget.grupos.where((g) => g.nombre == _grupo).firstOrNull?.partes.first;

  Future<void> _guardar() async {
    final l = L10n.of(context);
    final nombre = _nombre.text.trim();
    final cabeza = _cabeza;
    if (cabeza == null || nombre.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.catFaltaSub)));
      return;
    }
    final nueva = Categoria(
      categoria: _grupo,
      subcategoria: nombre,
      tipoAplicable: cabeza.tipoAplicable,
      icono: _icono.text.trim().isEmpty ? '🏷' : _icono.text.trim(),
      color: cabeza.color,
      orden: widget.original?.orden ?? cabeza.orden,
    );
    final dao = ref.read(daoProvider);
    final o = widget.original;
    if (o == null) {
      await dao.guardarCategoria(nueva);
      // El grupo recien creado tenia una parte con su propio nombre para
      // existir: ahora que tiene una de verdad, sobra.
      final g = widget.grupos.where((g) => g.nombre == _grupo).firstOrNull;
      if (g != null &&
          g.partes.length == 1 &&
          g.partes.first.subcategoria == _grupo &&
          nombre != _grupo) {
        await dao.renombrarCategoria(
          antesCategoria: _grupo,
          antesSubcategoria: _grupo,
          nueva: nueva,
        );
      }
    } else {
      await dao.renombrarCategoria(
        antesCategoria: o.categoria,
        antesSubcategoria: o.subcategoria,
        nueva: nueva,
      );
    }
    ref.read(revisionProvider.notifier).refrescar();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _quitar() async {
    final l = L10n.of(context);
    final o = widget.original!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.catQuitarTitulo(o.subcategoria)),
        content: Text(l.catQuitarTexto),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.edCancelar),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.catQuitar),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(daoProvider).eliminarCategoria(o.categoria, o.subcategoria);
    ref.read(revisionProvider.notifier).refrescar();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final cabeza = _cabeza;
    final color = Tokens.desdeHex(cabeza?.color ?? '#94A3B8');
    final editando = widget.original != null;
    final nombre = _nombre.text.trim();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _encabezado(
              context,
              icono: _icono.text,
              color: color,
              nombre: nombre.isEmpty ? l.catSubNueva : nombre,
              nota: [
                editando ? l.catEditarSub : l.catSub,
                if (_grupo.isNotEmpty) _grupo,
              ].join(' · '),
            ),
            _rotulo(context, l.catPaso1),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final g in widget.grupos)
                  Material(
                    color: g.nombre == _grupo
                        ? t.marca
                        : t.tinta.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(radioPastilla),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(radioPastilla),
                      onTap: () => setState(() => _grupo = g.nombre),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        child: Text(
                          [
                            if (g.partes.first.icono.isNotEmpty)
                              g.partes.first.icono,
                            g.nombre,
                          ].join(' '),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: g.nombre == _grupo ? t.marcaTinta : t.tinta,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            _rotulo(context, l.catPaso2),
            TextField(
              controller: _nombre,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(hintText: l.catSubHint),
            ),
            _rotulo(context, l.catPaso3),
            _CampoEmoji(
              controlador: _icono,
              color: color,
              alCambiar: () => setState(() {}),
            ),
            const SizedBox(height: 12),
            Text(
              l.catColorDelGrupo,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.45,
                color: t.tinta.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _guardar,
              child: Text(editando ? l.edGuardar : l.catCrearSub),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.edCancelar),
            ),
            if (editando)
              TextButton(
                onPressed: _quitar,
                style: TextButton.styleFrom(foregroundColor: t.critico),
                child: Text(l.catQuitarSub),
              ),
          ],
        ),
      ),
    );
  }
}

/// Crear o editar un grupo: su nombre, su emoji (al crearlo) y su color.
class _FormGrupo extends ConsumerStatefulWidget {
  const _FormGrupo({this.original});

  final _Grupo? original;

  @override
  ConsumerState<_FormGrupo> createState() => _EstadoGrupo();
}

class _EstadoGrupo extends ConsumerState<_FormGrupo> {
  late final _nombre =
      TextEditingController(text: widget.original?.nombre ?? '');
  late final _icono =
      TextEditingController(text: widget.original?.partes.first.icono ?? '📁');
  late String _color = widget.original?.partes.first.color ?? _colores.first;
  late bool _mas = _colores.indexOf(_color) >= 6;

  @override
  void dispose() {
    _nombre.dispose();
    _icono.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final l = L10n.of(context);
    final nombre = _nombre.text.trim();
    if (nombre.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.catFaltaNombre)));
      return;
    }
    final o = widget.original;
    if (o == null) {
      // El catalogo guarda partes, no grupos: el grupo nace con una parte de
      // su mismo nombre hasta que le sumes las tuyas.
      await ref.read(daoProvider).guardarCategoria(Categoria(
            categoria: nombre,
            subcategoria: nombre,
            icono: _icono.text.trim().isEmpty ? '📁' : _icono.text.trim(),
            color: _color,
            orden: 500,
          ));
    } else {
      await ref.read(repositorioProvider).renombrarGrupo(
            antes: o.nombre,
            nuevo: nombre,
            color: _color,
          );
    }
    ref.read(revisionProvider.notifier).refrescar();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final editando = widget.original != null;
    final nombre = _nombre.text.trim();
    final visibles = _mas ? _colores : _colores.take(6).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _encabezado(
              context,
              icono: _icono.text,
              color: Tokens.desdeHex(_color),
              nombre: nombre.isEmpty ? l.catGrupoNuevo : nombre,
              nota: editando ? l.catEditarGrupo : l.catPrincipal,
            ),
            _rotulo(context, l.catComoSeLlama),
            TextField(
              controller: _nombre,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(hintText: l.catGrupoHint),
            ),
            if (editando)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l.catRenombrarNota,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: t.tinta.withValues(alpha: 0.6),
                  ),
                ),
              )
            else ...[
              _rotulo(context, l.catSuEmoji),
              _CampoEmoji(
                controlador: _icono,
                color: Tokens.desdeHex(_color),
                alCambiar: () => setState(() {}),
              ),
            ],
            _rotulo(context, l.catSuColor),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in visibles)
                  InkWell(
                    borderRadius: BorderRadius.circular(radioPastilla),
                    onTap: () => setState(() => _color = c),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Tokens.desdeHex(c),
                        border: Border.all(
                          color: _color == c ? t.tinta : Colors.transparent,
                          width: 2.4,
                        ),
                      ),
                      child: _color == c
                          ? const Icon(Icons.check_rounded,
                              size: 18, color: Colors.white)
                          : null,
                    ),
                  ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => setState(() => _mas = !_mas),
                style: TextButton.styleFrom(
                  foregroundColor: t.bueno,
                  padding: EdgeInsets.zero,
                ),
                child: Text(_mas ? l.catMenosColores : l.catMasColores),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _guardar,
              child: Text(editando ? l.edGuardar : l.catCrearGrupo),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.edCancelar),
            ),
          ],
        ),
      ),
    );
  }
}
