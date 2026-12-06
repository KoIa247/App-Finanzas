import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas_idioma.dart';
import '../../core/tema.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';

/// Fuentes de datos, con las tarjetas del v44.
///
/// La lista dice la verdad: solo estan las fuentes que la app consulta hoy.
/// El prototipo dibuja ademas la SBS, el BCRP, la SMV y la BVL, pero nada de
/// eso esta conectado todavia, y una pantalla que promete datos que no
/// llegan es peor que no tenerla.
class PantallaFuentes extends ConsumerStatefulWidget {
  const PantallaFuentes({super.key});

  @override
  ConsumerState<PantallaFuentes> createState() => _Estado();
}

class _Estado extends ConsumerState<PantallaFuentes> {
  bool _consultando = false;

  Future<void> _actualizar() async {
    final l = L10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _consultando = true);
    final tc = await ref.read(tipoCambioProvider).actualizar();
    if (!mounted) return;
    setState(() => _consultando = false);
    ref.invalidate(ultimoTipoCambioProvider);
    messenger.showSnackBar(SnackBar(
      content: Text(tc == null ? l.fueSinRespuesta : l.fueActualizado),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tenue = t.tinta.withValues(alpha: 0.64);

    final remitentes = ref.watch(remitentesProvider).valueOrNull ?? const [];
    final activos = remitentes.where((r) => r.activo).length;
    final sesion = ref.watch(sesionProvider).valueOrNull ?? false;
    final correo = ref.watch(autenticacionProvider).correo;
    final conectado = sesion && correo.isNotEmpty;
    final leido = ref.watch(ultimaLecturaCorreoProvider).valueOrNull ?? '';
    final tc = ref.watch(ultimoTipoCambioProvider).valueOrNull;

    String cuando(String f) =>
        f.isEmpty ? l.fueNunca : fechaCortaL(context, f.substring(0, 10));

    final usaPrimera = tc == null || tc.fuente != 'frankfurter.app';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
      children: [
        Text(
          l.fueIntro,
          style: TextStyle(fontSize: 13, height: 1.65, color: tenue),
        ),
        const SizedBox(height: 20),
        _Fuente(
          org: 'GOOGLE · GMAIL',
          estado: conectado ? l.fueConectado : l.fueSinConectar,
          ok: conectado,
          dato: l.fueCorreoDato,
          detalle:
              '${l.fueCorreoDetalle} ${activos == 0 ? l.fueSinRemitentes : l.fueRemitentes(activos)}',
          alimenta: l.fueCorreoAlimenta,
          ultima: cuando(leido),
          cadencia: l.fueCorreoCadencia,
          origen: conectado ? correo : 'gmail.googleapis.com',
        ),
        const SizedBox(height: 13),
        _Fuente(
          org: 'OPEN.ER-API.COM',
          estado: tc == null
              ? l.fueSinConsultar
              : (usaPrimera ? l.fueEnUso : l.fueEnReserva),
          ok: tc != null && usaPrimera,
          dato: tc == null || !usaPrimera
              ? l.fueTcDato
              : 'USD/PEN · ${tc.tc.toStringAsFixed(3)}',
          detalle: l.fueTcDetalle,
          alimenta: l.fueTcAlimenta,
          ultima: usaPrimera && tc != null ? cuando(tc.fecha) : '—',
          cadencia: l.fueTcCadencia,
          origen: 'open.er-api.com/v6/latest/USD',
        ),
        const SizedBox(height: 13),
        _Fuente(
          org: 'FRANKFURTER.APP',
          estado: !usaPrimera ? l.fueEnUso : l.fueEnReserva,
          ok: !usaPrimera,
          dato: !usaPrimera
              ? 'USD/PEN · ${tc.tc.toStringAsFixed(3)}'
              : l.fueRespaldoDato,
          detalle: l.fueRespaldoDetalle,
          alimenta: l.fueTcAlimenta,
          ultima: !usaPrimera ? cuando(tc.fecha) : '—',
          cadencia: l.fueRespaldoCadencia,
          origen: 'api.frankfurter.app',
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
          decoration: BoxDecoration(
            color: const Color(0x3386C79A),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.fueOrden,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: t.tinta,
                ),
              ),
              const SizedBox(height: 12),
              for (final (i, (a, b)) in [
                (l.fueOrden1, l.fueOrden1Sub),
                (l.fueOrden2, l.fueOrden2Sub),
                (l.fueOrden3, l.fueOrden3Sub),
              ].indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 11),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 21,
                        height: 21,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i == 2 ? const Color(0xFF9E4420) : t.marca,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFF5EAD8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text.rich(
                          TextSpan(children: [
                            TextSpan(
                              text: '$a ',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(text: b),
                          ]),
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.55,
                            color: t.tinta.withValues(alpha: 0.75),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _consultando ? null : _actualizar,
          icon: _consultando
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh_rounded, size: 18),
          label: Text(l.fueActualizar),
        ),
        const SizedBox(height: 12),
        Text(
          l.fueNadaSale,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11.5, height: 1.55, color: tenue),
        ),
      ],
    );
  }
}

/// Una fuente, como en el v44: quien la publica, que dato da y la grilla de
/// lo que alimenta, cuando se leyo, cada cuanto y de donde.
class _Fuente extends StatelessWidget {
  const _Fuente({
    required this.org,
    required this.estado,
    required this.ok,
    required this.dato,
    required this.detalle,
    required this.alimenta,
    required this.ultima,
    required this.cadencia,
    required this.origen,
  });

  final String org;
  final String estado;
  final bool ok;
  final String dato;
  final String detalle;
  final String alimenta;
  final String ultima;
  final String cadencia;
  final String origen;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final punto = ok ? t.bueno : t.tinta.withValues(alpha: 0.3);

    Widget celda(String etiqueta, String valor, {bool fuerte = true}) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              etiqueta.toUpperCase(),
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.95,
                color: t.tinta.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              valor,
              style: TextStyle(
                fontSize: fuerte ? 12 : 11.5,
                fontWeight: fuerte ? FontWeight.w600 : FontWeight.w400,
                color: fuerte ? t.tinta : t.tinta.withValues(alpha: 0.7),
              ),
            ),
          ],
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(21, 19, 21, 19),
      decoration: BoxDecoration(
        color: t.superficie,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: punto, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  org,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: fuenteTitular,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 0.24,
                    color: t.tinta,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                decoration: BoxDecoration(
                  color: ok
                      ? t.bueno.withValues(alpha: 0.16)
                      : t.tinta.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  estado,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: ok ? t.bueno : t.tinta.withValues(alpha: 0.64),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            dato,
            style: TextStyle(
              fontFamily: fuenteTitular,
              fontWeight: FontWeight.w600,
              fontSize: 15,
              height: 1.3,
              color: t.tinta,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            detalle,
            style: TextStyle(
              fontSize: 12,
              height: 1.6,
              color: t.tinta.withValues(alpha: 0.66),
            ),
          ),
          const SizedBox(height: 15),
          Container(height: 1, color: t.tinta.withValues(alpha: 0.1)),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: celda(l.fueAlimenta, alimenta)),
              const SizedBox(width: 12),
              Expanded(child: celda(l.fueUltima, ultima)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: celda(l.fueFrecuencia, cadencia, fuerte: false)),
              const SizedBox(width: 12),
              Expanded(child: celda(l.fueOrigen, origen, fuerte: false)),
            ],
          ),
        ],
      ),
    );
  }
}
