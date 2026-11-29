import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @navInicio.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navInicio;

  /// No description provided for @navActividad.
  ///
  /// In es, this message translates to:
  /// **'Actividad'**
  String get navActividad;

  /// No description provided for @navPlan.
  ///
  /// In es, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @navMetas.
  ///
  /// In es, this message translates to:
  /// **'Metas'**
  String get navMetas;

  /// No description provided for @navMiDinero.
  ///
  /// In es, this message translates to:
  /// **'Mi dinero'**
  String get navMiDinero;

  /// No description provided for @secRevisar.
  ///
  /// In es, this message translates to:
  /// **'Revisar'**
  String get secRevisar;

  /// No description provided for @secCategorias.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get secCategorias;

  /// No description provided for @secSuscripciones.
  ///
  /// In es, this message translates to:
  /// **'Suscripciones'**
  String get secSuscripciones;

  /// No description provided for @secAccesibilidad.
  ///
  /// In es, this message translates to:
  /// **'Accesibilidad'**
  String get secAccesibilidad;

  /// No description provided for @secPerfil.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get secPerfil;

  /// No description provided for @secFuentes.
  ///
  /// In es, this message translates to:
  /// **'Fuentes de datos'**
  String get secFuentes;

  /// No description provided for @secAjustes.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get secAjustes;

  /// No description provided for @miDineroCuentas.
  ///
  /// In es, this message translates to:
  /// **'Cuentas'**
  String get miDineroCuentas;

  /// No description provided for @miDineroTarjetas.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas'**
  String get miDineroTarjetas;

  /// No description provided for @miDineroInversiones.
  ///
  /// In es, this message translates to:
  /// **'Inversiones'**
  String get miDineroInversiones;

  /// No description provided for @abrirMenu.
  ///
  /// In es, this message translates to:
  /// **'Abrir el menú'**
  String get abrirMenu;

  /// No description provided for @volver.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get volver;

  /// No description provided for @cerrar.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get cerrar;

  /// No description provided for @guardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get guardar;

  /// No description provided for @usar.
  ///
  /// In es, this message translates to:
  /// **'Usar'**
  String get usar;

  /// No description provided for @libroSoles.
  ///
  /// In es, this message translates to:
  /// **'Libro en soles'**
  String get libroSoles;

  /// No description provided for @libroDolares.
  ///
  /// In es, this message translates to:
  /// **'Libro en dólares'**
  String get libroDolares;

  /// No description provided for @cambiarMes.
  ///
  /// In es, this message translates to:
  /// **'Cambiar de mes'**
  String get cambiarMes;

  /// No description provided for @syncLeer.
  ///
  /// In es, this message translates to:
  /// **'Volver a leer tu correo'**
  String get syncLeer;

  /// No description provided for @syncConectar.
  ///
  /// In es, this message translates to:
  /// **'Conecta tu Gmail'**
  String get syncConectar;

  /// No description provided for @syncNuevos.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 movimiento nuevo} other{{n} movimientos nuevos}}'**
  String syncNuevos(int n);

  /// No description provided for @syncNada.
  ///
  /// In es, this message translates to:
  /// **'Todo al día. Nada nuevo que registrar.'**
  String get syncNada;

  /// No description provided for @syncDetalle.
  ///
  /// In es, this message translates to:
  /// **'Detalle'**
  String get syncDetalle;

  /// No description provided for @syncUltima.
  ///
  /// In es, this message translates to:
  /// **'Última sincronización'**
  String get syncUltima;

  /// No description provided for @registrarMovimiento.
  ///
  /// In es, this message translates to:
  /// **'Registrar un movimiento'**
  String get registrarMovimiento;

  /// No description provided for @idioma.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get idioma;

  /// No description provided for @tema.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get tema;

  /// No description provided for @saludoManana.
  ///
  /// In es, this message translates to:
  /// **'Buenos días'**
  String get saludoManana;

  /// No description provided for @saludoTarde.
  ///
  /// In es, this message translates to:
  /// **'Buenas tardes'**
  String get saludoTarde;

  /// No description provided for @saludoNoche.
  ///
  /// In es, this message translates to:
  /// **'Buenas noches'**
  String get saludoNoche;

  /// No description provided for @saludoConNombre.
  ///
  /// In es, this message translates to:
  /// **'{saludo}, {nombre}'**
  String saludoConNombre(String saludo, String nombre);

  /// No description provided for @saludoSubActual.
  ///
  /// In es, this message translates to:
  /// **'{fecha} · así va tu mes'**
  String saludoSubActual(String fecha);

  /// No description provided for @saludoSubPasado.
  ///
  /// In es, this message translates to:
  /// **'Así cerró {mes}'**
  String saludoSubPasado(String mes);

  /// No description provided for @libreKicker.
  ///
  /// In es, this message translates to:
  /// **'Libre para ti'**
  String get libreKicker;

  /// No description provided for @libreKickerExcedido.
  ///
  /// In es, this message translates to:
  /// **'Libre para ti · excedido'**
  String get libreKickerExcedido;

  /// No description provided for @librePorDia.
  ///
  /// In es, this message translates to:
  /// **'{monto} al día'**
  String librePorDia(String monto);

  /// No description provided for @libreHoyYMas.
  ///
  /// In es, this message translates to:
  /// **' · hoy y {n, plural, =1{1 día más} other{{n} días más}}'**
  String libreHoyYMas(int n);

  /// No description provided for @libreUltimoDia.
  ///
  /// In es, this message translates to:
  /// **' · hoy es el último día del mes'**
  String get libreUltimoDia;

  /// No description provided for @deficitBase.
  ///
  /// In es, this message translates to:
  /// **'Lo esencial va {monto} por encima de lo planificado en Base.'**
  String deficitBase(String monto);

  /// No description provided for @deficitImpulso.
  ///
  /// In es, this message translates to:
  /// **'Aportaste {monto} más de lo planificado en Impulso.'**
  String deficitImpulso(String monto);

  /// No description provided for @deficitDisfrute.
  ///
  /// In es, this message translates to:
  /// **'Gastaste {monto} más de lo planificado en Disfrute.'**
  String deficitDisfrute(String monto);

  /// No description provided for @deDondeSale.
  ///
  /// In es, this message translates to:
  /// **'¿De dónde sale?'**
  String get deDondeSale;

  /// No description provided for @segReservado.
  ///
  /// In es, this message translates to:
  /// **'Reservado'**
  String get segReservado;

  /// No description provided for @segGastadoDisfrute.
  ///
  /// In es, this message translates to:
  /// **'Gastado en Disfrute'**
  String get segGastadoDisfrute;

  /// No description provided for @segLibre.
  ///
  /// In es, this message translates to:
  /// **'Libre'**
  String get segLibre;

  /// No description provided for @notaReservado.
  ///
  /// In es, this message translates to:
  /// **'Reservado = Base {base} + Impulso {imp}.'**
  String notaReservado(String base, String imp);

  /// No description provided for @notaSoloPlan.
  ///
  /// In es, this message translates to:
  /// **'Sale de tu plan: lo que planificaste para Base e Impulso queda reservado y lo que gastaste en Disfrute ya salió. Tus saldos todavía no entran en esta cifra.'**
  String get notaSoloPlan;

  /// No description provided for @extraIngreso.
  ///
  /// In es, this message translates to:
  /// **'Entró {monto} más de lo planificado. Súbelo en tu plan si quieres sumarlo a Libre para ti.'**
  String extraIngreso(String monto);

  /// No description provided for @enBancosHoy.
  ///
  /// In es, this message translates to:
  /// **'En bancos hoy'**
  String get enBancosHoy;

  /// No description provided for @enBancosRegistro.
  ///
  /// In es, this message translates to:
  /// **'Tu último registro · {fecha}'**
  String enBancosRegistro(String fecha);

  /// No description provided for @enBancosSin.
  ///
  /// In es, this message translates to:
  /// **'Aún no registras tus saldos'**
  String get enBancosSin;

  /// No description provided for @enBancosNota.
  ///
  /// In es, this message translates to:
  /// **'Es lo que anotaste en Mi dinero, no una consulta a tu banco.'**
  String get enBancosNota;

  /// No description provided for @sinDatosTitulo.
  ///
  /// In es, this message translates to:
  /// **'Aún no podemos calcularlo'**
  String get sinDatosTitulo;

  /// No description provided for @sinDatosTexto.
  ///
  /// In es, this message translates to:
  /// **'Necesitamos tu ingreso del mes y tus primeros gastos. Mientras tanto, no te mostramos una cifra inventada.'**
  String get sinDatosTexto;

  /// No description provided for @fijarIngreso.
  ///
  /// In es, this message translates to:
  /// **'Fijar mi ingreso'**
  String get fijarIngreso;

  /// No description provided for @registrarGasto.
  ///
  /// In es, this message translates to:
  /// **'Registrar un gasto'**
  String get registrarGasto;

  /// No description provided for @pasadoKicker.
  ///
  /// In es, this message translates to:
  /// **'Cierre de {mes}'**
  String pasadoKicker(String mes);

  /// No description provided for @pasadoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Entró {ing} · gastaste {gas} · aportaste {apo}'**
  String pasadoDetalle(String ing, String gas, String apo);

  /// No description provided for @pasadoQuedo.
  ///
  /// In es, this message translates to:
  /// **'Te quedó'**
  String get pasadoQuedo;

  /// No description provided for @pasadoFalto.
  ///
  /// In es, this message translates to:
  /// **'Te faltó'**
  String get pasadoFalto;

  /// No description provided for @ojoMostrar.
  ///
  /// In es, this message translates to:
  /// **'Mostrar montos'**
  String get ojoMostrar;

  /// No description provided for @ojoOcultar.
  ///
  /// In es, this message translates to:
  /// **'Ocultar montos'**
  String get ojoOcultar;

  /// No description provided for @tuEquilibrio.
  ///
  /// In es, this message translates to:
  /// **'Tu equilibrio'**
  String get tuEquilibrio;

  /// No description provided for @distribucionPlanificada.
  ///
  /// In es, this message translates to:
  /// **'Distribución planificada'**
  String get distribucionPlanificada;

  /// No description provided for @pilarBase.
  ///
  /// In es, this message translates to:
  /// **'Base'**
  String get pilarBase;

  /// No description provided for @pilarDisfrute.
  ///
  /// In es, this message translates to:
  /// **'Disfrute'**
  String get pilarDisfrute;

  /// No description provided for @pilarImpulso.
  ///
  /// In es, this message translates to:
  /// **'Impulso'**
  String get pilarImpulso;

  /// No description provided for @pilarBaseDesc.
  ///
  /// In es, this message translates to:
  /// **'Necesidades y obligaciones'**
  String get pilarBaseDesc;

  /// No description provided for @pilarDisfruteDesc.
  ///
  /// In es, this message translates to:
  /// **'Gustos y experiencias'**
  String get pilarDisfruteDesc;

  /// No description provided for @pilarImpulsoDesc.
  ///
  /// In es, this message translates to:
  /// **'Ahorro, metas e inversiones'**
  String get pilarImpulsoDesc;

  /// No description provided for @verboGastado.
  ///
  /// In es, this message translates to:
  /// **'gastado'**
  String get verboGastado;

  /// No description provided for @verboAportado.
  ///
  /// In es, this message translates to:
  /// **'aportado'**
  String get verboAportado;

  /// No description provided for @verPilarEnPlan.
  ///
  /// In es, this message translates to:
  /// **'Ver {pilar} en Plan'**
  String verPilarEnPlan(String pilar);

  /// No description provided for @necesitaAtencion.
  ///
  /// In es, this message translates to:
  /// **'Necesita tu atención'**
  String get necesitaAtencion;

  /// No description provided for @verMas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Ver 1 más} other{Ver {n} más}}'**
  String verMas(int n);

  /// No description provided for @verMenos.
  ///
  /// In es, this message translates to:
  /// **'Ver menos'**
  String get verMenos;

  /// No description provided for @todoEnOrden.
  ///
  /// In es, this message translates to:
  /// **'Todo en orden'**
  String get todoEnOrden;

  /// No description provided for @nadaPendiente.
  ///
  /// In es, this message translates to:
  /// **'No tienes nada pendiente por ahora.'**
  String get nadaPendiente;

  /// No description provided for @cuandoHoy.
  ///
  /// In es, this message translates to:
  /// **'hoy'**
  String get cuandoHoy;

  /// No description provided for @cuandoManana.
  ///
  /// In es, this message translates to:
  /// **'mañana'**
  String get cuandoManana;

  /// No description provided for @cuandoEnDias.
  ///
  /// In es, this message translates to:
  /// **'en {n} días'**
  String cuandoEnDias(int n);

  /// No description provided for @chipHoy.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get chipHoy;

  /// No description provided for @chipDias.
  ///
  /// In es, this message translates to:
  /// **'{n} d'**
  String chipDias(int n);

  /// No description provided for @alTarjetaTitulo.
  ///
  /// In es, this message translates to:
  /// **'Vence el pago de {tarjeta}'**
  String alTarjetaTitulo(String tarjeta);

  /// No description provided for @alTarjetaTexto.
  ///
  /// In es, this message translates to:
  /// **'Vence {cuando} · consumo del mes {monto}'**
  String alTarjetaTexto(String cuando, String monto);

  /// No description provided for @alExcedidoUno.
  ///
  /// In es, this message translates to:
  /// **'Excedido en {cat}'**
  String alExcedidoUno(String cat);

  /// No description provided for @alExcedidoVarios.
  ///
  /// In es, this message translates to:
  /// **'{n} presupuestos excedidos'**
  String alExcedidoVarios(int n);

  /// No description provided for @alExcedidoTexto.
  ///
  /// In es, this message translates to:
  /// **'{monto} por encima de tu límite'**
  String alExcedidoTexto(String monto);

  /// No description provided for @alExcedidoTextoVarios.
  ///
  /// In es, this message translates to:
  /// **'{monto} por encima · {cats}'**
  String alExcedidoTextoVarios(String monto, String cats);

  /// No description provided for @chipExcedido.
  ///
  /// In es, this message translates to:
  /// **'Excedido'**
  String get chipExcedido;

  /// No description provided for @alRevisar.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 movimiento por revisar} other{{n} movimientos por revisar}}'**
  String alRevisar(int n);

  /// No description provided for @alRevisarTexto.
  ///
  /// In es, this message translates to:
  /// **'Llegaron del correo · confirma su categoría'**
  String get alRevisarTexto;

  /// No description provided for @chipRevisar.
  ///
  /// In es, this message translates to:
  /// **'Revisar'**
  String get chipRevisar;

  /// No description provided for @alSuscripcion.
  ///
  /// In es, this message translates to:
  /// **'{comercio} se cobra {cuando}'**
  String alSuscripcion(String comercio, String cuando);

  /// No description provided for @alSuscripcionTexto.
  ///
  /// In es, this message translates to:
  /// **'Suscripción · {monto}'**
  String alSuscripcionTexto(String monto);

  /// No description provided for @alImpulso.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de aportar: {monto} en Impulso'**
  String alImpulso(String monto);

  /// No description provided for @alImpulsoTexto.
  ///
  /// In es, this message translates to:
  /// **'Lo que planificaste para metas e inversiones'**
  String get alImpulsoTexto;

  /// No description provided for @tuProximoSalto.
  ///
  /// In es, this message translates to:
  /// **'Tu próximo salto'**
  String get tuProximoSalto;

  /// No description provided for @metaDeObjetivo.
  ///
  /// In es, this message translates to:
  /// **'{ahorrado} de {objetivo}'**
  String metaDeObjetivo(String ahorrado, String objetivo);

  /// No description provided for @metaFalta.
  ///
  /// In es, this message translates to:
  /// **'Faltan {monto}'**
  String metaFalta(String monto);

  /// No description provided for @metaCumplida.
  ///
  /// In es, this message translates to:
  /// **'¡Lo lograste!'**
  String get metaCumplida;

  /// No description provided for @metaSinMetaTitulo.
  ///
  /// In es, this message translates to:
  /// **'Ponle nombre a tu próximo salto'**
  String get metaSinMetaTitulo;

  /// No description provided for @metaSinMetaTexto.
  ///
  /// In es, this message translates to:
  /// **'Crea una meta y aparta para ella cada mes.'**
  String get metaSinMetaTexto;

  /// No description provided for @exploraTuMes.
  ///
  /// In es, this message translates to:
  /// **'Explora tu mes'**
  String get exploraTuMes;

  /// No description provided for @exploraActividad.
  ///
  /// In es, this message translates to:
  /// **'Tus movimientos del mes'**
  String get exploraActividad;

  /// No description provided for @exploraActividadSub.
  ///
  /// In es, this message translates to:
  /// **'Búscalos, fíltralos y corrígelos'**
  String get exploraActividadSub;

  /// No description provided for @exploraPlan.
  ///
  /// In es, this message translates to:
  /// **'Tu plan del mes'**
  String get exploraPlan;

  /// No description provided for @exploraPlanSub.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto por categoría'**
  String get exploraPlanSub;

  /// No description provided for @eqAjustarTitulo.
  ///
  /// In es, this message translates to:
  /// **'Ajustar tu equilibrio'**
  String get eqAjustarTitulo;

  /// No description provided for @eqAjustarTexto.
  ///
  /// In es, this message translates to:
  /// **'Reparte tu ingreso del mes entre lo esencial, lo que disfrutas y lo que te impulsa.'**
  String get eqAjustarTexto;

  /// No description provided for @eqIngresoPlanificado.
  ///
  /// In es, this message translates to:
  /// **'Ingreso planificado'**
  String get eqIngresoPlanificado;

  /// No description provided for @eqIngresoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Cuánto esperas que entre cada mes en este libro.'**
  String get eqIngresoAyuda;

  /// No description provided for @eqSugerenciaIngreso.
  ///
  /// In es, this message translates to:
  /// **'El mes pasado entraron {monto}'**
  String eqSugerenciaIngreso(String monto);

  /// No description provided for @eqSugerido.
  ///
  /// In es, this message translates to:
  /// **'Usar 50 · 30 · 20'**
  String get eqSugerido;

  /// No description provided for @eqSuma.
  ///
  /// In es, this message translates to:
  /// **'Suma {pct}%: tiene que sumar 100%.'**
  String eqSuma(int pct);

  /// No description provided for @eqGuardado.
  ///
  /// In es, this message translates to:
  /// **'Tu equilibrio quedó guardado.'**
  String get eqGuardado;

  /// No description provided for @eqDelIngreso.
  ///
  /// In es, this message translates to:
  /// **'{monto} al mes'**
  String eqDelIngreso(String monto);
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'es':
      return L10nEs();
  }

  throw FlutterError(
      'L10n.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
