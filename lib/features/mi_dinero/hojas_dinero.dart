import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas.dart';
import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../data/repos/dao.dart';
import '../../data/repos/vistas.dart';
import '../../domain/catalogo.dart';
import '../../domain/enums.dart';
import '../../domain/movimiento.dart';
import '../../domain/saldos.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../movimientos/ficha_movimiento.dart';
import 'pantalla_mi_dinero.dart';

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

Widget _titulo(BuildContext context, String t, [String? sub]) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t,
            style: TextStyle(
              fontFamily: fuenteTitular,
              fontWeight: FontWeight.w600,
              fontSize: 20,
              color: context.tokens.tinta,
            ),
          ),
          if (sub != null) ...[
            const SizedBox(height: 4),
            Text(
              sub,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: context.tokens.tinta.withValues(alpha: 0.66),
              ),
            ),
          ],
        ],
      ),
    );

double? _numero(String s) => double.tryParse(s.replaceAll(',', '').trim());
final _soloNumero = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\-]'))];
String _prefijo(String m) => m == 'USD' ? r'$ ' : 'S/ ';

Widget _desplegable<T>({
  required String label,
  required T valor,
  required Map<T, String> opciones,
  required ValueChanged<T> alCambiar,
}) =>
    InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          value: valor,
          items: [
            for (final e in opciones.entries)
              DropdownMenuItem(value: e.key, child: Text(e.value)),
          ],
          onChanged: (v) {
            if (v != null) alCambiar(v);
          },
        ),
      ),
    );

// ============================================================================
//  NUEVA CUENTA / EDITAR
// ============================================================================

/// Alta o edicion de una cuenta o tarjeta. Al editar se conserva todo lo que
/// el formulario no muestra: el saldo inicial y su fecha no se tocan aqui,
/// se cambian con «Confirmar saldo».
Future<void> abrirFormCuenta(
  BuildContext context, {
  Cuenta? previa,
  required String moneda,
  bool tarjeta = false,
}) =>
    _hoja(
        context, _FormCuenta(previa: previa, moneda: moneda, tarjeta: tarjeta));

class _FormCuenta extends ConsumerStatefulWidget {
  const _FormCuenta({this.previa, required this.moneda, required this.tarjeta});

  final Cuenta? previa;
  final String moneda;
  final bool tarjeta;

  @override
  ConsumerState<_FormCuenta> createState() => _EstadoFormCuenta();
}

class _EstadoFormCuenta extends ConsumerState<_FormCuenta> {
  late final Cuenta? _p = widget.previa;
  late final _nombre = TextEditingController(text: _p?.nombre ?? '');
  late final _banco = TextEditingController(text: _p?.banco ?? 'BCP');
  late final _u4 = TextEditingController(text: _p?.ultimos4 ?? '');
  final _saldo = TextEditingController();
  late final _linea = TextEditingController(
      text: (_p?.lineaCredito ?? 0) > 0
          ? _p!.lineaCredito.toStringAsFixed(0)
          : '');
  late final _cierre =
      TextEditingController(text: _p?.diaCierre?.toString() ?? '');
  late final _pago = TextEditingController(text: _p?.diaPago?.toString() ?? '');
  late String _tipo = _p?.tipo ??
      (widget.tarjeta ? TipoCuenta.tarjetaCredito : TipoCuenta.ahorros);
  late String _moneda = _p?.moneda ?? widget.moneda;
  late bool _activa = _p?.activa ?? true;
  late bool _propia = _p?.esPropia ?? true;
  bool _guardando = false;

  bool get _esTarjeta =>
      _tipo == TipoCuenta.tarjetaCredito || _tipo == TipoCuenta.tarjetaDebito;

  @override
  void dispose() {
    for (final c in [_nombre, _banco, _u4, _saldo, _linea, _cierre, _pago]) {
      c.dispose();
    }
    super.dispose();
  }

  String _nuevoId() {
    final base = _nombre.text
        .trim()
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    final sufijo = DateTime.now().millisecondsSinceEpoch.toString();
    return '${base.isEmpty ? 'CTA' : base}_${sufijo.substring(sufijo.length - 4)}';
  }

