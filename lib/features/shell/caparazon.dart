import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas_idioma.dart';
import '../../core/tema.dart';
import '../../domain/perfil.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/animaciones.dart';
import '../../widgets/marca.dart';
import '../ajustes/exportar_csv.dart';
import '../ajustes/pantalla_accesibilidad.dart';
import '../ajustes/pantalla_ajustes.dart';
import '../ajustes/pantalla_fuentes.dart';
import '../ajustes/pantalla_perfil.dart';
import '../categorias/pantalla_categorias.dart';
import '../inicio/pantalla_inicio.dart';
import '../insights/pantalla_insights.dart';
import '../metas/pantalla_metas.dart';
import '../mi_dinero/pantalla_mi_dinero.dart';
import '../movimientos/pantalla_movimientos.dart';
import '../onboarding/pantalla_onboarding.dart';
import '../plan/pantalla_plan.dart';
import '../revision/pantalla_revision.dart';
import '../suscripciones/pantalla_suscripciones.dart';
import 'registro_manual.dart';

/// Las secciones de la app.
///
/// Las cinco primeras son la barra de abajo del prototipo v44: Inicio,
/// Actividad, Plan, Metas y Mi dinero. El resto son pantallas a las que se
/// entra desde donde nacen (Revisar desde su aviso en Inicio) o desde el cajon.
enum Seccion {
  inicio(Icons.home_outlined, Icons.home_rounded),
  actividad(Icons.swap_horiz_rounded, Icons.swap_horiz_rounded),
  plan(Icons.pie_chart_outline_rounded, Icons.pie_chart_rounded),
  metas(Icons.flag_outlined, Icons.flag_rounded),
  miDinero(Icons.account_balance_wallet_outlined,
      Icons.account_balance_wallet_rounded),
  revision(Icons.rule_outlined, Icons.rule),
  insights(Icons.lightbulb_outline_rounded, Icons.lightbulb_rounded),
  categorias(Icons.label_outline, Icons.label),
  suscripciones(Icons.autorenew_outlined, Icons.autorenew),
  perfil(Icons.person_outline, Icons.person),
  fuentes(Icons.cloud_outlined, Icons.cloud),
  accesibilidad(Icons.accessibility_new_outlined, Icons.accessibility_new),
  ajustes(Icons.settings_outlined, Icons.settings);

  const Seccion(this.icono, this.iconoActivo);

  final IconData icono;
  final IconData iconoActivo;

  String titulo(L10n l) => switch (this) {
        Seccion.inicio => l.navInicio,
        Seccion.actividad => l.navActividad,
        Seccion.plan => l.navPlan,
        Seccion.metas => l.navMetas,
        Seccion.miDinero => l.navMiDinero,
        Seccion.revision => l.secRevisar,
        Seccion.insights => l.secInsights,
        Seccion.categorias => l.secCategorias,
        Seccion.suscripciones => l.secSuscripciones,
        Seccion.perfil => l.secPerfil,
        Seccion.fuentes => l.secFuentes,
        Seccion.accesibilidad => l.secAccesibilidad,
        Seccion.ajustes => l.secAjustes,
      };

  Widget get pantalla => switch (this) {
        Seccion.inicio => const PantallaInicio(),
        Seccion.actividad => const PantallaMovimientos(),
        Seccion.plan => const PantallaPlan(),
        Seccion.metas => const PantallaMetas(),
        Seccion.miDinero => const PantallaMiDinero(),
        Seccion.revision => const PantallaRevision(),
        Seccion.insights => const PantallaInsights(),
        Seccion.categorias => const PantallaCategorias(),
        Seccion.suscripciones => const PantallaSuscripciones(),
        Seccion.perfil => const PantallaPerfil(),
        Seccion.fuentes => const PantallaFuentes(),
        Seccion.accesibilidad => const PantallaAccesibilidad(),
        Seccion.ajustes => const PantallaAjustes(),
      };

  bool get enBarra => index < 5;

  /// Las que dependen del mes elegido llevan el selector en la barra de
  /// arriba. Metas y Mi dinero no: miran todo, no un mes. Plan lleva el suyo
  /// junto al titulo, partido en mes y anio, como en el prototipo.
  bool get conMes => this == Seccion.inicio;

