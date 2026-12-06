import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/fechas.dart';
import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../domain/catalogo.dart';
import '../../domain/meta.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/piezas.dart';
import 'camino.dart';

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

double? _numero(String s) => double.tryParse(s.replaceAll(',', '').trim());
final _soloNumero = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];
String _prefijo(String m) => m == 'USD' ? r'$ ' : 'S/ ';
String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

Widget _rotulo(BuildContext context, String s) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        s.toUpperCase(),
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
          color: context.tokens.tinta.withValues(alpha: 0.6),
        ),
      ),
    );

// ============================================================================
//  NUEVA META / EDITAR
// ============================================================================

Future<void> abrirFormMeta(
  BuildContext context, {
  Meta? previa,
  required String moneda,
}) =>
    _hoja(context, _FormMeta(previa: previa, moneda: moneda));

class _FormMeta extends ConsumerStatefulWidget {
  const _FormMeta({this.previa, required this.moneda});

  final Meta? previa;
  final String moneda;

  @override
  ConsumerState<_FormMeta> createState() => _EstadoFormMeta();
}

class _EstadoFormMeta extends ConsumerState<_FormMeta> {
  late final _nombre = TextEditingController(text: widget.previa?.nombre ?? '');
  late final _objetivo = TextEditingController(
    text: (widget.previa?.objetivo ?? 0) > 0
        ? widget.previa!.objetivo.toStringAsFixed(0)
        : '',
  );
  late String _fecha = widget.previa?.fechaLimite ?? '';
  bool _guardando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _objetivo.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final l = L10n.of(context);
    setState(() => _guardando = true);
    final repo = ref.read(repositorioProvider);
    final obj = _numero(_objetivo.text) ?? 0;
    if (widget.previa == null) {
      await repo.crearMeta(
        nombre: _nombre.text,
        objetivo: obj,
        moneda: widget.moneda,
        fechaLimite: _fecha,
      );
    } else {
      await repo.guardarMeta(widget.previa!.copyWith(
        nombre: _nombre.text.trim(),
        objetivo: obj,
        fechaLimite: _fecha,
      ));
    }
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(widget.previa == null ? l.metCreada : l.metGuardada),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final hoy = DateTime.parse(hoyLima());
    final plazos = <(String, String)>[
      (l.metSinFecha, ''),
      (l.metEn6Meses, _iso(DateTime(hoy.year, hoy.month + 6, hoy.day))),
      (l.metEn1Anio, _iso(DateTime(hoy.year + 1, hoy.month, hoy.day))),
      (l.metEn2Anios, _iso(DateTime(hoy.year + 2, hoy.month, hoy.day))),
    ];
    final obj = _numero(_objetivo.text) ?? 0;
    final meses = _fecha.isEmpty ? null : mesesHasta(_fecha);
    final nota = obj <= 0
        ? l.metNotaSinMonto
        : meses == null
            ? l.metNotaSinFecha
            : l.metNotaPorMes(
                plata(obj / meses, moneda: widget.moneda, conDecimales: false),
                meses);
    final valido = _nombre.text.trim().isNotEmpty && obj > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.previa == null ? l.metNueva : l.metEditar,
          style: TextStyle(
            fontFamily: fuenteTitular,
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: t.tinta,
          ),
        ),
        const SizedBox(height: 4),
        Text(l.metNuevaSub,
            style: TextStyle(
                fontSize: 12.5, color: t.tinta.withValues(alpha: 0.66))),
        if (widget.previa == null) ...[
          _rotulo(context, l.metIdeas),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final idea in [
                l.metIdeaViaje,
                l.metIdeaEmergencia,
                l.metIdeaEquipo,
                l.metIdeaCasa,
              ])
                ActionChip(
                  label: Text(idea),
                  onPressed: () => setState(() => _nombre.text = idea),
                ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        TextField(
          controller: _nombre,
          onChanged: (_) => setState(() {}),
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l.desNombre,
            hintText: l.metNombreHint,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _objetivo,
          onChanged: (_) => setState(() {}),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _soloNumero,
          decoration: InputDecoration(
            labelText: l.metCuanto,
            prefixText: _prefijo(widget.moneda),
          ),
        ),
        _rotulo(context, l.metParaCuando),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (txt, f) in plazos)
              ChoiceChip(
                label: Text(txt),
                selected: _fecha == f,
                onSelected: (_) => setState(() => _fecha = f),
              ),
            ActionChip(
              avatar: const Icon(Icons.event_outlined, size: 16),
              label: Text(_fecha.isEmpty || plazos.any((x) => x.$2 == _fecha)
                  ? l.desElegirFecha
                  : fechaCortaL(context, _fecha)),
              onPressed: () async {
                final f = await showDatePicker(
                  context: context,
                  initialDate: DateTime.tryParse(_fecha) ?? hoy,
                  firstDate: hoy,
                  lastDate: DateTime(hoy.year + 30),
                );
                if (f != null) setState(() => _fecha = _iso(f));
              },
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: t.superficie2.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(nota,
              style: TextStyle(fontSize: 12.5, height: 1.4, color: t.tinta)),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: !valido || _guardando ? null : _guardar,
          child: Text(l.guardar),
        ),
      ],
    );
  }
}