  Future<void> _guardar() async {
    final l = L10n.of(context);
    setState(() => _guardando = true);
    final saldo = _numero(_saldo.text);
    final base = _p ?? Cuenta(id: _nuevoId(), nombre: '');
    var c = base.copyWith(
      nombre: _nombre.text.trim(),
      banco: _banco.text.trim(),
      tipo: _tipo,
      moneda: _moneda,
      ultimos4: _u4.text.trim(),
      lineaCredito: _numero(_linea.text) ?? 0,
      diaCierre: int.tryParse(_cierre.text.trim()),
      diaPago: int.tryParse(_pago.text.trim()),
      activa: _activa,
      esPropia: _propia,
    );
    // Solo al crearla: el saldo (o la deuda) de hoy es su punto de partida.
    // Sin saldo queda como desconocido, nunca como cero.
    if (_p == null && saldo != null && _tipo != TipoCuenta.tarjetaDebito) {
      c = c.copyWith(saldoInicial: saldo, fechaSaldoInicial: ahoraLima());
    }
    await ref.read(daoProvider).guardarCuenta(c);

    // Marcarla como ajena saca de tus totales lo que ya se habia registrado.
    var anulados = 0;
    if ((_p?.esPropia ?? true) && !_propia) {
      anulados = await ref.read(daoProvider).anularMovimientosDeCuenta(c.id);
    }
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(anulados > 0
          ? l.mdAnulados(anulados)
          : _p == null
              ? l.mdCuentaCreada
              : l.mdCuentaGuardada),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final tipos = widget.tarjeta ||
            (_p?.esTarjetaCredito ?? false) ||
            _p?.tipo == TipoCuenta.tarjetaDebito
        ? [TipoCuenta.tarjetaCredito, TipoCuenta.tarjetaDebito]
        : [
            TipoCuenta.ahorros,
            TipoCuenta.cuentaCorriente,
            TipoCuenta.efectivo,
            TiposInmovilizados.cts,
            TiposInmovilizados.plazoFijo,
            TipoCuenta.inversion,
          ];
    if (!tipos.contains(_tipo)) tipos.insert(0, _tipo);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _titulo(
          context,
          _p != null
              ? l.mdEditarCuenta
              : widget.tarjeta
                  ? l.mdNuevaTarjeta
                  : l.mdNuevaCuenta,
          _p == null ? l.mdNuevaSub : null,
        ),
        TextField(
          controller: _nombre,
          onChanged: (_) => setState(() {}),
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l.desNombre,
            hintText: l.mdNombreHint,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _banco,
                decoration: InputDecoration(labelText: l.mdBanco),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _desplegable<String>(
                label: l.desMoneda,
                valor: _moneda,
                opciones: const {'PEN': 'S/ PEN', 'USD': r'$ USD'},
                alCambiar: (v) => setState(() => _moneda = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _desplegable<String>(
          label: l.mdTipo,
          valor: _tipo,
          opciones: {for (final x in tipos) x: etiquetaTipo(l, x)},
          alCambiar: (v) => setState(() => _tipo = v),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _u4,
          keyboardType: TextInputType.number,
          maxLength: 4,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: l.mdUltimos4,
            helperText: l.mdUltimos4Ayuda,
          ),
        ),
        if (_p == null && _tipo != TipoCuenta.tarjetaDebito) ...[
          const SizedBox(height: 10),
          TextField(
            controller: _saldo,
            keyboardType: const TextInputType.numberWithOptions(
                decimal: true, signed: true),
            inputFormatters: _soloNumero,
            decoration: InputDecoration(
              labelText: _esTarjeta ? l.mdDeudaHoy : l.mdSaldoHoy,
              prefixText: _prefijo(_moneda),
              helperText: _esTarjeta ? l.mdDeudaAyuda : l.mdSaldoAyuda,
              helperMaxLines: 4,
            ),
          ),
        ],
        if (_tipo == TipoCuenta.tarjetaCredito) ...[
          const SizedBox(height: 10),
          TextField(
            controller: _linea,
            keyboardType: TextInputType.number,
            inputFormatters: _soloNumero,
            decoration: InputDecoration(
              labelText: l.mdLinea,
              prefixText: _prefijo(_moneda),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cierre,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.mdDiaCierre),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _pago,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.mdDiaPago),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 6),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _activa,
          onChanged: (v) => setState(() => _activa = v),
          title: Text(l.mdActiva),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: !_propia,
          onChanged: (v) => setState(() => _propia = !v),
          title: Text(l.mdNoEsMio),
          subtitle: Text(l.mdNoEsMioSub),
        ),
        const SizedBox(height: 12),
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
//  DETALLE DE UNA CUENTA O TARJETA
// ============================================================================

/// De donde sale el saldo: el punto de partida, lo que lo movio y lo que ya
/// estaba incluido. Desde aqui se confirma con el banco.
Future<void> abrirCuenta(BuildContext context, SaldoCuenta s) =>
    _hoja(context, _DetalleCuenta(s.cuenta.id));

class _DetalleCuenta extends ConsumerWidget {
  const _DetalleCuenta(this.id);

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final d = ref.watch(miDineroProvider).valueOrNull;
    final s = d?.saldos.where((x) => x.cuenta.id == id).firstOrNull;
    if (d == null || s == null) {
      return const SizedBox(
          height: 200, child: Center(child: CircularProgressIndicator()));
    }
    final c = s.cuenta;
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v, moneda: c.moneda, tapado: tapado);
    final tenue = t.tinta.withValues(alpha: 0.66);
    final verificado = s.desde.length > 10;
    final movs =
        (ref.watch(movimientosDeCuentaProvider(id)).valueOrNull ?? const [])
            .take(8)
            .toList();

    Widget fila(String a, String b, [String? nota]) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a, style: TextStyle(fontSize: 13, color: t.tinta)),
                    if (nota != null)
                      Text(nota, style: TextStyle(fontSize: 11, color: tenue)),
                  ],
                ),
              ),
              Text(
                b,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: t.tinta,
                ),
              ),
            ],
          ),
        );

    final cuando = s.desde.isEmpty
        ? ''
        : s.desde.substring(0, 10) == hoyLima()
            ? l.cuandoHoy
            : fechaCortaL(context, s.desde.substring(0, 10));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            InsigniaBanco(c, tamanio: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.nombre,
                    style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: t.tinta,
                    ),
                  ),
                  Text(
                    [
                      etiquetaTipo(l, c.tipo),
                      if (c.ultimos4.isNotEmpty) '····${c.ultimos4}',
                    ].join(' · '),
                    style: TextStyle(fontSize: 12, color: tenue),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l.mdEditarCuenta,
              onPressed: () {
                Navigator.pop(context);
                abrirFormCuenta(context, previa: c, moneda: c.moneda);
              },
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          (s.esTarjeta ? l.mdDebesHoy : l.mdSaldo).toUpperCase(),
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            color: tenue,
          ),
        ),
        Text(
          s.conocido ? p(s.saldo!) : l.mdSinSaldo,
          style: TextStyle(
            fontFamily: fuenteTitular,
            fontWeight: FontWeight.w700,
            fontSize: 30,
            letterSpacing: -0.6,
            color: s.conocido ? t.tinta : t.aviso,
          ),
        ),
        if (s.conocido && (d.reservado[id] ?? 0) > 0.004)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              '${l.mdReservado(p(d.reservado[id]!))} · '
              '${l.mdLibreEnCuenta} ${p(s.saldo! - d.reservado[id]!)}',
              style: TextStyle(fontSize: 12, color: t.impulso),
            ),
          ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          decoration: BoxDecoration(
            color: t.superficie2.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              if (!s.conocido)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(l.mdSinSaldoTexto,
                      style: TextStyle(
                          fontSize: 12.5, height: 1.45, color: tenue)),
                )
              else ...[
                if (s.desde.isNotEmpty)
                  fila(
                    verificado
                        ? l.mdSaldoVerificado(cuando)
                        : l.mdSaldoInicial(cuando),
                    p(s.inicial),
                  )
                else
                  fila(l.mdSinDeudaInicial, p(0)),
                fila(
                  l.mdDesdeEntonces,
                  '${s.movido >= 0 ? '+' : '−'}${p(s.movido.abs())}',
                  l.mdMovimientosN(s.movimientos),
                ),
                if (s.anteriores > 0)
                  fila(
                    l.mdAnteriores,
                    '${s.anteriores}',
                    s.esTarjeta ? l.mdAnterioresDeuda : l.mdAnterioresSaldo,
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(l.mdNoConsulta, style: TextStyle(fontSize: 11.5, color: tenue)),
        const SizedBox(height: 14),
        if (!s.esTarjeta)
          FilledButton.icon(
            onPressed: () => _confirmar(context, ref, s),
            icon: const Icon(Icons.verified_outlined, size: 18),
            label: Text(s.conocido ? l.mdConfirmarSaldo : l.mdPonerSaldo),
          )
        else
          FilledButton(
            onPressed: d.cuentas.isEmpty
                ? null
                : () {
                    Navigator.pop(context);
                    abrirPagoTarjeta(context, d, tarjeta: c);
                  },
            child: Text(l.mdRegistrarPago),
          ),
        if (movs.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            l.mdUltimosMovimientos.toUpperCase(),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: tenue,
            ),
          ),
          for (final m in movs) FichaMovimiento(m),
        ],
      ],
    );
  }

  Future<void> _confirmar(
      BuildContext context, WidgetRef ref, SaldoCuenta s) async {
    final l = L10n.of(context);
    final ctrl = TextEditingController(
        text: s.conocido ? s.saldo!.toStringAsFixed(2) : '');
    final v = await showDialog<double>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.mdConfirmarSaldo),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.mdConfirmarTexto),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                  decimal: true, signed: true),
              inputFormatters: _soloNumero,
              decoration:
                  InputDecoration(prefixText: _prefijo(s.cuenta.moneda)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cerrar)),
          FilledButton(
            onPressed: () => Navigator.pop(c, _numero(ctrl.text)),
            child: Text(l.guardar),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (v == null) return;
    await ref.read(repositorioProvider).confirmarSaldo(s.cuenta, v);
    ref.read(revisionProvider.notifier).refrescar();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.mdSaldoConfirmado)));
  }
}

