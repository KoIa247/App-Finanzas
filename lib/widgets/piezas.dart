import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/formato.dart';
import '../core/tema.dart';
import '../domain/equilibrio.dart';
import '../l10n/app_localizations.dart';
import '../providers.dart';
import 'nenufar.dart';

/// Las piezas de la interfaz del prototipo v44 que comparten Inicio, Plan y
/// las pantallas que vienen: la tarjeta verde, la cifra grande, el
/// encabezado de seccion, la fila de lista y la etiqueta de estado.

/// Los colores de la tarjeta verde. Sobre ella siempre va texto claro, en los
/// dos temas.
class HeroColores {
  static Color tinta(BuildContext c) => c.tokens.portadaTinta;
  static Color tenue(BuildContext c) =>
      c.tokens.portadaTinta.withValues(alpha: 0.72);
  static const kicker = Color(0xEB9ED6AE);
}

/// El fondo verde con sus dos nenufares. Lo comparten las tres variantes de
/// la tarjeta.
class FondoHero extends StatelessWidget {
  const FondoHero({super.key, required this.child, this.hojas = true});

  final Widget child;
  final bool hojas;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: LinearGradient(
          // Los 162 grados del prototipo.
          begin: const Alignment(-0.31, -0.95),
          end: const Alignment(0.31, 0.95),
          colors: [t.heroBrillo, t.portada, t.heroHondo],
          stops: const [0, 0.54, 1],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xBF0A2816),
            offset: Offset(0, 26),
            blurRadius: 46,
            spreadRadius: -28,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: Stack(
          children: [
            if (hojas) ...[
              // El grande enmarca la tarjeta y su hendidura apunta al monto.
              Positioned(
                right: -112,
                top: -118,
                child: Nenufar(
                  color: t.heroHoja,
                  tamanio: 290,
                  angulo: 146 * math.pi / 180,
                  hendidura: 1,
                  relieve: true,
                ),
              ),
              // El chico queda bajo el vidrio de «En bancos hoy».
              Positioned(
                left: -58,
                bottom: -34,
                child: Nenufar(
                  color: t.heroHoja,
                  tamanio: 168,
                  angulo: -52 * math.pi / 180,
                  hendidura: 1,
                  relieve: true,
                ),
              ),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// Parte "S/ 1,205.10" en simbolo, entero y centavos para dibujarlos a
/// distinto tamanio, como el prototipo.
({String simbolo, String entero, String centavos}) partirMonto(String s) {
  final m = RegExp(r'^([^\d]*)(\d[\d,]*)([.,]\d{2})?$').firstMatch(s);
  if (m == null) return (simbolo: '', entero: s, centavos: '');
  return (
    simbolo: m.group(1)!.trim(),
    entero: m.group(2)!,
    centavos: m.group(3) ?? '',
  );
}

/// La cifra grande de la tarjeta.
class CifraGrande extends StatelessWidget {
  const CifraGrande({
    super.key,
    required this.monto,
    required this.moneda,
    required this.tapado,
  });

  final double monto;
  final String moneda;
  final bool tapado;

  @override
  Widget build(BuildContext context) {
    final negativo = monto < 0;
    final p = partirMonto(plata(monto.abs(), moneda: moneda));
    final simbolo = '${negativo ? '−' : ''}${p.simbolo}';
    final entero = tapado ? '••••' : p.entero;
    final centavos = tapado ? '' : p.centavos;
    final ink = HeroColores.tinta(context);

    // El prototipo achica la cifra para que siempre entre en una linea.
    final largo =
        entero.length + 0.45 * simbolo.length + 0.48 * centavos.length;
    final px = math.min(64.0, 300 / (0.62 * largo)).floorToDouble();
    final pxSimbolo = (px * 0.27).roundToDouble();

    return Semantics(
      label: tapado ? '••••' : plata(monto, moneda: moneda),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: px * 0.12, right: 6),
              child: Text(
                simbolo,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w600,
                  fontSize: pxSimbolo,
                  height: 1,
                  color: ink.withValues(alpha: 0.7),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  entero,
                  style: TextStyle(
                    fontFamily: fuenteTitular,
                    fontWeight: FontWeight.w600,
                    fontSize: px,
                    height: 1,
                    letterSpacing: -0.055 * px,
                    color: ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (centavos.isNotEmpty)
                  Text(
                    centavos,
                    style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w600,
                      fontSize: (px * 0.44).roundToDouble(),
                      height: 1,
                      color: ink.withValues(alpha: 0.62),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class BotonOjoHero extends ConsumerWidget {
  const BotonOjoHero({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tapado = ref.watch(privacidadProvider);
    final l = L10n.of(context);
    final ink = HeroColores.tinta(context);
    return Tooltip(
      message: tapado ? l.ojoMostrar : l.ojoOcultar,
      child: Material(
        color: ink.withValues(alpha: 0.1),
        shape:
            CircleBorder(side: BorderSide(color: ink.withValues(alpha: 0.1))),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => ref.read(privacidadProvider.notifier).alternar(),
          child: SizedBox.square(
            dimension: 32,
            child: Icon(
              tapado
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 15,
              color: ink.withValues(alpha: tapado ? 0.9 : 0.75),
            ),
          ),
        ),
      ),
    );
  }
}

Color colorPilar(Pilar p) => switch (p) {
      Pilar.base => Tokens.pilarBase,
      Pilar.disfrute => Tokens.pilarDisfrute,
      Pilar.impulso => Tokens.pilarImpulso,
    };

String nombrePilar(L10n l, Pilar p) => switch (p) {
      Pilar.base => l.pilarBase,
      Pilar.disfrute => l.pilarDisfrute,
      Pilar.impulso => l.pilarImpulso,
    };

class DivisorLista extends StatelessWidget {
  const DivisorLista({super.key});

  @override
  Widget build(BuildContext context) => Container(
        height: 1,
        margin: const EdgeInsets.only(left: 60, right: 14),
        color: context.tokens.tinta.withValues(alpha: 0.07),
      );
}

enum TonoChip { neutro, urge, malo }

class ChipEstado extends StatelessWidget {
  const ChipEstado(this.texto, this.tono, {super.key});

  final String texto;
  final TonoChip tono;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (fondo, tinta) = switch (tono) {
      TonoChip.neutro => (
          t.tinta.withValues(alpha: 0.07),
          t.tinta.withValues(alpha: 0.72),
        ),
      TonoChip.urge => (const Color(0x33E08B5B), t.aviso),
      TonoChip.malo => (const Color(0x24C2566F), t.critico),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(radioPastilla),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: tinta,
        ),
      ),
    );
  }
}

/// Una fila de lista con icono redondo, titulo, texto y flecha: la de
/// «Necesita tu atencion» y la de «Explora tu mes».
class FilaLista extends StatelessWidget {
  const FilaLista({
    super.key,
    required this.icono,
    required this.titulo,
    required this.texto,
    required this.alTocar,
    this.chip,
  });

  final IconData icono;
  final String titulo;
  final String texto;
  final VoidCallback alTocar;
  final Widget? chip;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: alTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: t.tinta.withValues(alpha: 0.055),
                shape: BoxShape.circle,
              ),
              child: Icon(icono, size: 17, color: t.bueno),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                      color: t.tinta,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    texto,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                      color: t.tinta.withValues(alpha: 0.66),
                    ),
                  ),
                ],
              ),
            ),
            if (chip != null) ...[const SizedBox(width: 8), chip!],
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded,
                size: 16, color: t.tinta.withValues(alpha: 0.36)),
          ],
        ),
      ),
    );
  }
}

