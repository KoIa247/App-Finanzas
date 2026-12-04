import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas.dart';
import '../../core/fechas_idioma.dart';
import '../../core/formato.dart';
import '../../core/tema.dart';
import '../../data/repos/vistas.dart';
import '../../domain/equilibrio.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/animaciones.dart';
import '../../widgets/async.dart';
import '../../widgets/marca.dart';
import '../../widgets/nenufar.dart';
import '../../widgets/piezas.dart';
import '../mi_dinero/pantalla_mi_dinero.dart';
import '../insights/pantalla_insights.dart';
import '../plan/pantalla_plan.dart';
import '../shell/caparazon.dart';
import '../shell/registro_manual.dart';
import 'hoja_equilibrio.dart';

/// Inicio, como en el prototipo v44: el saludo, «Libre para ti», tu
/// equilibrio entre Base, Disfrute e Impulso, lo que necesita tu atencion y
/// tu proxima meta.
class PantallaInicio extends ConsumerWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datos = ref.watch(inicioProvider);

    return RefreshIndicator(
      onRefresh: () async => ref.read(revisionProvider.notifier).refrescar(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 110),
        children: [
          datos.vista(
            (d) => _Contenido(d),
            alReintentar: () => ref.invalidate(inicioProvider),
            altoCarga: 320,
          ),
        ],
      ),
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido(this.d);

  final DatosInicio d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final verEquilibrio = d.esActual && !d.sinDatos;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Saludo(d),
        EntradaPop(
          child: !d.esActual
              ? _TarjetaCierre(d)
              : d.sinDatos
                  ? _TarjetaSinDatos(d)
                  : _TarjetaLibre(d),
        ),
        if (verEquilibrio) ...[
          EncabezadoSeccion(
            l.tuEquilibrio,
            enlace: l.navPlan,
            alTocar: () => ref.read(seccionProvider.notifier).ir(Seccion.plan),
          ),
          EntradaPop(
            retraso: const Duration(milliseconds: 60),
            child: _TuEquilibrio(d),
          ),
        ],
        if (d.esActual) ...[
          EncabezadoSeccion(
            l.necesitaAtencion,
            insignia: d.alertas.isEmpty ? null : d.alertas.length,
          ),
          _Atencion(d),
        ],
        EncabezadoSeccion(
          l.tuProximoSalto,
          enlace: l.navMetas,
          alTocar: () => ref.read(seccionProvider.notifier).ir(Seccion.metas),
        ),
        _ProximoSalto(d),
        EncabezadoSeccion(l.exploraTuMes),
        const _Explora(),
      ],
    );
  }
}

// ============================================================================
//  SALUDO
// ============================================================================

class _Saludo extends ConsumerWidget {
  const _Saludo(this.d);

