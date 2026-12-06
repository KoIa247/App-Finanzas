import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fechas.dart';
import '../../core/fechas_idioma.dart';
import '../../core/tema.dart';
import '../../domain/perfil.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../widgets/async.dart';

/// Mi perfil, como en el v44: la cuenta de Google arriba, cuanto esta
/// respondido y cuatro bloques opcionales.
///
/// Nada de esto es obligatorio y la app funciona entera sin tocarlo. Sirve
/// para que el plan deje de ser una plantilla: no es lo mismo lo que le
/// sobra a alguien que vive solo que a alguien con dos personas a cargo.
class PantallaPerfil extends ConsumerWidget {
  const PantallaPerfil({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(configProvider).vista((config) => _Formulario(config));
  }
}

class _Formulario extends ConsumerStatefulWidget {
  const _Formulario(this.config);

  final Map<String, String> config;

  @override
  ConsumerState<_Formulario> createState() => _Estado();
}

class _Estado extends ConsumerState<_Formulario> {
  late final _nombre = TextEditingController(text: _v(ClavesPerfil.nombre));
  late final _ciudad = TextEditingController(text: _v(ClavesPerfil.ciudad));
  late final _ocupacion =
      TextEditingController(text: _v(ClavesPerfil.ocupacion));
  late final _ingreso = TextEditingController(text: _v(ClavesPerfil.ingreso));
  late final _diaPago = TextEditingController(text: _v(ClavesPerfil.diaPago));

  late String _nacimiento = _v(ClavesPerfil.nacimiento);
  late String _tipo = normalizarOpcionPerfil(_v(ClavesPerfil.tipoIngreso));
  late String _hogar = normalizarOpcionPerfil(_v(ClavesPerfil.hogar));
  late int _dependientes = int.tryParse(_v(ClavesPerfil.dependientes)) ?? 0;
  late Set<String> _objetivos = {
    for (final o in _v(ClavesPerfil.objetivos).split(','))
      if (o.trim().isNotEmpty) o.trim(),
  };

  /// Lo ultimo guardado, para saber si hay algo que guardar.
  late Map<String, String> _guardado = _valores();
  bool _guardando = false;

  String _v(String k) => (widget.config[k] ?? '').trim();

  Map<String, String> _valores() => {
        ClavesPerfil.nombre: _nombre.text.trim(),
        ClavesPerfil.nacimiento: _nacimiento,
        ClavesPerfil.ciudad: _ciudad.text.trim(),
        ClavesPerfil.ocupacion: _ocupacion.text.trim(),
        ClavesPerfil.ingreso: _ingreso.text.trim(),
        ClavesPerfil.tipoIngreso: _tipo,
        ClavesPerfil.diaPago: _diaPago.text.trim(),
        ClavesPerfil.hogar: _hogar,
        ClavesPerfil.dependientes: _dependientes == 0 ? '' : '$_dependientes',
        ClavesPerfil.objetivos:
            objetivosPerfil.where(_objetivos.contains).join(','),
      };

  bool get _sinCambios {
    final v = _valores();
    return v.keys.every((k) => v[k] == _guardado[k]);
  }

  @override
  void dispose() {
    _nombre.dispose();
    _ciudad.dispose();
    _ocupacion.dispose();
    _ingreso.dispose();
    _diaPago.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final l = L10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _guardando = true);
    final dao = ref.read(daoProvider);
    final v = _valores();
    for (final e in v.entries) {
      await dao.guardarConfig(e.key, e.value);
    }
    ref.read(revisionProvider.notifier).refrescar();
    if (!mounted) return;
    setState(() {
      _guardando = false;
      _guardado = v;
    });
    messenger.showSnackBar(SnackBar(content: Text(l.perGuardado)));
  }

