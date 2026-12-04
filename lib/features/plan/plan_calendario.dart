import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/fechas.dart';
import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../data/repos/vistas.dart';
import '../../domain/calendario.dart';
import '../../domain/programado.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/async.dart';
import '../mi_dinero/pantalla_mi_dinero.dart';
import '../shell/caparazon.dart';
import 'hoja_programado.dart';

/// El Calendario de Plan: lo que entra y sale en los proximos treinta dias.
class PlanCalendario extends ConsumerWidget {
  const PlanCalendario({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datos = ref.watch(calendarioProvider);
    return RefreshIndicator(
      onRefresh: () async => ref.read(revisionProvider.notifier).refrescar(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 110),
        children: [
          datos.vista(
            (d) => _Contenido(d),
            alReintentar: () => ref.invalidate(calendarioProvider),
            altoCarga: 300,
          ),
        ],
      ),
    );
  }
}

TextStyle _tenue(BuildContext c, [double size = 12]) => TextStyle(
      fontSize: size,
      height: 1.45,
      color: c.tokens.tinta.withValues(alpha: 0.66),
    );

TextStyle _cifra(BuildContext c, double size, [Color? color]) => TextStyle(
      fontFamily: fuenteTitular,
      fontWeight: FontWeight.w700,
      fontSize: size,
      letterSpacing: -0.4,
      color: color ?? c.tokens.tinta,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

class _Contenido extends ConsumerWidget {
  const _Contenido(this.d);

  final DatosCalendario d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final c = d.calendario;
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);
    final conSaldo = c.saldoInicial != null;
    final idioma = Localizations.localeOf(context).languageCode;

    void programar() =>
        abrirProgramado(context, moneda: d.moneda, metas: d.metas);

    Widget aviso(String texto, {VoidCallback? alTocar, bool alerta = false}) =>
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Material(
            color: const Color(0x33E08B5B),
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: alTocar,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                child: Row(
                  children: [
                    if (alerta) ...[
                      Icon(Icons.warning_amber_rounded,
                          size: 18, color: t.aviso),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Text(
                        texto,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          fontWeight: FontWeight.w600,
                          color: alerta ? t.aviso : t.tinta,
                        ),
                      ),
                    ),
                    if (alTocar != null)
                      Icon(Icons.chevron_right_rounded,
                          size: 16, color: t.tinta.withValues(alpha: 0.4)),
                  ],
                ),
              ),
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // El resumen de los treinta dias.
        Container(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
          decoration: BoxDecoration(
            color: t.superficie,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                (d.moneda == 'USD' ? l.calTituloUsd : l.calTituloPen)
                    .toUpperCase(),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: t.tinta.withValues(alpha: 0.62),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(conSaldo ? l.calSaldoHoy : l.calEntran,
                            style: _tenue(context)),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            conSaldo ? p(c.saldoInicial!) : p(c.entra),
                            style:
                                _cifra(context, 21, conSaldo ? null : t.bueno),
                          ),
                        ),
                        if (conSaldo)
                          Text(
                            l.enBancosRegistro(
                                fechaCortaL(context, d.fechaSaldo)),
                            style: _tenue(context, 11),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(conSaldo ? l.calEn30 : l.calSalen,
                            style: _tenue(context)),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            conSaldo
                                ? (c.hayIngresos ? p(c.saldoFinal!) : '—')
                                : p(c.sale),
                            style: _cifra(context, 21),
                          ),
                        ),
                        if (conSaldo)
                          Text(
                            c.hayIngresos ? l.calSiTodoSale : l.calSinIngresos,
                            style: _tenue(context, 11),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (conSaldo) ...[
                const SizedBox(height: 14),
                Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: '${l.calEntran} ${p(c.entra)}',
                      style: TextStyle(color: t.bueno),
                    ),
                    const TextSpan(text: '     '),
                    TextSpan(text: '${l.calSalen} ${p(c.sale)}'),
                  ]),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: t.tinta,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              if (!conSaldo) Text(l.calSinSaldo, style: _tenue(context, 11.5)),
              if (c.sinImporte > 0)
                Text(l.calSinImporte(c.sinImporte),
                    style: _tenue(context, 11.5)),
            ],
          ),
        ),
        if (c.falta != null)
          aviso(
            l.calFalta(
              p(c.falta!.monto),
              DateFormat(idioma == 'en' ? 'MMMM d' : "d 'de' MMMM", idioma)
                  .format(c.falta!.fecha),
            ),
            alerta: true,
          ),
        if (d.pendientes > 0)
          aviso(
            l.calPendientes(d.pendientes),
            alTocar: () =>
                ref.read(seccionProvider.notifier).ir(Seccion.revision),
          ),
        if (!c.vacio && !c.hayIngresos)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(l.calSinIngresosTexto, style: _tenue(context)),
          ),
        if (c.vacio)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Text(l.calVacio, style: _tenue(context, 13)),
          ),
        for (final dia in c.dias) _Dia(d: d, dia: dia, conSaldo: conSaldo),
        const SizedBox(height: 18),
        _BotonProgramar(alTocar: programar),
        const SizedBox(height: 14),
        Text(l.calPie, style: _tenue(context, 11.5)),
      ],
    );
  }
}

class _Dia extends ConsumerWidget {
  const _Dia({required this.d, required this.dia, required this.conSaldo});

