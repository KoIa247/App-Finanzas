import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas.dart';
import '../../core/fechas_idioma.dart';
import '../../core/tema.dart';
import '../../domain/catalogo.dart';
import '../../domain/enums.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/async.dart';
import '../../widgets/comunes.dart';
import 'exportar_csv.dart';

class PantallaAjustes extends ConsumerWidget {
  const PantallaAjustes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: const [
        _Cuenta(),
        SizedBox(height: 14),
        _Sincronizacion(),
        SizedBox(height: 14),
        _PoliticaDebito(),
        SizedBox(height: 14),
        _PoliticaTerceros(),
        SizedBox(height: 14),
        _Reglas(),
        SizedBox(height: 14),
        _Remitentes(),
        SizedBox(height: 14),
        _Privacidad(),
      ],
    );
  }
}

/// Conexion con Gmail.
class _Cuenta extends ConsumerWidget {
  const _Cuenta();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesion = ref.watch(sesionProvider);
    final auth = ref.watch(autenticacionProvider);
    final t = context.tokens;
    final l = L10n.of(context);

    return Bloque(
      titulo: l.ajCorreo,
      nota: l.ajCorreoNota,
      child: sesion.vista(
        (conectado) {
          if (!conectado) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Aviso(tono: TonoAviso.info, texto: l.ajConectaNota),
                const SizedBox(height: 14),
                FilledButton.icon(
                  icon: const Icon(Icons.mail_outline),
                  label: Text(l.ajConectarGoogle),
                  onPressed: () => ref.read(sesionProvider.notifier).entrar(),
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: t.superficie2,
                  backgroundImage:
                      auth.fotoUrl == null ? null : NetworkImage(auth.fotoUrl!),
                  child: auth.fotoUrl == null
                      ? Icon(Icons.person, color: t.apagado)
                      : null,
                ),
                title: Text(auth.nombre.isEmpty ? l.fueConectado : auth.nombre),
                subtitle: Text(auth.correo),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(l.ajDesconectarTitulo),
                      content: Text(l.ajDesconectarNota),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(l.ajCancelar),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(l.ajDesconectar),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await ref.read(sesionProvider.notifier).desconectar();
                  }
                },
                child: Text(l.ajDesconectar),
              ),
            ],
          );
        },
        altoCarga: 120,
      ),
    );
  }
}

class _Sincronizacion extends ConsumerStatefulWidget {
  const _Sincronizacion();

  @override
  ConsumerState<_Sincronizacion> createState() => _EstadoSincronizacion();
}

class _EstadoSincronizacion extends ConsumerState<_Sincronizacion> {
  DateTime _desde = DateTime.now().subtract(const Duration(days: 90));
  DateTime _hasta = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(syncProvider);
    final corriendo = estado is SyncCorriendo;
    final l = L10n.of(context);

    return Bloque(
      titulo: l.ajSync,
      nota: l.ajSyncNota,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: corriendo ? null : () => _elegir(esDesde: true),
                  child: Text(l.ajDesde(_fmt(_desde))),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: corriendo ? null : () => _elegir(esDesde: false),
                  child: Text(l.ajHasta(_fmt(_hasta))),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: corriendo
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.history),
            label: Text(corriendo ? l.ajProcesando : l.ajProcesar),
            onPressed: corriendo
                ? null
                : () =>
                    ref.read(syncProvider.notifier).historico(_desde, _hasta),
          ),
          if (estado is SyncListo) ...[
            const SizedBox(height: 14),
            Aviso(
              tono: TonoAviso.bueno,
              titulo: l.ajUltimaCorrida,
              texto: estado.resultado.resumen,
            ),
          ],
          if (estado is SyncFallo) ...[
            const SizedBox(height: 14),
            Aviso(
              tono: TonoAviso.critico,
              titulo: l.ajSyncFallo,
              texto: estado.mensaje,
            ),
          ],
        ],
      ),
    );
  }

  String _fmt(DateTime d) =>
      '${fechaCortaL(context, normalizarFecha(d))} ${d.year}';

  Future<void> _elegir({required bool esDesde}) async {
    final d = await showDatePicker(
      context: context,
      initialDate: esDesde ? _desde : _hasta,
      firstDate: DateTime(2018),
      lastDate: DateTime.now(),
    );
    if (d == null) return;
    setState(() => esDesde ? _desde = d : _hasta = d);
  }
}

/// De fabrica solo se registran los consumos con tarjeta de credito.
class _PoliticaDebito extends ConsumerWidget {
  const _PoliticaDebito();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final l = L10n.of(context);

    return Bloque(
      titulo: l.ajTarjetas,
      nota: l.ajTarjetasNota,
      child: config.vista(
        (c) => SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: (c['registrar_debito'] ?? 'NO') == 'SI',
          title: Text(l.ajDebito),
          onChanged: (v) async {
            await ref
                .read(daoProvider)
                .guardarConfig('registrar_debito', v ? 'SI' : 'NO');
            ref.read(revisionProvider.notifier).refrescar();
          },
        ),
        altoCarga: 70,
      ),
    );
  }
}