  Future<void> _elegirNacimiento() async {
    final hoy = DateTime.tryParse(hoyLima()) ?? DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_nacimiento) ?? DateTime(hoy.year - 30),
      firstDate: DateTime(1920),
      lastDate: hoy,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (d == null) return;
    setState(() => _nacimiento = normalizarFecha(d));
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = context.tokens;
    final tenue = t.tinta.withValues(alpha: 0.64);
    final auth = ref.watch(autenticacionProvider);
    final sesion = ref.watch(sesionProvider).valueOrNull ?? false;
    final conectado = sesion && auth.correo.isNotEmpty;
    final moneda = ref.watch(monedaProvider);

    final llenos = perfilLlenos(_valores());
    final total = ClavesPerfil.contadas.length;
    final nombre = _nombre.text.trim().isNotEmpty
        ? _nombre.text.trim()
        : (auth.nombre.isNotEmpty ? auth.nombre : l.perSinNombre);
    final inicial =
        nombre.isEmpty ? '?' : nombre.characters.first.toUpperCase();

    final etiquetaTipo = {
      'FIJO': l.perFijo,
      'VARIABLE': l.perVariable,
      'MIXTO': l.perMixto,
    };
    final etiquetaHogar = {
      'SOLO': l.perSolo,
      'PAREJA': l.perPareja,
      'FAMILIA': l.perFamilia,
    };
    final etiquetaObjetivo = {
      'SABER': l.perObjSaber,
      'AHORRAR': l.perObjAhorrar,
      'DEUDAS': l.perObjDeudas,
      'INVERTIR': l.perObjInvertir,
      'ANTOJOS': l.perObjAntojos,
    };