/// Los ultimos movimientos que tocan una cuenta.
final movimientosDeCuentaProvider =
    FutureProvider.autoDispose.family<List<Movimiento>, String>((ref, id) {
  ref.watch(revisionProvider);
  return ref
      .watch(daoProvider)
      .movimientos(FiltroMovimientos(cuentaId: id, limite: 8));
});

// ============================================================================
//  TRANSFERIR Y PAGAR TARJETA
// ============================================================================

Future<void> abrirTransferir(BuildContext context, DatosMiDinero d) =>
    _hoja(context, _Movimiento(d: d, pago: false));

Future<void> abrirPagoTarjeta(
  BuildContext context,
  DatosMiDinero d, {
  Cuenta? tarjeta,
}) =>
    _hoja(context, _Movimiento(d: d, pago: true, tarjeta: tarjeta));

class _Movimiento extends ConsumerStatefulWidget {
  const _Movimiento({required this.d, required this.pago, this.tarjeta});

  final DatosMiDinero d;
  final bool pago;
  final Cuenta? tarjeta;

  @override
  ConsumerState<_Movimiento> createState() => _EstadoMovimiento();
}

class _EstadoMovimiento extends ConsumerState<_Movimiento> {
  late final List<Cuenta> _cuentas = widget.d.cuentas;
  late final List<Cuenta> _tarjetas =
      widget.d.tarjetas.map((s) => s.cuenta).toList();
  late String _origen = _cuentas.first.id;
  late String _destino = widget.pago
      ? (widget.tarjeta?.id ?? _tarjetas.first.id)
      : (_cuentas.length > 1 ? _cuentas[1].id : _cuentas.first.id);
  late final _monto = TextEditingController(
    text: widget.pago ? _deuda(_destino)?.toStringAsFixed(2) ?? '' : '',
  );
  bool _guardando = false;

