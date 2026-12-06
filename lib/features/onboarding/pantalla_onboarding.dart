import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas.dart';
import '../../core/tema.dart';
import '../../domain/equilibrio.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/marca.dart';

/// La clave de `config` que recuerda que ya pasaste por aqui.
const String claveOnboarding = 'onboarding_hecho';

/// La primera vez que se abre la app, como el asistente del v44: una
/// bienvenida y tres pasos con su barra de avance.
///
/// Ningun paso es obligatorio: se puede seguir sin conectar nada y registrar
/// todo a mano. Es a proposito, porque conectar el correo es la parte que mas
/// desconfianza da y obligar a hacerlo de entrada es la mejor forma de que
/// alguien desinstale la app antes de verla.
///
/// Del v44 no estan el espacio de demostracion, la fecha de inicio ni el
/// alta de cuentas: la app no tiene demo, cuenta desde el primer correo que
/// lee, y las cuentas se agregan en Mi dinero cuando hacen falta.
class PantallaOnboarding extends ConsumerStatefulWidget {
  const PantallaOnboarding({super.key, required this.alTerminar});

  final VoidCallback alTerminar;

  @override
  ConsumerState<PantallaOnboarding> createState() => _Estado();
}

class _Estado extends ConsumerState<PantallaOnboarding> {
  static const _pasos = 3;

  /// 0 es la bienvenida; 1 a 3, los pasos.
  int _paso = 0;
  bool _armando = false;
  int? _lineasArmadas;
  final _ingreso = TextEditingController();

  @override
  void dispose() {
    _ingreso.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;

    final cuerpo = switch (_paso) {
      0 => _bienvenida(context),
      1 => _monedas(context),
      2 => _correo(context),
      _ => _plan(context),
    };

    return Scaffold(
      backgroundColor: t.plano,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.marca,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: MarcaLeep(tamanio: 30, color: t.marcaTinta),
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
                            fontSize: 26,
                            height: 0.9,
                            letterSpacing: 0.26,
                            color: t.marca,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l.onbLema,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: t.tinta.withValues(alpha: 0.66),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_paso > 0)
                    Text(
                      l.onbPaso(_paso, _pasos),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: t.tinta.withValues(alpha: 0.66),
                      ),
                    ),
                ],
              ),
            ),
            if (_paso > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                child: Row(
                  children: [
                    for (var i = 1; i <= _pasos; i++) ...[
                      if (i > 1) const SizedBox(width: 5),
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          height: 4,
                          decoration: BoxDecoration(
                            color: i <= _paso
                                ? t.marca
                                : t.tinta.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
                children: [cuerpo],
              ),
            ),
            if (_paso > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 6, 24, 18),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: l.onbAtras,
                      onPressed: () => setState(() => _paso--),
                      style: IconButton.styleFrom(
                        backgroundColor: t.superficie2,
                        fixedSize: const Size(52, 52),
                      ),
                      icon: Icon(Icons.arrow_back_rounded, color: t.tinta),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: _seguir,
                          child: Text(
                            _paso == _pasos ? l.onbEntrar : l.onbSeguir,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _bienvenida(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.onbTitulo,
          style: TextStyle(
            fontFamily: fuenteTitular,
            fontWeight: FontWeight.w700,
            fontSize: 31,
            height: 1.1,
            letterSpacing: -0.6,
            color: t.tinta,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l.onbIntro,
          style: TextStyle(
            fontSize: 14,
            height: 1.65,
            color: t.tinta.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 24),
        // La tarjeta verde con los anillos, como la portada de Inicio.
        Material(
          color: t.portada,
          borderRadius: BorderRadius.circular(30),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => setState(() => _paso = 1),
            child: Stack(
              children: [
                Positioned(
                  right: -42,
                  top: -42,
                  child: _Anillo(156, t.portadaTinta.withValues(alpha: 0.12)),
                ),
                Positioned(
                  right: -14,
                  top: -14,
                  child: _Anillo(100, t.portadaTinta.withValues(alpha: 0.15)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.onbMisFinanzas.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.3,
                          color: t.portadaTinta.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l.onbEmpezar,
                        style: TextStyle(
                          fontFamily: fuenteTitular,
                          fontWeight: FontWeight.w700,
                          fontSize: 21,
                          color: t.portadaTinta,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l.onbEmpezarSub,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.55,
                          color: t.portadaTinta.withValues(alpha: 0.78),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            l.onbComenzar,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: t.portadaTinta,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(Icons.arrow_forward_rounded,
                              size: 17, color: t.portadaTinta),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        _Nota(l.onbPrivacidad, icono: Icons.lock_outline_rounded, suave: true),
      ],
    );
  }

  Widget _monedas(BuildContext context) {
    final l = L10n.of(context);
    final idioma = ref.watch(idiomaProvider);
    final moneda = ref.watch(monedaProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Titulo(l.onbMonedasTitulo, l.onbMonedasSub),
        _Rotulo(l.cajIdioma),
        _Pastillas<String>(
          valor: idioma.languageCode,
          opciones: const [('es', 'Español'), ('en', 'English')],
          alElegir: (v) => ref.read(idiomaProvider.notifier).cambiar(Locale(v)),
        ),
        _Rotulo(l.onbMonedaLibro),
        _Pastillas<String>(
          valor: moneda,
          opciones: [
            ('PEN', 'S/ · ${l.cajSoles}'),
            ('USD', r'$ · ' + l.cajDolares)
          ],
          alElegir: (v) => ref.read(monedaProvider.notifier).cambiar(v),
        ),
        const SizedBox(height: 14),
        _Nota(l.onbMonedasNota),
      ],
    );
  }

  Widget _correo(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final sesion = ref.watch(sesionProvider).valueOrNull ?? false;
    final correo = ref.watch(autenticacionProvider).correo;
    final conectado = sesion && correo.isNotEmpty;

    Widget fuente(String nombre, String detalle, String estado, bool ok) =>
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      nombre,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: t.tinta,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: ok
                          ? const Color(0x4D86C79A)
                          : t.tinta.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      estado.toUpperCase(),
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: ok ? t.marca : t.tinta.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                detalle,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: t.tinta.withValues(alpha: 0.66),
                ),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Titulo(l.onbCorreoTitulo, l.onbCorreoSub),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: t.superficie,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              fuente(
                l.onbFuenteCorreo,
                conectado ? correo : l.onbFuenteCorreoSub,
                conectado ? l.fueConectado : l.fueSinConectar,
                conectado,
              ),
              if (!conectado)
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  child: FilledButton.icon(
                    onPressed: _conectar,
                    icon: const Icon(Icons.mail_outline_rounded, size: 18),
                    label: Text(l.onbConGoogle),
                  ),
                ),
              Container(
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: t.tinta.withValues(alpha: 0.07),
              ),
              fuente(l.onbFuenteMano, l.onbFuenteManoSub, l.onbSiempre, true),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Nota(l.onbCorreoNota),
      ],
    );
  }

  Widget _plan(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final moneda = ref.watch(monedaProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Titulo(l.onbPlanTitulo, l.onbPlanSub),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            color: t.superficie,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.onbIngreso,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: t.tinta.withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: 7),
              TextField(
                controller: _ingreso,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: t.tinta,
                ),
                decoration: InputDecoration(
                  hintText: '0',
                  isDense: true,
                  filled: true,
                  fillColor: t.plano,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 15, right: 9),
                    child: Text(
                      moneda == 'USD' ? r'$' : 'S/',
                      style: TextStyle(
                        fontFamily: fuenteTitular,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: t.tinta.withValues(alpha: 0.64),
                      ),
                    ),
                  ),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 0, minHeight: 0),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide:
                        BorderSide(color: t.tinta.withValues(alpha: 0.16)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: t.marca, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        ),
        _Rotulo(l.onbPresupuesto),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            color: t.superficie,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                switch (_lineasArmadas) {
                  null => l.onbPresupuestoSub,
                  0 => l.onbPresupuestoVacio,
                  final n => l.onbPresupuestoListo(n),
                },
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.55,
                  color: t.tinta.withValues(alpha: 0.72),
                ),
              ),
              if (_lineasArmadas == null) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _armando ? null : _armarPresupuesto,
                  child: _armando
                      ? const RanaCargando(tamanio: 17)
                      : Text(l.onbArmar),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Nota(l.onbPlanNota),
      ],
    );
  }

  Future<void> _seguir() async {
    if (_paso < _pasos) {
      setState(() => _paso++);
      return;
    }
    await _terminar();
  }

  Future<void> _conectar() async {
    await ref.read(sesionProvider.notifier).entrar();
    ref.read(revisionProvider.notifier).refrescar();
  }

  Future<void> _armarPresupuesto() async {
    setState(() => _armando = true);
    final n = await ref.read(repositorioProvider).presupuestoDesdeHistorial(
          periodo: ref.read(periodoProvider),
          moneda: ref.read(monedaProvider),
        );
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    setState(() {
      _armando = false;
      _lineasArmadas = n;
    });
  }

  Future<void> _terminar() async {
    final dao = ref.read(daoProvider);
    // El ingreso solo se guarda si se escribio: en blanco, la app no
    // inventa una cifra y la pide cuando hace falta.
    final ingreso = double.tryParse(_ingreso.text.trim()) ?? 0;
    if (ingreso > 0) {
      await dao.guardarConfig(
        PlanEquilibrio.claveIngreso(ref.read(monedaProvider)),
        ingreso.toString(),
      );
    }
    await dao.guardarConfig(claveOnboarding, hoyLima());
    ref.read(revisionProvider.notifier).refrescar();
    widget.alTerminar();
  }
}