  /// Inicio saluda en vez de titularse y Plan arma su propio encabezado.
  bool get conTitulo =>
      enBarra && this != Seccion.inicio && this != Seccion.plan;
}

const List<Seccion> _barra = [
  Seccion.inicio,
  Seccion.actividad,
  Seccion.plan,
  Seccion.metas,
  Seccion.miDinero,
];

final seccionProvider =
    NotifierProvider<SeccionNotifier, Seccion>(SeccionNotifier.new);

class SeccionNotifier extends Notifier<Seccion> {
  @override
  Seccion build() => Seccion.inicio;

  void ir(Seccion s) => state = s;
}

class Caparazon extends ConsumerStatefulWidget {
  const Caparazon({super.key});

  @override
  ConsumerState<Caparazon> createState() => _EstadoCaparazon();
}

class _EstadoCaparazon extends ConsumerState<Caparazon> {
  /// Se salta el onboarding dentro de esta sesion sin esperar a que la
  /// config vuelva de la base: si no, al terminarlo la pantalla parpadea.
  bool _saltado = false;

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(configProvider).valueOrNull;

    // Mientras no se sepa, no se muestra nada: ensenar la app y taparla un
    // instante despues con el onboarding se ve peor que esperar.
    if (config == null) {
      return const Scaffold(body: Center(child: RanaCargando(tamanio: 30)));
    }
    if (!_saltado && (config[claveOnboarding] ?? '').isEmpty) {
      return PantallaOnboarding(
        alTerminar: () => setState(() => _saltado = true),
      );
    }
    return const _Caparazon();
  }
}

class _Caparazon extends ConsumerWidget {
  const _Caparazon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seccion = ref.watch(seccionProvider);
    final esAncho = MediaQuery.sizeOf(context).width >= 900;
    final t = context.tokens;
    final l = L10n.of(context);

    return PopScope(
      // El boton de atras del telefono vuelve a Inicio antes de cerrar la app.
      canPop: seccion == Seccion.inicio,
      onPopInvokedWithResult: (hecho, _) {
        if (!hecho) ref.read(seccionProvider.notifier).ir(Seccion.inicio);
      },
      child: Scaffold(
        drawer: esAncho ? null : const _Cajon(),
        body: SafeArea(
          bottom: false,
          child: Row(
            children: [
              if (esAncho) const _Riel(),
              Expanded(
                child: Column(
                  children: [
                    _BarraSuperior(seccion),
                    if (seccion.conTitulo || !seccion.enBarra)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 6, 24, 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            seccion.titulo(l),
                            style: TextStyle(
                              fontFamily: fuenteTitular,
                              fontWeight: FontWeight.w600,
                              fontSize: 25,
                              height: 1.15,
                              letterSpacing: -0.6,
                              color: t.tinta,
                            ),
                          ),
                        ),
                      ),
                    Expanded(child: seccion.pantalla),
                  ],
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: seccion.enBarra
            ? FloatingActionButton(
                tooltip: l.registrarMovimiento,
                onPressed: () => abrirRegistroManual(context, ref),
                backgroundColor: t.marca,
                foregroundColor: t.marcaTinta,
                elevation: 3,
                shape: const CircleBorder(),
                child: const Icon(Icons.add_rounded, size: 30),
              )
            : null,
        // Las secciones que no estan en la barra son pantallas a las que se
        // entra, no pestanias: llevan flecha de volver y no barra.
        bottomNavigationBar: esAncho || !seccion.enBarra
            ? null
            : NavigationBar(
                selectedIndex: _barra.indexOf(seccion),
                onDestinationSelected: (i) =>
                    ref.read(seccionProvider.notifier).ir(_barra[i]),
                indicatorShape: const CircleBorder(),
                destinations: [
                  for (final s in _barra)
                    NavigationDestination(
                      icon: Icon(s.icono),
                      selectedIcon: Icon(s.iconoActivo, color: t.bueno),
                      label: s.titulo(l),
                    ),
                ],
              ),
      ),
    );
  }
}

/// La barra de arriba del prototipo: el menu, el libro, la rana al centro y
/// el mes. Fuera de la barra de abajo, el menu se vuelve flecha de volver.
class _BarraSuperior extends StatelessWidget {
  const _BarraSuperior(this.seccion);

