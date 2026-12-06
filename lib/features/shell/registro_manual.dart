import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas.dart';
import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../domain/catalogo.dart';
import '../../domain/enums.dart';
import '../../domain/saldos.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/comunes.dart';
import '../../widgets/marca.dart';
import '../movimientos/selector_categoria.dart';

/// El registro manual: lo que el correo del banco no trae.
///
/// Son dos agujeros, no uno. El gasto en efectivo no deja rastro en ningun
/// correo, y el abono del sueldo tampoco se notifica. Por eso la hoja tiene
/// las dos caras. Como en el v44, va en dos pasos: primero cuanto, con que y
/// cuando; despues en que.
Future<void> abrirRegistroManual(
  BuildContext context,
  WidgetRef ref, {
  bool ingreso = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _RegistroManual(ingreso: ingreso),
  );
}

class _RegistroManual extends ConsumerStatefulWidget {
  const _RegistroManual({required this.ingreso});

  final bool ingreso;

  @override
  ConsumerState<_RegistroManual> createState() => _Estado();
}

/// Un atajo: categoria, subcategoria e icono. La etiqueta sale del idioma.
typedef _Atajo = ({String cat, String sub, String icono});

/// Efectivo no es una cuenta: es la falta de una.
const _efectivo = '';

class _Estado extends ConsumerState<_RegistroManual> {
  final _importe = TextEditingController();
  final _comercio = TextEditingController();
  String _categoria = '';
  String _subcategoria = '';
  String _cuentaId = _efectivo;
  String _fecha = hoyLima();
  int _paso = 1;
  bool _guardando = false;
  late bool _esIngreso = widget.ingreso;

  /// Lo que cubre casi todo el gasto en efectivo del dia a dia. Se usa
  /// cuando todavia no hay historia de la que sacar «las de siempre».
  static const List<_Atajo> _gastos = [
    (cat: 'Alimentacion', sub: 'Restaurantes', icono: '🍽'),
    (cat: 'Transporte', sub: 'Taxi / Apps', icono: '🚗'),
    (cat: 'Alimentacion', sub: 'Supermercado', icono: '🛒'),
    (cat: 'Alimentacion', sub: 'Cafeteria', icono: '☕'),
    (cat: 'Salud', sub: 'Farmacia', icono: '💊'),
  ];

  /// Los del regimen peruano, que son los que de verdad se repiten.
  static const List<_Atajo> _ingresos = [
    (cat: 'Ingresos', sub: 'Sueldo', icono: '💵'),
    (cat: 'Ingresos', sub: 'Quincena', icono: '💵'),
    (cat: 'Ingresos', sub: 'Gratificacion', icono: '🎁'),
    (cat: 'Ingresos', sub: 'CTS', icono: '🏦'),
    (cat: 'Ingresos', sub: 'Dividendos', icono: '📈'),
    (cat: 'Ingresos', sub: 'Intereses', icono: '🏦'),
    (cat: 'Ingresos', sub: 'Alquiler cobrado', icono: '🏠'),
    (cat: 'Ingresos', sub: 'Trabajo independiente', icono: '💼'),
    (cat: 'Ingresos', sub: 'Reembolsos', icono: '↩'),
    (cat: 'Ingresos', sub: 'Otros', icono: '➕'),
  ];

  String _etiqueta(L10n l, String sub) => switch (sub) {
        'Sueldo' => l.regSueldo,
        'Quincena' => l.regQuincena,
        'Gratificacion' => l.regGratificacion,
        'CTS' => 'CTS',
        'Dividendos' => l.regDividendos,
        'Intereses' => l.regIntereses,
        'Alquiler cobrado' => l.regAlquiler,
        'Trabajo independiente' => l.regFreelance,
        'Reembolsos' => l.regReembolso,
        'Otros' => l.regOtro,
        _ => sub,
      };

  double get _monto => double.tryParse(_importe.text.replaceAll(',', '.')) ?? 0;

  @override
  void dispose() {
    _importe.dispose();
    _comercio.dispose();
    super.dispose();
  }