class _Anillo extends StatelessWidget {
  const _Anillo(this.tamanio, this.color);

  final double tamanio;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: tamanio,
        height: tamanio,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color),
        ),
      );
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.titulo, this.sub);

  final String titulo;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: TextStyle(
            fontFamily: fuenteTitular,
            fontWeight: FontWeight.w700,
            fontSize: 24,
            height: 1.15,
            letterSpacing: -0.36,
            color: t.tinta,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          sub,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.6,
            color: t.tinta.withValues(alpha: 0.68),
          ),
        ),
      ],
    );
  }
}

class _Rotulo extends StatelessWidget {
  const _Rotulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 20, 2, 9),
        child: Text(
          texto.toUpperCase(),
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.26,
            color: context.tokens.tinta.withValues(alpha: 0.66),
          ),
        ),
      );
}

/// La nota verde con su icono, como las del v44.
class _Nota extends StatelessWidget {
  const _Nota(this.texto,
      {this.icono = Icons.info_outline_rounded, this.suave = false});

  final String texto;
  final IconData icono;

  /// Sin fondo: la de la bienvenida va suelta al pie.
  final bool suave;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding:
          suave ? EdgeInsets.zero : const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: suave
          ? null
          : BoxDecoration(
              color: const Color(0x2E86C79A),
              borderRadius: BorderRadius.circular(20),
            ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono,
              size: 17,
              color: suave ? t.tinta.withValues(alpha: 0.6) : t.marca),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: TextStyle(
                fontSize: suave ? 11.5 : 12,
                height: 1.55,
                color: t.tinta.withValues(alpha: suave ? 0.66 : 0.78),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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
                        fontSize: 12.5,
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