class EncabezadoSeccion extends StatelessWidget {
  const EncabezadoSeccion(this.titulo,
      {super.key, this.enlace, this.alTocar, this.insignia});

  final String titulo;
  final String? enlace;
  final VoidCallback? alTocar;
  final int? insignia;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 32, 2, 12),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    titulo,
                    style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      height: 1.2,
                      letterSpacing: -0.3,
                      color: t.tinta,
                    ),
                  ),
                ),
                if (insignia != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.marca,
                      borderRadius: BorderRadius.circular(radioPastilla),
                    ),
                    child: Text(
                      '$insignia',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: t.marcaTinta,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (enlace != null)
            InkWell(
              borderRadius: BorderRadius.circular(radioPastilla),
              onTap: alTocar,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                child: Row(
                  children: [
                    Text(
                      enlace!,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: t.bueno,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 16, color: t.bueno),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// El segmentado del prototipo: un riel claro con la opcion elegida en una
/// pastilla de superficie.
class Segmentado<T> extends StatelessWidget {
  const Segmentado({
    super.key,
    required this.valor,
    required this.opciones,
    required this.alCambiar,
    this.relleno = false,
  });

  final T valor;
  final Map<T, String> opciones;
  final ValueChanged<T> alCambiar;

  /// La opcion elegida en verde lleno, como las pestanias de Plan. Sin
  /// relleno va en una pastilla de superficie, como en Mi dinero.
  final bool relleno;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.superficie2,
        borderRadius: BorderRadius.circular(radioPastilla),
      ),
      child: Row(
        children: [
          for (final e in opciones.entries)
            Expanded(
              child: Semantics(
                selected: e.key == valor,
                button: true,
                child: GestureDetector(
                  onTap: () => alCambiar(e.key),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: e.key == valor
                          ? (relleno ? t.marca : t.superficie)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(radioPastilla),
                      boxShadow: e.key == valor && !relleno
                          ? [
                              BoxShadow(
                                color: t.tinta.withValues(alpha: 0.08),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      e.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fuenteTexto,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: e.key == valor
                            ? (relleno ? t.marcaTinta : t.tinta)
                            : t.tinta.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