    void cambio(_) => setState(() {});

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
      children: [
        _Tarjeta(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          child: Column(
            children: [
              Container(
                width: 84,
                height: 84,
                alignment: Alignment.center,
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(
                  color: Color(0xFF86C79A),
                  shape: BoxShape.circle,
                ),
                child: conectado && auth.fotoUrl != null
                    ? Image.network(
                        auth.fotoUrl!,
                        width: 84,
                        height: 84,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _Inicial(inicial),
                      )
                    : _Inicial(inicial),
              ),
              const SizedBox(height: 14),
              Text(
                nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                  letterSpacing: -0.3,
                  color: t.tinta,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                conectado ? auth.correo : l.perSinCuenta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.5, color: tenue),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(l.perCompletada,
                      style: TextStyle(fontSize: 12, color: tenue)),
                  const Spacer(),
                  Text(
                    l.perLlenos(llenos, total),
                    style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: t.tinta,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: llenos / total,
                  minHeight: 6,
                  backgroundColor: t.tinta.withValues(alpha: 0.08),
                  valueColor: AlwaysStoppedAnimation(t.marca),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
          child: Text(
            l.perNota,
            style: TextStyle(fontSize: 12.5, height: 1.6, color: tenue),
          ),
        ),
        const SizedBox(height: 14),
        _Bloque(
          titulo: l.perPersonales,
          hijos: [
            _Campo(
              etiqueta: l.perNombre,
              child: TextField(
                controller: _nombre,
                style: _estiloCampo(context),
                textCapitalization: TextCapitalization.words,
                onChanged: cambio,
                decoration: _deco(context, l.perNombreHint),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _Campo(
                    etiqueta: l.perNacimiento,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: _elegirNacimiento,
                      child: InputDecorator(
                        decoration: _deco(context, ''),
                        child: Text(
                          _nacimiento.isEmpty
                              ? '—'
                              : '${fechaCortaL(context, _nacimiento)} '
                                  '${_nacimiento.substring(0, 4)}',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _nacimiento.isEmpty ? tenue : t.tinta,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Campo(
                    etiqueta: l.perCiudad,
                    child: TextField(
                      controller: _ciudad,
                      style: _estiloCampo(context),
                      textCapitalization: TextCapitalization.words,
                      onChanged: cambio,
                      decoration: _deco(context, 'Lima'),
                    ),
                  ),
                ),
              ],
            ),
            _Campo(
              etiqueta: l.perOcupacion,
              child: TextField(
                controller: _ocupacion,
                style: _estiloCampo(context),
                textCapitalization: TextCapitalization.sentences,
                onChanged: cambio,
                decoration: _deco(context, l.perOcupacionHint),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _Bloque(
          titulo: l.perFinanciera,
          hijos: [
            _Campo(
              etiqueta: l.perIngreso,
              child: TextField(
                controller: _ingreso,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                ],
                onChanged: cambio,
                style: TextStyle(
                  fontFamily: fuenteTitular,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: t.tinta,
                ),
                decoration: _deco(context, '0').copyWith(
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 15, right: 9),
                    child: Text(
                      moneda == 'USD' ? r'$' : 'S/',
                      style: TextStyle(
                        fontFamily: fuenteTitular,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: tenue,
                      ),
                    ),
                  ),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 0, minHeight: 0),
                ),
              ),
            ),
            _Campo(
              etiqueta: l.perTipo,
              child: _Segmento(
                opciones: tiposIngreso,
                etiquetas: etiquetaTipo,
                valor: _tipo,
                alElegir: (v) => setState(() => _tipo = _tipo == v ? '' : v),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _etiqueta(context, l.perDiaPago),
                      Text(l.perDiaPagoSub,
                          style: TextStyle(fontSize: 11, color: tenue)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 76,
                  child: TextField(
                    controller: _diaPago,
                    style: _estiloCampo(context),
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                      _HastaTreintaYUno(),
                    ],
                    onChanged: cambio,
                    decoration: _deco(context, '—'),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        _Bloque(
          titulo: l.perHogar,
          hijos: [
            _Campo(
              etiqueta: l.perConvivencia,
              child: _Segmento(
                opciones: hogares,
                etiquetas: etiquetaHogar,
                valor: _hogar,
                alElegir: (v) => setState(() => _hogar = _hogar == v ? '' : v),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _etiqueta(context, l.perDependientes),
                      Text(l.perDependientesSub,
                          style: TextStyle(fontSize: 11, color: tenue)),
                    ],
                  ),
                ),
                _BotonRedondo(
                  icono: Icons.remove_rounded,
                  semantica: l.perUnaMenos,
                  alTocar: _dependientes == 0
                      ? null
                      : () => setState(() => _dependientes--),
                ),
                SizedBox(
                  width: 40,
                  child: Text(
                    '$_dependientes',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: fuenteTitular,
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                      color: t.tinta,
                    ),
                  ),
                ),
                _BotonRedondo(
                  icono: Icons.add_rounded,
                  semantica: l.perUnaMas,
                  alTocar: _dependientes >= 20
                      ? null
                      : () => setState(() => _dependientes++),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        _Bloque(
          titulo: l.perBuscas,
          subtitulo: l.perBuscasSub,
          hijos: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final o in objetivosPerfil)
                  _Opcion(
                    texto: etiquetaObjetivo[o]!,
                    activa: _objetivos.contains(o),
                    alTocar: () => setState(() {
                      _objetivos = {..._objetivos};
                      if (!_objetivos.remove(o)) _objetivos.add(o);
                    }),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: _guardando || _sinCambios ? null : _guardar,
          child: Text(_sinCambios ? l.perTodoGuardado : l.perGuardar),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            color: const Color(0x2E86C79A),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Text(
            l.perNota2,
            style: TextStyle(
              fontSize: 12,
              height: 1.6,
              color: t.tinta.withValues(alpha: 0.74),
            ),
          ),
        ),
        if (conectado) ...[
          const SizedBox(height: 14),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: t.critico,
              backgroundColor: t.critico.withValues(alpha: 0.1),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: const StadiumBorder(),
            ),
            onPressed: () => ref.read(sesionProvider.notifier).salir(),
            child: Text(
              l.perCerrarSesion,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ],
    );
  }
}

InputDecoration _deco(BuildContext context, String hint) {
  final t = context.tokens;
  OutlineInputBorder borde(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: c, width: w),
      );
  return InputDecoration(
    hintText: hint.isEmpty ? null : hint,
    isDense: true,
    filled: true,
    fillColor: t.plano,
    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
    enabledBorder: borde(t.tinta.withValues(alpha: 0.16)),
    focusedBorder: borde(t.marca, 1.5),
    border: borde(t.tinta.withValues(alpha: 0.16)),
  );
}

TextStyle _estiloCampo(BuildContext context) => TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: context.tokens.tinta,
    );

Widget _etiqueta(BuildContext context, String s) => Text(
      s,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: context.tokens.tinta.withValues(alpha: 0.72),
      ),
    );

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.child, required this.padding});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: context.tokens.superficie,
          borderRadius: BorderRadius.circular(28),
        ),
        child: child,
      );
}

class _Inicial extends StatelessWidget {
  const _Inicial(this.letra);

  final String letra;

  @override
  Widget build(BuildContext context) => Text(
        letra,
        style: const TextStyle(
          fontFamily: fuenteTitular,
          fontWeight: FontWeight.w700,
          fontSize: 32,
          color: Color(0xFF1B2A19),
        ),
      );
}

/// Uno de los cuatro bloques del formulario.
class _Bloque extends StatelessWidget {
  const _Bloque({required this.titulo, required this.hijos, this.subtitulo});

  final String titulo;
  final String? subtitulo;
  final List<Widget> hijos;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return _Tarjeta(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            titulo,
            style: TextStyle(
              fontFamily: fuenteTitular,
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: t.tinta,
            ),
          ),
          if (subtitulo != null)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                subtitulo!,
                style: TextStyle(
                  fontSize: 11.5,
                  color: t.tinta.withValues(alpha: 0.64),
                ),
              ),
            ),
          for (final h in hijos) ...[const SizedBox(height: 15), h],
        ],
      ),
    );
  }
}

