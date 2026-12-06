import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'fechas.dart';

/// Fechas en el idioma de la app.
///
/// Las de `fechas.dart` escriben en castellano a mano y siguen sirviendo al
/// parser y a las pantallas que aun no pasaron al ingles. Estas toman el
/// idioma del contexto. Los nombres de dias y meses los trae intl, que
/// flutter_localizations ya deja cargado.
String _idioma(BuildContext context) =>
    Localizations.localeOf(context).languageCode;

String _mayuscula(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

DateTime? _mes(String periodo) {
  final p = periodo.split('-');
  if (p.length < 2) return null;
  final a = int.tryParse(p[0]);
  final m = int.tryParse(p[1]);
  if (a == null || m == null) return null;
  return DateTime(a, m);
}

/// "2026-11" -> "Nov 2026"
String periodoCortoL(BuildContext context, String periodo) {
  final d = _mes(periodo);
  if (d == null) return periodo;
  final mes = DateFormat.MMM(_idioma(context)).format(d).replaceAll('.', '');
  return '${_mayuscula(mes)} ${d.year}';
}

/// "2026-11" -> "noviembre" / "November"
String nombreMesL(BuildContext context, String periodo) {
  final d = _mes(periodo);
  if (d == null) return periodo;
  return DateFormat.MMMM(_idioma(context)).format(d);
}

/// Hoy en Lima, largo: "Sábado 21 de noviembre" / "Saturday, November 21".
String hoyLargoL(BuildContext context) {
  final d = DateTime.tryParse(hoyLima()) ?? DateTime.now();
  final idioma = _idioma(context);
  final patron = idioma == 'en' ? 'EEEE, MMMM d' : "EEEE d 'de' MMMM";
  return _mayuscula(DateFormat(patron, idioma).format(d));
}

/// "2026-11-12" -> "12 nov" / "Nov 12"
String fechaCortaL(BuildContext context, String fecha) {
  final d = DateTime.tryParse(normalizarFecha(fecha));
  if (d == null) return fecha;
  final idioma = _idioma(context);
  return DateFormat(idioma == 'en' ? 'MMM d' : 'd MMM', idioma)
      .format(d)
      .replaceAll('.', '');
}

/// "2026-11-14" -> "Sábado 14 de noviembre" / "Saturday, November 14".
String fechaLargaL(BuildContext context, String fecha) {
  final d = DateTime.tryParse(normalizarFecha(fecha));
  if (d == null) return fecha;
  final idioma = _idioma(context);
  final patron = idioma == 'en' ? 'EEEE, MMMM d' : "EEEE d 'de' MMMM";
  return _mayuscula(DateFormat(patron, idioma).format(d));
}

/// "2026-11-14" -> "Sábado 14 nov" / "Saturday, Nov 14".
String diaCortoL(BuildContext context, String fecha) {
  final d = DateTime.tryParse(normalizarFecha(fecha));
  if (d == null) return fecha;
  final idioma = _idioma(context);
  final patron = idioma == 'en' ? 'EEEE, MMM d' : 'EEEE d MMM';
  return _mayuscula(DateFormat(patron, idioma).format(d).replaceAll('.', ''));
}

/// "2026-11" -> "Noviembre 2026" / "November 2026".
String periodoLargoL(BuildContext context, String periodo) {
  final d = _mes(periodo);
  if (d == null) return periodo;
  return '${_mayuscula(DateFormat.MMMM(_idioma(context)).format(d))} ${d.year}';
}