// ============================================================================
//  APORTAR
// ============================================================================

enum _Modo { reservar, mover, anotar }

/// Aportar a una meta: reservar en una cuenta, moverlo a otra cuenta tuya o
/// solo anotarlo.
Future<void> abrirAporte(BuildContext context, {required Meta meta}) =>
    _hoja(context, _Aporte(meta));

class _Aporte extends ConsumerStatefulWidget {
  const _Aporte(this.meta);

  final Meta meta;

  @override
  ConsumerState<_Aporte> createState() => _EstadoAporte();
}

class _EstadoAporte extends ConsumerState<_Aporte> {
  final _monto = TextEditingController();
  _Modo? _modo;
  String? _cuenta;
  String? _hacia;
  bool _guardando = false;

  @override
  void dispose() {
    _monto.dispose();
    super.dispose();
  }

  Future<void> _guardar(double v, List<Cuenta> cuentas) async {
    final l = L10n.of(context);
    setState(() => _guardando = true);
    Cuenta? c(String? id) => cuentas.where((x) => x.id == id).firstOrNull;
    final modo = _modo!;
    await ref.read(repositorioProvider).aportarAMeta(
          metaId: widget.meta.id,
          importe: v,
          moneda: widget.meta.moneda,
          reservaEn: modo == _Modo.reservar ? c(_cuenta) : null,
          desde: modo == _Modo.mover ? c(_cuenta) : null,
          hacia: modo == _Modo.mover ? c(_hacia) : null,
        );
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(switch (modo) {
        _Modo.reservar => l.metReservado,
        _Modo.mover => l.metMovido,
        _Modo.anotar => l.metAnotado,
      }),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final cuentas =
        (ref.watch(miDineroProvider).valueOrNull?.cuentas ?? const [])
            .where((c) => c.moneda == widget.meta.moneda)
            .toList();
    final modo = _modo ?? (cuentas.isEmpty ? _Modo.anotar : _Modo.reservar);
    _cuenta ??= cuentas.firstOrNull?.id;
    _hacia ??= cuentas.length > 1 ? cuentas[1].id : null;
    final v = _numero(_monto.text);
    final valido = v != null &&
        v > 0 &&
        switch (modo) {
          _Modo.reservar => _cuenta != null,
          _Modo.mover => _cuenta != null && _hacia != null && _cuenta != _hacia,
          _Modo.anotar => true,
        };

    Widget cuentaSel(String label, String? valor, ValueChanged<String> f) =>
        InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: valor,
              items: [
                for (final c in cuentas)
                  DropdownMenuItem(value: c.id, child: Text(c.nombre)),
              ],
              onChanged: (x) {
                if (x != null) f(x);
              },
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.metAportarA(widget.meta.nombre),
          style: TextStyle(
            fontFamily: fuenteTitular,
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: t.tinta,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _monto,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _soloNumero,
          decoration: InputDecoration(prefixText: _prefijo(widget.meta.moneda)),
        ),
        const SizedBox(height: 14),
        Segmentado<_Modo>(
          valor: modo,
          relleno: true,
          opciones: {
            if (cuentas.isNotEmpty) _Modo.reservar: l.metModoReservar,
            if (cuentas.length > 1) _Modo.mover: l.metModoMover,
            _Modo.anotar: l.metModoAnotar,
          },
          alCambiar: (x) => setState(() => _modo = x),
        ),
        const SizedBox(height: 10),
        Text(
          switch (modo) {
            _Modo.reservar => l.metModoReservarTexto,
            _Modo.mover => l.metModoMoverTexto,
            _Modo.anotar => cuentas.isEmpty
                ? l.metModoAnotarSinCuentas
                : l.metModoAnotarTexto,
          },
          style: TextStyle(
              fontSize: 12,
              height: 1.45,
              color: t.tinta.withValues(alpha: 0.66)),
        ),
        if (modo != _Modo.anotar) ...[
          const SizedBox(height: 12),
          cuentaSel(modo == _Modo.reservar ? l.metEnCuenta : l.mdDesde, _cuenta,
              (x) => setState(() => _cuenta = x)),
        ],
        if (modo == _Modo.mover) ...[
          const SizedBox(height: 10),
          cuentaSel(l.mdHacia, _hacia, (x) => setState(() => _hacia = x)),
        ],
        const SizedBox(height: 18),
        FilledButton(
          onPressed: !valido || _guardando ? null : () => _guardar(v, cuentas),
          child: Text(l.metAportar),
        ),
      ],
    );
  }
}

// ============================================================================
//  DETALLE
// ============================================================================

final _aportesProvider =
    FutureProvider.autoDispose.family<List<AporteMeta>, String>((ref, id) {
  ref.watch(revisionProvider);
  return ref.watch(repositorioProvider).aportesDe(id);
});

Future<void> abrirDetalleMeta(BuildContext context, String id) =>
    _hoja(context, _Detalle(id));