class _Campo extends StatelessWidget {
  const _Campo({required this.etiqueta, required this.child});

  final String etiqueta;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _etiqueta(context, etiqueta),
          const SizedBox(height: 7),
          child,
        ],
      );
}

/// Las tres opciones en una pastilla, como el segmentado del v44. Tocar la
/// elegida la quita: ninguna respuesta es obligatoria.
class _Segmento extends StatelessWidget {
  const _Segmento({
    required this.opciones,
    required this.etiquetas,
    required this.valor,
    required this.alElegir,
  });

  final List<String> opciones;
  final Map<String, String> etiquetas;
  final String valor;
  final ValueChanged<String> alElegir;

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
          for (final o in opciones)
            Expanded(
              child: Semantics(
                button: true,
                selected: valor == o,
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => alElegir(o),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: valor == o ? t.marca : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      etiquetas[o] ?? o,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: valor == o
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

class _Opcion extends StatelessWidget {
  const _Opcion({
    required this.texto,
    required this.activa,
    required this.alTocar,
  });

  final String texto;
  final bool activa;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: activa,
      child: Material(
        color: activa ? const Color(0x4D86C79A) : Colors.transparent,
        shape: StadiumBorder(
          side: BorderSide(
            color: activa
                ? const Color(0xFF86C79A)
                : t.tinta.withValues(alpha: 0.16),
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: alTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Text(
              texto,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: activa ? t.marca : t.tinta,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BotonRedondo extends StatelessWidget {
  const _BotonRedondo({
    required this.icono,
    required this.semantica,
    required this.alTocar,
  });

  final IconData icono;
  final String semantica;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IconButton(
      tooltip: semantica,
      onPressed: alTocar,
      style: IconButton.styleFrom(
        backgroundColor: t.superficie2,
        fixedSize: const Size(38, 38),
      ),
      icon: Icon(icono, size: 18, color: t.tinta),
    );
  }
}

/// El dia de pago va del 1 al 31.
class _HastaTreintaYUno extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue antes,
    TextEditingValue ahora,
  ) {
    final n = int.tryParse(ahora.text);
    if (ahora.text.isEmpty || (n != null && n >= 1 && n <= 31)) return ahora;
    return antes;
  }
}
