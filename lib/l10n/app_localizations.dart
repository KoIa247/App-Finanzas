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
  /// **'Del correo'**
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
  /// **'Mi perfil'**
  String get secPerfil;

  /// No description provided for @secFuentes.
  ///
  /// In es, this message translates to:
  /// **'Fuentes de datos'**
  String get secFuentes;

  /// No description provided for @secAjustes.
  ///
  /// In es, this message translates to:
  /// **'Correo y bancos'**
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
  /// **'Sin saldos conocidos en tus cuentas, sale solo de tu plan. Complétalos en Mi dinero.'**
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

  /// No description provided for @enBancosSin.
  ///
  /// In es, this message translates to:
  /// **'Aún no añades cuentas con saldo'**
  String get enBancosSin;

  /// No description provided for @enBancosNota.
  ///
  /// In es, this message translates to:
  /// **'Saldo inicial más lo que registraste. No es una consulta a tu banco: confírmalo en Mi dinero cuando quieras.'**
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

  /// No description provided for @noSePudoCargar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar'**
  String get noSePudoCargar;

  /// No description provided for @planEsteMes.
  ///
  /// In es, this message translates to:
  /// **'Este mes'**
  String get planEsteMes;

  /// No description provided for @planHistorial.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get planHistorial;

  /// No description provided for @planPresupuestoDisponible.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto disponible'**
  String get planPresupuestoDisponible;

  /// No description provided for @planPresupuestoExcedido.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto excedido'**
  String get planPresupuestoExcedido;

  /// No description provided for @planGastoTotal.
  ///
  /// In es, this message translates to:
  /// **'Gasto total del mes'**
  String get planGastoTotal;

  /// No description provided for @planGastado.
  ///
  /// In es, this message translates to:
  /// **'Gastado'**
  String get planGastado;

  /// No description provided for @planAsignadoEn.
  ///
  /// In es, this message translates to:
  /// **'Asignado en {n, plural, =1{1 categoría} other{{n} categorías}}'**
  String planAsignadoEn(int n);

  /// No description provided for @planAvanceMes.
  ///
  /// In es, this message translates to:
  /// **'{pct}% del mes · {n, plural, =0{último día de {mes}} =1{1 día de {mes} por delante} other{{n} días de {mes} por delante}}'**
  String planAvanceMes(int pct, int n, String mes);

  /// No description provided for @planExcedidas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 categoría excedida} other{{n} categorías excedidas}}'**
  String planExcedidas(int n);

  /// No description provided for @planCerrado.
  ///
  /// In es, this message translates to:
  /// **'Mes cerrado.'**
  String get planCerrado;

  /// No description provided for @planCerradoConLimites.
  ///
  /// In es, this message translates to:
  /// **'Mes cerrado · asignaste {monto}.'**
  String planCerradoConLimites(String monto);

  /// No description provided for @planSinLimites.
  ///
  /// In es, this message translates to:
  /// **'Aún no pones límites. Ponlos en «Gastos por categoría» y aquí verás cuánto te queda.'**
  String get planSinLimites;

  /// No description provided for @planSinClasificar.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 movimiento sin clasificar} other{{n} movimientos sin clasificar}}'**
  String planSinClasificar(int n);

  /// No description provided for @planSinClasificarTexto.
  ///
  /// In es, this message translates to:
  /// **'Cuentan en Base hasta que les pongas categoría'**
  String get planSinClasificarTexto;

  /// No description provided for @planActivas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 activa} other{{n} activas}}'**
  String planActivas(int n);

  /// No description provided for @planProximoCobro.
  ///
  /// In es, this message translates to:
  /// **'Próximo cobro: {nombre} · {cuando}'**
  String planProximoCobro(String nombre, String cuando);

  /// No description provided for @planAlMes.
  ///
  /// In es, this message translates to:
  /// **'al mes'**
  String get planAlMes;

  /// No description provided for @planAjustar.
  ///
  /// In es, this message translates to:
  /// **'Ajustar'**
  String get planAjustar;

  /// No description provided for @planIngresoPlanificado.
  ///
  /// In es, this message translates to:
  /// **'Ingreso planificado {monto}'**
  String planIngresoPlanificado(String monto);

  /// No description provided for @planSinAsignar.
  ///
  /// In es, this message translates to:
  /// **'{monto} sin asignar'**
  String planSinAsignar(String monto);

  /// No description provided for @planAsignadoDeMas.
  ///
  /// In es, this message translates to:
  /// **'{monto} asignado de más'**
  String planAsignadoDeMas(String monto);

  /// No description provided for @planSinIngreso.
  ///
  /// In es, this message translates to:
  /// **'Fija tu ingreso del mes y lo repartimos entre Base, Disfrute e Impulso.'**
  String get planSinIngreso;

  /// No description provided for @planLeyendaPlanificado.
  ///
  /// In es, this message translates to:
  /// **'Planificado'**
  String get planLeyendaPlanificado;

  /// No description provided for @planLeyendaUsado.
  ///
  /// In es, this message translates to:
  /// **'Gastado o aportado'**
  String get planLeyendaUsado;

  /// No description provided for @planPendienteAportar.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de aportar: {monto}'**
  String planPendienteAportar(String monto);

  /// No description provided for @planCumpliste.
  ///
  /// In es, this message translates to:
  /// **'Cumpliste tu Impulso'**
  String get planCumpliste;

  /// No description provided for @planDisponibles.
  ///
  /// In es, this message translates to:
  /// **'{monto} disponibles'**
  String planDisponibles(String monto);

  /// No description provided for @planExcedidoPor.
  ///
  /// In es, this message translates to:
  /// **'Excedido por {monto}'**
  String planExcedidoPor(String monto);

  /// No description provided for @planRitmoAlto.
  ///
  /// In es, this message translates to:
  /// **'Ritmo de gasto superior al previsto'**
  String get planRitmoAlto;

  /// No description provided for @planPlanificado.
  ///
  /// In es, this message translates to:
  /// **'Planificado'**
  String get planPlanificado;

  /// No description provided for @planPctIngreso.
  ///
  /// In es, this message translates to:
  /// **'{pct}% de tu ingreso'**
  String planPctIngreso(int pct);

  /// No description provided for @planRegistradoMes.
  ///
  /// In es, this message translates to:
  /// **'Registrado este mes'**
  String get planRegistradoMes;

  /// No description provided for @planComprometido.
  ///
  /// In es, this message translates to:
  /// **'Comprometido'**
  String get planComprometido;

  /// No description provided for @planNadaConFecha.
  ///
  /// In es, this message translates to:
  /// **'Nada con fecha este mes'**
  String get planNadaConFecha;

  /// No description provided for @planDisponible.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get planDisponible;

  /// No description provided for @planSinTocarComprometido.
  ///
  /// In es, this message translates to:
  /// **'Sin tocar lo comprometido'**
  String get planSinTocarComprometido;

  /// No description provided for @planExcedido.
  ///
  /// In es, this message translates to:
  /// **'Excedido'**
  String get planExcedido;

  /// No description provided for @planContandoComprometido.
  ///
  /// In es, this message translates to:
  /// **'Contando lo comprometido'**
  String get planContandoComprometido;

  /// No description provided for @planQueCuentaAqui.
  ///
  /// In es, this message translates to:
  /// **'Qué cuenta aquí'**
  String get planQueCuentaAqui;

  /// No description provided for @planTodoA.
  ///
  /// In es, this message translates to:
  /// **'Todo a {pilar}'**
  String planTodoA(String pilar);

  /// No description provided for @planMovidaCategoria.
  ///
  /// In es, this message translates to:
  /// **'Todo {cat} ahora cuenta en {pilar}.'**
  String planMovidaCategoria(String cat, String pilar);

  /// No description provided for @planMovidaSub.
  ///
  /// In es, this message translates to:
  /// **'{sub} ahora cuenta en {pilar}.'**
  String planMovidaSub(String sub, String pilar);

  /// No description provided for @planMovimientos.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get planMovimientos;

  /// No description provided for @planVerMovimientos.
  ///
  /// In es, this message translates to:
  /// **'Ver los {n} movimientos'**
  String planVerMovimientos(int n);

  /// No description provided for @planAportado.
  ///
  /// In es, this message translates to:
  /// **'Aportado'**
  String get planAportado;

  /// No description provided for @planAportesDelMes.
  ///
  /// In es, this message translates to:
  /// **'Aportes de este mes'**
  String get planAportesDelMes;

  /// No description provided for @planPendienteAportarCorto.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de aportar'**
  String get planPendienteAportarCorto;

  /// No description provided for @planParaLlegar.
  ///
  /// In es, this message translates to:
  /// **'Para llegar a tu plan'**
  String get planParaLlegar;

  /// No description provided for @planAportesNoSonGasto.
  ///
  /// In es, this message translates to:
  /// **'Tus aportes no son gasto: salen de una cuenta y quedan guardados en tus metas o tu portafolio.'**
  String get planAportesNoSonGasto;

  /// No description provided for @planADondeVa.
  ///
  /// In es, this message translates to:
  /// **'A dónde va tu Impulso'**
  String get planADondeVa;

  /// No description provided for @planEsteMesMonto.
  ///
  /// In es, this message translates to:
  /// **'{monto} este mes'**
  String planEsteMesMonto(String monto);

  /// No description provided for @planAcumulado.
  ///
  /// In es, this message translates to:
  /// **'Acumulado {ahorrado} de {objetivo}'**
  String planAcumulado(String ahorrado, String objetivo);

  /// No description provided for @planAportesPortafolio.
  ///
  /// In es, this message translates to:
  /// **'Aportes a tu portafolio'**
  String get planAportesPortafolio;

  /// No description provided for @planVerMetas.
  ///
  /// In es, this message translates to:
  /// **'Ver mis metas'**
  String get planVerMetas;

  /// No description provided for @planGastosPorCategoria.
  ///
  /// In es, this message translates to:
  /// **'Gastos por categoría'**
  String get planGastosPorCategoria;

  /// No description provided for @planEsteMesTotal.
  ///
  /// In es, this message translates to:
  /// **'{monto} este mes'**
  String planEsteMesTotal(String monto);

  /// No description provided for @planEditar.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get planEditar;

  /// No description provided for @planDejarEditar.
  ///
  /// In es, this message translates to:
  /// **'Dejar de editar'**
  String get planDejarEditar;

  /// No description provided for @planColCategoria.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get planColCategoria;

  /// No description provided for @planColGastado.
  ///
  /// In es, this message translates to:
  /// **'Gastado'**
  String get planColGastado;

  /// No description provided for @planColAsignado.
  ///
  /// In es, this message translates to:
  /// **'Asignado'**
  String get planColAsignado;

  /// No description provided for @planVerCategorias.
  ///
  /// In es, this message translates to:
  /// **'Ver las {n} categorías'**
  String planVerCategorias(int n);

  /// No description provided for @planSinLimitesTexto.
  ///
  /// In es, this message translates to:
  /// **'Ponle un límite a una categoría para ver cuánto te queda. Las que no tienen límite igual cuentan en tu equilibrio.'**
  String get planSinLimitesTexto;

  /// No description provided for @planSinLimite.
  ///
  /// In es, this message translates to:
  /// **'Sin límite'**
  String get planSinLimite;

  /// No description provided for @planSinLimiteTexto.
  ///
  /// In es, this message translates to:
  /// **'No consumen tu presupuesto'**
  String get planSinLimiteTexto;

  /// No description provided for @planMasLimite.
  ///
  /// In es, this message translates to:
  /// **'+ Límite'**
  String get planMasLimite;

  /// No description provided for @planLimiteDe.
  ///
  /// In es, this message translates to:
  /// **'Límite de {cat}'**
  String planLimiteDe(String cat);

  /// No description provided for @planQuitarLimite.
  ///
  /// In es, this message translates to:
  /// **'Quitar límite'**
  String get planQuitarLimite;

  /// No description provided for @planMenos.
  ///
  /// In es, this message translates to:
  /// **'Bajar {monto}'**
  String planMenos(String monto);

  /// No description provided for @planMas.
  ///
  /// In es, this message translates to:
  /// **'Subir {monto}'**
  String planMas(String monto);

  /// No description provided for @planCopiarLimites.
  ///
  /// In es, this message translates to:
  /// **'Copiar límites de {mes}'**
  String planCopiarLimites(String mes);

  /// No description provided for @planNadaQueCopiar.
  ///
  /// In es, this message translates to:
  /// **'No había límites nuevos que copiar.'**
  String get planNadaQueCopiar;

  /// No description provided for @planCopiadas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Se copió 1 límite.} other{Se copiaron {n} límites.}}'**
  String planCopiadas(int n);

  /// No description provided for @planTuHistoria.
  ///
  /// In es, this message translates to:
  /// **'Tu historia'**
  String get planTuHistoria;

  /// No description provided for @planTuHistoriaTexto.
  ///
  /// In es, this message translates to:
  /// **'Gastas {monto} al mes en promedio'**
  String planTuHistoriaTexto(String monto);

  /// No description provided for @histChip.
  ///
  /// In es, this message translates to:
  /// **'Análisis histórico'**
  String get histChip;

  /// No description provided for @histChipTexto.
  ///
  /// In es, this message translates to:
  /// **'Meses cerrados. No cambia tu plan de este mes.'**
  String get histChipTexto;

  /// No description provided for @hist12Meses.
  ///
  /// In es, this message translates to:
  /// **'12 meses'**
  String get hist12Meses;

  /// No description provided for @histPorAnio.
  ///
  /// In es, this message translates to:
  /// **'Por año'**
  String get histPorAnio;

  /// No description provided for @histVacio.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay meses cerrados en este libro. Cuando termine tu primer mes con movimientos, aquí verás lo que entró contra lo que salió.'**
  String get histVacio;

  /// No description provided for @histDoceMeses.
  ///
  /// In es, this message translates to:
  /// **'Doce meses'**
  String get histDoceMeses;

  /// No description provided for @histDoceMesesTextoPen.
  ///
  /// In es, this message translates to:
  /// **'Lo que entró contra lo que salió, mes a mes, en soles.'**
  String get histDoceMesesTextoPen;

  /// No description provided for @histDoceMesesTextoUsd.
  ///
  /// In es, this message translates to:
  /// **'Lo que entró contra lo que salió, mes a mes, en dólares.'**
  String get histDoceMesesTextoUsd;

  /// No description provided for @histEntro.
  ///
  /// In es, this message translates to:
  /// **'Entró'**
  String get histEntro;

  /// No description provided for @histSalio.
  ///
  /// In es, this message translates to:
  /// **'Salió'**
  String get histSalio;

  /// No description provided for @histEntroAlMes.
  ///
  /// In es, this message translates to:
  /// **'Entró al mes'**
  String get histEntroAlMes;

  /// No description provided for @histSalioAlMes.
  ///
  /// In es, this message translates to:
  /// **'Salió al mes'**
  String get histSalioAlMes;

  /// No description provided for @histPromedio.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{promedio de 1 mes cerrado} other{promedio de {n} meses cerrados}}'**
  String histPromedio(int n);

  /// No description provided for @histGuardaste.
  ///
  /// In es, this message translates to:
  /// **'Guardaste al mes'**
  String get histGuardaste;

  /// No description provided for @histTeFalto.
  ///
  /// In es, this message translates to:
  /// **'Te faltó al mes'**
  String get histTeFalto;

  /// No description provided for @histDeLoQueEntro.
  ///
  /// In es, this message translates to:
  /// **'{pct}% de lo que entró'**
  String histDeLoQueEntro(int pct);

  /// No description provided for @histMejorMes.
  ///
  /// In es, this message translates to:
  /// **'Tu mejor mes'**
  String get histMejorMes;

  /// No description provided for @histMasAjustado.
  ///
  /// In es, this message translates to:
  /// **'El más ajustado'**
  String get histMasAjustado;

  /// No description provided for @histAtipicos.
  ///
  /// In es, this message translates to:
  /// **'Los meses que se salen de la curva'**
  String get histAtipicos;

  /// No description provided for @histAtipicosTexto.
  ///
  /// In es, this message translates to:
  /// **'No son un error de registro: el régimen peruano paga catorce sueldos al año.'**
  String get histAtipicosTexto;

  /// No description provided for @histEntroMas.
  ///
  /// In es, this message translates to:
  /// **'entró más'**
  String get histEntroMas;

  /// No description provided for @histIngresos.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get histIngresos;

  /// No description provided for @histYTambien.
  ///
  /// In es, this message translates to:
  /// **'{a} y {b}'**
  String histYTambien(String a, String b);

  /// No description provided for @histAnioCompleto.
  ///
  /// In es, this message translates to:
  /// **'año completo'**
  String get histAnioCompleto;

  /// No description provided for @histMesesCorridos.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 mes corrido} other{{n} meses corridos}}'**
  String histMesesCorridos(int n);

  /// No description provided for @histGuardado.
  ///
  /// In es, this message translates to:
  /// **'{pct}% guardado'**
  String histGuardado(int pct);

  /// No description provided for @histQuedo.
  ///
  /// In es, this message translates to:
  /// **'Quedó'**
  String get histQuedo;

  /// No description provided for @histPrimerAnio.
  ///
  /// In es, this message translates to:
  /// **'primer año registrado'**
  String get histPrimerAnio;

  /// No description provided for @histPuntos.
  ///
  /// In es, this message translates to:
  /// **'{pts} puntos vs. el anterior'**
  String histPuntos(String pts);

  /// No description provided for @histNotaParcial.
  ///
  /// In es, this message translates to:
  /// **'{anio} va con {n, plural, =1{1 mes corrido} other{{n} meses corridos}}, así que su total no se compara de frente con los años cerrados; la tasa de ahorro sí.'**
  String histNotaParcial(int anio, int n);

  /// No description provided for @planCalendario.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get planCalendario;

  /// No description provided for @planComprometidoNota.
  ///
  /// In es, this message translates to:
  /// **'Suscripciones y pagos programados por venir'**
  String get planComprometidoNota;

  /// No description provided for @planProgramado.
  ///
  /// In es, this message translates to:
  /// **'Programado'**
  String get planProgramado;

  /// No description provided for @planProgramadoNota.
  ///
  /// In es, this message translates to:
  /// **'Aportes con fecha este mes'**
  String get planProgramadoNota;

  /// No description provided for @calTituloPen.
  ///
  /// In es, this message translates to:
  /// **'Próximos 30 días · libro en soles'**
  String get calTituloPen;

  /// No description provided for @calTituloUsd.
  ///
  /// In es, this message translates to:
  /// **'Próximos 30 días · libro en dólares'**
  String get calTituloUsd;

  /// No description provided for @calSaldoHoy.
  ///
  /// In es, this message translates to:
  /// **'Saldo hoy'**
  String get calSaldoHoy;

  /// No description provided for @calEn30.
  ///
  /// In es, this message translates to:
  /// **'En 30 días'**
  String get calEn30;

  /// No description provided for @calSiTodoSale.
  ///
  /// In es, this message translates to:
  /// **'Si todo sale como está programado'**
  String get calSiTodoSale;

  /// No description provided for @calSinIngresos.
  ///
  /// In es, this message translates to:
  /// **'Sin ingresos programados'**
  String get calSinIngresos;

  /// No description provided for @calEntran.
  ///
  /// In es, this message translates to:
  /// **'Entran'**
  String get calEntran;

  /// No description provided for @calSalen.
  ///
  /// In es, this message translates to:
  /// **'Salen'**
  String get calSalen;

  /// No description provided for @calSinSaldo.
  ///
  /// In es, this message translates to:
  /// **'Registra tus saldos en Mi dinero y te diremos cuánto te quedaría cada día.'**
  String get calSinSaldo;

  /// No description provided for @calSinImporte.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 movimiento sin importe confirmado no entra en la cuenta.} other{{n} movimientos sin importe confirmado no entran en la cuenta.}}'**
  String calSinImporte(int n);

  /// No description provided for @calFalta.
  ///
  /// In es, this message translates to:
  /// **'Podrías necesitar {monto} adicionales para cubrir tus pagos del {fecha}. Sale solo de montos confirmados.'**
  String calFalta(String monto, String fecha);

  /// No description provided for @calPendientes.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 movimiento del correo por revisar. No entra hasta que lo confirmes.} other{{n} movimientos del correo por revisar. No entran hasta que los confirmes.}}'**
  String calPendientes(int n);

  /// No description provided for @calSinIngresosTexto.
  ///
  /// In es, this message translates to:
  /// **'Sin ingresos programados: programa tu sueldo para ver cuánto te quedaría.'**
  String get calSinIngresosTexto;

  /// No description provided for @calVacio.
  ///
  /// In es, this message translates to:
  /// **'Nada con fecha en los próximos 30 días. Programa tu sueldo, el alquiler o un aporte y aquí verás cuándo entra y sale cada cosa.'**
  String get calVacio;

  /// No description provided for @calPie.
  ///
  /// In es, this message translates to:
  /// **'Lo programado no crea movimientos: cuando llegue, regístralo como siempre. Los pagos de tarjeta salen según tu estado de cuenta. Soles y dólares nunca se suman.'**
  String get calPie;

  /// No description provided for @calManana.
  ///
  /// In es, this message translates to:
  /// **'Mañana'**
  String get calManana;

  /// No description provided for @calQuedaria.
  ///
  /// In es, this message translates to:
  /// **'Quedaría {monto}'**
  String calQuedaria(String monto);

  /// No description provided for @calNeto.
  ///
  /// In es, this message translates to:
  /// **'Neto {monto}'**
  String calNeto(String monto);

  /// No description provided for @calUnaVez.
  ///
  /// In es, this message translates to:
  /// **'Una vez'**
  String get calUnaVez;

  /// No description provided for @calCadaMes.
  ///
  /// In es, this message translates to:
  /// **'Cada mes'**
  String get calCadaMes;

  /// No description provided for @calCadaQuincena.
  ///
  /// In es, this message translates to:
  /// **'Cada quincena'**
  String get calCadaQuincena;

  /// No description provided for @calCadaAnio.
  ///
  /// In es, this message translates to:
  /// **'Cada año'**
  String get calCadaAnio;

  /// No description provided for @calSuscripcion.
  ///
  /// In es, this message translates to:
  /// **'Suscripción'**
  String get calSuscripcion;

  /// No description provided for @calTarjeta.
  ///
  /// In es, this message translates to:
  /// **'Vence el pago'**
  String get calTarjeta;

  /// No description provided for @calAMeta.
  ///
  /// In es, this message translates to:
  /// **'a {meta}'**
  String calAMeta(String meta);

  /// No description provided for @calSinImporteCorto.
  ///
  /// In es, this message translates to:
  /// **'Sin importe'**
  String get calSinImporteCorto;

  /// No description provided for @calSegunEstado.
  ///
  /// In es, this message translates to:
  /// **'según tu estado de cuenta'**
  String get calSegunEstado;

  /// No description provided for @calNoEntra.
  ///
  /// In es, this message translates to:
  /// **'no entra en la cuenta'**
  String get calNoEntra;

  /// No description provided for @calPasaMeta.
  ///
  /// In es, this message translates to:
  /// **'pasa a tu meta'**
  String get calPasaMeta;

  /// No description provided for @calPagoTarjeta.
  ///
  /// In es, this message translates to:
  /// **'Pago de {tarjeta}'**
  String calPagoTarjeta(String tarjeta);

  /// No description provided for @progTitulo.
  ///
  /// In es, this message translates to:
  /// **'Programar un movimiento'**
  String get progTitulo;

  /// No description provided for @progTituloEditar.
  ///
  /// In es, this message translates to:
  /// **'Editar movimiento programado'**
  String get progTituloEditar;

  /// No description provided for @progSubPen.
  ///
  /// In es, this message translates to:
  /// **'Se guarda en tu libro en soles. No crea ningún movimiento hasta que ocurra.'**
  String get progSubPen;

  /// No description provided for @progSubUsd.
  ///
  /// In es, this message translates to:
  /// **'Se guarda en tu libro en dólares. No crea ningún movimiento hasta que ocurra.'**
  String get progSubUsd;

  /// No description provided for @progIngreso.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get progIngreso;

  /// No description provided for @progGasto.
  ///
  /// In es, this message translates to:
  /// **'Gasto'**
  String get progGasto;

  /// No description provided for @progAporte.
  ///
  /// In es, this message translates to:
  /// **'Aporte a meta'**
  String get progAporte;

  /// No description provided for @progMeta.
  ///
  /// In es, this message translates to:
  /// **'Meta'**
  String get progMeta;

  /// No description provided for @progSinMetas.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes metas. Créala en Metas y vuelve a programar su aporte.'**
  String get progSinMetas;

  /// No description provided for @progNombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get progNombre;

  /// No description provided for @progNombreIngreso.
  ///
  /// In es, this message translates to:
  /// **'Sueldo, cliente, alquiler cobrado…'**
  String get progNombreIngreso;

  /// No description provided for @progNombreGasto.
  ///
  /// In es, this message translates to:
  /// **'Alquiler, colegio, cuota…'**
  String get progNombreGasto;

  /// No description provided for @progNombreAporte.
  ///
  /// In es, this message translates to:
  /// **'Aporte a tu meta'**
  String get progNombreAporte;

  /// No description provided for @progMonto.
  ///
  /// In es, this message translates to:
  /// **'Monto'**
  String get progMonto;

  /// No description provided for @progMontoNota.
  ///
  /// In es, this message translates to:
  /// **'Si aún no sabes el monto, déjalo vacío: se verá como «Sin importe» y no entrará en la cuenta.'**
  String get progMontoNota;

  /// No description provided for @progCategoria.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get progCategoria;

  /// No description provided for @progSinCategoria.
  ///
  /// In es, this message translates to:
  /// **'Sin categoría (cuenta en Base)'**
  String get progSinCategoria;

  /// No description provided for @progCadaCuanto.
  ///
  /// In es, this message translates to:
  /// **'Cada cuánto'**
  String get progCadaCuanto;

  /// No description provided for @progUna.
  ///
  /// In es, this message translates to:
  /// **'Una vez'**
  String get progUna;

  /// No description provided for @progMensual.
  ///
  /// In es, this message translates to:
  /// **'Mensual'**
  String get progMensual;

  /// No description provided for @progQuincenal.
  ///
  /// In es, this message translates to:
  /// **'Quincenal'**
  String get progQuincenal;

  /// No description provided for @progAnual.
  ///
  /// In es, this message translates to:
  /// **'Anual'**
  String get progAnual;

  /// No description provided for @progDia.
  ///
  /// In es, this message translates to:
  /// **'Día del mes'**
  String get progDia;

  /// No description provided for @progSeraEl.
  ///
  /// In es, this message translates to:
  /// **'Será el {fecha}'**
  String progSeraEl(String fecha);

  /// No description provided for @progProximoCae.
  ///
  /// In es, this message translates to:
  /// **'El próximo cae el {fecha}'**
  String progProximoCae(String fecha);

  /// No description provided for @progProgramar.
  ///
  /// In es, this message translates to:
  /// **'Programar'**
  String get progProgramar;

  /// No description provided for @progGuardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get progGuardar;

  /// No description provided for @progQuitar.
  ///
  /// In es, this message translates to:
  /// **'Quitar del calendario'**
  String get progQuitar;

  /// No description provided for @progPrimeroMeta.
  ///
  /// In es, this message translates to:
  /// **'Primero crea una meta'**
  String get progPrimeroMeta;

  /// No description provided for @progPonleNombre.
  ///
  /// In es, this message translates to:
  /// **'Ponle nombre'**
  String get progPonleNombre;

  /// No description provided for @progAporteA.
  ///
  /// In es, this message translates to:
  /// **'Aporte a {meta}'**
  String progAporteA(String meta);

  /// No description provided for @progAgregado.
  ///
  /// In es, this message translates to:
  /// **'Lo agregamos a tu calendario.'**
  String get progAgregado;

  /// No description provided for @progActualizado.
  ///
  /// In es, this message translates to:
  /// **'Calendario actualizado.'**
  String get progActualizado;

  /// No description provided for @progQuitado.
  ///
  /// In es, this message translates to:
  /// **'Lo quitamos del calendario.'**
  String get progQuitado;

  /// No description provided for @exploraProyeccion.
  ///
  /// In es, this message translates to:
  /// **'Así cerrarás tu mes'**
  String get exploraProyeccion;

  /// No description provided for @exploraProyeccionSub.
  ///
  /// In es, this message translates to:
  /// **'Gasto estimado al cierre'**
  String get exploraProyeccionSub;

  /// No description provided for @exploraCalendario.
  ///
  /// In es, this message translates to:
  /// **'Tus próximos 30 días'**
  String get exploraCalendario;

  /// No description provided for @exploraCalendarioSub.
  ///
  /// In es, this message translates to:
  /// **'Lo que entra y sale en el calendario'**
  String get exploraCalendarioSub;

  /// No description provided for @proyVolver.
  ///
  /// In es, this message translates to:
  /// **'Tu plan del mes'**
  String get proyVolver;

  /// No description provided for @proyTitulo.
  ///
  /// In es, this message translates to:
  /// **'Así cerrarás {mes}'**
  String proyTitulo(String mes);

  /// No description provided for @proyRango.
  ///
  /// In es, this message translates to:
  /// **'Gasto estimado al cierre · rango {a} – {b}'**
  String proyRango(String a, String b);

  /// No description provided for @proyPreliminar.
  ///
  /// In es, this message translates to:
  /// **'Gasto estimado al cierre · proyección preliminar'**
  String get proyPreliminar;

  /// No description provided for @proySinRango.
  ///
  /// In es, this message translates to:
  /// **'Gasto estimado al cierre · sin rango: falta variación para medirlo'**
  String get proySinRango;

  /// No description provided for @proyRegistrado.
  ///
  /// In es, this message translates to:
  /// **'Registrado'**
  String get proyRegistrado;

  /// No description provided for @proyConocidos.
  ///
  /// In es, this message translates to:
  /// **'Pagos conocidos'**
  String get proyConocidos;

  /// No description provided for @proyEstimado.
  ///
  /// In es, this message translates to:
  /// **'Estimado'**
  String get proyEstimado;

  /// No description provided for @proyEstimadoCorto.
  ///
  /// In es, this message translates to:
  /// **'estimado'**
  String get proyEstimadoCorto;

  /// No description provided for @proyPresupuesto.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto {monto}'**
  String proyPresupuesto(String monto);

  /// No description provided for @proyPresupuestoCorto.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto'**
  String get proyPresupuestoCorto;

  /// No description provided for @proyEnLinea.
  ///
  /// In es, this message translates to:
  /// **'En línea con tu presupuesto'**
  String get proyEnLinea;

  /// No description provided for @proyDebajo.
  ///
  /// In es, this message translates to:
  /// **'{monto} por debajo del presupuesto'**
  String proyDebajo(String monto);

  /// No description provided for @proyEncima.
  ///
  /// In es, this message translates to:
  /// **'{monto} por encima del presupuesto'**
  String proyEncima(String monto);

  /// No description provided for @proyFilaSinPresupuesto.
  ///
  /// In es, this message translates to:
  /// **'Sin límites por categoría con qué comparar'**
  String get proyFilaSinPresupuesto;

  /// No description provided for @proyDiaADia.
  ///
  /// In es, this message translates to:
  /// **'Tu gasto, día a día'**
  String get proyDiaADia;

  /// No description provided for @proyRealHoy.
  ///
  /// In es, this message translates to:
  /// **'Real hasta hoy'**
  String get proyRealHoy;

  /// No description provided for @proyExcediste.
  ///
  /// In es, this message translates to:
  /// **'Excediste tu presupuesto el {dia} de {mes}.'**
  String proyExcediste(int dia, String mes);

  /// No description provided for @proyExcederias.
  ///
  /// In es, this message translates to:
  /// **'A este ritmo excederías tu presupuesto alrededor del {dia} de {mes}.'**
  String proyExcederias(int dia, String mes);

  /// No description provided for @proySinPresupuesto.
  ///
  /// In es, this message translates to:
  /// **'Sin presupuesto por categoría'**
  String get proySinPresupuesto;

  /// No description provided for @proyQuedaria.
  ///
  /// In es, this message translates to:
  /// **'Quedaría en tu presupuesto'**
  String get proyQuedaria;

  /// No description provided for @proyExcederiasCorto.
  ///
  /// In es, this message translates to:
  /// **'Excederías tu presupuesto'**
  String get proyExcederiasCorto;

  /// No description provided for @proyPresupuestoMenos.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto menos gasto estimado'**
  String get proyPresupuestoMenos;

  /// No description provided for @proyAhorro.
  ///
  /// In es, this message translates to:
  /// **'Ahorro estimado'**
  String get proyAhorro;

  /// No description provided for @proyAhorroNota.
  ///
  /// In es, this message translates to:
  /// **'Ingresos {ing} menos gasto estimado'**
  String proyAhorroNota(String ing);

  /// No description provided for @proyAhorroNotaAportes.
  ///
  /// In es, this message translates to:
  /// **'Ingresos {ing} menos gasto estimado. Incluye {apo} para metas e inversiones'**
  String proyAhorroNotaAportes(String ing, String apo);

  /// No description provided for @proySinIngresos.
  ///
  /// In es, this message translates to:
  /// **'Sin ingresos registrados ni programados este mes'**
  String get proySinIngresos;

  /// No description provided for @proyEfectivo.
  ///
  /// In es, this message translates to:
  /// **'Efectivo al cierre'**
  String get proyEfectivo;

  /// No description provided for @proyEfectivoNota.
  ///
  /// In es, this message translates to:
  /// **'Tu último saldo registrado con los pagos e ingresos programados. No resta el gasto variable estimado.'**
  String get proyEfectivoNota;

  /// No description provided for @proyEquilibrioCierre.
  ///
  /// In es, this message translates to:
  /// **'Tu equilibrio al cierre'**
  String get proyEquilibrioCierre;

  /// No description provided for @proyPlan.
  ///
  /// In es, this message translates to:
  /// **'Plan {monto}'**
  String proyPlan(String monto);

  /// No description provided for @proyAlCierre.
  ///
  /// In es, this message translates to:
  /// **'Al cierre {monto}'**
  String proyAlCierre(String monto);

  /// No description provided for @proyBaseBien.
  ///
  /// In es, this message translates to:
  /// **'Tus gastos esenciales quedarían {monto} por debajo de lo asignado'**
  String proyBaseBien(String monto);

  /// No description provided for @proyBaseMal.
  ///
  /// In es, this message translates to:
  /// **'Tus gastos esenciales superarían lo asignado por {monto}'**
  String proyBaseMal(String monto);

  /// No description provided for @proyDisfBien.
  ///
  /// In es, this message translates to:
  /// **'Puedes gastar hasta {monto} más en Disfrute sin exceder lo planificado'**
  String proyDisfBien(String monto);

  /// No description provided for @proyDisfMal.
  ///
  /// In es, this message translates to:
  /// **'Superarías Disfrute por {monto}'**
  String proyDisfMal(String monto);

  /// No description provided for @proyImpFalta.
  ///
  /// In es, this message translates to:
  /// **'Aportado {actual}. Con lo programado llegarías a {cierre}: quedarían {falta} pendientes de aportar'**
  String proyImpFalta(String actual, String cierre, String falta);

  /// No description provided for @proyImpBien.
  ///
  /// In es, this message translates to:
  /// **'Con lo programado cumplirías tu Impulso'**
  String get proyImpBien;

  /// No description provided for @proyQuePasaria.
  ///
  /// In es, this message translates to:
  /// **'¿Qué pasaría si…?'**
  String get proyQuePasaria;

  /// No description provided for @proySimGasto.
  ///
  /// In es, this message translates to:
  /// **'Gasto adicional'**
  String get proySimGasto;

  /// No description provided for @proySimCuentaEn.
  ///
  /// In es, this message translates to:
  /// **'Cuenta en'**
  String get proySimCuentaEn;

  /// No description provided for @proySimRecorte.
  ///
  /// In es, this message translates to:
  /// **'Recorto Disfrute'**
  String get proySimRecorte;

  /// No description provided for @proySimIngreso.
  ///
  /// In es, this message translates to:
  /// **'Ingreso adicional'**
  String get proySimIngreso;

  /// No description provided for @proySimAporte.
  ///
  /// In es, this message translates to:
  /// **'Aporte extra a una meta'**
  String get proySimAporte;

  /// No description provided for @proySimNota.
  ///
  /// In es, this message translates to:
  /// **'Es solo un escenario: no cambia tus movimientos ni tus presupuestos. Para que cuente, prográmalo en tu calendario.'**
  String get proySimNota;

  /// No description provided for @proySimLimpiar.
  ///
  /// In es, this message translates to:
  /// **'Volver a lo real'**
  String get proySimLimpiar;

  /// No description provided for @proyAtencion.
  ///
  /// In es, this message translates to:
  /// **'Para tener en cuenta'**
  String get proyAtencion;

  /// No description provided for @proyPosibleExceso.
  ///
  /// In es, this message translates to:
  /// **'Posible exceso en {cat}'**
  String proyPosibleExceso(String cat);

  /// No description provided for @proyPosibleExcesoTexto.
  ///
  /// In es, this message translates to:
  /// **'Si mantienes este ritmo, podrías superar tu presupuesto de {cat} en {monto}.'**
  String proyPosibleExcesoTexto(String cat, String monto);

  /// No description provided for @proyComo.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo calculamos esto?'**
  String get proyComo;

  /// No description provided for @proyComoUltimo.
  ///
  /// In es, this message translates to:
  /// **'Hoy es el último día de {mes}.'**
  String proyComoUltimo(String mes);

  /// No description provided for @proyComoDias.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Queda 1 día} other{Quedan {n} días}} de {mes}: van {dia} de {total}.'**
  String proyComoDias(int n, String mes, int dia, int total);

  /// No description provided for @proyComoRegistrado.
  ///
  /// In es, this message translates to:
  /// **'Registrado: {monto} en {n, plural, =1{1 gasto} other{{n} gastos}} de consumo. Los pagos de tarjeta, las transferencias entre tus cuentas y los aportes no cuentan como gasto.'**
  String proyComoRegistrado(String monto, int n);

  /// No description provided for @proyComoSinConocidos.
  ///
  /// In es, this message translates to:
  /// **'No hay pagos conocidos de aquí a fin de mes.'**
  String get proyComoSinConocidos;

  /// No description provided for @proyComoConocidos.
  ///
  /// In es, this message translates to:
  /// **'Pagos conocidos de aquí a fin de mes: {lista}.'**
  String proyComoConocidos(String lista);

  /// No description provided for @proyComoSinEstimado.
  ///
  /// In es, this message translates to:
  /// **'Sin gasto variable por estimar.'**
  String get proyComoSinEstimado;

  /// No description provided for @proyComoEstimado.
  ///
  /// In es, this message translates to:
  /// **'Estimamos {monto} adicionales en {cat}, con tu ritmo registrado de {dia} por día y los {n} días que faltan.'**
  String proyComoEstimado(String monto, String cat, String dia, int n);

  /// No description provided for @proyComoEstimadoMezcla.
  ///
  /// In es, this message translates to:
  /// **'Estimamos {monto} adicionales en {cat}, con tu ritmo de {dia} por día. Como aún es temprano, lo mezclamos con tu presupuesto ({pct}% ritmo).'**
  String proyComoEstimadoMezcla(String monto, String cat, String dia, int pct);

  /// No description provided for @proyComoEstimadoPresupuesto.
  ///
  /// In es, this message translates to:
  /// **'Estimamos {monto} adicionales en {cat}, usando tu presupuesto restante como referencia.'**
  String proyComoEstimadoPresupuesto(String monto, String cat);

  /// No description provided for @proyComoExtra.
  ///
  /// In es, this message translates to:
  /// **'No proyectamos {nombre} ({monto}): es más de 3 veces tu gasto típico ({tipico}) y lo tratamos como extraordinario.'**
  String proyComoExtra(String nombre, String monto, String tipico);

  /// No description provided for @proyComoRango.
  ///
  /// In es, this message translates to:
  /// **'El rango sale de cuánto varía tu gasto variable de un día a otro: desviación de {sigma} por día, multiplicada por la raíz de los {n} días que faltan.'**
  String proyComoRango(String sigma, int n);

  /// No description provided for @proyComoSinRango.
  ///
  /// In es, this message translates to:
  /// **'Sin rango: hacen falta al menos 7 días y 5 gastos variables para medir cuánto varía tu gasto.'**
  String get proyComoSinRango;

  /// No description provided for @proyComoFalta.
  ///
  /// In es, this message translates to:
  /// **'Para afinarla'**
  String get proyComoFalta;

  /// No description provided for @proyFaltaSinRitmo.
  ///
  /// In es, this message translates to:
  /// **'Sin gastos variables registrados todavía: usamos tu presupuesto restante como referencia, no tu comportamiento.'**
  String get proyFaltaSinRitmo;

  /// No description provided for @proyFaltaPreliminar.
  ///
  /// In es, this message translates to:
  /// **'Con más días y gastos registrados, la proyección deja de ser preliminar.'**
  String get proyFaltaPreliminar;

  /// No description provided for @proyFaltaIngresos.
  ///
  /// In es, this message translates to:
  /// **'Programa tus ingresos en el calendario para estimar mejor tu ahorro.'**
  String get proyFaltaIngresos;

  /// No description provided for @proyFaltaImporte.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Confirma el importe de 1 pago programado: hoy no entra en la cuenta.} other{Confirma el importe de {n} pagos programados: hoy no entran en la cuenta.}}'**
  String proyFaltaImporte(int n);

  /// No description provided for @proyFaltaLimite.
  ///
  /// In es, this message translates to:
  /// **'Sin límite: {cats}. Su gasto cuenta contra tu presupuesto total.'**
  String proyFaltaLimite(String cats);

  /// No description provided for @secInsights.
  ///
  /// In es, this message translates to:
  /// **'Insights'**
  String get secInsights;

  /// No description provided for @insSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Calculados en este teléfono con tus datos. Nada se envía a otro servicio.'**
  String get insSubtitulo;

  /// No description provided for @insTodos.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get insTodos;

  /// No description provided for @insTipoGastos.
  ///
  /// In es, this message translates to:
  /// **'Gastos'**
  String get insTipoGastos;

  /// No description provided for @insTipoPresupuesto.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto'**
  String get insTipoPresupuesto;

  /// No description provided for @insTipoAhorro.
  ///
  /// In es, this message translates to:
  /// **'Ahorro'**
  String get insTipoAhorro;

  /// No description provided for @insTipoOportunidades.
  ///
  /// In es, this message translates to:
  /// **'Oportunidades'**
  String get insTipoOportunidades;

  /// No description provided for @insTipoAlertas.
  ///
  /// In es, this message translates to:
  /// **'Alertas'**
  String get insTipoAlertas;

  /// No description provided for @insVacio.
  ///
  /// In es, this message translates to:
  /// **'Nada que destacar por ahora. Los Insights aparecen cuando algo de tu mes merece atención: un límite que se acerca, una meta que se atrasa, un mes que se sale de lo habitual.'**
  String get insVacio;

  /// No description provided for @insNuevo.
  ///
  /// In es, this message translates to:
  /// **'Nuevo'**
  String get insNuevo;

  /// No description provided for @insInsight.
  ///
  /// In es, this message translates to:
  /// **'Insight'**
  String get insInsight;

  /// No description provided for @insPorQue.
  ///
  /// In es, this message translates to:
  /// **'¿Por qué veo esto?'**
  String get insPorQue;

  /// No description provided for @insOcultar.
  ///
  /// In es, this message translates to:
  /// **'Ocultar explicación'**
  String get insOcultar;

  /// No description provided for @insEvidencia.
  ///
  /// In es, this message translates to:
  /// **'Los movimientos'**
  String get insEvidencia;

  /// No description provided for @insDescartar.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get insDescartar;

  /// No description provided for @insDescartado.
  ///
  /// In es, this message translates to:
  /// **'Insight descartado. Vuelve solo si sus datos cambian.'**
  String get insDescartado;

  /// No description provided for @insDeshacer.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get insDeshacer;

  /// No description provided for @insVerDescartados.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Ver 1 descartado} other{Ver {n} descartados}}'**
  String insVerDescartados(int n);

  /// No description provided for @insOcultarDescartados.
  ///
  /// In es, this message translates to:
  /// **'Ocultar descartados'**
  String get insOcultarDescartados;

  /// No description provided for @insRestaurar.
  ///
  /// In es, this message translates to:
  /// **'Restaurar'**
  String get insRestaurar;

  /// No description provided for @insNingunoCorto.
  ///
  /// In es, this message translates to:
  /// **'Nada que destacar por ahora'**
  String get insNingunoCorto;

  /// No description provided for @insNuevosCorto.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 nuevo para revisar} other{{n} nuevos para revisar}}'**
  String insNuevosCorto(int n);

  /// No description provided for @insTotalCorto.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 para revisar} other{{n} para revisar}}'**
  String insTotalCorto(int n);

  /// No description provided for @insPeriodo.
  ///
  /// In es, this message translates to:
  /// **'{dia, plural, =1{1 de este mes} other{Del 1 al {dia} de este mes}}'**
  String insPeriodo(int dia);

  /// No description provided for @insPeriodoMasEstimados.
  ///
  /// In es, this message translates to:
  /// **'{periodo} + {n, plural, =1{1 día estimado} other{{n} días estimados}}'**
  String insPeriodoMasEstimados(String periodo, int n);

  /// No description provided for @insDias.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 día} other{{n} días}}'**
  String insDias(int n);

  /// No description provided for @insPctGastado.
  ///
  /// In es, this message translates to:
  /// **'{pct} gastado'**
  String insPctGastado(String pct);

  /// No description provided for @insAlMes.
  ///
  /// In es, this message translates to:
  /// **'{monto}/mes'**
  String insAlMes(String monto);

  /// No description provided for @insAsignadoDe.
  ///
  /// In es, this message translates to:
  /// **'{monto} ({pct}% de {ing})'**
  String insAsignadoDe(String monto, int pct, String ing);

  /// No description provided for @insKickerPresupuesto.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto'**
  String get insKickerPresupuesto;

  /// No description provided for @insKickerEstimacion.
  ///
  /// In es, this message translates to:
  /// **'Estimación'**
  String get insKickerEstimacion;

  /// No description provided for @insKickerLiquidez.
  ///
  /// In es, this message translates to:
  /// **'Liquidez'**
  String get insKickerLiquidez;

  /// No description provided for @insKickerIngresos.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get insKickerIngresos;

  /// No description provided for @insKickerOportunidad.
  ///
  /// In es, this message translates to:
  /// **'Oportunidad'**
  String get insKickerOportunidad;

  /// No description provided for @insFilaPeriodo.
  ///
  /// In es, this message translates to:
  /// **'Periodo'**
  String get insFilaPeriodo;

  /// No description provided for @insFilaGastadoEn.
  ///
  /// In es, this message translates to:
  /// **'Gastado en {cat}'**
  String insFilaGastadoEn(String cat);

  /// No description provided for @insFilaTuLimite.
  ///
  /// In es, this message translates to:
  /// **'Tu límite'**
  String get insFilaTuLimite;

  /// No description provided for @insFilaGastadoPct.
  ///
  /// In es, this message translates to:
  /// **'Gastado'**
  String get insFilaGastadoPct;

  /// No description provided for @insFilaExceso.
  ///
  /// In es, this message translates to:
  /// **'Exceso'**
  String get insFilaExceso;

  /// No description provided for @insFilaQuedan.
  ///
  /// In es, this message translates to:
  /// **'Quedan'**
  String get insFilaQuedan;

  /// No description provided for @insFilaAlCierre.
  ///
  /// In es, this message translates to:
  /// **'Al cierre'**
  String get insFilaAlCierre;

  /// No description provided for @insFilaAsignado.
  ///
  /// In es, this message translates to:
  /// **'Asignado'**
  String get insFilaAsignado;

  /// No description provided for @insFilaPrimerDia.
  ///
  /// In es, this message translates to:
  /// **'Primer día sin saldo'**
  String get insFilaPrimerDia;

  /// No description provided for @insFilaFaltaria.
  ///
  /// In es, this message translates to:
  /// **'Faltaría'**
  String get insFilaFaltaria;

  /// No description provided for @insFilaPromedio.
  ///
  /// In es, this message translates to:
  /// **'Promedio'**
  String get insFilaPromedio;

  /// No description provided for @insFilaUltimo.
  ///
  /// In es, this message translates to:
  /// **'Último cargo'**
  String get insFilaUltimo;

  /// No description provided for @insFilaDiferencia.
  ///
  /// In es, this message translates to:
  /// **'Diferencia'**
  String get insFilaDiferencia;

  /// No description provided for @insFilaEn12.
  ///
  /// In es, this message translates to:
  /// **'En 12 meses'**
  String get insFilaEn12;

  /// No description provided for @insFilaActivas.
  ///
  /// In es, this message translates to:
  /// **'Suscripciones activas'**
  String get insFilaActivas;

  /// No description provided for @insFilaAlMes.
  ///
  /// In es, this message translates to:
  /// **'Al mes'**
  String get insFilaAlMes;

  /// No description provided for @insFilaProporcion.
  ///
  /// In es, this message translates to:
  /// **'Proporción'**
  String get insFilaProporcion;

  /// No description provided for @insFilaAportado.
  ///
  /// In es, this message translates to:
  /// **'Aportado a metas e inversiones'**
  String get insFilaAportado;

  /// No description provided for @insFilaCumplido.
  ///
  /// In es, this message translates to:
  /// **'Cumplido'**
  String get insFilaCumplido;

  /// No description provided for @insFilaAvanceMes.
  ///
  /// In es, this message translates to:
  /// **'Avance del mes'**
  String get insFilaAvanceMes;

  /// No description provided for @insFilaAhorrado.
  ///
  /// In es, this message translates to:
  /// **'Ahorrado'**
  String get insFilaAhorrado;

  /// No description provided for @insFilaObjetivo.
  ///
  /// In es, this message translates to:
  /// **'Objetivo'**
  String get insFilaObjetivo;

  /// No description provided for @insFilaPendiente.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get insFilaPendiente;

  /// No description provided for @insFilaFecha.
  ///
  /// In es, this message translates to:
  /// **'Fecha objetivo'**
  String get insFilaFecha;

  /// No description provided for @insFilaNecesario.
  ///
  /// In es, this message translates to:
  /// **'Aporte necesario'**
  String get insFilaNecesario;

  /// No description provided for @insFilaAportadoMes.
  ///
  /// In es, this message translates to:
  /// **'Aportado este mes'**
  String get insFilaAportadoMes;

  /// No description provided for @insFilaEstimadoCierre.
  ///
  /// In es, this message translates to:
  /// **'Este mes, estimado al cierre'**
  String get insFilaEstimadoCierre;

  /// No description provided for @insFilaRegistradoMes.
  ///
  /// In es, this message translates to:
  /// **'Registrado este mes'**
  String get insFilaRegistradoMes;

  /// No description provided for @insFilaMovimientos.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get insFilaMovimientos;

  /// No description provided for @insFilaTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get insFilaTotal;

  /// No description provided for @insFilaSimulacion.
  ///
  /// In es, this message translates to:
  /// **'Simulación'**
  String get insFilaSimulacion;

  /// No description provided for @insExcedidoTitulo.
  ///
  /// In es, this message translates to:
  /// **'Excediste tu límite de {cat}'**
  String insExcedidoTitulo(String cat);

  /// No description provided for @insExcedidoTexto.
  ///
  /// In es, this message translates to:
  /// **'Gastaste {gastado} en {cat}: {exceso} más que tu límite de {limite}.'**
  String insExcedidoTexto(
      String gastado, String cat, String exceso, String limite);

  /// No description provided for @insExcedidoRegla.
  ///
  /// In es, this message translates to:
  /// **'Avisamos cuando lo gastado supera el límite de la categoría.'**
  String get insExcedidoRegla;

  /// No description provided for @insCercaTitulo.
  ///
  /// In es, this message translates to:
  /// **'Te estás acercando a tu límite'**
  String get insCercaTitulo;

  /// No description provided for @insCercaTexto.
  ///
  /// In es, this message translates to:
  /// **'Ya usaste el {pct} de tu presupuesto de {cat} y {n, plural, =1{queda 1 día} other{quedan {n} días}}.'**
  String insCercaTexto(String pct, String cat, int n);

  /// No description provided for @insCercaRegla.
  ///
  /// In es, this message translates to:
  /// **'Avisamos desde el {pct} del límite mientras el mes no termina. Una categoría con un pago programado (el alquiler) no avisa: ya lo cumplió.'**
  String insCercaRegla(String pct);

  /// No description provided for @insProyTitulo.
  ///
  /// In es, this message translates to:
  /// **'Podrías pasar tu límite de {cat}'**
  String insProyTitulo(String cat);

  /// No description provided for @insProyTexto.
  ///
  /// In es, this message translates to:
  /// **'Es una estimación: a tu ritmo actual cerrarías {cat} en {cierre}, {exceso} sobre tu límite.'**
  String insProyTexto(String cat, String cierre, String exceso);

  /// No description provided for @insPreliminar.
  ///
  /// In es, this message translates to:
  /// **'Proyección preliminar.'**
  String get insPreliminar;

  /// No description provided for @insProyRegla.
  ///
  /// In es, this message translates to:
  /// **'El mismo cálculo que «Así cerrarás tu mes»: registrado + pagos conocidos + estimado por tu ritmo.'**
  String get insProyRegla;

  /// No description provided for @insPilarExcedido.
  ///
  /// In es, this message translates to:
  /// **'Excediste lo asignado a {pilar}'**
  String insPilarExcedido(String pilar);

  /// No description provided for @insPilarCerca.
  ///
  /// In es, this message translates to:
  /// **'Te acercas al límite de {pilar}'**
  String insPilarCerca(String pilar);

  /// No description provided for @insPilarTexto.
  ///
  /// In es, this message translates to:
  /// **'Ya utilizaste el {pct} de {pilar} y {n, plural, =1{queda 1 día} other{quedan {n} días}}.'**
  String insPilarTexto(String pct, String pilar, int n);

  /// No description provided for @insPilarTextoFin.
  ///
  /// In es, this message translates to:
  /// **'Utilizaste el {pct} de {pilar}.'**
  String insPilarTextoFin(String pct, String pilar);

  /// No description provided for @insPilarReglaDisfrute.
  ///
  /// In es, this message translates to:
  /// **'Suma los gastos de las subcategorías que cuentan en {pilar} y los compara con su parte de tu ingreso planificado. Avisamos desde el {pct}.'**
  String insPilarReglaDisfrute(String pilar, String pct);

  /// No description provided for @insPilarReglaBase.
  ///
  /// In es, this message translates to:
  /// **'Suma los gastos de las subcategorías que cuentan en {pilar} y los compara con su parte de tu ingreso planificado. Avisamos solo si se supera.'**
  String insPilarReglaBase(String pilar);

  /// No description provided for @insLiquidezTitulo.
  ///
  /// In es, this message translates to:
  /// **'Tus pagos podrían superar tu saldo'**
  String get insLiquidezTitulo;

  /// No description provided for @insLiquidezTexto.
  ///
  /// In es, this message translates to:
  /// **'Con lo programado, el {fecha} te faltarían {monto} en tus cuentas. Solo cuenta montos confirmados.'**
  String insLiquidezTexto(String fecha, String monto);

  /// No description provided for @insLiquidezRegla.
  ///
  /// In es, this message translates to:
  /// **'Recorre tu calendario: tu último saldo registrado + ingresos − pagos con importe confirmado. Avisa el primer día con saldo negativo.'**
  String get insLiquidezRegla;

  /// No description provided for @insSubeTitulo.
  ///
  /// In es, this message translates to:
  /// **'{nombre} cuesta más'**
  String insSubeTitulo(String nombre);

  /// No description provided for @insSubeTexto.
  ///
  /// In es, this message translates to:
  /// **'El último cargo fue de {ultimo}, por encima de su promedio de {promedio}. Si se queda así, son {anual} más al año.'**
  String insSubeTexto(String ultimo, String promedio, String anual);

  /// No description provided for @insSubeRegla.
  ///
  /// In es, this message translates to:
  /// **'Compara el último cargo de la suscripción con el promedio de sus cargos. No sabemos si la usas: solo vemos cuánto cuesta.'**
  String get insSubeRegla;

  /// No description provided for @insPesoTitulo.
  ///
  /// In es, this message translates to:
  /// **'Lo que suman tus pagos fijos'**
  String get insPesoTitulo;

  /// No description provided for @insPesoTexto.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Tu suscripción equivale} other{Tus {n} suscripciones equivalen}} a {monto} al mes, el {pct} de tu ingreso planificado.'**
  String insPesoTexto(int n, String monto, String pct);

  /// No description provided for @insPesoRegla.
  ///
  /// In es, this message translates to:
  /// **'Aparece cuando tus suscripciones pasan el {pct} de tu ingreso planificado.'**
  String insPesoRegla(String pct);

  /// No description provided for @insImpCompleto.
  ///
  /// In es, this message translates to:
  /// **'Completaste tu Impulso del mes'**
  String get insImpCompleto;

  /// No description provided for @insImpAsiVa.
  ///
  /// In es, this message translates to:
  /// **'Así va tu Impulso'**
  String get insImpAsiVa;

  /// No description provided for @insImpCompletoTexto.
  ///
  /// In es, this message translates to:
  /// **'Aportaste {apo} de los {plan} planificados para ahorro e inversión.'**
  String insImpCompletoTexto(String apo, String plan);

  /// No description provided for @insImpAsiVaTexto.
  ///
  /// In es, this message translates to:
  /// **'Completaste el {pct} de tu aporte mensual planificado: {apo} de {plan}.'**
  String insImpAsiVaTexto(String pct, String apo, String plan);

  /// No description provided for @insImpRegla.
  ///
  /// In es, this message translates to:
  /// **'Solo cuentan los aportes a metas e inversiones. Las transferencias entre tus cuentas no son ahorro y los aportes no son gasto.'**
  String get insImpRegla;

  /// No description provided for @insMetaCasi.
  ///
  /// In es, this message translates to:
  /// **'Casi completas {meta}'**
  String insMetaCasi(String meta);

  /// No description provided for @insMetaCasiTexto.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de aportar: {falta} para llegar a {objetivo}.'**
  String insMetaCasiTexto(String falta, String objetivo);

  /// No description provided for @insMetaCasiRegla.
  ///
  /// In es, this message translates to:
  /// **'Aparece cuando una meta activa pasa el 90%.'**
  String get insMetaCasiRegla;

  /// No description provided for @insMetaATiempo.
  ///
  /// In es, this message translates to:
  /// **'Para llegar a tiempo con {meta}'**
  String insMetaATiempo(String meta);

  /// No description provided for @insMetaAlDia.
  ///
  /// In es, this message translates to:
  /// **'Vas al día con {meta}'**
  String insMetaAlDia(String meta);

  /// No description provided for @insMetaRitmoTexto.
  ///
  /// In es, this message translates to:
  /// **'Para completarla en {cuando} necesitas aportar {porMes} al mes. Este mes llevas {apo}.'**
  String insMetaRitmoTexto(String cuando, String porMes, String apo);

  /// No description provided for @insMetaRitmoRegla.
  ///
  /// In es, this message translates to:
  /// **'Lo que falta ÷ los meses hasta la fecha objetivo. Si una meta no tiene fecha, no calculamos un aporte.'**
  String get insMetaRitmoRegla;

  /// No description provided for @insGastoArriba.
  ///
  /// In es, this message translates to:
  /// **'Este mes cerrarías por encima de lo habitual'**
  String get insGastoArriba;

  /// No description provided for @insGastoAbajo.
  ///
  /// In es, this message translates to:
  /// **'Este mes cerrarías por debajo de lo habitual'**
  String get insGastoAbajo;

  /// No description provided for @insGastoArribaTexto.
  ///
  /// In es, this message translates to:
  /// **'Si cierras como proyectamos, gastarías {dif} más que el promedio de tus 3 meses anteriores.'**
  String insGastoArribaTexto(String dif);

  /// No description provided for @insGastoAbajoTexto.
  ///
  /// In es, this message translates to:
  /// **'Si cierras como proyectamos, gastarías {dif} menos que el promedio de tus 3 meses anteriores.'**
  String insGastoAbajoTexto(String dif);

  /// No description provided for @insGastoExtra.
  ///
  /// In es, this message translates to:
  /// **'Incluye una compra mayor que tu gasto típico: {nombre} ({monto}).'**
  String insGastoExtra(String nombre, String monto);

  /// No description provided for @insGastoRegla.
  ///
  /// In es, this message translates to:
  /// **'Compara meses completos: los 3 anteriores contra la proyección de este mes al cierre, no contra lo que llevas. Avisa desde ±{pct}.'**
  String insGastoRegla(String pct);

  /// No description provided for @insIngresoTitulo.
  ///
  /// In es, this message translates to:
  /// **'Este mes entró más de lo habitual'**
  String get insIngresoTitulo;

  /// No description provided for @insIngresoTexto.
  ///
  /// In es, this message translates to:
  /// **'Tus ingresos registrados ya superan en {dif} el promedio de tus 3 meses anteriores. No asumimos que se repita.'**
  String insIngresoTexto(String dif);

  /// No description provided for @insIngresoRegla.
  ///
  /// In es, this message translates to:
  /// **'Solo compara cuando lo ya recibido supera el promedio: un mes a medias no puede quedar «por debajo». Las transferencias entre tus cuentas no son ingreso.'**
  String get insIngresoRegla;

  /// No description provided for @insOpTitulo.
  ///
  /// In es, this message translates to:
  /// **'{sub}: {n, plural, =1{1 vez} other{{n} veces}} este mes'**
  String insOpTitulo(String sub, int n);

  /// No description provided for @insOpTexto.
  ///
  /// In es, this message translates to:
  /// **'Llevas {n} movimientos de {sub} por {total}. Reducir {red} al mes liberaría {anual} en 12 meses, si mantienes la reducción.'**
  String insOpTexto(int n, String sub, String total, String red, String anual);

  /// No description provided for @insSimulacion.
  ///
  /// In es, this message translates to:
  /// **'{red} × 12 meses = {anual}'**
  String insSimulacion(String red, String anual);

  /// No description provided for @insOpRegla.
  ///
  /// In es, this message translates to:
  /// **'Subcategoría de Disfrute con {n} o más movimientos en el mes y al menos el {pct} de lo asignado a Disfrute. La reducción es una simulación, no un ahorro conseguido.'**
  String insOpRegla(int n, String pct);

  /// No description provided for @insVerPresupuesto.
  ///
  /// In es, this message translates to:
  /// **'Ver presupuesto'**
  String get insVerPresupuesto;

  /// No description provided for @insVerProyeccion.
  ///
  /// In es, this message translates to:
  /// **'Ver proyección'**
  String get insVerProyeccion;

  /// No description provided for @insVerCalendario.
  ///
  /// In es, this message translates to:
  /// **'Ver calendario'**
  String get insVerCalendario;

  /// No description provided for @insVerSuscripciones.
  ///
  /// In es, this message translates to:
  /// **'Ver suscripciones'**
  String get insVerSuscripciones;

  /// No description provided for @insVerMetas.
  ///
  /// In es, this message translates to:
  /// **'Ver metas'**
  String get insVerMetas;

  /// No description provided for @insVerPilar.
  ///
  /// In es, this message translates to:
  /// **'Ver {pilar}'**
  String insVerPilar(String pilar);

  /// No description provided for @desDeseos.
  ///
  /// In es, this message translates to:
  /// **'Deseos'**
  String get desDeseos;

  /// No description provided for @desTitulo.
  ///
  /// In es, this message translates to:
  /// **'Lista de deseos'**
  String get desTitulo;

  /// No description provided for @desResumenProductos.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 producto} other{{n} productos}}'**
  String desResumenProductos(int n);

  /// No description provided for @desResumenTotal.
  ///
  /// In es, this message translates to:
  /// **'{monto} en este libro'**
  String desResumenTotal(String monto);

  /// No description provided for @desResumenOtras.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 en otra moneda} other{{n} en otra moneda}}'**
  String desResumenOtras(int n);

  /// No description provided for @desPegaHint.
  ///
  /// In es, this message translates to:
  /// **'Pega un enlace o texto compartido'**
  String get desPegaHint;

  /// No description provided for @desAnadir.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get desAnadir;

  /// No description provided for @desAnadirMano.
  ///
  /// In es, this message translates to:
  /// **'Añadir a mano'**
  String get desAnadirMano;

  /// No description provided for @desNoSeLeyo.
  ///
  /// In es, this message translates to:
  /// **'No encontramos un enlace ni un precio en lo que pegaste. Complétalo a mano.'**
  String get desNoSeLeyo;

  /// No description provided for @desEnTuLista.
  ///
  /// In es, this message translates to:
  /// **'En tu lista'**
  String get desEnTuLista;

  /// No description provided for @desPlanificados.
  ///
  /// In es, this message translates to:
  /// **'Planificados'**
  String get desPlanificados;

  /// No description provided for @desComprados.
  ///
  /// In es, this message translates to:
  /// **'Comprados'**
  String get desComprados;

  /// No description provided for @desVacio.
  ///
  /// In es, this message translates to:
  /// **'Guarda aquí lo que quieres comprar: anota sus precios, ponle un objetivo y planifica cuándo comprarlo sin salirte de tu plan.'**
  String get desVacio;

  /// No description provided for @desVacioFiltro.
  ///
  /// In es, this message translates to:
  /// **'Nada por aquí todavía.'**
  String get desVacioFiltro;

  /// No description provided for @desPie.
  ///
  /// In es, this message translates to:
  /// **'Precios registrados por ti · sin consulta automática a tiendas'**
  String get desPie;

  /// No description provided for @desSinPrecio.
  ///
  /// In es, this message translates to:
  /// **'Sin precio'**
  String get desSinPrecio;

  /// No description provided for @desBajo.
  ///
  /// In es, this message translates to:
  /// **'Bajó {pct} %'**
  String desBajo(int pct);

  /// No description provided for @desBajoA.
  ///
  /// In es, this message translates to:
  /// **'Bajó {pct} % · ahora {monto}'**
  String desBajoA(int pct, String monto);

  /// No description provided for @desLlegoObjetivo.
  ///
  /// In es, this message translates to:
  /// **'Llegó a tu precio objetivo · {monto}'**
  String desLlegoObjetivo(String monto);

  /// No description provided for @desObjetivoChip.
  ///
  /// In es, this message translates to:
  /// **'Objetivo'**
  String get desObjetivoChip;

  /// No description provided for @desNovedades.
  ///
  /// In es, this message translates to:
  /// **'{n} novedades en tu lista de deseos'**
  String desNovedades(int n);

  /// No description provided for @desNovedadesTexto.
  ///
  /// In es, this message translates to:
  /// **'Precios que bajaron o llegaron a tu objetivo'**
  String get desNovedadesTexto;

  /// No description provided for @desObjetivoCorto.
  ///
  /// In es, this message translates to:
  /// **'Objetivo {monto}'**
  String desObjetivoCorto(String monto);

  /// No description provided for @desPlanificadoEl.
  ///
  /// In es, this message translates to:
  /// **'Planificado · {fecha}'**
  String desPlanificadoEl(String fecha);

  /// No description provided for @desCompradoEl.
  ///
  /// In es, this message translates to:
  /// **'Comprado · {fecha}'**
  String desCompradoEl(String fecha);

  /// No description provided for @desComprasPlanificadas.
  ///
  /// In es, this message translates to:
  /// **'Compras planificadas'**
  String get desComprasPlanificadas;

  /// No description provided for @desNuevo.
  ///
  /// In es, this message translates to:
  /// **'Nuevo producto'**
  String get desNuevo;

  /// No description provided for @desEditar.
  ///
  /// In es, this message translates to:
  /// **'Editar producto'**
  String get desEditar;

  /// No description provided for @desNuevoSub.
  ///
  /// In es, this message translates to:
  /// **'Completa lo que sepas. LEEP no visita la tienda: los precios los anotas tú.'**
  String get desNuevoSub;

  /// No description provided for @desNombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get desNombre;

  /// No description provided for @desNombreHint.
  ///
  /// In es, this message translates to:
  /// **'Qué producto es'**
  String get desNombreHint;

  /// No description provided for @desTienda.
  ///
  /// In es, this message translates to:
  /// **'Tienda'**
  String get desTienda;

  /// No description provided for @desTiendaHint.
  ///
  /// In es, this message translates to:
  /// **'Dónde se vende'**
  String get desTiendaHint;

  /// No description provided for @desMarca.
  ///
  /// In es, this message translates to:
  /// **'Marca'**
  String get desMarca;

  /// No description provided for @desOpcional.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get desOpcional;

  /// No description provided for @desVariante.
  ///
  /// In es, this message translates to:
  /// **'Variante'**
  String get desVariante;

  /// No description provided for @desVarianteHint.
  ///
  /// In es, this message translates to:
  /// **'Color, talla, capacidad…'**
  String get desVarianteHint;

  /// No description provided for @desEnlace.
  ///
  /// In es, this message translates to:
  /// **'Enlace de la tienda'**
  String get desEnlace;

  /// No description provided for @desMoneda.
  ///
  /// In es, this message translates to:
  /// **'Moneda'**
  String get desMoneda;

  /// No description provided for @desPrecioVisto.
  ///
  /// In es, this message translates to:
  /// **'Precio que viste'**
  String get desPrecioVisto;

  /// No description provided for @desDisponibilidad.
  ///
  /// In es, this message translates to:
  /// **'Disponibilidad'**
  String get desDisponibilidad;

  /// No description provided for @desDisponible.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get desDisponible;

  /// No description provided for @desAgotado.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get desAgotado;

  /// No description provided for @desSinDato.
  ///
  /// In es, this message translates to:
  /// **'Sin dato'**
  String get desSinDato;

  /// No description provided for @desObjetivo.
  ///
  /// In es, this message translates to:
  /// **'Precio objetivo'**
  String get desObjetivo;

  /// No description provided for @desObjetivoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Te avisamos cuando anotes un precio igual o menor.'**
  String get desObjetivoAyuda;

  /// No description provided for @desGuardado.
  ///
  /// In es, this message translates to:
  /// **'Lo agregamos a tu lista de deseos. No mueve tu plata.'**
  String get desGuardado;

  /// No description provided for @desActualizado.
  ///
  /// In es, this message translates to:
  /// **'Producto actualizado.'**
  String get desActualizado;

  /// No description provided for @desRegistrarPrecio.
  ///
  /// In es, this message translates to:
  /// **'Registrar precio'**
  String get desRegistrarPrecio;

  /// No description provided for @desRegistrarPrecioSub.
  ///
  /// In es, this message translates to:
  /// **'Lo que ves hoy para {nombre}.'**
  String desRegistrarPrecioSub(String nombre);

  /// No description provided for @desPrecioGuardado.
  ///
  /// In es, this message translates to:
  /// **'Precio registrado.'**
  String get desPrecioGuardado;

  /// No description provided for @desUltimoPrecio.
  ///
  /// In es, this message translates to:
  /// **'Último precio'**
  String get desUltimoPrecio;

  /// No description provided for @desRegistradoPorTi.
  ///
  /// In es, this message translates to:
  /// **'Registrado por ti · {cuando}'**
  String desRegistradoPorTi(String cuando);

  /// No description provided for @desHaceDias.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{hace 1 día} other{hace {n} días}}'**
  String desHaceDias(int n);

  /// No description provided for @desAlGuardarlo.
  ///
  /// In es, this message translates to:
  /// **'Al guardarlo'**
  String get desAlGuardarlo;

  /// No description provided for @desTuObjetivo.
  ///
  /// In es, this message translates to:
  /// **'Tu objetivo'**
  String get desTuObjetivo;

  /// No description provided for @desFaltan.
  ///
  /// In es, this message translates to:
  /// **'faltan {monto}'**
  String desFaltan(String monto);

  /// No description provided for @desLlegaste.
  ///
  /// In es, this message translates to:
  /// **'¡llegaste!'**
  String get desLlegaste;

  /// No description provided for @desHistorialPrecios.
  ///
  /// In es, this message translates to:
  /// **'Historial de precios ({n})'**
  String desHistorialPrecios(int n);

  /// No description provided for @desAtento.
  ///
  /// In es, this message translates to:
  /// **'Atento al precio'**
  String get desAtento;

  /// No description provided for @desAtentoSub.
  ///
  /// In es, this message translates to:
  /// **'Manual: compara los precios que registras'**
  String get desAtentoSub;

  /// No description provided for @desAvisoBaja.
  ///
  /// In es, this message translates to:
  /// **'Si baja 3 % o más'**
  String get desAvisoBaja;

  /// No description provided for @desAvisoObjetivo.
  ///
  /// In es, this message translates to:
  /// **'Solo al llegar a mi objetivo'**
  String get desAvisoObjetivo;

  /// No description provided for @desSinObjetivo.
  ///
  /// In es, this message translates to:
  /// **'Ponle un precio objetivo con «Editar» para que te avisemos al llegar.'**
  String get desSinObjetivo;

  /// No description provided for @desPlanCompra.
  ///
  /// In es, this message translates to:
  /// **'Plan de compra'**
  String get desPlanCompra;

  /// No description provided for @desPlanCompraSub.
  ///
  /// In es, this message translates to:
  /// **'Cuándo, hasta cuánto y cómo lo pagarías. No mueve tu plata.'**
  String get desPlanCompraSub;

  /// No description provided for @desPlanificar.
  ///
  /// In es, this message translates to:
  /// **'Planificar'**
  String get desPlanificar;

  /// No description provided for @desSinPlan.
  ///
  /// In es, this message translates to:
  /// **'Sin plan todavía: ponle fecha y mira cómo encaja en tu mes.'**
  String get desSinPlan;

  /// No description provided for @desCuando.
  ///
  /// In es, this message translates to:
  /// **'Cuándo'**
  String get desCuando;

  /// No description provided for @desHasta.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get desHasta;

  /// No description provided for @desComo.
  ///
  /// In es, this message translates to:
  /// **'Cómo'**
  String get desComo;

  /// No description provided for @desAsignacion.
  ///
  /// In es, this message translates to:
  /// **'Asignación'**
  String get desAsignacion;

  /// No description provided for @desAsignacionNota.
  ///
  /// In es, this message translates to:
  /// **'La categoría con cuyo presupuesto lo comparamos y en la que quedaría el gasto.'**
  String get desAsignacionNota;

  /// No description provided for @desEsteMes.
  ///
  /// In es, this message translates to:
  /// **'Este mes'**
  String get desEsteMes;

  /// No description provided for @desProximoMes.
  ///
  /// In es, this message translates to:
  /// **'El próximo mes'**
  String get desProximoMes;

  /// No description provided for @desEn1Mes.
  ///
  /// In es, this message translates to:
  /// **'En 1 mes'**
  String get desEn1Mes;

  /// No description provided for @desEn3Meses.
  ///
  /// In es, this message translates to:
  /// **'En 3 meses'**
  String get desEn3Meses;

  /// No description provided for @desElegirFecha.
  ///
  /// In es, this message translates to:
  /// **'Elegir fecha'**
  String get desElegirFecha;

  /// No description provided for @desEligeCuando.
  ///
  /// In es, this message translates to:
  /// **'Elige cuándo'**
  String get desEligeCuando;

  /// No description provided for @desUsarUltimo.
  ///
  /// In es, this message translates to:
  /// **'Usar {monto}'**
  String desUsarUltimo(String monto);

  /// No description provided for @desContado.
  ///
  /// In es, this message translates to:
  /// **'Al contado'**
  String get desContado;

  /// No description provided for @desTarjeta.
  ///
  /// In es, this message translates to:
  /// **'Con tarjeta'**
  String get desTarjeta;

  /// No description provided for @desAunNoSe.
  ///
  /// In es, this message translates to:
  /// **'Aún no sé'**
  String get desAunNoSe;

  /// No description provided for @desPlanGuardado.
  ///
  /// In es, this message translates to:
  /// **'Plan guardado. Simulación: no cambia tus saldos.'**
  String get desPlanGuardado;

  /// No description provided for @desPlanQuitado.
  ///
  /// In es, this message translates to:
  /// **'Quitamos el plan de compra.'**
  String get desPlanQuitado;

  /// No description provided for @desQuitarPlan.
  ///
  /// In es, this message translates to:
  /// **'Quitar plan'**
  String get desQuitarPlan;

  /// No description provided for @desVerImpacto.
  ///
  /// In es, this message translates to:
  /// **'Ver impacto'**
  String get desVerImpacto;

  /// No description provided for @desImpacto.
  ///
  /// In es, this message translates to:
  /// **'Impacto de compra'**
  String get desImpacto;

  /// No description provided for @desImpactoSinPrecio.
  ///
  /// In es, this message translates to:
  /// **'Para ver el impacto hace falta un precio. Registra el que viste.'**
  String get desImpactoSinPrecio;

  /// No description provided for @desHoy.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get desHoy;

  /// No description provided for @desHoyMinus.
  ///
  /// In es, this message translates to:
  /// **'hoy'**
  String get desHoyMinus;

  /// No description provided for @desTuFecha.
  ///
  /// In es, this message translates to:
  /// **'Tu fecha · {fecha}'**
  String desTuFecha(String fecha);

  /// No description provided for @desConTarjeta.
  ///
  /// In es, this message translates to:
  /// **'con tarjeta'**
  String get desConTarjeta;

  /// No description provided for @desAlContado.
  ///
  /// In es, this message translates to:
  /// **'al contado'**
  String get desAlContado;

  /// No description provided for @desMedioSinDecidir.
  ///
  /// In es, this message translates to:
  /// **'medio sin decidir'**
  String get desMedioSinDecidir;

  /// No description provided for @desNoCabeEn.
  ///
  /// In es, this message translates to:
  /// **'No cabe en {cat}'**
  String desNoCabeEn(String cat);

  /// No description provided for @desNoCabeLibre.
  ///
  /// In es, this message translates to:
  /// **'No cabe en Libre para ti'**
  String get desNoCabeLibre;

  /// No description provided for @desNoCabePilar.
  ///
  /// In es, this message translates to:
  /// **'No cabe en {pilar}'**
  String desNoCabePilar(String pilar);

  /// No description provided for @desCabe.
  ///
  /// In es, this message translates to:
  /// **'Cabe en tu plan'**
  String get desCabe;

  /// No description provided for @desPorEncimaDe.
  ///
  /// In es, this message translates to:
  /// **'por encima de {cat} en {mes}'**
  String desPorEncimaDe(String cat, String mes);

  /// No description provided for @desPorEncimaLibre.
  ///
  /// In es, this message translates to:
  /// **'por encima de lo que tienes libre este mes'**
  String get desPorEncimaLibre;

  /// No description provided for @desQuedanEn.
  ///
  /// In es, this message translates to:
  /// **'quedarían en {cat} en {mes}'**
  String desQuedanEn(String cat, String mes);

  /// No description provided for @desQuedanLibre.
  ///
  /// In es, this message translates to:
  /// **'quedarían libres para ti este mes'**
  String get desQuedanLibre;

  /// No description provided for @desPrecioEstimado.
  ///
  /// In es, this message translates to:
  /// **'Precio estimado'**
  String get desPrecioEstimado;

  /// No description provided for @desSupuestoUltimo.
  ///
  /// In es, this message translates to:
  /// **'último precio que registraste ({fecha})'**
  String desSupuestoUltimo(String fecha);

  /// No description provided for @desSupuestoMax.
  ///
  /// In es, this message translates to:
  /// **'tu precio máximo del plan'**
  String get desSupuestoMax;

  /// No description provided for @desSupuestoEnvio.
  ///
  /// In es, this message translates to:
  /// **'sin envío'**
  String get desSupuestoEnvio;

  /// No description provided for @desSupuestoLimite.
  ///
  /// In es, this message translates to:
  /// **'ese mes aún no tiene límites: usamos los de este'**
  String get desSupuestoLimite;

  /// No description provided for @desSupuestoOtros.
  ///
  /// In es, this message translates to:
  /// **'incluye {monto} de otras compras planificadas'**
  String desSupuestoOtros(String monto);

  /// No description provided for @desSupuestoTarjeta.
  ///
  /// In es, this message translates to:
  /// **'con tarjeta, el dinero sale cuando pagues el estado de cuenta'**
  String get desSupuestoTarjeta;

  /// No description provided for @desAhoraODespues.
  ///
  /// In es, this message translates to:
  /// **'Ahora o después'**
  String get desAhoraODespues;

  /// No description provided for @desTrasCompra.
  ///
  /// In es, this message translates to:
  /// **'tras la compra'**
  String get desTrasCompra;

  /// No description provided for @desExcede.
  ///
  /// In es, this message translates to:
  /// **'excede'**
  String get desExcede;

  /// No description provided for @desDisponibleCorto.
  ///
  /// In es, this message translates to:
  /// **'disponible'**
  String get desDisponibleCorto;

  /// No description provided for @desSinLimite.
  ///
  /// In es, this message translates to:
  /// **'sin límite'**
  String get desSinLimite;

  /// No description provided for @desSoloEsteMes.
  ///
  /// In es, this message translates to:
  /// **'solo este mes'**
  String get desSoloEsteMes;

  /// No description provided for @desSimulacion.
  ///
  /// In es, this message translates to:
  /// **'Simulación: no cambia tus saldos.'**
  String get desSimulacion;

  /// No description provided for @desYaLoCompre.
  ///
  /// In es, this message translates to:
  /// **'Ya lo compré'**
  String get desYaLoCompre;

  /// No description provided for @desPagado.
  ///
  /// In es, this message translates to:
  /// **'Pagado'**
  String get desPagado;

  /// No description provided for @desRegistrarAhora.
  ///
  /// In es, this message translates to:
  /// **'Registrar el gasto ahora'**
  String get desRegistrarAhora;

  /// No description provided for @desRegistrarAhoraSub.
  ///
  /// In es, this message translates to:
  /// **'Crea el movimiento en {cat}: cuenta en tu plan y en tus saldos.'**
  String desRegistrarAhoraSub(String cat);

  /// No description provided for @desSinMovimiento.
  ///
  /// In es, this message translates to:
  /// **'Sin movimiento por ahora'**
  String get desSinMovimiento;

  /// No description provided for @desSinMovimientoSub.
  ///
  /// In es, this message translates to:
  /// **'Si llega por el correo del banco o lo anotas después, no se cuenta dos veces.'**
  String get desSinMovimientoSub;

  /// No description provided for @desMarcarComprado.
  ///
  /// In es, this message translates to:
  /// **'Marcar como comprado'**
  String get desMarcarComprado;

  /// No description provided for @desCompradoNota.
  ///
  /// In es, this message translates to:
  /// **'Sigue atento al precio si quieres: lo puedes apagar en la ficha.'**
  String get desCompradoNota;

  /// No description provided for @desComprado.
  ///
  /// In es, this message translates to:
  /// **'Lo marcamos como comprado.'**
  String get desComprado;

  /// No description provided for @desCompradoConGasto.
  ///
  /// In es, this message translates to:
  /// **'Lo marcamos como comprado y registramos el gasto.'**
  String get desCompradoConGasto;

  /// No description provided for @desCompradoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Comprado por {monto} el {fecha}'**
  String desCompradoDetalle(String monto, String fecha);

  /// No description provided for @desNadaMueve.
  ///
  /// In es, this message translates to:
  /// **'Guardar, planificar o simular no mueve tu plata. Solo «Ya lo compré» puede registrar el gasto.'**
  String get desNadaMueve;

  /// No description provided for @desNoExiste.
  ///
  /// In es, this message translates to:
  /// **'Este producto ya no está en tu lista.'**
  String get desNoExiste;

  /// No description provided for @desEnlaceCopiado.
  ///
  /// In es, this message translates to:
  /// **'Enlace copiado.'**
  String get desEnlaceCopiado;

  /// No description provided for @desBorrar.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get desBorrar;

  /// No description provided for @desBorrarTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar este producto?'**
  String get desBorrarTitulo;

  /// No description provided for @desBorrarTexto.
  ///
  /// In es, this message translates to:
  /// **'Se borran también los precios que anotaste.'**
  String get desBorrarTexto;

  /// No description provided for @desBorrarComprado.
  ///
  /// In es, this message translates to:
  /// **'Se borran sus precios. El movimiento de la compra, si lo registraste, se queda.'**
  String get desBorrarComprado;

  /// No description provided for @notaCaja.
  ///
  /// In es, this message translates to:
  /// **'Limitado por tu saldo: de lo que tienes en tus cuentas descontamos lo que debes en tarjetas ({deuda}) y lo que falta de Base e Impulso.'**
  String notaCaja(String deuda);

  /// No description provided for @notaCajaCobro.
  ///
  /// In es, this message translates to:
  /// **'Contamos {monto} de ingreso programado que aún no llega.'**
  String notaCajaCobro(String monto);

  /// No description provided for @notaPlanManda.
  ///
  /// In es, this message translates to:
  /// **'Tus cuentas alcanzan: la cifra la pone tu plan.'**
  String get notaPlanManda;

  /// No description provided for @enBancosRegistrado.
  ///
  /// In es, this message translates to:
  /// **'Saldo inicial más lo que registraste'**
  String get enBancosRegistrado;

  /// No description provided for @enBancosConCobro.
  ///
  /// In es, this message translates to:
  /// **'Saldo registrado · llegan {monto} este mes'**
  String enBancosConCobro(String monto);

  /// No description provided for @enBancosFaltaSaldo.
  ///
  /// In es, this message translates to:
  /// **'Falta el saldo de alguna cuenta'**
  String get enBancosFaltaSaldo;

  /// No description provided for @mdPatrimonio.
  ///
  /// In es, this message translates to:
  /// **'Patrimonio neto'**
  String get mdPatrimonio;

  /// No description provided for @mdInmediato.
  ///
  /// In es, this message translates to:
  /// **'De uso inmediato'**
  String get mdInmediato;

  /// No description provided for @mdInmovilizado.
  ///
  /// In es, this message translates to:
  /// **'Inmovilizado'**
  String get mdInmovilizado;

  /// No description provided for @mdDeudaTarjetas.
  ///
  /// In es, this message translates to:
  /// **'Deuda tarjetas'**
  String get mdDeudaTarjetas;

  /// No description provided for @mdParaUsarHoy.
  ///
  /// In es, this message translates to:
  /// **'para usar hoy'**
  String get mdParaUsarHoy;

  /// No description provided for @mdDesconocidas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 cuenta sin saldo no suma: complétala abajo.} other{{n} cuentas sin saldo no suman: complétalas abajo.}}'**
  String mdDesconocidas(int n);

  /// No description provided for @mdTransferir.
  ///
  /// In es, this message translates to:
  /// **'Transferir'**
  String get mdTransferir;

  /// No description provided for @mdPagarTarjeta.
  ///
  /// In es, this message translates to:
  /// **'Pagar tarjeta'**
  String get mdPagarTarjeta;

  /// No description provided for @mdAportar.
  ///
  /// In es, this message translates to:
  /// **'Aportar'**
  String get mdAportar;

  /// No description provided for @mdAnadir.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get mdAnadir;

  /// No description provided for @mdAjenas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 cuenta que operas no es tuya: no suma ni registra movimientos.} other{{n} cuentas que operas no son tuyas: no suman ni registran movimientos.}}'**
  String mdAjenas(int n);

  /// No description provided for @mdParaUsar.
  ///
  /// In es, this message translates to:
  /// **'Para usar cuando quieras'**
  String get mdParaUsar;

  /// No description provided for @mdGuardado.
  ///
  /// In es, this message translates to:
  /// **'Guardado hasta una fecha'**
  String get mdGuardado;

  /// No description provided for @mdAnadirCuenta.
  ///
  /// In es, this message translates to:
  /// **'Añadir cuenta'**
  String get mdAnadirCuenta;

  /// No description provided for @mdAnadirTarjeta.
  ///
  /// In es, this message translates to:
  /// **'Añadir tarjeta'**
  String get mdAnadirTarjeta;

  /// No description provided for @mdSinCuentas.
  ///
  /// In es, this message translates to:
  /// **'Añade tus cuentas con el saldo que ves hoy en tu banco. Desde ahí, LEEP suma y resta lo que registras para saber cuánto tienes.'**
  String get mdSinCuentas;

  /// No description provided for @mdSinTarjetas.
  ///
  /// In es, this message translates to:
  /// **'Añade tus tarjetas con sus últimos 4 dígitos: así cada correo del banco cae en la suya y sabes cuánto debes.'**
  String get mdSinTarjetas;

  /// No description provided for @mdSinSaldo.
  ///
  /// In es, this message translates to:
  /// **'Sin saldo'**
  String get mdSinSaldo;

  /// No description provided for @mdPlazoFijo.
  ///
  /// In es, this message translates to:
  /// **'Plazo fijo'**
  String get mdPlazoFijo;

  /// No description provided for @mdCorriente.
  ///
  /// In es, this message translates to:
  /// **'Día a día'**
  String get mdCorriente;

  /// No description provided for @mdAhorro.
  ///
  /// In es, this message translates to:
  /// **'Ahorro'**
  String get mdAhorro;

  /// No description provided for @mdEfectivo.
  ///
  /// In es, this message translates to:
  /// **'Efectivo'**
  String get mdEfectivo;

  /// No description provided for @mdCredito.
  ///
  /// In es, this message translates to:
  /// **'Crédito'**
  String get mdCredito;

  /// No description provided for @mdDebito.
  ///
  /// In es, this message translates to:
  /// **'Débito'**
  String get mdDebito;

  /// No description provided for @mdDebitoTitulo.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas de débito'**
  String get mdDebitoTitulo;

  /// No description provided for @mdDebitoNota.
  ///
  /// In es, this message translates to:
  /// **'Una tarjeta de débito usa la plata de su cuenta: no lleva saldo propio.'**
  String get mdDebitoNota;

  /// No description provided for @mdDebesHoy.
  ///
  /// In es, this message translates to:
  /// **'Debes hoy'**
  String get mdDebesHoy;

  /// No description provided for @mdLineaLibre.
  ///
  /// In es, this message translates to:
  /// **'{libre} libres de tu línea de {linea}'**
  String mdLineaLibre(String libre, String linea);

  /// No description provided for @mdPagasEl.
  ///
  /// In es, this message translates to:
  /// **'Pagas el {fecha} · {n, plural, =0{hoy} =1{mañana} other{en {n} días}}'**
  String mdPagasEl(String fecha, int n);

  /// No description provided for @mdRegistrarPago.
  ///
  /// In es, this message translates to:
  /// **'Registrar pago'**
  String get mdRegistrarPago;

  /// No description provided for @mdVerDetalle.
  ///
  /// In es, this message translates to:
  /// **'Ver detalle'**
  String get mdVerDetalle;

  /// No description provided for @mdCicloEnCurso.
  ///
  /// In es, this message translates to:
  /// **'Ciclo en curso: consumos y pagos'**
  String get mdCicloEnCurso;

  /// No description provided for @mdEditarCuenta.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get mdEditarCuenta;

  /// No description provided for @mdNuevaCuenta.
  ///
  /// In es, this message translates to:
  /// **'Nueva cuenta'**
  String get mdNuevaCuenta;

  /// No description provided for @mdNuevaTarjeta.
  ///
  /// In es, this message translates to:
  /// **'Nueva tarjeta'**
  String get mdNuevaTarjeta;

  /// No description provided for @mdNuevaSub.
  ///
  /// In es, this message translates to:
  /// **'Con el saldo que ves hoy en tu banco. Si no lo sabes, déjalo vacío: queda como desconocido, nunca como cero.'**
  String get mdNuevaSub;

  /// No description provided for @mdNombreHint.
  ///
  /// In es, this message translates to:
  /// **'Cuenta sueldo, Visa Oro…'**
  String get mdNombreHint;

  /// No description provided for @mdBanco.
  ///
  /// In es, this message translates to:
  /// **'Banco'**
  String get mdBanco;

  /// No description provided for @mdTipo.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get mdTipo;

  /// No description provided for @mdUltimos4.
  ///
  /// In es, this message translates to:
  /// **'Últimos 4 dígitos'**
  String get mdUltimos4;

  /// No description provided for @mdUltimos4Ayuda.
  ///
  /// In es, this message translates to:
  /// **'Es lo que conecta cada correo del banco con esta cuenta.'**
  String get mdUltimos4Ayuda;

  /// No description provided for @mdSaldoHoy.
  ///
  /// In es, this message translates to:
  /// **'Saldo de hoy'**
  String get mdSaldoHoy;

  /// No description provided for @mdSaldoAyuda.
  ///
  /// In es, this message translates to:
  /// **'El saldo inicial no cuenta como ingreso. Lo que registres después con fecha anterior no lo cambia.'**
  String get mdSaldoAyuda;

  /// No description provided for @mdDeudaHoy.
  ///
  /// In es, this message translates to:
  /// **'Deuda de hoy'**
  String get mdDeudaHoy;

  /// No description provided for @mdDeudaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Lo que debes hoy en la tarjeta, según tu banco. Vacío arranca en cero y suma lo que llega por el correo.'**
  String get mdDeudaAyuda;

  /// No description provided for @mdLinea.
  ///
  /// In es, this message translates to:
  /// **'Línea de crédito'**
  String get mdLinea;

  /// No description provided for @mdDiaCierre.
  ///
  /// In es, this message translates to:
  /// **'Día de cierre'**
  String get mdDiaCierre;

  /// No description provided for @mdDiaPago.
  ///
  /// In es, this message translates to:
  /// **'Día de pago'**
  String get mdDiaPago;

  /// No description provided for @mdActiva.
  ///
  /// In es, this message translates to:
  /// **'Activa'**
  String get mdActiva;

  /// No description provided for @mdNoEsMio.
  ///
  /// In es, this message translates to:
  /// **'Este dinero no es mío'**
  String get mdNoEsMio;

  /// No description provided for @mdNoEsMioSub.
  ///
  /// In es, this message translates to:
  /// **'Para cuentas que operas pero son de otra persona. Sus operaciones no se registran.'**
  String get mdNoEsMioSub;

  /// No description provided for @mdCuentaCreada.
  ///
  /// In es, this message translates to:
  /// **'Cuenta añadida.'**
  String get mdCuentaCreada;

  /// No description provided for @mdCuentaGuardada.
  ///
  /// In es, this message translates to:
  /// **'Cuenta guardada.'**
  String get mdCuentaGuardada;

  /// No description provided for @mdAnulados.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Se quitó 1 movimiento de tus totales.} other{Se quitaron {n} movimientos de tus totales.}}'**
  String mdAnulados(int n);

  /// No description provided for @mdSaldo.
  ///
  /// In es, this message translates to:
  /// **'Saldo'**
  String get mdSaldo;

  /// No description provided for @mdSinSaldoTexto.
  ///
  /// In es, this message translates to:
  /// **'Esta cuenta no tiene saldo inicial: no suma a tu patrimonio ni a «Libre para ti». Ponle el saldo que ves hoy en tu banco.'**
  String get mdSinSaldoTexto;

  /// No description provided for @mdSaldoInicial.
  ///
  /// In es, this message translates to:
  /// **'Saldo inicial · {cuando}'**
  String mdSaldoInicial(String cuando);

  /// No description provided for @mdSaldoVerificado.
  ///
  /// In es, this message translates to:
  /// **'Saldo verificado · {cuando}'**
  String mdSaldoVerificado(String cuando);

  /// No description provided for @mdSinDeudaInicial.
  ///
  /// In es, this message translates to:
  /// **'Sin deuda inicial'**
  String get mdSinDeudaInicial;

  /// No description provided for @mdDesdeEntonces.
  ///
  /// In es, this message translates to:
  /// **'Movimientos desde entonces'**
  String get mdDesdeEntonces;

  /// No description provided for @mdMovimientosN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{ninguno} =1{1 movimiento} other{{n} movimientos}}'**
  String mdMovimientosN(int n);

  /// No description provided for @mdAnteriores.
  ///
  /// In es, this message translates to:
  /// **'Registros anteriores'**
  String get mdAnteriores;

  /// No description provided for @mdAnterioresSaldo.
  ///
  /// In es, this message translates to:
  /// **'no mueven el saldo: ya estaban en él'**
  String get mdAnterioresSaldo;

  /// No description provided for @mdAnterioresDeuda.
  ///
  /// In es, this message translates to:
  /// **'ya estaban en tu deuda'**
  String get mdAnterioresDeuda;

  /// No description provided for @mdNoConsulta.
  ///
  /// In es, this message translates to:
  /// **'Saldo inicial más lo que registraste. No es una consulta a tu banco.'**
  String get mdNoConsulta;

  /// No description provided for @mdConfirmarSaldo.
  ///
  /// In es, this message translates to:
  /// **'Confirmar saldo'**
  String get mdConfirmarSaldo;

  /// No description provided for @mdPonerSaldo.
  ///
  /// In es, this message translates to:
  /// **'Poner saldo'**
  String get mdPonerSaldo;

  /// No description provided for @mdConfirmarTexto.
  ///
  /// In es, this message translates to:
  /// **'Escribe lo que ves hoy en tu banco. Pasa a ser el punto de partida: lo anterior ya no lo mueve.'**
  String get mdConfirmarTexto;

  /// No description provided for @mdSaldoConfirmado.
  ///
  /// In es, this message translates to:
  /// **'Saldo verificado.'**
  String get mdSaldoConfirmado;

  /// No description provided for @mdUltimosMovimientos.
  ///
  /// In es, this message translates to:
  /// **'Últimos movimientos'**
  String get mdUltimosMovimientos;

  /// No description provided for @mdTransferirSub.
  ///
  /// In es, this message translates to:
  /// **'Entre tus cuentas: no es ingreso ni gasto.'**
  String get mdTransferirSub;

  /// No description provided for @mdPagoSub.
  ///
  /// In es, this message translates to:
  /// **'Baja tu deuda y tu cuenta. No es un gasto nuevo: las compras ya contaron.'**
  String get mdPagoSub;

  /// No description provided for @mdTarjeta.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta'**
  String get mdTarjeta;

  /// No description provided for @mdDesde.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get mdDesde;

  /// No description provided for @mdHacia.
  ///
  /// In es, this message translates to:
  /// **'Hacia'**
  String get mdHacia;

  /// No description provided for @mdTodoLoQueDebes.
  ///
  /// In es, this message translates to:
  /// **'Todo lo que debes: {monto}'**
  String mdTodoLoQueDebes(String monto);

  /// No description provided for @mdMismaCuenta.
  ///
  /// In es, this message translates to:
  /// **'Elige dos cuentas distintas.'**
  String get mdMismaCuenta;

  /// No description provided for @mdPagoRegistrado.
  ///
  /// In es, this message translates to:
  /// **'Pago registrado.'**
  String get mdPagoRegistrado;

  /// No description provided for @mdTransferenciaRegistrada.
  ///
  /// In es, this message translates to:
  /// **'Transferencia registrada.'**
  String get mdTransferenciaRegistrada;

  /// No description provided for @metAlDia.
  ///
  /// In es, this message translates to:
  /// **'Al día: este mes llevas {monto}'**
  String metAlDia(String monto);

  /// No description provided for @metAlMes.
  ///
  /// In es, this message translates to:
  /// **'Al mes'**
  String get metAlMes;

  /// No description provided for @metAnotado.
  ///
  /// In es, this message translates to:
  /// **'Aporte anotado.'**
  String get metAnotado;

  /// No description provided for @metAportar.
  ///
  /// In es, this message translates to:
  /// **'Aportar'**
  String get metAportar;

  /// No description provided for @metAportarA.
  ///
  /// In es, this message translates to:
  /// **'Aportar a {meta}'**
  String metAportarA(String meta);

  /// No description provided for @metAportaste.
  ///
  /// In es, this message translates to:
  /// **'Aportaste {aportado} de {plan}'**
  String metAportaste(String aportado, String plan);

  /// No description provided for @metAporte.
  ///
  /// In es, this message translates to:
  /// **'Aporte'**
  String get metAporte;

  /// No description provided for @metAporteMovido.
  ///
  /// In es, this message translates to:
  /// **'Aporte · movido a otra cuenta'**
  String get metAporteMovido;

  /// No description provided for @metArchivar.
  ///
  /// In es, this message translates to:
  /// **'Archivar'**
  String get metArchivar;

  /// No description provided for @metComoSeCompone.
  ///
  /// In es, this message translates to:
  /// **'Cómo se compone'**
  String get metComoSeCompone;

  /// No description provided for @metComposicion.
  ///
  /// In es, this message translates to:
  /// **'{reservado} reservado · {aportado} aportado'**
  String metComposicion(String reservado, String aportado);

  /// No description provided for @metCreada.
  ///
  /// In es, this message translates to:
  /// **'Meta creada.'**
  String get metCreada;

  /// No description provided for @metCuanto.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto necesitas?'**
  String get metCuanto;

  /// No description provided for @metDe.
  ///
  /// In es, this message translates to:
  /// **'de {monto}'**
  String metDe(String monto);

  /// No description provided for @metDeObjetivo.
  ///
  /// In es, this message translates to:
  /// **'{ahorrado} de {objetivo}'**
  String metDeObjetivo(String ahorrado, String objetivo);

  /// No description provided for @metEditar.
  ///
  /// In es, this message translates to:
  /// **'Editar meta'**
  String get metEditar;

  /// No description provided for @metEn1Anio.
  ///
  /// In es, this message translates to:
  /// **'En 1 año'**
  String get metEn1Anio;

  /// No description provided for @metEn2Anios.
  ///
  /// In es, this message translates to:
  /// **'En 2 años'**
  String get metEn2Anios;

  /// No description provided for @metEn6Meses.
  ///
  /// In es, this message translates to:
  /// **'En 6 meses'**
  String get metEn6Meses;

  /// No description provided for @metEnCuenta.
  ///
  /// In es, this message translates to:
  /// **'En la cuenta'**
  String get metEnCuenta;

  /// No description provided for @metEsteMesLlevas.
  ///
  /// In es, this message translates to:
  /// **'Este mes llevas {monto}'**
  String metEsteMesLlevas(String monto);

  /// No description provided for @metGuardada.
  ///
  /// In es, this message translates to:
  /// **'Meta guardada.'**
  String get metGuardada;

  /// No description provided for @metHacerPrincipal.
  ///
  /// In es, this message translates to:
  /// **'Hacer principal'**
  String get metHacerPrincipal;

  /// No description provided for @metIdeaCasa.
  ///
  /// In es, this message translates to:
  /// **'Casa propia'**
  String get metIdeaCasa;

  /// No description provided for @metIdeaEmergencia.
  ///
  /// In es, this message translates to:
  /// **'Fondo de emergencia'**
  String get metIdeaEmergencia;

  /// No description provided for @metIdeaEquipo.
  ///
  /// In es, this message translates to:
  /// **'Laptop nueva'**
  String get metIdeaEquipo;

  /// No description provided for @metIdeaViaje.
  ///
  /// In es, this message translates to:
  /// **'Viaje'**
  String get metIdeaViaje;

  /// No description provided for @metIdeas.
  ///
  /// In es, this message translates to:
  /// **'Ideas'**
  String get metIdeas;

  /// No description provided for @metImpulsoDe.
  ///
  /// In es, this message translates to:
  /// **'Impulso de {mes}'**
  String metImpulsoDe(String mes);

  /// No description provided for @metLiberar.
  ///
  /// In es, this message translates to:
  /// **'Liberar'**
  String get metLiberar;

  /// No description provided for @metLogradas.
  ///
  /// In es, this message translates to:
  /// **'Logradas'**
  String get metLogradas;

  /// No description provided for @metModoAnotar.
  ///
  /// In es, this message translates to:
  /// **'Solo anotar'**
  String get metModoAnotar;

  /// No description provided for @metModoAnotarSinCuentas.
  ///
  /// In es, this message translates to:
  /// **'Lo anotamos como aporte. Cuando agregues tus cuentas podrás reservarlo en una.'**
  String get metModoAnotarSinCuentas;

  /// No description provided for @metModoAnotarTexto.
  ///
  /// In es, this message translates to:
  /// **'Lo anotamos como aporte sin tocar tus cuentas: ya lo moviste por tu lado.'**
  String get metModoAnotarTexto;

  /// No description provided for @metModoMover.
  ///
  /// In es, this message translates to:
  /// **'Mover'**
  String get metModoMover;

  /// No description provided for @metModoMoverTexto.
  ///
  /// In es, this message translates to:
  /// **'Registramos una transferencia entre tus cuentas y la contamos como aporte.'**
  String get metModoMoverTexto;

  /// No description provided for @metModoReservar.
  ///
  /// In es, this message translates to:
  /// **'Reservar'**
  String get metModoReservar;

  /// No description provided for @metModoReservarTexto.
  ///
  /// In es, this message translates to:
  /// **'La plata se queda en tu cuenta, pero ya tiene destino: deja de contar como libre.'**
  String get metModoReservarTexto;

  /// No description provided for @metMovido.
  ///
  /// In es, this message translates to:
  /// **'Aporte movido.'**
  String get metMovido;

  /// No description provided for @metMovimientos.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get metMovimientos;

  /// No description provided for @metNombreHint.
  ///
  /// In es, this message translates to:
  /// **'¿Para qué ahorras?'**
  String get metNombreHint;

  /// No description provided for @metNotaPorMes.
  ///
  /// In es, this message translates to:
  /// **'Son {monto} al mes durante {n, plural, =1{1 mes} other{{n} meses}}.'**
  String metNotaPorMes(String monto, int n);

  /// No description provided for @metNotaSinFecha.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha, avanzas a tu ritmo.'**
  String get metNotaSinFecha;

  /// No description provided for @metNotaSinMonto.
  ///
  /// In es, this message translates to:
  /// **'Ponle un monto y te decimos cuánto apartar al mes.'**
  String get metNotaSinMonto;

  /// No description provided for @metNueva.
  ///
  /// In es, this message translates to:
  /// **'Nueva meta'**
  String get metNueva;

  /// No description provided for @metNuevaSub.
  ///
  /// In es, this message translates to:
  /// **'Ponle nombre, monto y, si quieres, una fecha.'**
  String get metNuevaSub;

  /// No description provided for @metParaCuando.
  ///
  /// In es, this message translates to:
  /// **'¿Para cuándo?'**
  String get metParaCuando;

  /// No description provided for @metParaSalto.
  ///
  /// In es, this message translates to:
  /// **'Faltan {monto} para el próximo salto'**
  String metParaSalto(String monto);

  /// No description provided for @metPorPrioridad.
  ///
  /// In es, this message translates to:
  /// **'Por prioridad'**
  String get metPorPrioridad;

  /// No description provided for @metReserva.
  ///
  /// In es, this message translates to:
  /// **'Reserva'**
  String get metReserva;

  /// No description provided for @metReservado.
  ///
  /// In es, this message translates to:
  /// **'Reservado para tu meta.'**
  String get metReservado;

  /// No description provided for @metReservadoT.
  ///
  /// In es, this message translates to:
  /// **'Reservado'**
  String get metReservadoT;

  /// No description provided for @metSalioDeCuentas.
  ///
  /// In es, this message translates to:
  /// **'Ya salió de tus cuentas'**
  String get metSalioDeCuentas;

  /// No description provided for @metSigueEnCuentas.
  ///
  /// In es, this message translates to:
  /// **'Sigue en tus cuentas'**
  String get metSigueEnCuentas;

  /// No description provided for @metSinAporteMes.
  ///
  /// In es, this message translates to:
  /// **'Este mes todavía no aportas'**
  String get metSinAporteMes;

  /// No description provided for @metSinFecha.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha'**
  String get metSinFecha;

  /// No description provided for @metSinMetasTexto.
  ///
  /// In es, this message translates to:
  /// **'Una meta le da destino a lo que apartas. Empieza con una.'**
  String get metSinMetasTexto;

  /// No description provided for @metTeFalta.
  ///
  /// In es, this message translates to:
  /// **'Te faltan {monto} este mes'**
  String metTeFalta(String monto);

  /// No description provided for @metTusOtras.
  ///
  /// In es, this message translates to:
  /// **'Tus otras metas'**
  String get metTusOtras;

  /// No description provided for @mdReservado.
  ///
  /// In es, this message translates to:
  /// **'{monto} reservado para metas'**
  String mdReservado(String monto);

  /// No description provided for @mdLibreEnCuenta.
  ///
  /// In es, this message translates to:
  /// **'Libre'**
  String get mdLibreEnCuenta;

  /// No description provided for @actDetalle.
  ///
  /// In es, this message translates to:
  /// **'Detalle del movimiento'**
  String get actDetalle;

  /// No description provided for @actSinIdentificar.
  ///
  /// In es, this message translates to:
  /// **'Sin identificar'**
  String get actSinIdentificar;

  /// No description provided for @actDelCorreo.
  ///
  /// In es, this message translates to:
  /// **'Del correo'**
  String get actDelCorreo;

  /// No description provided for @actAMano.
  ///
  /// In es, this message translates to:
  /// **'A mano'**
  String get actAMano;

  /// No description provided for @actPorRevisar.
  ///
  /// In es, this message translates to:
  /// **'Por revisar'**
  String get actPorRevisar;

  /// No description provided for @actCategoria.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get actCategoria;

  /// No description provided for @actSinCategoria.
  ///
  /// In es, this message translates to:
  /// **'Sin clasificar'**
  String get actSinCategoria;

  /// No description provided for @actSubcategoria.
  ///
  /// In es, this message translates to:
  /// **'Subcategoría'**
  String get actSubcategoria;

  /// No description provided for @actMedioPago.
  ///
  /// In es, this message translates to:
  /// **'Medio de pago'**
  String get actMedioPago;

  /// No description provided for @actHacia.
  ///
  /// In es, this message translates to:
  /// **'Hacia'**
  String get actHacia;

  /// No description provided for @actEnTuEquilibrio.
  ///
  /// In es, this message translates to:
  /// **'En tu equilibrio'**
  String get actEnTuEquilibrio;

  /// No description provided for @actRelaciones.
  ///
  /// In es, this message translates to:
  /// **'Relaciones y estado'**
  String get actRelaciones;

  /// No description provided for @actVerificacion.
  ///
  /// In es, this message translates to:
  /// **'Verificación'**
  String get actVerificacion;

  /// No description provided for @actVerificado.
  ///
  /// In es, this message translates to:
  /// **'Confirmado'**
  String get actVerificado;

  /// No description provided for @actOrigen.
  ///
  /// In es, this message translates to:
  /// **'Origen'**
  String get actOrigen;

  /// No description provided for @actOrigenCorreo.
  ///
  /// In es, this message translates to:
  /// **'Correo del banco'**
  String get actOrigenCorreo;

  /// No description provided for @actOrigenCorreoDe.
  ///
  /// In es, this message translates to:
  /// **'Correo de {banco}'**
  String actOrigenCorreoDe(String banco);

  /// No description provided for @actOrigenManual.
  ///
  /// In es, this message translates to:
  /// **'Registrado a mano'**
  String get actOrigenManual;

  /// No description provided for @actOperacion.
  ///
  /// In es, this message translates to:
  /// **'N.º de operación'**
  String get actOperacion;

  /// No description provided for @actRecurrente.
  ///
  /// In es, this message translates to:
  /// **'Recurrente'**
  String get actRecurrente;

  /// No description provided for @actSi.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get actSi;

  /// No description provided for @actNota.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get actNota;

  /// No description provided for @actPorQueRevisar.
  ///
  /// In es, this message translates to:
  /// **'Por qué revisarlo'**
  String get actPorQueRevisar;

  /// No description provided for @actEditar.
  ///
  /// In es, this message translates to:
  /// **'Editar movimiento'**
  String get actEditar;

  /// No description provided for @tmGasto.
  ///
  /// In es, this message translates to:
  /// **'Gasto'**
  String get tmGasto;

  /// No description provided for @tmIngreso.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get tmIngreso;

  /// No description provided for @tmTransferencia.
  ///
  /// In es, this message translates to:
  /// **'Transferencia'**
  String get tmTransferencia;

  /// No description provided for @tmPagoTarjeta.
  ///
  /// In es, this message translates to:
  /// **'Pago de tarjeta'**
  String get tmPagoTarjeta;

  /// No description provided for @tmDevolucion.
  ///
  /// In es, this message translates to:
  /// **'Devolución'**
  String get tmDevolucion;

  /// No description provided for @tmRetiroEfectivo.
  ///
  /// In es, this message translates to:
  /// **'Retiro de efectivo'**
  String get tmRetiroEfectivo;

  /// No description provided for @tmAporteInversion.
  ///
  /// In es, this message translates to:
  /// **'Aporte a inversión'**
  String get tmAporteInversion;

  /// No description provided for @tmRetiroInversion.
  ///
  /// In es, this message translates to:
  /// **'Retiro de inversión'**
  String get tmRetiroInversion;

  /// No description provided for @tmComision.
  ///
  /// In es, this message translates to:
  /// **'Comisión'**
  String get tmComision;

  /// No description provided for @actBuscar.
  ///
  /// In es, this message translates to:
  /// **'Comercio, categoría o monto'**
  String get actBuscar;

  /// No description provided for @actLimpiarBusqueda.
  ///
  /// In es, this message translates to:
  /// **'Borrar búsqueda'**
  String get actLimpiarBusqueda;

  /// No description provided for @actResultados.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 movimiento} other{{n} movimientos}}'**
  String actResultados(int n);

  /// No description provided for @actQuitarFiltros.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtros'**
  String get actQuitarFiltros;

  /// No description provided for @actVacioMesTitulo.
  ///
  /// In es, this message translates to:
  /// **'Sin movimientos este mes'**
  String get actVacioMesTitulo;

  /// No description provided for @actVacioMesTexto.
  ///
  /// In es, this message translates to:
  /// **'Cuando llegue un correo de tu banco o registres algo, aparece aquí.'**
  String get actVacioMesTexto;

  /// No description provided for @actVacioTitulo.
  ///
  /// In es, this message translates to:
  /// **'Nada con esos filtros'**
  String get actVacioTitulo;

  /// No description provided for @actVacioTexto.
  ///
  /// In es, this message translates to:
  /// **'Prueba con otra búsqueda o quita los filtros.'**
  String get actVacioTexto;

  /// No description provided for @actMesAnterior.
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get actMesAnterior;

  /// No description provided for @actMesSiguiente.
  ///
  /// In es, this message translates to:
  /// **'Mes siguiente'**
  String get actMesSiguiente;

  /// No description provided for @actMesEste.
  ///
  /// In es, this message translates to:
  /// **'{mes} · este mes'**
  String actMesEste(String mes);

  /// No description provided for @actPorRevisarN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 movimiento por revisar} other{{n} movimientos por revisar}}'**
  String actPorRevisarN(int n);

  /// No description provided for @actPorRevisarTexto.
  ///
  /// In es, this message translates to:
  /// **'Llegaron del correo sin una categoría segura.'**
  String get actPorRevisarTexto;

  /// No description provided for @actFiltros.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get actFiltros;

  /// No description provided for @actFiltrosN.
  ///
  /// In es, this message translates to:
  /// **'Filtros · {n}'**
  String actFiltrosN(int n);

  /// No description provided for @actFecha.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get actFecha;

  /// No description provided for @actTodoElMes.
  ///
  /// In es, this message translates to:
  /// **'Todo el mes'**
  String get actTodoElMes;

  /// No description provided for @actUltimos7.
  ///
  /// In es, this message translates to:
  /// **'Últimos 7 días'**
  String get actUltimos7;

  /// No description provided for @actHoy.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get actHoy;

  /// No description provided for @actAyer.
  ///
  /// In es, this message translates to:
  /// **'Ayer'**
  String get actAyer;

  /// No description provided for @actTipo.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get actTipo;

  /// No description provided for @actTodo.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get actTodo;

  /// No description provided for @actGastos.
  ///
  /// In es, this message translates to:
  /// **'Gastos'**
  String get actGastos;

  /// No description provided for @actIngresos.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get actIngresos;

  /// No description provided for @actTransferencias.
  ///
  /// In es, this message translates to:
  /// **'Transferencias'**
  String get actTransferencias;

  /// No description provided for @actFuente.
  ///
  /// In es, this message translates to:
  /// **'Fuente'**
  String get actFuente;

  /// No description provided for @actTodas.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get actTodas;

  /// No description provided for @actParecidos.
  ///
  /// In es, this message translates to:
  /// **'{n} movimientos parecidos'**
  String actParecidos(int n);

  /// No description provided for @actParecidosTexto.
  ///
  /// In es, this message translates to:
  /// **'Mismo comercio y monto en días seguidos · revísalos'**
  String get actParecidosTexto;

  /// No description provided for @actViendoDuplicados.
  ///
  /// In es, this message translates to:
  /// **'Viendo posibles duplicados'**
  String get actViendoDuplicados;

  /// No description provided for @actVolverLista.
  ///
  /// In es, this message translates to:
  /// **'Toca para volver a la lista completa'**
  String get actVolverLista;

  /// No description provided for @selTitulo.
  ///
  /// In es, this message translates to:
  /// **'Elige la categoría'**
  String get selTitulo;

  /// No description provided for @selTexto.
  ///
  /// In es, this message translates to:
  /// **'Toca una categoría para ver sus subcategorías.'**
  String get selTexto;

  /// No description provided for @edComercio.
  ///
  /// In es, this message translates to:
  /// **'Comercio'**
  String get edComercio;

  /// No description provided for @edMonto.
  ///
  /// In es, this message translates to:
  /// **'Monto'**
  String get edMonto;

  /// No description provided for @edEquivale.
  ///
  /// In es, this message translates to:
  /// **'Equivale a {pen} (TC {tc})'**
  String edEquivale(String pen, String tc);

  /// No description provided for @edOpcional.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get edOpcional;

  /// No description provided for @edSuscripcion.
  ///
  /// In es, this message translates to:
  /// **'Es una suscripción'**
  String get edSuscripcion;

  /// No description provided for @edSuscripcionTexto.
  ///
  /// In es, this message translates to:
  /// **'Se cobra sola cada mes y aparece en Suscripciones.'**
  String get edSuscripcionTexto;

  /// No description provided for @edRecordar.
  ///
  /// In es, this message translates to:
  /// **'Recordar esta corrección'**
  String get edRecordar;

  /// No description provided for @edRecordarTexto.
  ///
  /// In es, this message translates to:
  /// **'La próxima compra en {comercio} se clasificará sola.'**
  String edRecordarTexto(String comercio);

  /// No description provided for @edRecordarTextoSin.
  ///
  /// In es, this message translates to:
  /// **'La próxima compra en este comercio se clasificará sola.'**
  String get edRecordarTextoSin;

  /// No description provided for @edDescartar.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get edDescartar;

  /// No description provided for @edGuardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get edGuardar;

  /// No description provided for @edCancelar.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get edCancelar;

  /// No description provided for @edElige.
  ///
  /// In es, this message translates to:
  /// **'Elige una categoría.'**
  String get edElige;

  /// No description provided for @edEligeCategoria.
  ///
  /// In es, this message translates to:
  /// **'Elegir categoría'**
  String get edEligeCategoria;

  /// No description provided for @edDescartarTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar este movimiento?'**
  String get edDescartarTitulo;

  /// No description provided for @edDescartarTexto.
  ///
  /// In es, this message translates to:
  /// **'Sale de tus totales. No se borra del todo: queda guardado para que el mismo correo no se vuelva a registrar.'**
  String get edDescartarTexto;

  /// No description provided for @motRevisaDatos.
  ///
  /// In es, this message translates to:
  /// **'Revisa que los datos estén bien.'**
  String get motRevisaDatos;

  /// No description provided for @motTransferencia.
  ///
  /// In es, this message translates to:
  /// **'Confirma si es un gasto, un préstamo o un aporte a inversión.'**
  String get motTransferencia;

  /// No description provided for @motSinCategoria.
  ///
  /// In es, this message translates to:
  /// **'Ninguna regla lo reconoce todavía. Elige su categoría y la próxima vez entra solo.'**
  String get motSinCategoria;

  /// No description provided for @motDevolucion.
  ///
  /// In es, this message translates to:
  /// **'Vincula la devolución con el gasto original si corresponde.'**
  String get motDevolucion;

  /// No description provided for @motSinCuenta.
  ///
  /// In es, this message translates to:
  /// **'No reconocimos la cuenta o tarjeta.'**
  String get motSinCuenta;

  /// No description provided for @motSinCuentaDe.
  ///
  /// In es, this message translates to:
  /// **'No reconocimos la cuenta o tarjeta {cuenta}.'**
  String motSinCuentaDe(String cuenta);

  /// No description provided for @motEntradaAjena.
  ///
  /// In es, this message translates to:
  /// **'Entró plata a tu cuenta desde {quien}.'**
  String motEntradaAjena(String quien);

  /// No description provided for @motSalidaAjena.
  ///
  /// In es, this message translates to:
  /// **'Salió hacia una cuenta que no es tuya: {quien}.'**
  String motSalidaAjena(String quien);

  /// No description provided for @revIntro.
  ///
  /// In es, this message translates to:
  /// **'Lo que ya tiene regla entró solo. Esto no la tiene todavía: cuando eliges la categoría, se vuelve regla y la próxima vez lo hace sin ti.'**
  String get revIntro;

  /// No description provided for @revReaplicar.
  ///
  /// In es, this message translates to:
  /// **'Reaplicar reglas'**
  String get revReaplicar;

  /// No description provided for @revNadaQueReaplicar.
  ///
  /// In es, this message translates to:
  /// **'No hubo nada que reclasificar.'**
  String get revNadaQueReaplicar;

  /// No description provided for @revResueltos.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 movimiento se resolvió solo.} other{{n} movimientos se resolvieron solos.}}'**
  String revResueltos(int n);

  /// No description provided for @revEntraronSolas.
  ///
  /// In es, this message translates to:
  /// **'Entraron solas'**
  String get revEntraronSolas;

  /// No description provided for @revEsteMes.
  ///
  /// In es, this message translates to:
  /// **'{n} este mes'**
  String revEsteMes(int n);

  /// No description provided for @revTodoEnOrden.
  ///
  /// In es, this message translates to:
  /// **'Todo en orden'**
  String get revTodoEnOrden;

  /// No description provided for @revTodoEnOrdenTexto.
  ///
  /// In es, this message translates to:
  /// **'Nada espera tu decisión. Las reglas que creaste ya trabajan solas.'**
  String get revTodoEnOrdenTexto;

  /// No description provided for @revSugerida.
  ///
  /// In es, this message translates to:
  /// **'Sugerida'**
  String get revSugerida;

  /// No description provided for @revSinSugerencia.
  ///
  /// In es, this message translates to:
  /// **'Sin sugerencia'**
  String get revSinSugerencia;

  /// No description provided for @revCambiar.
  ///
  /// In es, this message translates to:
  /// **'cambiar'**
  String get revCambiar;

  /// No description provided for @revElegir.
  ///
  /// In es, this message translates to:
  /// **'elegir'**
  String get revElegir;

  /// No description provided for @revEsMio.
  ///
  /// In es, this message translates to:
  /// **'Es mío, clasifícalo'**
  String get revEsMio;

  /// No description provided for @revNoEsMio.
  ///
  /// In es, this message translates to:
  /// **'No es mío'**
  String get revNoEsMio;

  /// No description provided for @revClasificado.
  ///
  /// In es, this message translates to:
  /// **'Listo: {categoria}. La próxima vez entra solo.'**
  String revClasificado(String categoria);

  /// No description provided for @regNuevoGasto.
  ///
  /// In es, this message translates to:
  /// **'Nuevo gasto'**
  String get regNuevoGasto;

  /// No description provided for @regNuevoIngreso.
  ///
  /// In es, this message translates to:
  /// **'Nuevo ingreso'**
  String get regNuevoIngreso;

  /// No description provided for @regSubGasto.
  ///
  /// In es, this message translates to:
  /// **'Lo que el banco no te avisa por correo.'**
  String get regSubGasto;

  /// No description provided for @regSubIngreso.
  ///
  /// In es, this message translates to:
  /// **'El banco no avisa cuando te cae el sueldo.'**
  String get regSubIngreso;

  /// No description provided for @regPaso.
  ///
  /// In es, this message translates to:
  /// **'Paso {n} de 2'**
  String regPaso(int n);

  /// No description provided for @regComoPagaste.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo pagaste?'**
  String get regComoPagaste;

  /// No description provided for @regDondeEntro.
  ///
  /// In es, this message translates to:
  /// **'¿Dónde entró?'**
  String get regDondeEntro;

  /// No description provided for @regEfectivo.
  ///
  /// In es, this message translates to:
  /// **'Efectivo'**
  String get regEfectivo;

  /// No description provided for @regSinCuentas.
  ///
  /// In es, this message translates to:
  /// **'Sin cuentas en esta moneda: queda anotado sin cuenta.'**
  String get regSinCuentas;

  /// No description provided for @regFecha.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get regFecha;

  /// No description provided for @regSiguiente.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get regSiguiente;

  /// No description provided for @regEscribeMonto.
  ///
  /// In es, this message translates to:
  /// **'Escribe un monto'**
  String get regEscribeMonto;

  /// No description provided for @regCambiar.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get regCambiar;

  /// No description provided for @regEfectivoNota.
  ///
  /// In es, this message translates to:
  /// **'En efectivo: cuenta como gasto del mes, pero no descuenta de ninguna cuenta porque Leep no lleva tu efectivo como saldo.'**
  String get regEfectivoNota;

  /// No description provided for @regEnQue.
  ///
  /// In es, this message translates to:
  /// **'¿En qué?'**
  String get regEnQue;

  /// No description provided for @regDeDonde.
  ///
  /// In es, this message translates to:
  /// **'¿De dónde?'**
  String get regDeDonde;

  /// No description provided for @regCategoriaNota.
  ///
  /// In es, this message translates to:
  /// **'Toca para ver todas las categorías'**
  String get regCategoriaNota;

  /// No description provided for @regLasDeSiempre.
  ///
  /// In es, this message translates to:
  /// **'Las de siempre'**
  String get regLasDeSiempre;

  /// No description provided for @regDonde.
  ///
  /// In es, this message translates to:
  /// **'Dónde'**
  String get regDonde;

  /// No description provided for @regConcepto.
  ///
  /// In es, this message translates to:
  /// **'Concepto'**
  String get regConcepto;

  /// No description provided for @regRegistrar.
  ///
  /// In es, this message translates to:
  /// **'Registrar gasto'**
  String get regRegistrar;

  /// No description provided for @regAnotar.
  ///
  /// In es, this message translates to:
  /// **'Anotar ingreso'**
  String get regAnotar;

  /// No description provided for @regAnotado.
  ///
  /// In es, this message translates to:
  /// **'Anotado: {monto}'**
  String regAnotado(String monto);

  /// No description provided for @regComercioEfectivo.
  ///
  /// In es, this message translates to:
  /// **'Gasto en efectivo'**
  String get regComercioEfectivo;

  /// No description provided for @regComercioGasto.
  ///
  /// In es, this message translates to:
  /// **'Gasto'**
  String get regComercioGasto;

  /// No description provided for @regComercioIngreso.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get regComercioIngreso;

  /// No description provided for @regSueldo.
  ///
  /// In es, this message translates to:
  /// **'Sueldo'**
  String get regSueldo;

  /// No description provided for @regQuincena.
  ///
  /// In es, this message translates to:
  /// **'Quincena'**
  String get regQuincena;

  /// No description provided for @regGratificacion.
  ///
  /// In es, this message translates to:
  /// **'Gratificación'**
  String get regGratificacion;

  /// No description provided for @regDividendos.
  ///
  /// In es, this message translates to:
  /// **'Dividendos'**
  String get regDividendos;

  /// No description provided for @regIntereses.
  ///
  /// In es, this message translates to:
  /// **'Intereses'**
  String get regIntereses;

  /// No description provided for @regAlquiler.
  ///
  /// In es, this message translates to:
  /// **'Alquiler'**
  String get regAlquiler;

  /// No description provided for @regFreelance.
  ///
  /// In es, this message translates to:
  /// **'Freelance'**
  String get regFreelance;

  /// No description provided for @regReembolso.
  ///
  /// In es, this message translates to:
  /// **'Reembolso'**
  String get regReembolso;

  /// No description provided for @regOtro.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get regOtro;

  /// No description provided for @catIntro.
  ///
  /// In es, this message translates to:
  /// **'Vienen {n} grupos con sus subcategorías de fábrica. Puedes crear las tuyas y decidir a qué categoría pertenece cada parte.'**
  String catIntro(int n);

  /// No description provided for @catCrear.
  ///
  /// In es, this message translates to:
  /// **'Crear'**
  String get catCrear;

  /// No description provided for @catNotaReglas.
  ///
  /// In es, this message translates to:
  /// **'Cuando corriges la categoría de un movimiento, esa corrección se guarda como regla — también si la categoría la creaste tú.'**
  String get catNotaReglas;

  /// No description provided for @catQueCrear.
  ///
  /// In es, this message translates to:
  /// **'¿Qué quieres crear?'**
  String get catQueCrear;

  /// No description provided for @catPrincipal.
  ///
  /// In es, this message translates to:
  /// **'Categoría principal'**
  String get catPrincipal;

  /// No description provided for @catPrincipalTexto.
  ///
  /// In es, this message translates to:
  /// **'Un grupo nuevo, con su límite en el presupuesto'**
  String get catPrincipalTexto;

  /// No description provided for @catSub.
  ///
  /// In es, this message translates to:
  /// **'Subcategoría'**
  String get catSub;

  /// No description provided for @catSubTexto.
  ///
  /// In es, this message translates to:
  /// **'Una parte dentro de una categoría que tú eliges'**
  String get catSubTexto;

  /// No description provided for @catPartes.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{sin partes} =1{1 parte} other{{n} partes}}'**
  String catPartes(int n);

  /// No description provided for @catSinPartes.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tiene partes.'**
  String get catSinPartes;

  /// No description provided for @catEditarGrupo.
  ///
  /// In es, this message translates to:
  /// **'Editar categoría'**
  String get catEditarGrupo;

  /// No description provided for @catEditarSub.
  ///
  /// In es, this message translates to:
  /// **'Editar subcategoría'**
  String get catEditarSub;

  /// No description provided for @catEmojiTexto.
  ///
  /// In es, this message translates to:
  /// **'Toca el círculo y escribe el emoji que quieras desde tu teclado.'**
  String get catEmojiTexto;

  /// No description provided for @catFaltaSub.
  ///
  /// In es, this message translates to:
  /// **'Elige su categoría y ponle nombre.'**
  String get catFaltaSub;

  /// No description provided for @catFaltaNombre.
  ///
  /// In es, this message translates to:
  /// **'Ponle un nombre.'**
  String get catFaltaNombre;

  /// No description provided for @catQuitarTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar «{nombre}»?'**
  String catQuitarTitulo(String nombre);

  /// No description provided for @catQuitarTexto.
  ///
  /// In es, this message translates to:
  /// **'Deja de aparecer al elegir una categoría. Los movimientos que ya la usan no cambian.'**
  String get catQuitarTexto;

  /// No description provided for @catQuitar.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get catQuitar;

  /// No description provided for @catQuitarSub.
  ///
  /// In es, this message translates to:
  /// **'Quitar esta subcategoría'**
  String get catQuitarSub;

  /// No description provided for @catSubNueva.
  ///
  /// In es, this message translates to:
  /// **'Nueva subcategoría'**
  String get catSubNueva;

  /// No description provided for @catGrupoNuevo.
  ///
  /// In es, this message translates to:
  /// **'Nueva categoría'**
  String get catGrupoNuevo;

  /// No description provided for @catPaso1.
  ///
  /// In es, this message translates to:
  /// **'1 · A qué categoría principal pertenece'**
  String get catPaso1;

  /// No description provided for @catPaso2.
  ///
  /// In es, this message translates to:
  /// **'2 · Cómo se llama'**
  String get catPaso2;

  /// No description provided for @catPaso3.
  ///
  /// In es, this message translates to:
  /// **'3 · Su emoji'**
  String get catPaso3;

  /// No description provided for @catSubHint.
  ///
  /// In es, this message translates to:
  /// **'Panadería, cochera, veterinaria…'**
  String get catSubHint;

  /// No description provided for @catColorDelGrupo.
  ///
  /// In es, this message translates to:
  /// **'El color lo pone la categoría principal: así las partes de un mismo grupo se leen juntas en el presupuesto.'**
  String get catColorDelGrupo;

  /// No description provided for @catCrearSub.
  ///
  /// In es, this message translates to:
  /// **'Crear subcategoría'**
  String get catCrearSub;

  /// No description provided for @catCrearGrupo.
  ///
  /// In es, this message translates to:
  /// **'Crear categoría'**
  String get catCrearGrupo;

  /// No description provided for @catComoSeLlama.
  ///
  /// In es, this message translates to:
  /// **'Cómo se llama'**
  String get catComoSeLlama;

  /// No description provided for @catGrupoHint.
  ///
  /// In es, this message translates to:
  /// **'Mascota, Estudios, Chibolos…'**
  String get catGrupoHint;

  /// No description provided for @catRenombrarNota.
  ///
  /// In es, this message translates to:
  /// **'Si le cambias el nombre, el cambio llega a los movimientos, reglas y límites que ya la usaban.'**
  String get catRenombrarNota;

  /// No description provided for @catSuEmoji.
  ///
  /// In es, this message translates to:
  /// **'Su emoji'**
  String get catSuEmoji;

  /// No description provided for @catSuColor.
  ///
  /// In es, this message translates to:
  /// **'Su color'**
  String get catSuColor;

  /// No description provided for @catMasColores.
  ///
  /// In es, this message translates to:
  /// **'Más colores'**
  String get catMasColores;

  /// No description provided for @catMenosColores.
  ///
  /// In es, this message translates to:
  /// **'Menos colores'**
  String get catMenosColores;

  /// No description provided for @subVacioTitulo.
  ///
  /// In es, this message translates to:
  /// **'Todavía no detectamos suscripciones'**
  String get subVacioTitulo;

  /// No description provided for @subVacioTexto.
  ///
  /// In es, this message translates to:
  /// **'Hace falta que un mismo cargo se repita unos meses con el mismo monto y cerca del mismo día. Sincroniza el correo y vuelve en un par de meses.'**
  String get subVacioTexto;

  /// No description provided for @subTodas.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get subTodas;

  /// No description provided for @subActivas.
  ///
  /// In es, this message translates to:
  /// **'Activas'**
  String get subActivas;

  /// No description provided for @subPuedeQueNo.
  ///
  /// In es, this message translates to:
  /// **'Puede que ya no'**
  String get subPuedeQueNo;

  /// No description provided for @subNota.
  ///
  /// In es, this message translates to:
  /// **'Salen de mirar tus cobros: una que deja de cobrarse deja de aparecer sola. Para sumar una, abre su movimiento y marca «Es una suscripción». Si el cobro ya está registrado como movimiento, no se suma otra vez.'**
  String get subNota;

  /// No description provided for @subFijo.
  ///
  /// In es, this message translates to:
  /// **'Fijo cada mes'**
  String get subFijo;

  /// No description provided for @subActivasN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 activa} other{{n} activas}}'**
  String subActivasN(int n);

  /// No description provided for @subAlAnio.
  ///
  /// In es, this message translates to:
  /// **'proyectado al año'**
  String get subAlAnio;

  /// No description provided for @subProximo.
  ///
  /// In es, this message translates to:
  /// **'próximo cobro'**
  String get subProximo;

  /// No description provided for @subProximoDe.
  ///
  /// In es, this message translates to:
  /// **'próximo: {nombre}'**
  String subProximoDe(String nombre);

  /// No description provided for @subDia.
  ///
  /// In es, this message translates to:
  /// **'Día {d}'**
  String subDia(int d);

  /// No description provided for @subOrigenTuya.
  ///
  /// In es, this message translates to:
  /// **'Tuya'**
  String get subOrigenTuya;

  /// No description provided for @subOrigenRegla.
  ///
  /// In es, this message translates to:
  /// **'Por regla'**
  String get subOrigenRegla;

  /// No description provided for @subOrigenDetectada.
  ///
  /// In es, this message translates to:
  /// **'Detectada'**
  String get subOrigenDetectada;

  /// No description provided for @subMensualDia.
  ///
  /// In es, this message translates to:
  /// **'Mensual · día ~{d}'**
  String subMensualDia(int d);

  /// No description provided for @subUltimo.
  ///
  /// In es, this message translates to:
  /// **'Último cobro {fecha}'**
  String subUltimo(String fecha);

  /// No description provided for @subAlAnioDe.
  ///
  /// In es, this message translates to:
  /// **'{monto} al año'**
  String subAlAnioDe(String monto);

  /// No description provided for @subSinCobrar.
  ///
  /// In es, this message translates to:
  /// **'{n} días sin cobrarte'**
  String subSinCobrar(int n);

  /// No description provided for @subCargos.
  ///
  /// In es, this message translates to:
  /// **'{cargos} cobros en {meses} meses'**
  String subCargos(int cargos, int meses);

  /// No description provided for @subVerCobros.
  ///
  /// In es, this message translates to:
  /// **'Ver sus cobros'**
  String get subVerCobros;

  /// No description provided for @subNoEs.
  ///
  /// In es, this message translates to:
  /// **'No es suscripción'**
  String get subNoEs;

  /// No description provided for @subYaNoLaTengo.
  ///
  /// In es, this message translates to:
  /// **'Ya no la tengo'**
  String get subYaNoLaTengo;

  /// No description provided for @subYaNoCuenta.
  ///
  /// In es, this message translates to:
  /// **'{nombre} ya no cuenta como suscripción.'**
  String subYaNoCuenta(String nombre);

  /// No description provided for @actEsSuscripcion.
  ///
  /// In es, this message translates to:
  /// **'Es una suscripción'**
  String get actEsSuscripcion;

  /// No description provided for @a11yIntro.
  ///
  /// In es, this message translates to:
  /// **'Todo lo de acá se aplica al instante y se queda guardado. Pruébalo y mira cómo cambia la app detrás.'**
  String get a11yIntro;

  /// No description provided for @a11yTamanio.
  ///
  /// In es, this message translates to:
  /// **'Tamaño de texto'**
  String get a11yTamanio;

  /// No description provided for @a11yTamanioSub.
  ///
  /// In es, this message translates to:
  /// **'Escala toda la interfaz, no solo las letras: los botones crecen con ella. Se suma a lo que ya pida tu teléfono.'**
  String get a11yTamanioSub;

  /// No description provided for @a11yNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get a11yNormal;

  /// No description provided for @a11yGrande.
  ///
  /// In es, this message translates to:
  /// **'Grande'**
  String get a11yGrande;

  /// No description provided for @a11yMuyGrande.
  ///
  /// In es, this message translates to:
  /// **'Muy grande'**
  String get a11yMuyGrande;

  /// No description provided for @a11yToque.
  ///
  /// In es, this message translates to:
  /// **'Áreas de toque grandes'**
  String get a11yToque;

  /// No description provided for @a11yToqueSub.
  ///
  /// In es, this message translates to:
  /// **'Filas y botones más altos, más fáciles de acertar'**
  String get a11yToqueSub;

  /// No description provided for @a11yEtiquetas.
  ///
  /// In es, this message translates to:
  /// **'Nombrar ingreso y gasto'**
  String get a11yEtiquetas;

  /// No description provided for @a11yEtiquetasSub.
  ///
  /// In es, this message translates to:
  /// **'No depender del color: cada movimiento dice si suma o resta'**
  String get a11yEtiquetasSub;

  /// No description provided for @a11yAnimaciones.
  ///
  /// In es, this message translates to:
  /// **'Animaciones'**
  String get a11yAnimaciones;

  /// No description provided for @a11yAnimacionesSub.
  ///
  /// In es, this message translates to:
  /// **'Las barras y anillos crecen al entrar. Apágalo si el movimiento te marea'**
  String get a11yAnimacionesSub;

  /// No description provided for @a11yPuesto.
  ///
  /// In es, this message translates to:
  /// **'Lo que ya viene puesto'**
  String get a11yPuesto;

  /// No description provided for @a11yPuesto1.
  ///
  /// In es, this message translates to:
  /// **'Ninguna cifra se explica solo con color: todo monto lleva signo y, si lo pides, la palabra «gasto» o «ingreso».'**
  String get a11yPuesto1;

  /// No description provided for @a11yPuesto2.
  ///
  /// In es, this message translates to:
  /// **'Cada botón de solo ícono tiene su nombre para el lector de pantalla.'**
  String get a11yPuesto2;

  /// No description provided for @a11yPuesto3.
  ///
  /// In es, this message translates to:
  /// **'Si tu teléfono pide «reducir movimiento», la app le hace caso sin que toques nada.'**
  String get a11yPuesto3;

  /// No description provided for @a11yPuesto4.
  ///
  /// In es, this message translates to:
  /// **'Cifras tabulares: una columna de montos nunca queda torcida.'**
  String get a11yPuesto4;

  /// No description provided for @a11yPuesto5.
  ///
  /// In es, this message translates to:
  /// **'El ojo de arriba tapa y destapa las cifras en cualquier pantalla, sin entrar acá.'**
  String get a11yPuesto5;

  /// No description provided for @a11yVerResumen.
  ///
  /// In es, this message translates to:
  /// **'Ver el resumen con estos ajustes'**
  String get a11yVerResumen;

  /// No description provided for @a11yEsGasto.
  ///
  /// In es, this message translates to:
  /// **'gasto'**
  String get a11yEsGasto;

  /// No description provided for @a11yEsIngreso.
  ///
  /// In es, this message translates to:
  /// **'ingreso'**
  String get a11yEsIngreso;

  /// No description provided for @fueIntro.
  ///
  /// In es, this message translates to:
  /// **'Lo que la app no calcula sola lo pide afuera. Estas son todas las fuentes que consulta hoy, y cada número de la app puede rastrearse hasta acá.'**
  String get fueIntro;

  /// No description provided for @fueConectado.
  ///
  /// In es, this message translates to:
  /// **'Conectado'**
  String get fueConectado;

  /// No description provided for @fueSinConectar.
  ///
  /// In es, this message translates to:
  /// **'Sin conectar'**
  String get fueSinConectar;

  /// No description provided for @fueEnUso.
  ///
  /// In es, this message translates to:
  /// **'En uso'**
  String get fueEnUso;

  /// No description provided for @fueEnReserva.
  ///
  /// In es, this message translates to:
  /// **'En reserva'**
  String get fueEnReserva;

  /// No description provided for @fueSinConsultar.
  ///
  /// In es, this message translates to:
  /// **'Sin consultar'**
  String get fueSinConsultar;

  /// No description provided for @fueNunca.
  ///
  /// In es, this message translates to:
  /// **'Todavía no'**
  String get fueNunca;

  /// No description provided for @fueCorreoDato.
  ///
  /// In es, this message translates to:
  /// **'Los correos de tus bancos'**
  String get fueCorreoDato;

  /// No description provided for @fueCorreoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Permiso de lectura y nada más: no puede escribir, enviar ni borrar.'**
  String get fueCorreoDetalle;

  /// No description provided for @fueSinRemitentes.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes remitentes activos, así que no trae nada.'**
  String get fueSinRemitentes;

  /// No description provided for @fueRemitentes.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Solo lee el remitente que tienes activo.} other{Solo lee los {n} remitentes que tienes activos.}}'**
  String fueRemitentes(int n);

  /// No description provided for @fueCorreoAlimenta.
  ///
  /// In es, this message translates to:
  /// **'Los movimientos'**
  String get fueCorreoAlimenta;

  /// No description provided for @fueCorreoCadencia.
  ///
  /// In es, this message translates to:
  /// **'Cuando tocas sincronizar'**
  String get fueCorreoCadencia;

  /// No description provided for @fueTcDato.
  ///
  /// In es, this message translates to:
  /// **'Tipo de cambio USD/PEN'**
  String get fueTcDato;

  /// No description provided for @fueTcDetalle.
  ///
  /// In es, this message translates to:
  /// **'La primera que se prueba. Gratuita y sin llave.'**
  String get fueTcDetalle;

  /// No description provided for @fueTcAlimenta.
  ///
  /// In es, this message translates to:
  /// **'El equivalente en soles'**
  String get fueTcAlimenta;

  /// No description provided for @fueTcCadencia.
  ///
  /// In es, this message translates to:
  /// **'Una vez al día, al leer el correo'**
  String get fueTcCadencia;

  /// No description provided for @fueRespaldoDato.
  ///
  /// In es, this message translates to:
  /// **'Tipo de cambio de respaldo'**
  String get fueRespaldoDato;

  /// No description provided for @fueRespaldoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Solo se consulta si la primera no respondió.'**
  String get fueRespaldoDetalle;

  /// No description provided for @fueRespaldoCadencia.
  ///
  /// In es, this message translates to:
  /// **'Solo si hace falta'**
  String get fueRespaldoCadencia;

  /// No description provided for @fueAlimenta.
  ///
  /// In es, this message translates to:
  /// **'Alimenta'**
  String get fueAlimenta;

  /// No description provided for @fueUltima.
  ///
  /// In es, this message translates to:
  /// **'Última lectura'**
  String get fueUltima;

  /// No description provided for @fueFrecuencia.
  ///
  /// In es, this message translates to:
  /// **'Frecuencia'**
  String get fueFrecuencia;

  /// No description provided for @fueOrigen.
  ///
  /// In es, this message translates to:
  /// **'Origen'**
  String get fueOrigen;

  /// No description provided for @fueOrden.
  ///
  /// In es, this message translates to:
  /// **'Orden de preferencia'**
  String get fueOrden;

  /// No description provided for @fueOrden1.
  ///
  /// In es, this message translates to:
  /// **'Lo guardado.'**
  String get fueOrden1;

  /// No description provided for @fueOrden1Sub.
  ///
  /// In es, this message translates to:
  /// **'Un gasto de marzo se valúa con el cambio de marzo, nunca con el de hoy.'**
  String get fueOrden1Sub;

  /// No description provided for @fueOrden2.
  ///
  /// In es, this message translates to:
  /// **'La fuente en línea.'**
  String get fueOrden2;

  /// No description provided for @fueOrden2Sub.
  ///
  /// In es, this message translates to:
  /// **'open.er-api.com primero; si no responde, frankfurter.app.'**
  String get fueOrden2Sub;

  /// No description provided for @fueOrden3.
  ///
  /// In es, this message translates to:
  /// **'El respaldo.'**
  String get fueOrden3;

  /// No description provided for @fueOrden3Sub.
  ///
  /// In es, this message translates to:
  /// **'Si no hay nada guardado ni red, se usa el valor de respaldo. Un importe sin convertir rompería todas las sumas del mes, así que nunca falla en silencio.'**
  String get fueOrden3Sub;

  /// No description provided for @fueActualizar.
  ///
  /// In es, this message translates to:
  /// **'Actualizar el tipo de cambio'**
  String get fueActualizar;

  /// No description provided for @fueActualizado.
  ///
  /// In es, this message translates to:
  /// **'Tipo de cambio de hoy guardado'**
  String get fueActualizado;

  /// No description provided for @fueSinRespuesta.
  ///
  /// In es, this message translates to:
  /// **'Ninguna fuente respondió. Se sigue usando el último guardado.'**
  String get fueSinRespuesta;

  /// No description provided for @fueNadaSale.
  ///
  /// In es, this message translates to:
  /// **'Estas fuentes son de entrada: la app no manda tus movimientos a ningún lado.'**
  String get fueNadaSale;

  /// No description provided for @perSinNombre.
  ///
  /// In es, this message translates to:
  /// **'Sin nombre todavía'**
  String get perSinNombre;

  /// No description provided for @perSinCuenta.
  ///
  /// In es, this message translates to:
  /// **'Sin cuenta de Google conectada'**
  String get perSinCuenta;

  /// No description provided for @perCompletada.
  ///
  /// In es, this message translates to:
  /// **'Información completada'**
  String get perCompletada;

  /// No description provided for @perLlenos.
  ///
  /// In es, this message translates to:
  /// **'{n} de {total}'**
  String perLlenos(int n, int total);

  /// No description provided for @perNota.
  ///
  /// In es, this message translates to:
  /// **'Estos datos son opcionales y se quedan en este teléfono. Sirven para ajustar el plan a tu situación.'**
  String get perNota;

  /// No description provided for @perPersonales.
  ///
  /// In es, this message translates to:
  /// **'Datos personales'**
  String get perPersonales;

  /// No description provided for @perNombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre preferido'**
  String get perNombre;

  /// No description provided for @perNombreHint.
  ///
  /// In es, this message translates to:
  /// **'Cómo quieres que te llamemos'**
  String get perNombreHint;

  /// No description provided for @perNacimiento.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento'**
  String get perNacimiento;

  /// No description provided for @perCiudad.
  ///
  /// In es, this message translates to:
  /// **'Ciudad'**
  String get perCiudad;

  /// No description provided for @perOcupacion.
  ///
  /// In es, this message translates to:
  /// **'Ocupación'**
  String get perOcupacion;

  /// No description provided for @perOcupacionHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. ingeniero, docente, estudiante'**
  String get perOcupacionHint;

  /// No description provided for @perFinanciera.
  ///
  /// In es, this message translates to:
  /// **'Información financiera'**
  String get perFinanciera;

  /// No description provided for @perIngreso.
  ///
  /// In es, this message translates to:
  /// **'Ingreso mensual aproximado'**
  String get perIngreso;

  /// No description provided for @perTipo.
  ///
  /// In es, this message translates to:
  /// **'Tipo de ingreso'**
  String get perTipo;

  /// No description provided for @perFijo.
  ///
  /// In es, this message translates to:
  /// **'Sueldo fijo'**
  String get perFijo;

  /// No description provided for @perVariable.
  ///
  /// In es, this message translates to:
  /// **'Variable'**
  String get perVariable;

  /// No description provided for @perMixto.
  ///
  /// In es, this message translates to:
  /// **'Mixto'**
  String get perMixto;

  /// No description provided for @perDiaPago.
  ///
  /// In es, this message translates to:
  /// **'Día de pago'**
  String get perDiaPago;

  /// No description provided for @perDiaPagoSub.
  ///
  /// In es, this message translates to:
  /// **'El ciclo mensual inicia en esta fecha'**
  String get perDiaPagoSub;

  /// No description provided for @perHogar.
  ///
  /// In es, this message translates to:
  /// **'Hogar'**
  String get perHogar;

  /// No description provided for @perConvivencia.
  ///
  /// In es, this message translates to:
  /// **'Convivencia'**
  String get perConvivencia;

  /// No description provided for @perSolo.
  ///
  /// In es, this message translates to:
  /// **'Solo'**
  String get perSolo;

  /// No description provided for @perPareja.
  ///
  /// In es, this message translates to:
  /// **'En pareja'**
  String get perPareja;

  /// No description provided for @perFamilia.
  ///
  /// In es, this message translates to:
  /// **'Con familia'**
  String get perFamilia;

  /// No description provided for @perDependientes.
  ///
  /// In es, this message translates to:
  /// **'Dependientes económicos'**
  String get perDependientes;

  /// No description provided for @perDependientesSub.
  ///
  /// In es, this message translates to:
  /// **'Personas a tu cargo'**
  String get perDependientesSub;

  /// No description provided for @perUnaMenos.
  ///
  /// In es, this message translates to:
  /// **'Una menos'**
  String get perUnaMenos;

  /// No description provided for @perUnaMas.
  ///
  /// In es, this message translates to:
  /// **'Una más'**
  String get perUnaMas;

  /// No description provided for @perBuscas.
  ///
  /// In es, this message translates to:
  /// **'Qué buscas con Leep'**
  String get perBuscas;

  /// No description provided for @perBuscasSub.
  ///
  /// In es, this message translates to:
  /// **'Elige las que quieras'**
  String get perBuscasSub;

  /// No description provided for @perObjSaber.
  ///
  /// In es, this message translates to:
  /// **'Saber en qué se me va'**
  String get perObjSaber;

  /// No description provided for @perObjAhorrar.
  ///
  /// In es, this message translates to:
  /// **'Ahorrar para algo'**
  String get perObjAhorrar;

  /// No description provided for @perObjDeudas.
  ///
  /// In es, this message translates to:
  /// **'Salir de deudas'**
  String get perObjDeudas;

  /// No description provided for @perObjInvertir.
  ///
  /// In es, this message translates to:
  /// **'Empezar a invertir'**
  String get perObjInvertir;

  /// No description provided for @perObjAntojos.
  ///
  /// In es, this message translates to:
  /// **'Gastar menos en antojos'**
  String get perObjAntojos;

  /// No description provided for @perGuardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get perGuardar;

  /// No description provided for @perTodoGuardado.
  ///
  /// In es, this message translates to:
  /// **'Todo guardado'**
  String get perTodoGuardado;

  /// No description provided for @perGuardado.
  ///
  /// In es, this message translates to:
  /// **'Perfil guardado'**
  String get perGuardado;

  /// No description provided for @perNota2.
  ///
  /// In es, this message translates to:
  /// **'Todo se guarda en este teléfono, como el resto de tus datos. No hay servidor al que mandarlo.'**
  String get perNota2;

  /// No description provided for @perCerrarSesion.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get perCerrarSesion;

  /// No description provided for @cajLema.
  ///
  /// In es, this message translates to:
  /// **'Da el siguiente salto.'**
  String get cajLema;

  /// No description provided for @cajCerrar.
  ///
  /// In es, this message translates to:
  /// **'Cerrar ajustes'**
  String get cajCerrar;

  /// No description provided for @cajApariencia.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get cajApariencia;

  /// No description provided for @cajIdioma.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get cajIdioma;

  /// No description provided for @cajClaroT.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get cajClaroT;

  /// No description provided for @cajAuto.
  ///
  /// In es, this message translates to:
  /// **'Auto'**
  String get cajAuto;

  /// No description provided for @cajOscuroT.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get cajOscuroT;

  /// No description provided for @cajClaro.
  ///
  /// In es, this message translates to:
  /// **'claro'**
  String get cajClaro;

  /// No description provided for @cajOscuro.
  ///
  /// In es, this message translates to:
  /// **'oscuro'**
  String get cajOscuro;

  /// No description provided for @cajTemaAuto.
  ///
  /// In es, this message translates to:
  /// **'Sigue a tu teléfono: ahora está en {modo}.'**
  String cajTemaAuto(String modo);

  /// No description provided for @cajTemaFijo.
  ///
  /// In es, this message translates to:
  /// **'Fijo en {modo}, pase lo que pase en tu teléfono.'**
  String cajTemaFijo(String modo);

  /// No description provided for @cajCorreo.
  ///
  /// In es, this message translates to:
  /// **'Avisos del banco por correo'**
  String get cajCorreo;

  /// No description provided for @cajCorreoNota.
  ///
  /// In es, this message translates to:
  /// **'Permiso de solo lectura. Leep nunca te pedirá la contraseña de tu correo.'**
  String get cajCorreoNota;

  /// No description provided for @cajSubRevision.
  ///
  /// In es, this message translates to:
  /// **'Lo que llegó del correo sin una categoría segura'**
  String get cajSubRevision;

  /// No description provided for @cajSubInsights.
  ///
  /// In es, this message translates to:
  /// **'Lo que vale la pena mirar este mes'**
  String get cajSubInsights;

  /// No description provided for @cajSubCategorias.
  ///
  /// In es, this message translates to:
  /// **'Organiza tus gastos a tu manera'**
  String get cajSubCategorias;

  /// No description provided for @cajSubSuscripciones.
  ///
  /// In es, this message translates to:
  /// **'Lo que se cobra solo cada mes'**
  String get cajSubSuscripciones;

  /// No description provided for @cajSubAjustes.
  ///
  /// In es, this message translates to:
  /// **'Remitentes, tarjetas y reglas'**
  String get cajSubAjustes;

  /// No description provided for @cajSubFuentes.
  ///
  /// In es, this message translates to:
  /// **'De dónde sale cada número'**
  String get cajSubFuentes;

  /// No description provided for @cajSubAccesibilidad.
  ///
  /// In es, this message translates to:
  /// **'Tamaño de texto y movimiento'**
  String get cajSubAccesibilidad;

  /// No description provided for @cajMonedas.
  ///
  /// In es, this message translates to:
  /// **'Monedas'**
  String get cajMonedas;

  /// No description provided for @cajMonedasNota.
  ///
  /// In es, this message translates to:
  /// **'Llevamos tus soles y tus dólares por separado. Cambia entre ellos desde aquí o desde el botón de arriba.'**
  String get cajMonedasNota;

  /// No description provided for @cajSoles.
  ///
  /// In es, this message translates to:
  /// **'Soles'**
  String get cajSoles;

  /// No description provided for @cajDolares.
  ///
  /// In es, this message translates to:
  /// **'Dólares'**
  String get cajDolares;

  /// No description provided for @cajCambioHoy.
  ///
  /// In es, this message translates to:
  /// **'Cambio de hoy'**
  String get cajCambioHoy;

  /// No description provided for @cajVerOnboarding.
  ///
  /// In es, this message translates to:
  /// **'Ver el onboarding'**
  String get cajVerOnboarding;

  /// No description provided for @ajCorreo.
  ///
  /// In es, this message translates to:
  /// **'Tu correo'**
  String get ajCorreo;

  /// No description provided for @ajCorreoNota.
  ///
  /// In es, this message translates to:
  /// **'La app solo lee los correos de los bancos que autorices. Nada más de tu bandeja se toca, y no puede escribir, enviar ni borrar nada.'**
  String get ajCorreoNota;

  /// No description provided for @ajConectaNota.
  ///
  /// In es, this message translates to:
  /// **'Conecta tu Gmail para que tus gastos se registren solos. Hasta entonces puedes usar la app registrando todo a mano.'**
  String get ajConectaNota;

  /// No description provided for @ajConectarGoogle.
  ///
  /// In es, this message translates to:
  /// **'Conectar con Google'**
  String get ajConectarGoogle;

  /// No description provided for @ajDesconectarTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Desconectar tu correo?'**
  String get ajDesconectarTitulo;

  /// No description provided for @ajDesconectarNota.
  ///
  /// In es, this message translates to:
  /// **'Se quita el permiso de lectura. Tus movimientos ya registrados se quedan en el teléfono: no se borra nada.'**
  String get ajDesconectarNota;

  /// No description provided for @ajCancelar.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get ajCancelar;

  /// No description provided for @ajDesconectar.
  ///
  /// In es, this message translates to:
  /// **'Desconectar'**
  String get ajDesconectar;

  /// No description provided for @ajSync.
  ///
  /// In es, this message translates to:
  /// **'Sincronización'**
  String get ajSync;

  /// No description provided for @ajSyncNota.
  ///
  /// In es, this message translates to:
  /// **'La sincronización normal revisa los últimos días. Si acabas de instalar la app, procesa un rango histórico para traer tus meses anteriores de una vez.'**
  String get ajSyncNota;

  /// No description provided for @ajDesde.
  ///
  /// In es, this message translates to:
  /// **'Desde {fecha}'**
  String ajDesde(String fecha);

  /// No description provided for @ajHasta.
  ///
  /// In es, this message translates to:
  /// **'Hasta {fecha}'**
  String ajHasta(String fecha);

  /// No description provided for @ajProcesando.
  ///
  /// In es, this message translates to:
  /// **'Procesando…'**
  String get ajProcesando;

  /// No description provided for @ajProcesar.
  ///
  /// In es, this message translates to:
  /// **'Procesar histórico'**
  String get ajProcesar;

  /// No description provided for @ajUltimaCorrida.
  ///
  /// In es, this message translates to:
  /// **'Última corrida'**
  String get ajUltimaCorrida;

  /// No description provided for @ajSyncFallo.
  ///
  /// In es, this message translates to:
  /// **'No se pudo sincronizar'**
  String get ajSyncFallo;

  /// No description provided for @ajTarjetas.
  ///
  /// In es, this message translates to:
  /// **'Qué tarjetas se registran'**
  String get ajTarjetas;

  /// No description provided for @ajTarjetasNota.
  ///
  /// In es, this message translates to:
  /// **'De fábrica solo se registran los consumos con tarjeta de crédito. Los correos de la tarjeta de débito se ignoran. Los Plin son la excepción que viene puesta: no son una compra con la tarjeta, es plata que le mandas a una persona.'**
  String get ajTarjetasNota;

  /// No description provided for @ajDebito.
  ///
  /// In es, this message translates to:
  /// **'Registrar también la tarjeta de débito'**
  String get ajDebito;

  /// No description provided for @ajTerceros.
  ///
  /// In es, this message translates to:
  /// **'Transferencias a otra persona'**
  String get ajTerceros;

  /// No description provided for @ajTercerosNota.
  ///
  /// In es, this message translates to:
  /// **'Qué hacer cuando envías dinero a alguien: tu mamá, un amigo, un proveedor. No aplica a las transferencias entre tus propias cuentas, que siempre son neutras.'**
  String get ajTercerosNota;

  /// No description provided for @ajTerIgnorar.
  ///
  /// In es, this message translates to:
  /// **'No registrarlas'**
  String get ajTerIgnorar;

  /// No description provided for @ajTerNeutro.
  ///
  /// In es, this message translates to:
  /// **'Registrar como movimiento interno'**
  String get ajTerNeutro;

  /// No description provided for @ajTerGasto.
  ///
  /// In es, this message translates to:
  /// **'Registrar como gasto'**
  String get ajTerGasto;

  /// No description provided for @ajTerIgnorarSub.
  ///
  /// In es, this message translates to:
  /// **'El correo se ignora. Es lo que viene de fábrica.'**
  String get ajTerIgnorarSub;

  /// No description provided for @ajTerNeutroSub.
  ///
  /// In es, this message translates to:
  /// **'Queda anotado pero no cuenta como gasto del mes.'**
  String get ajTerNeutroSub;

  /// No description provided for @ajTerGastoSub.
  ///
  /// In es, this message translates to:
  /// **'Cuenta como gasto y pasa por Del correo para revisarlo.'**
  String get ajTerGastoSub;

  /// No description provided for @ajReglas.
  ///
  /// In es, this message translates to:
  /// **'Reglas de clasificación'**
  String get ajReglas;

  /// No description provided for @ajReglasNota.
  ///
  /// In es, this message translates to:
  /// **'Se evalúan en orden de prioridad y gana la primera que calza. Las aprendidas salieron de correcciones tuyas.'**
  String get ajReglasNota;

  /// No description provided for @ajReglasCuenta.
  ///
  /// In es, this message translates to:
  /// **'{n} reglas · {a} aprendidas de tus correcciones'**
  String ajReglasCuenta(int n, int a);

  /// No description provided for @ajReglasTop.
  ///
  /// In es, this message translates to:
  /// **'Las que más trabajan'**
  String get ajReglasTop;

  /// No description provided for @ajRemitentes.
  ///
  /// In es, this message translates to:
  /// **'Remitentes autorizados'**
  String get ajRemitentes;

  /// No description provided for @ajRemitentesNota.
  ///
  /// In es, this message translates to:
  /// **'Solo se leen correos de estas direcciones. SOLO BANCOS: no agregues comercios como Rappi o tiendas. El gasto real es el que cobra el banco; si entrara también la boleta del comercio, la misma compra se contaría dos veces y tus totales saldrían inflados sin que nada avise.'**
  String get ajRemitentesNota;

  /// No description provided for @ajDatos.
  ///
  /// In es, this message translates to:
  /// **'Tus datos'**
  String get ajDatos;

  /// No description provided for @ajDatosNota.
  ///
  /// In es, this message translates to:
  /// **'Todo lo que ves en esta app vive solo en este teléfono, en una base de datos local. No hay servidor, no hay cuenta que crear y nada se sube a ningún lado. Los correos se leen directamente desde Gmail con el permiso que le diste, se procesan aquí mismo y no se guardan: de cada uno solo queda el movimiento que generó.'**
  String get ajDatosNota;

  /// No description provided for @ajBorrarTodo.
  ///
  /// In es, this message translates to:
  /// **'Borrar todo y empezar de cero'**
  String get ajBorrarTodo;

  /// No description provided for @ajBorrarTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar todo?'**
  String get ajBorrarTitulo;

  /// No description provided for @ajBorrarNota.
  ///
  /// In es, this message translates to:
  /// **'Se borran tus movimientos, presupuestos, cuentas y reglas aprendidas. Vuelve todo al estado de fábrica. Esto no se puede deshacer.'**
  String get ajBorrarNota;

  /// No description provided for @ajBorrar.
  ///
  /// In es, this message translates to:
  /// **'Borrar todo'**
  String get ajBorrar;

  /// No description provided for @ajBorrado.
  ///
  /// In es, this message translates to:
  /// **'Listo, todo de cero.'**
  String get ajBorrado;

  /// No description provided for @onbLema.
  ///
  /// In es, this message translates to:
  /// **'Tu dinero da el siguiente salto.'**
  String get onbLema;

  /// No description provided for @onbPaso.
  ///
  /// In es, this message translates to:
  /// **'Paso {n} de {total}'**
  String onbPaso(int n, int total);

  /// No description provided for @onbAtras.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get onbAtras;

  /// No description provided for @onbSeguir.
  ///
  /// In es, this message translates to:
  /// **'Seguir'**
  String get onbSeguir;

  /// No description provided for @onbEntrar.
  ///
  /// In es, this message translates to:
  /// **'Entrar a Leep'**
  String get onbEntrar;

  /// No description provided for @onbTitulo.
  ///
  /// In es, this message translates to:
  /// **'Tus finanzas, en orden y en un solo lugar.'**
  String get onbTitulo;

  /// No description provided for @onbIntro.
  ///
  /// In es, this message translates to:
  /// **'LEEP lee los avisos que tu banco ya te manda y los convierte en movimientos clasificados, para que tú te concentres en entenderlos.'**
  String get onbIntro;

  /// No description provided for @onbMisFinanzas.
  ///
  /// In es, this message translates to:
  /// **'Mis finanzas'**
  String get onbMisFinanzas;

  /// No description provided for @onbEmpezar.
  ///
  /// In es, this message translates to:
  /// **'Empezar con mis datos'**
  String get onbEmpezar;

  /// No description provided for @onbEmpezarSub.
  ///
  /// In es, this message translates to:
  /// **'Tres pasos cortos, ninguno obligatorio. Puedes cambiar todo después.'**
  String get onbEmpezarSub;

  /// No description provided for @onbComenzar.
  ///
  /// In es, this message translates to:
  /// **'Comenzar'**
  String get onbComenzar;

  /// No description provided for @onbPrivacidad.
  ///
  /// In es, this message translates to:
  /// **'Tus datos se guardan en este teléfono. LEEP no los envía a ningún servidor.'**
  String get onbPrivacidad;

  /// No description provided for @onbMonedasTitulo.
  ///
  /// In es, this message translates to:
  /// **'Idioma y moneda'**
  String get onbMonedasTitulo;

  /// No description provided for @onbMonedasSub.
  ///
  /// In es, this message translates to:
  /// **'Define cómo se ven las fechas y los importes. Puedes cambiarlos cuando quieras desde el cajón.'**
  String get onbMonedasSub;

  /// No description provided for @onbMonedaLibro.
  ///
  /// In es, this message translates to:
  /// **'Empiezas viendo'**
  String get onbMonedaLibro;

  /// No description provided for @onbMonedasNota.
  ///
  /// In es, this message translates to:
  /// **'Cada moneda lleva su propia cuenta: sus movimientos, su presupuesto y sus metas. Nada se suma entre monedas sin decírtelo.'**
  String get onbMonedasNota;

  /// No description provided for @onbCorreoTitulo.
  ///
  /// In es, this message translates to:
  /// **'Cómo llegan tus movimientos'**
  String get onbCorreoTitulo;

  /// No description provided for @onbCorreoSub.
  ///
  /// In es, this message translates to:
  /// **'Lo mejor es conectar el correo donde te llegan los avisos del banco. Si no, los registras a mano con el botón +.'**
  String get onbCorreoSub;

  /// No description provided for @onbFuenteCorreo.
  ///
  /// In es, this message translates to:
  /// **'Avisos del banco por correo'**
  String get onbFuenteCorreo;

  /// No description provided for @onbFuenteCorreoSub.
  ///
  /// In es, this message translates to:
  /// **'Gmail, con permiso de solo lectura. Hoy lee completo los avisos del BCP.'**
  String get onbFuenteCorreoSub;

  /// No description provided for @onbConGoogle.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get onbConGoogle;

  /// No description provided for @onbFuenteMano.
  ///
  /// In es, this message translates to:
  /// **'Registro manual'**
  String get onbFuenteMano;

  /// No description provided for @onbFuenteManoSub.
  ///
  /// In es, this message translates to:
  /// **'Con el botón + de cualquier pantalla, en dos pasos.'**
  String get onbFuenteManoSub;

  /// No description provided for @onbSiempre.
  ///
  /// In es, this message translates to:
  /// **'Siempre'**
  String get onbSiempre;

  /// No description provided for @onbCorreoNota.
  ///
  /// In es, this message translates to:
  /// **'LEEP nunca te pedirá contraseñas de tu banco ni de tu correo, y no marca nada como conectado si no lo está.'**
  String get onbCorreoNota;

  /// No description provided for @onbPlanTitulo.
  ///
  /// In es, this message translates to:
  /// **'Tu plan del mes'**
  String get onbPlanTitulo;

  /// No description provided for @onbPlanSub.
  ///
  /// In es, this message translates to:
  /// **'Opcional. Si lo dejas en blanco, LEEP no inventa cifras: te las pedirá cuando hagan falta.'**
  String get onbPlanSub;

  /// No description provided for @onbIngreso.
  ///
  /// In es, this message translates to:
  /// **'Ingreso mensual esperado'**
  String get onbIngreso;

  /// No description provided for @onbPresupuesto.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto por categoría'**
  String get onbPresupuesto;

  /// No description provided for @onbPresupuestoSub.
  ///
  /// In es, this message translates to:
  /// **'Lo armamos con tus últimos tres meses de movimientos.'**
  String get onbPresupuestoSub;

  /// No description provided for @onbPresupuestoVacio.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay historial para calcularlo. Lo pones a mano desde Plan cuando quieras.'**
  String get onbPresupuestoVacio;

  /// No description provided for @onbPresupuestoListo.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Listo: 1 categoría con límite sacado de lo que ya gastas.} other{Listo: {n} categorías con límite sacado de lo que ya gastas.}}'**
  String onbPresupuestoListo(int n);

  /// No description provided for @onbArmar.
  ///
  /// In es, this message translates to:
  /// **'Armarlo con mi historial'**
  String get onbArmar;

  /// No description provided for @onbPlanNota.
  ///
  /// In es, this message translates to:
  /// **'El ingreso reparte tu plan en Base, Disfrute e Impulso. Lo ajustas cuando quieras desde Plan.'**
  String get onbPlanNota;

  /// No description provided for @invPortafolio.
  ///
  /// In es, this message translates to:
  /// **'Portafolio'**
  String get invPortafolio;

  /// No description provided for @invVacio.
  ///
  /// In es, this message translates to:
  /// **'Todavía no registraste inversiones'**
  String get invVacio;

  /// No description provided for @invVacioSub.
  ///
  /// In es, this message translates to:
  /// **'Si ya tienes plata invertida, usa el botón de abajo: te pide cuánto pusiste y cuánto vale hoy, y listo. No necesitas reconstruir cada compra.'**
  String get invVacioSub;

  /// No description provided for @invYaTengo.
  ///
  /// In es, this message translates to:
  /// **'Ya tengo invertido'**
  String get invYaTengo;

  /// No description provided for @invEnDolares.
  ///
  /// In es, this message translates to:
  /// **'dólares'**
  String get invEnDolares;

  /// No description provided for @invEnSoles.
  ///
  /// In es, this message translates to:
  /// **'soles'**
  String get invEnSoles;

  /// No description provided for @invOtraMoneda.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Tienes 1 inversión en {moneda}: se ve en ese libro, con el botón de arriba.} other{Tienes {n} inversiones en {moneda}: se ven en ese libro, con el botón de arriba.}}'**
  String invOtraMoneda(int n, String moneda);

  /// No description provided for @invInvertido.
  ///
  /// In es, this message translates to:
  /// **'Invertido'**
  String get invInvertido;

  /// No description provided for @invValeHoy.
  ///
  /// In es, this message translates to:
  /// **'Vale hoy'**
  String get invValeHoy;

  /// No description provided for @invGanancia.
  ///
  /// In es, this message translates to:
  /// **'Ganancia'**
  String get invGanancia;

  /// No description provided for @invRendimiento.
  ///
  /// In es, this message translates to:
  /// **'Rendimiento'**
  String get invRendimiento;

  /// No description provided for @invPosiciones.
  ///
  /// In es, this message translates to:
  /// **'Posiciones'**
  String get invPosiciones;

  /// No description provided for @invAgregar.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get invAgregar;

  /// No description provided for @invCosto.
  ///
  /// In es, this message translates to:
  /// **'Costo {monto}'**
  String invCosto(String monto);

  /// No description provided for @invDistribucion.
  ///
  /// In es, this message translates to:
  /// **'Distribución'**
  String get invDistribucion;

  /// No description provided for @invFormSub.
  ///
  /// In es, this message translates to:
  /// **'Sin reconstruir cada compra: solo cuánto pusiste y cuánto vale hoy.'**
  String get invFormSub;

  /// No description provided for @invQueEs.
  ///
  /// In es, this message translates to:
  /// **'Qué es'**
  String get invQueEs;

  /// No description provided for @invQueEsHint.
  ///
  /// In es, this message translates to:
  /// **'Fondo Trii, acciones, depósitos a plazo…'**
  String get invQueEsHint;

  /// No description provided for @invCodigo.
  ///
  /// In es, this message translates to:
  /// **'Código corto'**
  String get invCodigo;

  /// No description provided for @invPusiste.
  ///
  /// In es, this message translates to:
  /// **'Cuánto pusiste'**
  String get invPusiste;

  /// No description provided for @invValeHoyForm.
  ///
  /// In es, this message translates to:
  /// **'Cuánto vale hoy'**
  String get invValeHoyForm;

  /// No description provided for @invMoneda.
  ///
  /// In es, this message translates to:
  /// **'Moneda'**
  String get invMoneda;

  /// No description provided for @invGuardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get invGuardar;

  /// No description provided for @invFalta.
  ///
  /// In es, this message translates to:
  /// **'Falta el código o el monto invertido.'**
  String get invFalta;

  /// No description provided for @errCargar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar'**
  String get errCargar;

  /// No description provided for @errReintentar.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get errReintentar;

  /// No description provided for @grafOtras.
  ///
  /// In es, this message translates to:
  /// **'Otras {n}'**
  String grafOtras(int n);

  /// No description provided for @grafIngresos.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get grafIngresos;

  /// No description provided for @grafGastos.
  ///
  /// In es, this message translates to:
  /// **'Gastos'**
  String get grafGastos;

  /// No description provided for @expTitulo.
  ///
  /// In es, this message translates to:
  /// **'Descargar mis movimientos'**
  String get expTitulo;

  /// No description provided for @expSub.
  ///
  /// In es, this message translates to:
  /// **'Archivo CSV para Excel o Google Sheets'**
  String get expSub;

  /// No description provided for @expVacio.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay movimientos para descargar.'**
  String get expVacio;

  /// No description provided for @expFallo.
  ///
  /// In es, this message translates to:
  /// **'No se pudo armar el archivo. Inténtalo de nuevo.'**
  String get expFallo;

  /// No description provided for @expAsunto.
  ///
  /// In es, this message translates to:
  /// **'Mis movimientos de Leep'**
  String get expAsunto;

  /// No description provided for @expFecha.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get expFecha;

  /// No description provided for @expHora.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get expHora;

  /// No description provided for @expTipo.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get expTipo;

  /// No description provided for @expComercio.
  ///
  /// In es, this message translates to:
  /// **'Comercio'**
  String get expComercio;

  /// No description provided for @expCategoria.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get expCategoria;

  /// No description provided for @expSubcategoria.
  ///
  /// In es, this message translates to:
  /// **'Subcategoría'**
  String get expSubcategoria;

  /// No description provided for @expMonto.
  ///
  /// In es, this message translates to:
  /// **'Monto'**
  String get expMonto;

  /// No description provided for @expMoneda.
  ///
  /// In es, this message translates to:
  /// **'Moneda'**
  String get expMoneda;

  /// No description provided for @expMontoSoles.
  ///
  /// In es, this message translates to:
  /// **'Monto en soles'**
  String get expMontoSoles;

  /// No description provided for @expCuenta.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get expCuenta;

  /// No description provided for @expBanco.
  ///
  /// In es, this message translates to:
  /// **'Banco'**
  String get expBanco;

  /// No description provided for @expOrigen.
  ///
  /// In es, this message translates to:
  /// **'Origen'**
  String get expOrigen;

  /// No description provided for @expNotas.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get expNotas;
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