class _Detalle extends ConsumerWidget {
  const _Detalle(this.id);

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final m = (ref.watch(metasProvider).valueOrNull ?? const [])
        .where((x) => x.meta.id == id)
        .firstOrNull;
    if (m == null) {
      return const SizedBox(
          height: 200, child: Center(child: CircularProgressIndicator()));
    }
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v,
        moneda: m.meta.moneda, tapado: tapado, conDecimales: false);
    final tenue = t.tinta.withValues(alpha: 0.66);
    final aportes = ref.watch(_aportesProvider(id)).valueOrNull ?? const [];
    final cuentas = ref.watch(cuentasProvider).valueOrNull ?? const [];
    final idioma = Localizations.localeOf(context).languageCode;
    final porMes = m.porMes;

    Widget cifra(String a, String b, [String? c]) => Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: t.tinta.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a, style: TextStyle(fontSize: 11, color: tenue)),
                Text(b,
                    style: TextStyle(
                        fontFamily: fuenteTitular,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: t.tinta)),
                if (c != null)
                  Text(c, style: TextStyle(fontSize: 10.5, color: tenue)),
              ],
            ),
          ),
        );

    final estado = m.cumplida
        ? l.metaCumplida
        : porMes == null
            ? (m.aportadoEnPeriodo > 0
                ? l.metEsteMesLlevas(p(m.aportadoEnPeriodo))
                : l.metSinAporteMes)
            : m.aportadoEnPeriodo >= porMes
                ? l.metAlDia(p(m.aportadoEnPeriodo))
                : l.metTeFalta(p(porMes - m.aportadoEnPeriodo));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          m.meta.nombre,
          style: TextStyle(
            fontFamily: fuenteTitular,
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: t.tinta,
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              p(m.ahorrado),
              style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w700,
                fontSize: 28,
                color: t.tinta,
              ),
            ),
            const SizedBox(width: 8),
            Text(l.metDe(p(m.meta.objetivo)),
                style: TextStyle(fontSize: 12.5, color: tenue)),
            const Spacer(),
            Text('${(m.porcentaje * 100).round()}%',
                style: TextStyle(
                    fontFamily: fuenteTitular,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: t.bueno)),
          ],
        ),
        const SizedBox(height: 10),
        CaminoNenufares(porcentaje: m.porcentaje, alto: 110),
        const SizedBox(height: 12),
        Row(
          children: [
            cifra(l.insFilaPendiente, p(m.falta)),
            const SizedBox(width: 8),
            cifra(
              l.insFilaFecha,
              m.meta.tieneFecha
                  ? DateFormat.yMMM(idioma)
                      .format(DateTime.parse(m.meta.fechaLimite))
                      .replaceAll('.', '')
                  : l.metSinFecha,
            ),
            const SizedBox(width: 8),
            cifra(l.metAlMes, porMes == null ? '—' : p(porMes)),
          ],
        ),
        const SizedBox(height: 10),
        Text(estado,
            style: TextStyle(
                fontSize: 12.5, fontWeight: FontWeight.w600, color: t.bueno)),
        _rotulo(context, l.metComoSeCompone),
        Row(
          children: [
            cifra(l.metReservadoT, p(m.reservado), l.metSigueEnCuentas),
            const SizedBox(width: 8),
            cifra(l.planAportado, p(m.aportado), l.metSalioDeCuentas),
          ],
        ),
        if (aportes.isNotEmpty) ...[
          _rotulo(context, l.metMovimientos),
          for (final a in aportes)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color:
                          (a.esReserva ? Tokens.pilarImpulso : Tokens.pilarBase)
                              .withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      a.esReserva
                          ? Icons.lock_outline_rounded
                          : Icons.add_rounded,
                      size: 16,
                      color: t.tinta,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.esReserva
                              ? l.metReserva
                              : a.movimientoId.isNotEmpty
                                  ? l.metAporteMovido
                                  : l.metAporte,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: t.tinta),
                        ),
                        Text(
                          [
                            fechaCortaL(context, a.fecha),
                            if (a.cuentaId.isNotEmpty)
                              cuentas
                                      .where((c) => c.id == a.cuentaId)
                                      .firstOrNull
                                      ?.nombre ??
                                  '',
                          ].where((x) => x.isNotEmpty).join(' · '),
                          style: TextStyle(fontSize: 11, color: tenue),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '+${p(a.importe)}',
                    style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      color: t.bueno,
                    ),
                  ),
                  if (a.esReserva)
                    TextButton(
                      onPressed: () async {
                        await ref.read(repositorioProvider).borrarAporte(a.id);
                        ref.read(revisionProvider.notifier).refrescar();
                      },
                      child: Text(l.metLiberar),
                    ),
                ],
              ),
            ),
        ],
        const SizedBox(height: 16),
        if (!m.cumplida)
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              abrirAporte(context, meta: m.meta);
            },
            child: Text(l.metAportar),
          ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            abrirFormMeta(context, previa: m.meta, moneda: m.meta.moneda);
          },
          child: Text(l.metEditar),
        ),
      ],
    );
  }
}