  final DatosInicio d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final nombre =
        (ref.watch(configProvider).valueOrNull?['perfil_nombre'] ?? '').trim();
    final hora = int.tryParse(horaLima().substring(0, 2)) ?? 9;
    final saludo = hora < 12
        ? l.saludoManana
        : hora < 19
            ? l.saludoTarde
            : l.saludoNoche;
    // Solo el primer nombre: "Buenos dias, Maria Fernanda Lopez" no entra.
    final primero = nombre.split(RegExp(r'\s+')).first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 4, 2, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            primero.isEmpty ? saludo : l.saludoConNombre(saludo, primero),
            style: TextStyle(
              fontFamily: fuenteTitular,
              fontWeight: FontWeight.w600,
              fontSize: 25,
              height: 1.15,
              letterSpacing: -0.6,
              color: t.tinta,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            d.esActual
                ? l.saludoSubActual(hoyLargoL(context))
                : l.saludoSubPasado(nombreMesL(context, d.periodo)),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              height: 1.4,
              color: t.tinta.withValues(alpha: 0.66),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
//  LIBRE PARA TI
// ============================================================================

class _TarjetaLibre extends ConsumerStatefulWidget {
  const _TarjetaLibre(this.d);

  final DatosInicio d;

  @override
  ConsumerState<_TarjetaLibre> createState() => _EstadoTarjetaLibre();
}

class _EstadoTarjetaLibre extends ConsumerState<_TarjetaLibre> {
  bool _abierto = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final l = L10n.of(context);
    final tapado = ref.watch(privacidadProvider);
    final lib = d.libre;
    final ink = HeroColores.tinta(context);
    final tenue = HeroColores.tenue(context);
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);

    final extra = d.ingresosReales - d.equilibrio.plan.ingreso;

    return FondoHero(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 32,
                  child: Row(
                    children: [
                      if (lib.excedido)
                        _ChipExcedido(l.libreKickerExcedido)
                      else
                        Text(
                          l.libreKicker.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2.2,
                            color: HeroColores.kicker,
                          ),
                        ),
                      const Spacer(),
                      const BotonOjoHero(),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                CifraGrande(
                  monto: lib.libre,
                  moneda: d.moneda,
                  tapado: tapado,
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: lib.excedido
                      ? Text(
                          switch (lib.causa) {
                            CausaDeficit.base => l.deficitBase(p(lib.exceso)),
                            CausaDeficit.impulso =>
                              l.deficitImpulso(p(lib.exceso)),
                            _ => l.deficitDisfrute(p(lib.exceso)),
                          },
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            height: 1.5,
                            color: tenue,
                          ),
                        )
                      : Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: l.librePorDia(
                                    p(lib.porDia(d.diasRestantes))),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: ink,
                                ),
                              ),
                              TextSpan(
                                text: d.diasRestantes <= 1
                                    ? l.libreUltimoDia
                                    : l.libreHoyYMas(d.diasRestantes - 1),
                              ),
                            ],
                          ),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            height: 1.5,
                            color: tenue,
                          ),
                        ),
                ),
                if (extra > 0.5)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: GestureDetector(
                      onTap: () => abrirAjusteEquilibrio(
                        context,
                        moneda: d.moneda,
                        plan: d.equilibrio.plan,
                        sugerido: d.ingresoSugerido,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: Text(
                          l.extraIngreso(p(extra)),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            height: 1.45,
                            color: Color(0xFF9ED6AE),
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                _BotonDeDondeSale(
                  abierto: _abierto,
                  alTocar: () => setState(() => _abierto = !_abierto),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: curvaLeep,
                  alignment: Alignment.topCenter,
                  child: _abierto
                      ? _DetalleLibre(d: d, p: p)
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
          _FilaBancos(d: d, abierto: _abierto),
        ],
      ),
    );
  }
}

class _ChipExcedido extends StatelessWidget {
  const _ChipExcedido(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
      decoration: BoxDecoration(
        color: const Color(0x24F0C9A8),
        borderRadius: BorderRadius.circular(radioPastilla),
        border: Border.all(color: const Color(0x29F0C9A8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 13, color: Color(0xFFF4D3B9)),
          const SizedBox(width: 6),
          Text(
            texto,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFFF4D3B9),
            ),
          ),
        ],
      ),
    );
  }
}

class _BotonDeDondeSale extends StatelessWidget {
  const _BotonDeDondeSale({required this.abierto, required this.alTocar});