  final Seccion seccion;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                if (seccion.enBarra)
                  const _BotonMenu()
                else
                  const _BotonVolver(),
                const SizedBox(width: 10),
                const _SelectorMoneda(),
                const Spacer(),
                if (seccion.conMes) const _SelectorPeriodo(),
                if (seccion == Seccion.plan) const _BotonDeseos(),
              ],
            ),
          ),
          const _BotonSync(),
        ],
      ),
    );
  }
}

class _BotonRedondo extends StatelessWidget {
  const _BotonRedondo({
    required this.icono,
    required this.tooltip,
    required this.alTocar,
  });

  final IconData icono;
  final String tooltip;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: t.superficie2,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: alTocar,
          child: SizedBox.square(
            dimension: 44,
            child: Icon(icono, size: 20, color: t.tinta),
          ),
        ),
      ),
    );
  }
}

class _BotonMenu extends StatelessWidget {
  const _BotonMenu();

  @override
  Widget build(BuildContext context) {
    // En pantallas anchas no hay cajon: el riel ya muestra todo.
    if (MediaQuery.sizeOf(context).width >= 900) return const SizedBox.shrink();
    return _BotonRedondo(
      icono: Icons.tune_rounded,
      tooltip: L10n.of(context).abrirMenu,
      alTocar: () => Scaffold.of(context).openDrawer(),
    );
  }
}

class _BotonVolver extends ConsumerWidget {
  const _BotonVolver();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _BotonRedondo(
      icono: Icons.arrow_back_rounded,
      tooltip: L10n.of(context).volver,
      alTocar: () => ref.read(seccionProvider.notifier).ir(Seccion.inicio),
    );
  }
}

class _Riel extends ConsumerWidget {
  const _Riel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seccion = ref.watch(seccionProvider);
    final t = context.tokens;
    final l = L10n.of(context);
    return NavigationRail(
      backgroundColor: t.superficie,
      selectedIndex: Seccion.values.indexOf(seccion),
      onDestinationSelected: (i) =>
          ref.read(seccionProvider.notifier).ir(Seccion.values[i]),
      labelType: NavigationRailLabelType.all,
      destinations: [
        for (final s in Seccion.values)
          NavigationRailDestination(
            icon: Icon(s.icono),
            selectedIcon: Icon(s.iconoActivo),
            label: Text(s.titulo(l)),
          ),
      ],
    );
  }
}

/// El cajon de Ajustes, como el del v44: el perfil arriba, apariencia e
/// idioma, el correo, las demas pantallas, las monedas y el onboarding.
///
/// Del v44 no estan las notificaciones ni la descarga de movimientos: la app
/// todavia no avisa nada fuera del Resumen ni sabe escribir archivos, y un
/// interruptor que no cambia nada es peor que no tenerlo.
class _Cajon extends ConsumerWidget {
  const _Cajon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(autenticacionProvider);
    final sesion = ref.watch(sesionProvider).valueOrNull ?? false;
    final conectado = sesion && auth.correo.isNotEmpty;
    final config = ref.watch(configProvider).valueOrNull ?? const {};
    final idioma = ref.watch(idiomaProvider);
    final tema = ref.watch(temaProvider);
    final moneda = ref.watch(monedaProvider);
    final tc = ref.watch(ultimoTipoCambioProvider).valueOrNull;
    final t = context.tokens;
    final l = L10n.of(context);
    final tenue = t.tinta.withValues(alpha: 0.64);

    void ir(Seccion s) {
      Navigator.pop(context);
      ref.read(seccionProvider.notifier).ir(s);
    }

    final nombrePerfil = (config[ClavesPerfil.nombre] ?? '').trim();
    final nombre = nombrePerfil.isNotEmpty
        ? nombrePerfil
        : (conectado && auth.nombre.isNotEmpty ? auth.nombre : l.perSinNombre);

    final oscuroAhora =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final temaNota = switch (tema) {
      ThemeMode.system => l.cajTemaAuto(oscuroAhora ? l.cajOscuro : l.cajClaro),
      ThemeMode.light => l.cajTemaFijo(l.cajClaro),
      ThemeMode.dark => l.cajTemaFijo(l.cajOscuro),
    };