  void _cambiarCara(bool ingreso) {
    if (_esIngreso == ingreso) return;
    setState(() {
      _esIngreso = ingreso;
      // Lo elegido para una cara no vale en la otra.
      _categoria = '';
      _subcategoria = '';
      _cuentaId = _efectivo;
      _comercio.clear();
    });
  }

  /// Las cuentas donde pudo salir o entrar la plata, en la moneda del libro.
  List<Cuenta> _cuentas(String moneda) =>
      (ref.watch(cuentasProvider).valueOrNull ?? const [])
          .where((c) =>
              c.activa &&
              c.esPropia &&
              c.moneda == moneda &&
              c.tipo != TipoCuenta.inversion &&
              c.tipo != TipoCuenta.efectivo &&
              // La CTS y un plazo fijo no pagan el almuerzo.
              !TiposInmovilizados.todos.contains(c.tipo) &&
              // Con una tarjeta de credito no entra un sueldo.
              (!_esIngreso || !c.esTarjetaCredito))
          .toList();

  /// «Las de siempre»: lo que mas registraste este mes. Sin historia, los
  /// atajos de fabrica.
  List<_Atajo> _deSiempre(List<Categoria> cats) {
    final movs = ref.watch(actividadProvider).valueOrNull ?? const [];
    final cuenta = <String, int>{};
    for (final m in movs) {
      if (m.tipo != TipoMovimiento.gasto ||
          m.categoria.isEmpty ||
          m.categoria == 'Sin clasificar') {
        continue;
      }
      final k = '${m.categoria}|${m.subcategoria}';
      cuenta[k] = (cuenta[k] ?? 0) + 1;
    }
    final orden = cuenta.keys.toList()
      ..sort((a, b) => cuenta[b]!.compareTo(cuenta[a]!));
    final out = <_Atajo>[
      for (final k in orden.take(6))
        () {
          final p = k.split('|');
          final c = cats
              .where((x) => x.categoria == p[0] && x.subcategoria == p[1])
              .firstOrNull;
          return (cat: p[0], sub: p[1], icono: c?.icono ?? '');
        }(),
    ];
    for (final a in _gastos) {
      if (out.length >= 6) break;
      if (!out.any((x) => x.cat == a.cat && x.sub == a.sub)) out.add(a);
    }
    return out;
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.parse(hoyLima());
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(_fecha),
      firstDate: DateTime(hoy.year - 1, hoy.month, hoy.day),
      lastDate: hoy,
    );
    if (d == null) return;
    setState(() => _fecha =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}');
  }

  Future<void> _elegirCategoria() async {
    final r = await elegirCategoria(
      context,
      categoria: _categoria,
      subcategoria: _subcategoria,
      tipo: _esIngreso ? 'INGRESO' : 'GASTO',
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
    final moneda = ref.watch(monedaProvider);
    final simbolo = moneda == 'USD' ? r'$' : 'S/';
    final tenue = t.tinta.withValues(alpha: 0.64);
    final cuentas = _cuentas(moneda);
    final cuenta = cuentas.where((c) => c.id == _cuentaId).firstOrNull;
    final signo = _esIngreso ? '+' : '−';

    Widget rotulo(String s) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 8),
          child: Text(
            s.toUpperCase(),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: tenue,
            ),
          ),
        );

    Widget chip(String s, bool on, VoidCallback alTocar, {String icono = ''}) =>
        Material(
          color: on ? t.marca : t.tinta.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(radioPastilla),
          child: InkWell(
            borderRadius: BorderRadius.circular(radioPastilla),
            onTap: alTocar,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              child: Text(
                [if (icono.isNotEmpty) icono, s].join(' '),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: on ? t.marcaTinta : t.tinta,
                ),
              ),
            ),
          ),
        );

    final encabezado = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _esIngreso ? l.regNuevoIngreso : l.regNuevoGasto,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                  color: t.tinta,
                ),
              ),
              Text(
                _esIngreso ? l.regSubIngreso : l.regSubGasto,
                style: TextStyle(fontSize: 12.5, color: tenue),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(l.regPaso(_paso),
                style: TextStyle(fontSize: 11, color: tenue)),
            const SizedBox(height: 5),
            Row(
              children: [
                for (var i = 1; i <= 2; i++)
                  Container(
                    width: i == _paso ? 18 : 7,
                    height: 7,
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      color: i <= _paso
                          ? t.bueno
                          : t.tinta.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(radioPastilla),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );

    final paso1 = <Widget>[
      const SizedBox(height: 16),
      _CaraSelector(esIngreso: _esIngreso, alCambiar: _cambiarCara),
      const SizedBox(height: 18),
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 140),
          child: IntrinsicWidth(
            child: TextField(
              controller: _importe,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))
              ],
              style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w700,
                fontSize: 40,
                letterSpacing: -1,
                color: _esIngreso ? t.bueno : t.tinta,
              ),
              decoration: InputDecoration(
                prefixText: '$signo$simbolo ',
                prefixStyle: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w600,
                  fontSize: 22,
                  color: tenue,
                ),
                hintText: '0',
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        ),
      ),
      rotulo(_esIngreso ? l.regDondeEntro : l.regComoPagaste),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          if (!_esIngreso)
            chip(l.regEfectivo, _cuentaId == _efectivo,
                () => setState(() => _cuentaId = _efectivo),
                icono: '💵'),
          for (final c in cuentas)
            chip(
              [c.nombre, if (c.ultimos4.isNotEmpty) '····${c.ultimos4}']
                  .join(' '),
              _cuentaId == c.id,
              () => setState(() => _cuentaId = c.id),
            ),
          if (_esIngreso && cuentas.isEmpty)
            Text(l.regSinCuentas, style: TextStyle(fontSize: 12, color: tenue)),
        ],
      ),
      rotulo(l.regFecha),
      Align(
        alignment: Alignment.centerLeft,
        child: chip(
          _fecha == hoyLima() ? l.actHoy : fechaLargaL(context, _fecha),
          false,
          _elegirFecha,
          icono: '📅',
        ),
      ),
      const SizedBox(height: 22),
      FilledButton(
        onPressed: _monto > 0 ? () => setState(() => _paso = 2) : null,
        child: Text(_monto > 0 ? l.regSiguiente : l.regEscribeMonto),
      ),
    ];

    final cats = ref.watch(categoriasProvider).valueOrNull ?? const [];
    final elegida = cats
        .where(
            (c) => c.categoria == _categoria && c.subcategoria == _subcategoria)
        .firstOrNull;
    final medioTxt = cuenta == null
        ? l.regEfectivo
        : [
            cuenta.nombre,
            if (cuenta.ultimos4.isNotEmpty) '····${cuenta.ultimos4}'
          ].join(' ');

    final paso2 = <Widget>[
      const SizedBox(height: 16),
      Material(
        color: t.superficie2.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => setState(() => _paso = 1),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$signo${plata(_monto, moneda: moneda)}',
                        style: TextStyle(
                          fontFamily: fuenteTitular,
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          color: _esIngreso ? t.bueno : t.tinta,
                        ),
                      ),
                      Text(
                        [
                          medioTxt,
                          if (_fecha != hoyLima()) fechaCortaL(context, _fecha),
                        ].join(' · '),
                        style: TextStyle(fontSize: 12, color: tenue),
                      ),
                    ],
                  ),
                ),
                Text(
                  l.regCambiar,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: t.bueno,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      if (!_esIngreso && cuenta == null) ...[
        const SizedBox(height: 10),
        Text(
          l.regEfectivoNota,
          style: TextStyle(fontSize: 11.5, height: 1.5, color: tenue),
        ),
      ],
      rotulo(_esIngreso ? l.regDeDonde : l.regEnQue),
      if (!_esIngreso) ...[
        Material(
          color: t.superficie2.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _elegirCategoria,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  InsigniaCategoria(
                    color: Tokens.desdeHex(elegida?.color ?? '#94A3B8'),
                    icono: elegida?.icono ?? '',
                    tamano: 38,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _categoria.isEmpty
                              ? l.edEligeCategoria
                              : (_subcategoria.isEmpty
                                  ? _categoria
                                  : _subcategoria),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: t.tinta,
                          ),
                        ),
                        Text(
                          _categoria.isEmpty ? l.regCategoriaNota : _categoria,
                          style: TextStyle(fontSize: 11.5, color: tenue),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded,
                      size: 18, color: t.tinta.withValues(alpha: 0.4)),
                ],
              ),
            ),
          ),
        ),
        rotulo(l.regLasDeSiempre),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final a in _deSiempre(cats))
              chip(
                a.sub,
                _categoria == a.cat && _subcategoria == a.sub,
                () => setState(() {
                  _categoria = a.cat;
                  _subcategoria = a.sub;
                }),
                icono: a.icono,
              ),
          ],
        ),
      ] else
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final a in _ingresos)
              chip(
                _etiqueta(l, a.sub),
                _categoria == a.cat && _subcategoria == a.sub,
                () => setState(() {
                  _categoria = a.cat;
                  _subcategoria = a.sub;
                }),
                icono: a.icono,
              ),
          ],
        ),
      const SizedBox(height: 14),
      TextField(
        controller: _comercio,
        decoration: InputDecoration(
          labelText: _esIngreso ? l.regConcepto : l.regDonde,
          hintText: l.edOpcional,
        ),
      ),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: _guardando ? null : _guardar,
        child: _guardando
            ? RanaCargando(tamanio: 18, color: t.marcaTinta)
            : Text(_esIngreso ? l.regAnotar : l.regRegistrar),
      ),
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [encabezado, ...(_paso == 1 ? paso1 : paso2)],
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    final l = L10n.of(context);
    final importe = _monto;
    if (importe <= 0) {
      setState(() => _paso = 1);
      return;
    }
    setState(() => _guardando = true);

    final config = ref.read(configProvider).valueOrNull ?? const {};
    final moneda = ref.read(monedaProvider);
    final cuentas = ref.read(cuentasProvider).valueOrNull ?? const [];
    final cuenta = cuentas.where((c) => c.id == _cuentaId).firstOrNull;
    final etiqueta = _subcategoria.isEmpty ? '' : _etiqueta(l, _subcategoria);

    final medio = cuenta == null
        ? (_esIngreso ? MedioPago.transferencia : MedioPago.efectivo)
        : cuenta.esTarjetaCredito
            ? MedioPago.tarjetaCredito
            : (_esIngreso ? MedioPago.transferencia : MedioPago.tarjetaDebito);

    await ref.read(repositorioProvider).crearMovimiento(
          tipo: _esIngreso ? TipoMovimiento.ingreso : TipoMovimiento.gasto,
          importe: importe,
          moneda: moneda,
          fecha: _fecha,
          comercio: _comercio.text.trim().isNotEmpty
              ? _comercio.text.trim()
              : (_esIngreso
                  ? (etiqueta.isEmpty ? l.regComercioIngreso : etiqueta)
                  : (cuenta == null
                      ? l.regComercioEfectivo
                      : (etiqueta.isEmpty ? l.regComercioGasto : etiqueta))),
          categoria: _categoria,
          subcategoria: _subcategoria,
          cuentaId: cuenta?.id ??
              (_esIngreso ? '' : (config['cuenta_efectivo'] ?? 'EFECTIVO')),
          medioPago: medio,
          descripcion: 'Registrado a mano desde la app',
        );

    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l.regAnotado(plata(importe, moneda: moneda)))),
    );
  }
}

/// Gasto o ingreso. Segmentado, como el de la moneda.
class _CaraSelector extends StatelessWidget {
  const _CaraSelector({required this.esIngreso, required this.alCambiar});

  final bool esIngreso;
  final ValueChanged<bool> alCambiar;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;

    Widget gajo(String etiqueta, bool ingreso) {
      final activo = esIngreso == ingreso;
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(radioPastilla),
          onTap: () => alCambiar(ingreso),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(vertical: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: activo ? t.marca : Colors.transparent,
              borderRadius: BorderRadius.circular(radioPastilla),
            ),
            child: Text(
              etiqueta,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: activo ? t.marcaTinta : t.tinta.withValues(alpha: 0.66),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: t.superficie2,
        borderRadius: BorderRadius.circular(radioPastilla),
      ),
      child: Row(children: [
        gajo(l.tmGasto, false),
        gajo(l.tmIngreso, true),
      ]),
    );
  }
}