  final bool abierto;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final ink = HeroColores.tinta(context);
    return Semantics(
      button: true,
      expanded: abierto,
      child: GestureDetector(
        onTap: alTocar,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                L10n.of(context).deDondeSale,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: ink.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: ink.withValues(alpha: 0.12)),
                ),
                child: AnimatedRotation(
                  turns: abierto ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(Icons.keyboard_arrow_down_rounded,
                      size: 14, color: ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lo que se despliega bajo «¿De donde sale?»: la barra de tres tramos y su
/// leyenda.
class _DetalleLibre extends StatelessWidget {
  const _DetalleLibre({required this.d, required this.p});

  final DatosInicio d;
  final String Function(double) p;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final lib = d.libre;
    final ink = HeroColores.tinta(context);
    final tenue = HeroColores.tenue(context);
    final libre = math.max(0.0, lib.libre);
    final tramos = [
      (l.segReservado, lib.reservado, ink.withValues(alpha: 0.3)),
      (l.segGastadoDisfrute, lib.gastadoDisfrute, const Color(0xFFD8B6A9)),
      (l.segLibre, libre, Tokens.menta),
    ];
    final total = math.max(1.0, lib.reservado + lib.gastadoDisfrute + libre);

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(radioPastilla),
            child: SizedBox(
              height: 6,
              child: Row(
                children: [
                  for (final (i, x) in tramos.indexed)
                    if (x.$2 > 0)
                      Expanded(
                        flex: math.max(1, (x.$2 / total * 1000).round()),
                        child: Container(
                          margin: EdgeInsets.only(left: i == 0 ? 0 : 3),
                          color: x.$3,
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          for (final x in tramos)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration:
                        BoxDecoration(color: x.$3, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(x.$1,
                        style: TextStyle(fontSize: 12, color: tenue)),
                  ),
                  Text(
                    p(x.$2),
                    style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text(
            lib.porCaja
                ? '${l.notaCaja(p(d.caja!.deudaTarjetas))}'
                    '${lib.porCobrar > 0 ? ' ${l.notaCajaCobro(p(lib.porCobrar))}' : ''}'
                : '${l.notaReservado(p(lib.baseReservado), p(lib.impulsoReservado))} '
                    '${lib.libreCaja == null ? l.notaSoloPlan : l.notaPlanManda}',
            style: TextStyle(fontSize: 11, height: 1.5, color: tenue),
          ),
        ],
      ),
    );
  }
}

/// «En bancos hoy», bajo un vidrio dentro de la tarjeta. Lleva a Mi dinero.
class _FilaBancos extends ConsumerWidget {
  const _FilaBancos({required this.d, required this.abierto});

  final DatosInicio d;
  final bool abierto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final tapado = ref.watch(privacidadProvider);
    final ink = HeroColores.tinta(context);
    final tenue = ink.withValues(alpha: 0.62);
    final hay = d.enBancos != null;
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 24, 12, 12),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.075),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ink.withValues(alpha: 0.1)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            ref.read(caraMiDineroProvider.notifier).ir(CaraMiDinero.cuentas);
            ref.read(seccionProvider.notifier).ir(Seccion.miDinero);
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: ink.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(Icons.account_balance_outlined,
                          size: 16, color: ink.withValues(alpha: 0.85)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  l.enBancosHoy,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: ink,
                                  ),
                                ),
                              ),
                              Text(
                                hay
                                    ? plataQuiza(d.enBancos!,
                                        moneda: d.moneda, tapado: tapado)
                                    : '—',
                                style: TextStyle(
                                  fontFamily: fuenteTitular,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 17,
                                  letterSpacing: -0.3,
                                  color: ink,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(Icons.chevron_right_rounded,
                                  size: 16, color: ink.withValues(alpha: 0.45)),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            hay
                                ? (d.caja != null && d.caja!.porCobrar > 0
                                    ? l.enBancosConCobro(p(d.caja!.porCobrar))
                                    : l.enBancosRegistrado)
                                : d.cuentasSinSaldo > 0
                                    ? l.enBancosFaltaSaldo
                                    : l.enBancosSin,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: tenue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (abierto && hay)
                  Padding(
                    padding: const EdgeInsets.only(left: 48, top: 8),
                    child: Text(
                      l.enBancosNota,
                      style: TextStyle(fontSize: 11, height: 1.5, color: tenue),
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

/// Sin ingreso planificado no hay «Libre para ti»: se dice, y no se inventa.
class _TarjetaSinDatos extends ConsumerWidget {
  const _TarjetaSinDatos(this.d);

  final DatosInicio d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final ink = HeroColores.tinta(context);

    return FondoHero(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.libreKicker.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 2.2,
                color: HeroColores.kicker,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l.sinDatosTitulo,
              style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w600,
                fontSize: 22,
                height: 1.2,
                color: ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l.sinDatosTexto,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.55,
                color: HeroColores.tenue(context),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFF5EAD8),
                    foregroundColor: const Color(0xFF1E5A37),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                    textStyle: const TextStyle(
                        fontFamily: fuenteTexto,
                        fontWeight: FontWeight.w600,
                        fontSize: 13),
                  ),
                  onPressed: () => abrirAjusteEquilibrio(
                    context,
                    moneda: d.moneda,
                    plan: d.equilibrio.plan,
                    sugerido: d.ingresoSugerido,
                  ),
                  child: Text(l.fijarIngreso),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ink,
                    side: BorderSide(color: ink.withValues(alpha: 0.3)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                    textStyle: const TextStyle(
                        fontFamily: fuenteTexto,
                        fontWeight: FontWeight.w600,
                        fontSize: 13),
                  ),
                  onPressed: () => abrirRegistroManual(context, ref),
                  child: Text(l.registrarGasto),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Un mes cerrado: lo que quedo despues de gastar y aportar.
class _TarjetaCierre extends ConsumerWidget {
  const _TarjetaCierre(this.d);

  final DatosInicio d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v, moneda: d.moneda, tapado: tapado);
    final neto = d.ingresosReales - d.gastos - d.equilibrio.aportado;

    return FondoHero(
      hojas: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.pasadoKicker(nombreMesL(context, d.periodo)).toUpperCase(),
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.3,
                color: Tokens.menta,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              neto >= 0 ? l.pasadoQuedo : l.pasadoFalto,
              style:
                  TextStyle(fontSize: 12.5, color: HeroColores.tenue(context)),
            ),
            const SizedBox(height: 4),
            CifraGrande(monto: neto.abs(), moneda: d.moneda, tapado: tapado),
            const SizedBox(height: 8),
            Text(
              l.pasadoDetalle(
                p(d.ingresosReales),
                p(d.gastos),
                p(d.equilibrio.aportado),
              ),
              style: TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: HeroColores.tenue(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
//  TU EQUILIBRIO
// ============================================================================

class _TuEquilibrio extends ConsumerWidget {
  const _TuEquilibrio(this.d);

  final DatosInicio d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    final e = d.equilibrio;

    // La grilla de abajo es 8 px mas ancha que la cabecera, como en el
    // prototipo: por eso la tarjeta lleva 10 de margen y la cabecera 8 mas.
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 16, 10, 4),
      decoration: BoxDecoration(
        color: t.superficie,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _CabeceraEquilibrio(d: d, tapado: tapado),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: t.tinta.withValues(alpha: 0.07)),
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, p) in Pilar.values.indexed)
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: i == 0
                                  ? Colors.transparent
                                  : t.tinta.withValues(alpha: 0.07),
                            ),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: _CeldaPilar(e: e, pilar: p),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CabeceraEquilibrio extends StatelessWidget {
  const _CabeceraEquilibrio({required this.d, required this.tapado});

  final DatosInicio d;
  final bool tapado;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final e = d.equilibrio;
    final tenue = t.tinta.withValues(alpha: 0.66);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                l.distribucionPlanificada,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: tenue,
                ),
              ),
            ),
            Text(
              plataQuiza(e.plan.ingreso, moneda: d.moneda, tapado: tapado),
              style: TextStyle(
                fontFamily: fuenteTitular,
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: t.tinta,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          label: [
            for (final p in Pilar.values)
              '${nombrePilar(l, p)} ${e.plan.pct(p)}%, '
                  '${(e.ejecucion(p) * 100).round()}% '
                  '${p == Pilar.impulso ? l.verboAportado : l.verboGastado}',
          ].join('; '),
          excludeSemantics: true,
          child: Row(
            children: [
              for (final (i, p) in Pilar.values.indexed)
                Expanded(
                  flex: math.max(1, e.plan.pct(p)),
                  child: Padding(
                    padding: EdgeInsets.only(left: i == 0 ? 0 : 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _BarraPilar(
                          color: colorPilar(p),
                          ejecucion: e.ejecucion(p),
                          excedido: e.excedido(p),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${e.plan.pct(p)}%',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: tenue,
                          ),
                        ),
                      ],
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

class _BarraPilar extends StatelessWidget {
  const _BarraPilar({
    required this.color,
    required this.ejecucion,
    required this.excedido,
  });

  final Color color;
  final double ejecucion;
  final bool excedido;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radioPastilla),
      child: Container(
        height: 10,
        color: color.withValues(alpha: 0.2),
        child: CrecerX(
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: ejecucion.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: excedido ? Tokens.pilarExcedido : color,
                borderRadius: BorderRadius.circular(radioPastilla),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CeldaPilar extends ConsumerWidget {
  const _CeldaPilar({required this.e, required this.pilar});

  final Equilibrio e;
  final Pilar pilar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final nombre = nombrePilar(l, pilar);
    final tinta = e.excedido(pilar)
        ? t.critico
        : switch (pilar) {
            Pilar.base => t.bueno,
            Pilar.disfrute => t.disfrute,
            Pilar.impulso => t.impulso,
          };

    return Semantics(
      button: true,
      label: l.verPilarEnPlan(nombre),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => ref.read(seccionProvider.notifier).ir(Seccion.plan),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Nenufar(color: colorPilar(pilar), tamanio: 14),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: t.tinta,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '${(e.ejecucion(pilar) * 100).round()}%',
                  style: TextStyle(
                    fontFamily: fuenteTitular,
                    fontWeight: FontWeight.w600,
                    fontSize: 22,
                    height: 1,
                    letterSpacing: -0.8,
                    color: tinta,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                pilar == Pilar.impulso ? l.verboAportado : l.verboGastado,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: t.tinta.withValues(alpha: 0.66),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
//  NECESITA TU ATENCION
// ============================================================================

class _Atencion extends ConsumerStatefulWidget {
  const _Atencion(this.d);

  final DatosInicio d;

  @override
  ConsumerState<_Atencion> createState() => _EstadoAtencion();
}

class _EstadoAtencion extends ConsumerState<_Atencion> {
  bool _todas = false;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final alertas = widget.d.alertas;
    final visibles = _todas ? alertas : alertas.take(1).toList();

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: t.superficie,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (alertas.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Row(
                children: [
                  MarcaLeep(tamanio: 30, color: t.bueno, conBoca: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.todoEnOrden,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: t.tinta,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l.nadaPendiente,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: t.tinta.withValues(alpha: 0.64),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          for (final (i, a) in visibles.indexed) ...[
            if (i > 0) const DivisorLista(),
            _FilaAlerta(a, moneda: widget.d.moneda),
          ],
          if (alertas.length > 1)
            Container(
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: t.tinta.withValues(alpha: 0.07)),
                ),
              ),
              child: TextButton(
                onPressed: () => setState(() => _todas = !_todas),
                style: TextButton.styleFrom(
                  foregroundColor: t.bueno,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  textStyle: const TextStyle(
                    fontFamily: fuenteTexto,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(
                  _todas ? l.verMenos : l.verMas(alertas.length - 1),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilaAlerta extends ConsumerWidget {
  const _FilaAlerta(this.a, {required this.moneda});

  final AlertaInicio a;
  final String moneda;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final tapado = ref.watch(privacidadProvider);
    String p(double v) => plataQuiza(v, moneda: moneda, tapado: tapado);
    String cuando(int d) => d <= 0
        ? l.cuandoHoy
        : d == 1
            ? l.cuandoManana
            : l.cuandoEnDias(d);
    String chipDias(int d) => d <= 0 ? l.chipHoy : l.chipDias(d);
    void ir(Seccion s) => ref.read(seccionProvider.notifier).ir(s);

    final (icono, titulo, texto, chip, tono, accion) = switch (a.tipo) {
      TipoAlerta.tarjeta => (
          Icons.credit_card_rounded,
          l.alTarjetaTitulo(a.nombre),
          l.alTarjetaTexto(cuando(a.dias), p(a.monto)),
          chipDias(a.dias),
          a.dias <= 3 ? TonoChip.urge : TonoChip.neutro,
          () {
            ref.read(caraMiDineroProvider.notifier).ir(CaraMiDinero.tarjetas);
            ir(Seccion.miDinero);
          },
        ),
      TipoAlerta.excedido => (
          Icons.bar_chart_rounded,
          a.cantidad == 1
              ? l.alExcedidoUno(a.nombres.first)
              : l.alExcedidoVarios(a.cantidad),
          a.cantidad == 1
              ? l.alExcedidoTexto(p(a.monto))
              : l.alExcedidoTextoVarios(
                  p(a.monto), a.nombres.take(2).join(', ')),
          l.chipExcedido,
          TonoChip.malo,
          () => ir(Seccion.plan),
        ),
      TipoAlerta.revisar => (
          Icons.mail_outline_rounded,
          l.alRevisar(a.cantidad),
          l.alRevisarTexto,
          l.chipRevisar,
          TonoChip.urge,
          () => ir(Seccion.revision),
        ),
      TipoAlerta.suscripcion => (
          Icons.autorenew_rounded,
          l.alSuscripcion(a.nombre, cuando(a.dias)),
          l.alSuscripcionTexto(p(a.monto)),
          chipDias(a.dias),
          a.dias <= 1 ? TonoChip.urge : TonoChip.neutro,
          () => ir(Seccion.suscripciones),
        ),
      TipoAlerta.deseo => (
          Icons.sell_outlined,
          a.cantidad == 1 ? a.nombre : l.desNovedades(a.cantidad),
          a.cantidad == 1
              ? (a.pct >= 0.03
                  ? l.desBajoA((a.pct * 100).round(), p(a.monto))
                  : l.desLlegoObjetivo(p(a.monto)))
              : l.desNovedadesTexto,
          a.pct >= 0.03 ? l.desBajo((a.pct * 100).round()) : l.desObjetivoChip,
          TonoChip.neutro,
          () {
            ref.read(vistaPlanProvider.notifier).ir(VistaPlan.deseos);
            ir(Seccion.plan);
          },
        ),
      TipoAlerta.impulso => (
          Icons.trending_up_rounded,
          l.alImpulso(p(a.monto)),
          l.alImpulsoTexto,
          '${(a.pct * 100).round()}%',
          TonoChip.neutro,
          () => ir(Seccion.plan),
        ),
    };

    return FilaLista(
      icono: icono,
      titulo: titulo,
      texto: texto,
      alTocar: accion,
      chip: ChipEstado(chip, tono),
    );
  }
}

// ============================================================================
//  TU PROXIMO SALTO
// ============================================================================

class _ProximoSalto extends ConsumerWidget {
  const _ProximoSalto(this.d);

  final DatosInicio d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tapado = ref.watch(privacidadProvider);
    final m = d.metaPrincipal;
    void irMetas() => ref.read(seccionProvider.notifier).ir(Seccion.metas);

    if (m == null) {
      return Material(
        color: t.superficie,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: irMetas,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Nenufar(color: Tokens.pilarImpulso, tamanio: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.metaSinMetaTitulo,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: t.tinta,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l.metaSinMetaTexto,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: t.tinta.withValues(alpha: 0.66),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    size: 16, color: t.tinta.withValues(alpha: 0.36)),
              ],
            ),
          ),
        ),
      );
    }

    String p(double v) => plataQuiza(v,
        moneda: m.meta.moneda, tapado: tapado, conDecimales: false);

    return Material(
      color: t.superficie,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: irMetas,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      m.meta.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fuenteTitular,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: t.tinta,
                      ),
                    ),
                  ),
                  Text(
                    '${(m.porcentaje * 100).round()}%',
                    style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: t.impulso,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(radioPastilla),
                child: Container(
                  height: 8,
                  color: Tokens.pilarImpulso.withValues(alpha: 0.2),
                  child: CrecerX(
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: m.porcentaje,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Tokens.pilarImpulso,
                          borderRadius: BorderRadius.circular(radioPastilla),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                m.cumplida
                    ? l.metaCumplida
                    : '${l.metaDeObjetivo(p(m.ahorrado), p(m.meta.objetivo))}'
                        ' · ${l.metaFalta(p(m.falta))}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: t.tinta.withValues(alpha: 0.66),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
//  EXPLORA TU MES
// ============================================================================

/// «Insights», con cuantos hay por revisar. Va primero en «Explora tu mes».
class _FilaExploraInsights extends ConsumerWidget {
  const _FilaExploraInsights();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final d = ref.watch(insightsProvider).valueOrNull;
    final r = d == null ? null : insightsDe(context, d);
    final nuevos = r?.activos.where((i) => i.nuevo).length ?? 0;
    final total = r?.activos.length ?? 0;
    return Column(
      children: [
        FilaLista(
          icono: Icons.lightbulb_outline_rounded,
          titulo: l.secInsights,
          texto: total == 0
              ? l.insNingunoCorto
              : nuevos > 0
                  ? l.insNuevosCorto(nuevos)
                  : l.insTotalCorto(total),
          alTocar: () =>
              ref.read(seccionProvider.notifier).ir(Seccion.insights),
        ),
        const DivisorLista(),
      ],
    );
  }
}

class _Explora extends ConsumerWidget {
  const _Explora();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(context);
    final t = context.tokens;
    void ir(Seccion s) => ref.read(seccionProvider.notifier).ir(s);
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: t.superficie,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const _FilaExploraInsights(),
          FilaLista(
            icono: Icons.swap_horiz_rounded,
            titulo: l.exploraActividad,
            texto: l.exploraActividadSub,
            alTocar: () => ir(Seccion.actividad),
          ),
          const DivisorLista(),
          FilaLista(
            icono: Icons.pie_chart_outline_rounded,
            titulo: l.exploraPlan,
            texto: l.exploraPlanSub,
            alTocar: () {
              ref.read(vistaPlanProvider.notifier).ir(VistaPlan.mes);
              ir(Seccion.plan);
            },
          ),
          const DivisorLista(),
          FilaLista(
            icono: Icons.trending_up_rounded,
            titulo: l.exploraProyeccion,
            texto: l.exploraProyeccionSub,
            alTocar: () {
              ref.read(vistaPlanProvider.notifier).ir(VistaPlan.proyeccion);
              ir(Seccion.plan);
            },
          ),
          const DivisorLista(),
          FilaLista(
            icono: Icons.calendar_month_outlined,
            titulo: l.exploraCalendario,
            texto: l.exploraCalendarioSub,
            alTocar: () {
              ref.read(vistaPlanProvider.notifier).ir(VistaPlan.calendario);
              ir(Seccion.plan);
            },
          ),
        ],
      ),
    );
  }
}