  double? _deuda(String id) =>
      widget.d.saldos.where((s) => s.cuenta.id == id).firstOrNull?.saldo;

  @override
  void dispose() {
    _monto.dispose();
    super.dispose();
  }

  Cuenta _c(String id) =>
      [..._cuentas, ..._tarjetas].firstWhere((c) => c.id == id);

  Future<void> _guardar(double v) async {
    final l = L10n.of(context);
    setState(() => _guardando = true);
    final repo = ref.read(repositorioProvider);
    if (widget.pago) {
      await repo.pagarTarjeta(
          origen: _c(_origen), tarjeta: _c(_destino), monto: v);
    } else {
      await repo.transferir(
          origen: _c(_origen), destino: _c(_destino), monto: v);
    }
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text(widget.pago ? l.mdPagoRegistrado : l.mdTransferenciaRegistrada),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final v = _numero(_monto.text);
    final igual = !widget.pago && _origen == _destino;
    final deuda = widget.pago ? _deuda(_destino) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _titulo(
          context,
          widget.pago ? l.mdPagarTarjeta : l.mdTransferir,
          widget.pago ? l.mdPagoSub : l.mdTransferirSub,
        ),
        if (widget.pago) ...[
          _desplegable<String>(
            label: l.mdTarjeta,
            valor: _destino,
            opciones: {for (final c in _tarjetas) c.id: c.nombre},
            alCambiar: (x) => setState(() {
              _destino = x;
              _monto.text = _deuda(x)?.toStringAsFixed(2) ?? '';
            }),
          ),
          const SizedBox(height: 10),
        ],
        _desplegable<String>(
          label: l.mdDesde,
          valor: _origen,
          opciones: {for (final c in _cuentas) c.id: c.nombre},
          alCambiar: (x) => setState(() => _origen = x),
        ),
        if (!widget.pago) ...[
          const SizedBox(height: 10),
          _desplegable<String>(
            label: l.mdHacia,
            valor: _destino,
            opciones: {for (final c in _cuentas) c.id: c.nombre},
            alCambiar: (x) => setState(() => _destino = x),
          ),
        ],
        const SizedBox(height: 10),
        TextField(
          controller: _monto,
          onChanged: (_) => setState(() {}),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _soloNumero,
          decoration: InputDecoration(
            labelText: l.progMonto,
            prefixText: _prefijo(_c(_origen).moneda),
            helperText: deuda != null && deuda > 0
                ? l.mdTodoLoQueDebes(plata(deuda, moneda: _c(_destino).moneda))
                : null,
          ),
        ),
        if (igual)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l.mdMismaCuenta,
                style:
                    TextStyle(color: context.tokens.critico, fontSize: 12.5)),
          ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: v == null || v <= 0 || igual || _guardando
              ? null
              : () => _guardar(v),
          child: Text(widget.pago ? l.mdRegistrarPago : l.mdTransferir),
        ),
      ],
    );
  }
}
