import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas_idioma.dart';
import '../../core/tema.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/animaciones.dart';
import '../../widgets/marca.dart';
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
  bool get conMes => this == Seccion.inicio || this == Seccion.actividad;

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

/// El cajon: lo que no vive en la barra, mas el tema y el idioma.
class _Cajon extends ConsumerWidget {
  const _Cajon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seccion = ref.watch(seccionProvider);
    final auth = ref.watch(autenticacionProvider);
    final idioma = ref.watch(idiomaProvider);
    final t = context.tokens;
    final l = L10n.of(context);

    return Drawer(
      backgroundColor: t.superficie,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.marca,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: MarcaLeep(tamanio: 24, color: t.marcaTinta),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Leep', style: context.texto.titleMedium),
                        Text(
                          auth.conectado ? auth.correo : l.syncConectar,
                          style: context.texto.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: t.borde),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  for (final s in Seccion.values.where((s) => !s.enBarra))
                    ListTile(
                      leading: Icon(s == seccion ? s.iconoActivo : s.icono),
                      title: Text(s.titulo(l)),
                      selected: s == seccion,
                      selectedColor: t.marca,
                      onTap: () {
                        ref.read(seccionProvider.notifier).ir(s);
                        Navigator.pop(context);
                      },
                    ),
                ],
              ),
            ),
            Divider(color: t.borde),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                      value: ThemeMode.light, icon: Icon(Icons.light_mode)),
                  ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto)),
                  ButtonSegment(
                      value: ThemeMode.dark, icon: Icon(Icons.dark_mode)),
                ],
                selected: {ref.watch(temaProvider)},
                showSelectedIcon: false,
                onSelectionChanged: (v) =>
                    ref.read(temaProvider.notifier).cambiar(v.first),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'es', label: Text('Español')),
                  ButtonSegment(value: 'en', label: Text('English')),
                ],
                selected: {idioma.languageCode},
                showSelectedIcon: false,
                onSelectionChanged: (v) =>
                    ref.read(idiomaProvider.notifier).cambiar(Locale(v.first)),
              ),
            ),
          ],
        ),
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
              AnimatedAlign(
                duration: const Duration(milliseconds: 280),
                curve: const Cubic(0.3, 0.7, 0.3, 1.15),
                alignment: esUsd ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 40,
                  decoration: BoxDecoration(
                    color: t.marca,
                    borderRadius: BorderRadius.circular(radioPastilla),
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

/// La rana como boton: se aplasta al tocarla y salta mientras sincroniza.
///
/// El prototipo le da `transform:scale(.88)` al pulsarla, con origen abajo,
/// que es lo que hace que se sienta una rana agachandose para saltar y no un
/// icono que parpadea.
class _RanaBoton extends StatefulWidget {
  const _RanaBoton({
    required this.tooltip,
    required this.alTocar,
    this.apagada = false,
  });

  final String tooltip;
  final Future<void> Function() alTocar;
  final bool apagada;

  @override
  State<_RanaBoton> createState() => _EstadoRanaBoton();
}

class _EstadoRanaBoton extends State<_RanaBoton> {
  bool _apretada = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _apretada = true),
          onTapCancel: () => setState(() => _apretada = false),
          onTapUp: (_) => setState(() => _apretada = false),
          onTap: widget.alTocar,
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
                child: Opacity(
                  opacity: widget.apagada ? 0.45 : 1,
                  child: MarcaLeep(tamanio: 27, color: t.bueno, conBoca: true),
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
      apagada: !conectado,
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