  final DatosCalendario d;
  final DiaCalendario dia;
  final bool conSaldo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    final hoy = DateTime.parse(hoyLima());
    final diff = dia.fecha.difference(hoy).inDays;
    final idioma = Localizations.localeOf(context).languageCode;
    final fecha = diff == 0
        ? l.chipHoy
        : diff == 1
            ? l.calManana
            : DateFormat(idioma == 'en' ? 'EEE, MMM d' : 'EEE d MMM', idioma)
                .format(dia.fecha)
                .replaceAll('.', '');
    final saldo = plataQuiza(dia.saldo.abs(), moneda: d.moneda, tapado: tapado);
    final derecha = conSaldo
        ? (d.calendario.hayIngresos
            ? l.calQuedaria('${dia.saldo < 0 ? '−' : ''}$saldo')
            : '')
        : l.calNeto('${dia.saldo < 0 ? '−' : '+'}$saldo');

    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    fecha.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                      color: t.tinta.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                Text(
                  derecha,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: conSaldo && dia.saldo < 0
                        ? t.aviso
                        : t.tinta.withValues(alpha: 0.64),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: t.superficie,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                for (final (i, e) in dia.eventos.indexed) ...[
                  if (i > 0)
                    Container(
                      height: 1,
                      margin: const EdgeInsets.only(left: 60, right: 14),
                      color: t.tinta.withValues(alpha: 0.07),
                    ),
                  _FilaEvento(d: d, e: e),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaEvento extends ConsumerWidget {
  const _FilaEvento({required this.d, required this.e});

  final DatosCalendario d;
  final EventoCalendario e;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);

    final (icono, fondo) = switch (e.tipo) {
      TipoEvento.ingreso => (
          Icons.work_outline_rounded,
          const Color(0x4286C79A)
        ),
      TipoEvento.aporte => (Icons.flag_outlined, const Color(0x3D7AA7C7)),
      TipoEvento.suscripcion => (
          Icons.autorenew_rounded,
          const Color(0x5CCFB8E8)
        ),
      TipoEvento.tarjeta => (
          Icons.credit_card_rounded,
          const Color(0x38E08B5B)
        ),
      TipoEvento.gasto => (
          Icons.receipt_long_outlined,
          t.tinta.withValues(alpha: 0.07)
        ),
    };
    final rec = switch (e.recurrencia) {
      Recurrencia.una => l.calUnaVez,
      Recurrencia.mensual => l.calCadaMes,
      Recurrencia.quincenal => l.calCadaQuincena,
      Recurrencia.anual => l.calCadaAnio,
      null => '',
    };
    final nota = switch (e.tipo) {
      TipoEvento.suscripcion => l.calSuscripcion,
      TipoEvento.tarjeta => l.calTarjeta,
      TipoEvento.aporte when e.detalle.isNotEmpty =>
        '$rec · ${l.calAMeta(e.detalle)}',
      _ => rec,
    };
    final montoTxt = !e.cuenta
        ? l.calSinImporteCorto
        : '${e.entra ? '+' : '−'}'
            '${plataQuiza(e.monto!, moneda: d.moneda, tapado: tapado)}';
    final efecto = e.tipo == TipoEvento.tarjeta
        ? l.calSegunEstado
        : !e.cuenta
            ? l.calNoEntra
            : e.tipo == TipoEvento.aporte
                ? l.calPasaMeta
                : '';

    void tocar() {
      switch (e.tipo) {
        case TipoEvento.suscripcion:
          ref.read(seccionProvider.notifier).ir(Seccion.suscripciones);
        case TipoEvento.tarjeta:
          ref.read(caraMiDineroProvider.notifier).ir(CaraMiDinero.tarjetas);
          ref.read(seccionProvider.notifier).ir(Seccion.miDinero);
        default:
          if (e.programado != null) {
            abrirProgramado(context,
                moneda: d.moneda, metas: d.metas, previo: e.programado);
          }
      }
    }

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: tocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: fondo, shape: BoxShape.circle),
              child:
                  Icon(icono, size: 17, color: t.tinta.withValues(alpha: 0.8)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.tipo == TipoEvento.tarjeta
                        ? l.calPagoTarjeta(e.titulo)
                        : e.titulo,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                      color: t.tinta,
                    ),
                  ),
                  if (nota.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(nota, style: _tenue(context, 11.5)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  montoTxt,
                  style: e.cuenta
                      ? _cifra(context, 14.5, e.entra ? t.bueno : null)
                      : TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: t.tinta.withValues(alpha: 0.66),
                        ),
                ),
                if (efecto.isNotEmpty)
                  Text(efecto, style: _tenue(context, 10.5)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// El boton de borde punteado del final.
class _BotonProgramar extends StatelessWidget {
  const _BotonProgramar({required this.alTocar});

  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return CustomPaint(
      painter: _Punteado(t.tinta.withValues(alpha: 0.28)),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(radioPastilla),
          onTap: alTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, size: 18, color: t.tinta),
                const SizedBox(width: 8),
                Text(
                  L10n.of(context).progTitulo,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: t.tinta,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Punteado extends CustomPainter {
  _Punteado(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
        Offset.zero & size, Radius.circular(size.height / 2));
    final camino = Path()..addRRect(r);
    final pincel = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    for (final m in camino.computeMetrics()) {
      for (var x = 0.0; x < m.length; x += 9) {
        canvas.drawPath(m.extractPath(x, x + 5), pincel);
      }
    }
  }

  @override
  bool shouldRepaint(_Punteado old) => old.color != color;
}
