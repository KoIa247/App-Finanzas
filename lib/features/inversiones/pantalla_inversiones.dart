import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../domain/finanzas.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/async.dart';
import '../../widgets/comunes.dart';
import '../../widgets/graficos.dart';

class PantallaInversiones extends ConsumerWidget {
  const PantallaInversiones({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posiciones = ref.watch(posicionesProvider);
    final moneda = ref.watch(monedaProvider);

    return RefreshIndicator(
      onRefresh: () async => ref.read(revisionProvider.notifier).refrescar(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          posiciones.vista(
            // Como en el patrimonio de Mi dinero: cada libro suma lo suyo.
            // Sumar soles con dolares daria un total que no existe.
            (lista) => _Contenido(
              lista.where((p) => p.moneda == moneda).toList(),
              enOtra: lista.where((p) => p.moneda != moneda).length,
            ),
            alReintentar: () => ref.invalidate(posicionesProvider),
            altoCarga: 260,
          ),
        ],
      ),
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido(this.posiciones, {required this.enOtra});

  final List<PosicionInversion> posiciones;

  /// Cuantas hay en la otra moneda, para avisar que existen.
  final int enOtra;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = L10n.of(context);
    final libro = ref.watch(monedaProvider);
    final otra = libro == 'PEN' ? l.invEnDolares : l.invEnSoles;
    final aviso = enOtra == 0
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Aviso(
                tono: TonoAviso.info, texto: l.invOtraMoneda(enOtra, otra)),
          );

    if (posiciones.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Bloque(
            titulo: l.invPortafolio,
            child: Vacio(
              titulo: l.invVacio,
              detalle: l.invVacioSub,
              icono: Icons.trending_up,
              accion: FilledButton(
                onPressed: () => _abrirPosicionInicial(context, ref),
                child: Text(l.invYaTengo),
              ),
            ),
          ),
          if (aviso != null) aviso,
        ],
      );
    }

    final costo = posiciones.fold(0.0, (a, p) => a + p.costoTotal);
    final valor = posiciones.fold(0.0, (a, p) => a + p.valorActual);
    final ganancia = valor - costo;
    final rendimiento = costo > 0 ? ganancia / costo : 0.0;
    final moneda = posiciones.first.moneda;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RejillaFichas(fichas: [
          Ficha(etiqueta: l.invInvertido, valor: plata(costo, moneda: moneda)),
          Ficha(etiqueta: l.invValeHoy, valor: plata(valor, moneda: moneda)),
          Ficha(
            etiqueta: l.invGanancia,
            valor: plata(ganancia, moneda: moneda),
            color: ganancia >= 0 ? t.bueno : t.critico,
          ),
          Ficha(
            etiqueta: l.invRendimiento,
            valor: porcentajeConSigno(rendimiento),
            color: rendimiento >= 0 ? t.bueno : t.critico,
          ),
        ]),
        const SizedBox(height: 14),
        Bloque(
          titulo: l.invPosiciones,
          accion: TextButton.icon(
            icon: const Icon(Icons.add, size: 18),
            label: Text(l.invAgregar),
            onPressed: () => _abrirPosicionInicial(context, ref),
          ),
          child: Column(
            children: [
              for (final p in posiciones)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.nombre,
                                style: context.texto.bodyMedium
                                    ?.copyWith(color: t.tinta)),
                            Text(
                              l.invCosto(plata(p.costoTotal, moneda: p.moneda)),
                              style: context.texto.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(plata(p.valorActual, moneda: p.moneda),
                              style: context.texto.titleSmall),
                          Text(
                            porcentajeConSigno(p.rendimiento),
                            style: context.texto.bodySmall?.copyWith(
                              color: p.rendimiento >= 0 ? t.bueno : t.critico,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Bloque(
          titulo: l.invDistribucion,
          child: BarraApilada(
            porciones: [
              for (var i = 0; i < posiciones.length; i++)
                Porcion(
                  etiqueta: posiciones[i].simbolo,
                  valor: posiciones[i].valorActual,
                  color: t.serie[i % t.serie.length],
                ),
            ],
          ),
        ),
        if (aviso != null) aviso,
      ],
    );
  }

  void _abrirPosicionInicial(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _FormularioPosicionInicial(),
    );
  }
}

class _FormularioPosicionInicial extends ConsumerStatefulWidget {
  const _FormularioPosicionInicial();

  @override
  ConsumerState<_FormularioPosicionInicial> createState() => _Estado();
}

class _Estado extends ConsumerState<_FormularioPosicionInicial> {
  final _simbolo = TextEditingController();
  final _nombre = TextEditingController();
  final _invertido = TextEditingController();
  final _valorHoy = TextEditingController();
  // Empieza en el libro que estas mirando: es donde la vas a buscar.
  late String _moneda = ref.read(monedaProvider);

  @override
  void dispose() {
    for (final c in [_simbolo, _nombre, _invertido, _valorHoy]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = L10n.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: t.grilla,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(l.invYaTengo, style: context.texto.titleMedium),
              const SizedBox(height: 4),
              Text(
                l.invFormSub,
                style: context.texto.bodySmall,
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _nombre,
                decoration: InputDecoration(
                  labelText: l.invQueEs,
                  hintText: l.invQueEsHint,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _simbolo,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l.invCodigo,
                  hintText: 'TRII, VOO, DPF…',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _invertido,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: l.invPusiste),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _valorHoy,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: l.invValeHoyForm),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _moneda,
                decoration: InputDecoration(labelText: l.invMoneda),
                items: [
                  DropdownMenuItem(value: 'PEN', child: Text(l.cajSoles)),
                  DropdownMenuItem(value: 'USD', child: Text(l.cajDolares)),
                ],
                onChanged: (v) => setState(() => _moneda = v ?? _moneda),
              ),
              const SizedBox(height: 20),
              FilledButton(onPressed: _guardar, child: Text(l.invGuardar)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    final simbolo = _simbolo.text.trim().toUpperCase();
    final invertido =
        double.tryParse(_invertido.text.replaceAll(',', '.')) ?? 0;
    final valorHoy = double.tryParse(_valorHoy.text.replaceAll(',', '.')) ?? 0;

    if (simbolo.isEmpty || invertido <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.of(context).invFalta)),
      );
      return;
    }

    await ref.read(repositorioProvider).posicionInicial(
          simbolo: simbolo,
          nombre: _nombre.text.trim().isEmpty ? simbolo : _nombre.text.trim(),
          invertido: invertido,
          valorHoy: valorHoy > 0 ? valorHoy : invertido,
          moneda: _moneda,
        );

    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    Navigator.pop(context);
  }
}
