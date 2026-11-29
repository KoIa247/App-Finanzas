import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../domain/equilibrio.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/nenufar.dart';
import '../../widgets/piezas.dart';

/// «Ajustar tu equilibrio»: el ingreso del mes y como se reparte.
///
/// [sugerido] es lo que entro el mes anterior: se ofrece como ingreso. Cero
/// si no se sabe.
Future<void> abrirAjusteEquilibrio(
  BuildContext context, {
  required String moneda,
  required PlanEquilibrio plan,
  double sugerido = 0,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        _HojaEquilibrio(moneda: moneda, plan: plan, sugerido: sugerido),
  );
}

class _HojaEquilibrio extends ConsumerStatefulWidget {
  const _HojaEquilibrio({
    required this.moneda,
    required this.plan,
    required this.sugerido,
  });

  final String moneda;
  final PlanEquilibrio plan;
  final double sugerido;

  @override
  ConsumerState<_HojaEquilibrio> createState() => _Estado();
}

class _Estado extends ConsumerState<_HojaEquilibrio> {
  late final PlanEquilibrio _inicial = widget.plan;
  late final _ingreso = TextEditingController(
    text: _inicial.tieneIngreso ? _inicial.ingreso.toStringAsFixed(2) : '',
  );
  late final Map<Pilar, int> _pct = {
    for (final p in Pilar.values) p: _inicial.pct(p),
  };
  bool _guardando = false;

  @override
  void dispose() {
    _ingreso.dispose();
    super.dispose();
  }

  double get _monto => double.tryParse(_ingreso.text.replaceAll(',', '')) ?? 0;
  int get _suma => _pct.values.fold(0, (a, x) => a + x);
  bool get _valido => _monto > 0 && _suma == 100;

  void _mover(Pilar p, int delta) =>
      setState(() => _pct[p] = (_pct[p]! + delta).clamp(0, 100));

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    final plan = PlanEquilibrio(
      ingreso: _monto,
      base: _pct[Pilar.base]!,
      disfrute: _pct[Pilar.disfrute]!,
      impulso: _pct[Pilar.impulso]!,
    );
    await ref
        .read(repositorioProvider)
        .guardarPlanEquilibrio(widget.moneda, plan);
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    final l = L10n.of(context);
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.eqGuardado)));
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final moneda = widget.moneda;
    final sugerido = widget.sugerido;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.eqAjustarTitulo,
              style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w600,
                fontSize: 20,
                color: t.tinta,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l.eqAjustarTexto,
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: t.tinta.withValues(alpha: 0.66),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _ingreso,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.eqIngresoPlanificado,
                helperText: l.eqIngresoAyuda,
                prefixText: moneda == 'USD' ? r'$ ' : 'S/ ',
              ),
            ),
            if (sugerido > 0 && (_monto - sugerido).abs() > 0.005)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.eqSugerenciaIngreso(plata(sugerido, moneda: moneda)),
                        style: TextStyle(
                          fontSize: 12.5,
                          color: t.tinta.withValues(alpha: 0.66),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(
                          () => _ingreso.text = sugerido.toStringAsFixed(2)),
                      child: Text(l.usar),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 18),
            for (final p in Pilar.values)
              _FilaPilar(
                pilar: p,
                pct: _pct[p]!,
                monto: _monto * _pct[p]! / 100,
                moneda: moneda,
                alMover: (d) => _mover(p, d),
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _suma == 100 ? '' : l.eqSuma(_suma),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: t.critico,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _pct[Pilar.base] = PlanEquilibrio.sugerido.base;
                    _pct[Pilar.disfrute] = PlanEquilibrio.sugerido.disfrute;
                    _pct[Pilar.impulso] = PlanEquilibrio.sugerido.impulso;
                  }),
                  child: Text(l.eqSugerido),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _valido && !_guardando ? _guardar : null,
              child: Text(l.guardar),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilaPilar extends StatelessWidget {
  const _FilaPilar({
    required this.pilar,
    required this.pct,
    required this.monto,
    required this.moneda,
    required this.alMover,
  });

  final Pilar pilar;
  final int pct;
  final double monto;
  final String moneda;
  final ValueChanged<int> alMover;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final desc = switch (pilar) {
      Pilar.base => l.pilarBaseDesc,
      Pilar.disfrute => l.pilarDisfruteDesc,
      Pilar.impulso => l.pilarImpulsoDesc,
    };

    Widget paso(IconData i, int d) => IconButton.filledTonal(
          onPressed: (pct + d) < 0 || (pct + d) > 100 ? null : () => alMover(d),
          icon: Icon(i, size: 18),
          visualDensity: VisualDensity.compact,
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Nenufar(color: colorPilar(pilar), tamanio: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombrePilar(l, pilar),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: t.tinta,
                  ),
                ),
                Text(
                  monto > 0
                      ? l.eqDelIngreso(plata(monto, moneda: moneda))
                      : desc,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: t.tinta.withValues(alpha: 0.66),
                  ),
                ),
              ],
            ),
          ),
          paso(Icons.remove_rounded, -5),
          SizedBox(
            width: 52,
            child: Text(
              '$pct%',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w600,
                fontSize: 17,
                color: t.tinta,
              ),
            ),
          ),
          paso(Icons.add_rounded, 5),
        ],
      ),
    );
  }
}