    Widget titulo(String s) => Text(
          s,
          style: TextStyle(
            fontFamily: fuenteTitular,
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: t.tinta,
          ),
        );

    final filas = [
      (Seccion.revision, l.cajSubRevision),
      (Seccion.insights, l.cajSubInsights),
      (Seccion.categorias, l.cajSubCategorias),
      (Seccion.suscripciones, l.cajSubSuscripciones),
      (Seccion.ajustes, l.cajSubAjustes),
      (Seccion.fuentes, l.cajSubFuentes),
      (Seccion.accesibilidad, l.cajSubAccesibilidad),
    ];

    return Drawer(
      width: 332,
      backgroundColor: t.plano,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.marca,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: MarcaLeep(tamanio: 28, color: t.marcaTinta),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LEEP',
                          style: TextStyle(
                            fontFamily: fuenteTitular,
                            fontWeight: FontWeight.w800,
                            fontSize: 24,
                            height: 0.9,
                            letterSpacing: 0.24,
                            color: t.marca,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          l.cajLema,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: t.tinta.withValues(alpha: 0.66),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l.cajCerrar,
                    onPressed: () => Navigator.pop(context),
                    style: IconButton.styleFrom(
                      backgroundColor: t.superficie2,
                      fixedSize: const Size(36, 36),
                    ),
                    icon: Icon(Icons.close_rounded, size: 18, color: t.tinta),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 26),
                children: [
                  // El perfil, en verde como la portada de Inicio.
                  Material(
                    color: t.portada,
                    borderRadius: BorderRadius.circular(32),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(32),
                      onTap: () => ir(Seccion.perfil),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              alignment: Alignment.center,
                              clipBehavior: Clip.antiAlias,
                              decoration: const BoxDecoration(
                                color: Color(0xFF86C79A),
                                shape: BoxShape.circle,
                              ),
                              child: conectado && auth.fotoUrl != null
                                  ? Image.network(
                                      auth.fotoUrl!,
                                      fit: BoxFit.cover,
                                      width: 44,
                                      height: 44,
                                    )
                                  : Text(
                                      nombre.characters.first.toUpperCase(),
                                      style: const TextStyle(
                                        fontFamily: fuenteTitular,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 19,
                                        color: Color(0xFF1B2A19),
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nombre,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: fuenteTitular,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                      color: t.portadaTinta,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${l.secPerfil} · '
                                    '${l.perLlenos(perfilLlenos(config), ClavesPerfil.contadas.length)}',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color:
                                          t.portadaTinta.withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded,
                                color: t.portadaTinta),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _TarjetaCajon(
                    children: [
                      titulo(l.cajApariencia),
                      const SizedBox(height: 14),
                      _Pastillas<ThemeMode>(
                        valor: tema,
                        opciones: [
                          (ThemeMode.light, l.cajClaroT),
                          (ThemeMode.system, l.cajAuto),
                          (ThemeMode.dark, l.cajOscuroT),
                        ],
                        alElegir: (v) =>
                            ref.read(temaProvider.notifier).cambiar(v),
                      ),
                      const SizedBox(height: 12),
                      Text(temaNota,
                          style: TextStyle(
                              fontSize: 11.5, height: 1.55, color: tenue)),
                      const SizedBox(height: 20),
                      titulo(l.cajIdioma),
                      const SizedBox(height: 14),
                      _Pastillas<String>(
                        valor: idioma.languageCode,
                        opciones: const [
                          ('es', 'Español'),
                          ('en', 'English'),
                        ],
                        alElegir: (v) => ref
                            .read(idiomaProvider.notifier)
                            .cambiar(Locale(v)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _TarjetaCajon(
                    alTocar: () => ir(Seccion.ajustes),
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: conectado
                                  ? const Color(0x4D86C79A)
                                  : t.tinta.withValues(alpha: 0.07),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.mail_outline_rounded,
                                size: 19, color: t.tinta),
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.cajCorreo,
                                  style: TextStyle(
                                    fontFamily: fuenteTitular,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.5,
                                    color: t.tinta,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  conectado ? auth.correo : l.syncConectar,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      TextStyle(fontSize: 11.5, color: tenue),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: conectado
                                  ? const Color(0xFF86C79A)
                                  : t.tinta.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        decoration: BoxDecoration(
                          color: t.tinta.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          l.cajCorreoNota,
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.6,
                            color: t.tinta.withValues(alpha: 0.66),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _TarjetaCajon(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                    children: [
                      for (final (s, sub) in filas)
                        _FilaCajon(
                          titulo: s.titulo(l),
                          sub: sub,
                          alTocar: () => ir(s),
                        ),
                      Builder(
                        builder: (fila) => _FilaCajon(
                          titulo: l.expTitulo,
                          sub: l.expSub,
                          icono: Icons.ios_share_rounded,
                          alTocar: () => exportarMovimientos(fila, ref),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _TarjetaCajon(
                    children: [
                      titulo(l.cajMonedas),
                      const SizedBox(height: 6),
                      Text(
                        l.cajMonedasNota,
                        style:
                            TextStyle(fontSize: 12, height: 1.6, color: tenue),
                      ),
                      const SizedBox(height: 15),
                      _Pastillas<String>(
                        valor: moneda,
                        opciones: [
                          ('PEN', l.cajSoles),
                          ('USD', l.cajDolares),
                        ],
                        alElegir: (v) =>
                            ref.read(monedaProvider.notifier).cambiar(v),
                      ),
                      const SizedBox(height: 6),
                      _FilaCajon(
                        titulo: l.cajCambioHoy,
                        sub: tc == null
                            ? l.fueSinConsultar
                            : '${tc.fuente} · ${fechaCortaL(context, tc.fecha)}',
                        valor: tc?.tc.toStringAsFixed(3),
                        alTocar: () => ir(Seccion.fuentes),
                        sinMargen: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (ctx) => PantallaOnboarding(
                          alTerminar: () => Navigator.of(ctx).pop(),
                        ),
                      ));
                    },
                    child: Text(l.cajVerOnboarding),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaCajon extends StatelessWidget {
  const _TarjetaCajon({
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(22, 20, 22, 20),
    this.alTocar,
  });

  final List<Widget> children;
  final EdgeInsets padding;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final contenido = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    return Material(
      color: context.tokens.superficie,
      borderRadius: BorderRadius.circular(28),
      child: alTocar == null
          ? contenido
          : InkWell(
              borderRadius: BorderRadius.circular(28),
              onTap: alTocar,
              child: contenido,
            ),
    );
  }
}

class _FilaCajon extends StatelessWidget {
  const _FilaCajon({
    required this.titulo,
    required this.sub,
    required this.alTocar,
    this.valor,
    this.sinMargen = false,
    this.icono = Icons.chevron_right_rounded,
  });

  final String titulo;
  final String sub;
  final String? valor;
  final VoidCallback alTocar;
  final bool sinMargen;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: alTocar,
      child: Padding(
        padding:
            EdgeInsets.symmetric(horizontal: sinMargen ? 0 : 12, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: t.tinta,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: TextStyle(
                      fontSize: 12,
                      color: t.tinta.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ),
            if (valor != null) ...[
              Text(
                valor!,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: t.tinta,
                ),
              ),
              const SizedBox(width: 4),
            ],
            Icon(icono, size: 20, color: t.tinta.withValues(alpha: 0.4)),
          ],
        ),
      ),
    );
  }
}

/// Las opciones en una pastilla, como los segmentados del v44.
class _Pastillas<T> extends StatelessWidget {
  const _Pastillas({
    required this.valor,
    required this.opciones,
    required this.alElegir,
  });

  final T valor;
  final List<(T, String)> opciones;
  final ValueChanged<T> alElegir;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: t.superficie2,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          for (final (v, etiqueta) in opciones)
            Expanded(
              child: Semantics(
                button: true,
                selected: v == valor,
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => alElegir(v),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: v == valor ? t.marca : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      etiqueta,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: v == valor
                            ? t.marcaTinta
                            : t.tinta.withValues(alpha: 0.72),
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

/// El cambio de libro: S/ | $ con la pastilla que se desliza, como en el
/// prototipo.
///
/// No es un filtro con dos estados escondidos detras de un toque: las dos
/// monedas se ven siempre, porque cada una es una contabilidad entera y hay
/// que saber en cual estas parado sin tener que adivinar.
class _SelectorMoneda extends ConsumerWidget {
  const _SelectorMoneda();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moneda = ref.watch(monedaProvider);
    final t = context.tokens;
    final l = L10n.of(context);
    final esUsd = moneda == 'USD';

    Widget gajo(String etiqueta, bool activo) => SizedBox(
          width: 40,
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontFamily: fuenteTexto,
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
                color: activo ? t.marcaTinta : t.tinta.withValues(alpha: 0.6),
              ),
              child: Text(etiqueta),
            ),
          ),
        );

    return Semantics(
      button: true,
      toggled: esUsd,
      label: esUsd ? l.libroDolares : l.libroSoles,
      child: GestureDetector(
        onTap: () => ref.read(monedaProvider.notifier).alternar(),
        child: Container(
          height: 44,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: t.superficie2,
            borderRadius: BorderRadius.circular(radioPastilla),
          ),
          child: Stack(
            children: [
              // Positioned.fill: sin el, el Align mide lo mismo que la
              // pastilla y no tiene por donde deslizarse.
              Positioned.fill(
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 280),
                  curve: const Cubic(0.3, 0.7, 0.3, 1.15),
                  alignment:
                      esUsd ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 40,
                    decoration: BoxDecoration(
                      color: t.marca,
                      borderRadius: BorderRadius.circular(radioPastilla),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [gajo('S/', !esUsd), gajo(r'$', esUsd)],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «Deseos» en la barra de Plan: cuantos productos hay y un punto verde si
/// algun precio bajo y todavia no lo viste.
class _BotonDeseos extends ConsumerWidget {
  const _BotonDeseos();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(deseosProvider).valueOrNull;
    final t = context.tokens;
    final l = L10n.of(context);
    final n = d?.activos.length ?? 0;
    final novedad = (d?.novedades.isNotEmpty ?? false);
    return Material(
      color: t.superficie2,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => ref.read(vistaPlanProvider.notifier).ir(VistaPlan.deseos),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 18, color: t.tinta),
                  if (novedad)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4F9A68),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 6),
              Text(
                l.desDeseos,
                style: TextStyle(
                  fontFamily: fuenteTexto,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                  color: t.tinta,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                decoration: BoxDecoration(
                  color: t.tinta.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(radioPastilla),
                ),
                child: Text(
                  '$n',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: t.tinta.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// El mes, en una pastilla con borde. Casi todo depende de el.
class _SelectorPeriodo extends ConsumerWidget {
  const _SelectorPeriodo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodo = ref.watch(periodoProvider);
    final periodos = ref.watch(periodosProvider).valueOrNull ?? [periodo];
    final t = context.tokens;

    return PopupMenuButton<String>(
      tooltip: L10n.of(context).cambiarMes,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      color: t.superficie,
      onSelected: (p) => ref.read(periodoProvider.notifier).cambiar(p),
      itemBuilder: (_) => [
        for (final p in periodos)
          PopupMenuItem(
            value: p,
            child: Text(
              periodoCortoL(context, p),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
                color: p == periodo ? t.bueno : t.tinta,
              ),
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          border: Border.all(color: t.tinta.withValues(alpha: 0.16)),
          borderRadius: BorderRadius.circular(radioPastilla),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              periodoCortoL(context, periodo),
              style: TextStyle(
                fontFamily: fuenteTexto,
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: t.tinta,
              ),
            ),
            const SizedBox(width: 5),
            Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: t.tinta),
          ],
        ),
      ),
    );
  }
}

/// La rana como boton: se agacha al tocarla y da un salto al soltarla.
///
/// Es el `ranaSalto` del prototipo: se aplasta contra el suelo, sube 17 px
/// estirada y un poco girada, cae aplastada y rebota. Mientras sincroniza,
/// [_BotonSync] la cambia por [RanaCargando], que salta sin parar.
class _RanaBoton extends StatefulWidget {
  const _RanaBoton({required this.tooltip, required this.alTocar});

  final String tooltip;
  final Future<void> Function() alTocar;

  @override
  State<_RanaBoton> createState() => _EstadoRanaBoton();
}

class _EstadoRanaBoton extends State<_RanaBoton>
    with SingleTickerProviderStateMixin {
  bool _apretada = false;
  late final AnimationController _salto = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 780),
  );

  @override
  void dispose() {
    _salto.dispose();
    super.dispose();
  }

  /// Los cuadros del `ranaSalto` del prototipo, con su curva en cada tramo.
  static const _cuadros = <(double, double, double, double, double)>[
    // (momento, y, escala x, escala y, giro)
    (0, 0, 1, 1, 0),
    (0.12, 0, 1.14, 0.84, 0),
    (0.46, -17, 0.93, 1.09, -0.087),
    (0.76, 0, 1.1, 0.88, 0),
    (0.88, 0, 0.97, 1.03, 0),
    (1, 0, 1, 1, 0),
  ];
  static const _curva = Cubic(0.3, 0.7, 0.4, 1);

  (double, double, double, double) _paso(double v) {
    for (var i = 1; i < _cuadros.length; i++) {
      final b = _cuadros[i];
      if (v > b.$1 && i < _cuadros.length - 1) continue;
      final a = _cuadros[i - 1];
      final k = _curva.transform(((v - a.$1) / (b.$1 - a.$1)).clamp(0.0, 1.0));
      double mezcla(double x, double y) => x + (y - x) * k;
      return (
        mezcla(a.$2, b.$2),
        mezcla(a.$3, b.$3),
        mezcla(a.$4, b.$4),
        mezcla(a.$5, b.$5),
      );
    }
    return (0, 1, 1, 0);
  }

  void _tocar() {
    if (!MediaQuery.disableAnimationsOf(context)) _salto.forward(from: 0);
    widget.alTocar();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final rana = MarcaLeep(tamanio: 27, color: t.bueno, conBoca: true);
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _apretada = true),
          onTapCancel: () => setState(() => _apretada = false),
          onTapUp: (_) => setState(() => _apretada = false),
          onTap: _tocar,
          behavior: HitTestBehavior.opaque,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: AnimatedScale(
                scale: _apretada ? 0.88 : 1,
                duration: const Duration(milliseconds: 150),
                curve: curvaLeep,
                alignment: Alignment.bottomCenter,
                child: AnimatedBuilder(
                  animation: _salto,
                  child: rana,
                  builder: (context, child) {
                    final (y, sx, sy, giro) = _paso(_salto.value);
                    return Transform.translate(
                      offset: Offset(0, y),
                      child: Transform.rotate(
                        angle: giro,
                        alignment: Alignment.bottomCenter,
                        child: Transform.scale(
                          scaleX: sx,
                          scaleY: sy,
                          alignment: Alignment.bottomCenter,
                          child: child,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BotonSync extends ConsumerWidget {
  const _BotonSync();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(syncProvider);
    final conectado = ref.watch(sesionProvider).valueOrNull ?? false;
    final l = L10n.of(context);

    // La rana es el boton de sincronizar, no un adorno: en el prototipo se
    // toca para volver a leer el correo y salta mientras lo hace.
    if (estado is SyncCorriendo) {
      return const RanaCargando(tamanio: 24);
    }

    return _RanaBoton(
      tooltip: conectado ? l.syncLeer : l.syncConectar,
      alTocar: () async {
        if (!conectado) {
          ref.read(seccionProvider.notifier).ir(Seccion.ajustes);
          return;
        }
        await ref.read(syncProvider.notifier).sincronizar();
        if (!context.mounted) return;
        final r = ref.read(syncProvider);
        final mensaje = switch (r) {
          SyncListo(:final resultado) => resultado.registrados > 0
              ? l.syncNuevos(resultado.registrados)
              : l.syncNada,
          SyncFallo(:final mensaje) => mensaje,
          _ => '',
        };
        if (mensaje.isEmpty) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(mensaje),
            action: r is SyncListo
                ? SnackBarAction(
                    label: l.syncDetalle,
                    onPressed: () => _verDetalle(context, r.resultado.resumen),
                  )
                : null,
          ),
        );
      },
    );
  }

  void _verDetalle(BuildContext context, String texto) {
    final l = L10n.of(context);
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.syncUltima),
        content: Text(texto),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.cerrar),
          ),
        ],
      ),
    );
  }
}