/// Que hacer cuando envias dinero a otra persona.
class _PoliticaTerceros extends ConsumerWidget {
  const _PoliticaTerceros();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final l = L10n.of(context);

    return Bloque(
      titulo: l.ajTerceros,
      nota: l.ajTercerosNota,
      child: config.vista(
        (c) {
          final actual = PoliticaTerceros.desde(c['transferencias_terceros']);
          return RadioGroup<PoliticaTerceros>(
            groupValue: actual,
            onChanged: (v) async {
              if (v == null) return;
              await ref
                  .read(daoProvider)
                  .guardarConfig('transferencias_terceros', v.valor);
              ref.read(revisionProvider.notifier).refrescar();
            },
            child: Column(
              children: [
                for (final p in PoliticaTerceros.values)
                  RadioListTile<PoliticaTerceros>(
                    contentPadding: EdgeInsets.zero,
                    value: p,
                    title: Text(switch (p) {
                      PoliticaTerceros.ignorar => l.ajTerIgnorar,
                      PoliticaTerceros.neutro => l.ajTerNeutro,
                      PoliticaTerceros.gasto => l.ajTerGasto,
                    }),
                    subtitle: Text(switch (p) {
                      PoliticaTerceros.ignorar => l.ajTerIgnorarSub,
                      PoliticaTerceros.neutro => l.ajTerNeutroSub,
                      PoliticaTerceros.gasto => l.ajTerGastoSub,
                    }),
                  ),
              ],
            ),
          );
        },
        altoCarga: 180,
      ),
    );
  }
}

class _Reglas extends ConsumerWidget {
  const _Reglas();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reglas = ref.watch(reglasProvider);
    final l = L10n.of(context);

    return Bloque(
      titulo: l.ajReglas,
      nota: l.ajReglasNota,
      child: reglas.vista(
        (lista) {
          final aprendidas =
              lista.where((r) => r.origen == 'APRENDIDA').toList();
          final usadas = lista.where((r) => r.aciertos > 0).toList()
            ..sort((a, b) => b.aciertos.compareTo(a.aciertos));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.ajReglasCuenta(lista.length, aprendidas.length),
                style: context.texto.bodyMedium,
              ),
              if (usadas.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(l.ajReglasTop, style: context.texto.labelSmall),
                const SizedBox(height: 8),
                for (final r in usadas.take(6)) _FilaRegla(r),
              ],
            ],
          );
        },
        altoCarga: 120,
      ),
    );
  }
}

class _FilaRegla extends StatelessWidget {
  const _FilaRegla(this.r);

  final Regla r;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.valor,
                    style: context.texto.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text('${r.categoria} / ${r.subcategoria}',
                    style: context.texto.bodySmall),
              ],
            ),
          ),
          Text('${r.aciertos}x', style: context.texto.bodySmall),
        ],
      ),
    );
  }
}

class _Remitentes extends ConsumerWidget {
  const _Remitentes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remitentes = ref.watch(remitentesProvider);
    final l = L10n.of(context);

    return Bloque(
      titulo: l.ajRemitentes,
      nota: l.ajRemitentesNota,
      child: remitentes.vista(
        (lista) => Column(
          children: [
            for (final r in lista)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: r.activo,
                title: Text(r.banco),
                subtitle: Text(r.remitente,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                onChanged: (v) async {
                  await ref
                      .read(daoProvider)
                      .guardarRemitente(r.copyWith(activo: v));
                  ref.read(revisionProvider.notifier).refrescar();
                },
              ),
          ],
        ),
        altoCarga: 200,
      ),
    );
  }
}

class _Privacidad extends ConsumerWidget {
  const _Privacidad();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    return Bloque(
      titulo: l.ajDatos,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.ajDatosNota,
            style: context.texto.bodySmall?.copyWith(height: 1.55),
          ),
          const SizedBox(height: 14),
          Builder(
            builder: (boton) => OutlinedButton.icon(
              icon: const Icon(Icons.ios_share_rounded, size: 18),
              label: Text(l.expTitulo),
              onPressed: () => exportarMovimientos(boton, ref),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            icon: const Icon(Icons.delete_forever_outlined, size: 18),
            label: Text(l.ajBorrarTodo),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(l.ajBorrarTitulo),
                  content: Text(l.ajBorrarNota),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(l.ajCancelar),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: context.tokens.critico,
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(l.ajBorrar),
                    ),
                  ],
                ),
              );
              if (ok != true) return;
              await ref.read(baseDatosProvider).reiniciar();
              ref.read(revisionProvider.notifier).refrescar();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l.ajBorrado)),
              );
            },
          ),
        ],
      ),
    );
  }
}
