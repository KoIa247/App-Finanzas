// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get navInicio => 'Home';

  @override
  String get navActividad => 'Activity';

  @override
  String get navPlan => 'Plan';

  @override
  String get navMetas => 'Goals';

  @override
  String get navMiDinero => 'My money';

  @override
  String get secRevisar => 'Review';

  @override
  String get secCategorias => 'Categories';

  @override
  String get secSuscripciones => 'Subscriptions';

  @override
  String get secAccesibilidad => 'Accessibility';

  @override
  String get secPerfil => 'Profile';

  @override
  String get secFuentes => 'Data sources';

  @override
  String get secAjustes => 'Settings';

  @override
  String get miDineroCuentas => 'Accounts';

  @override
  String get miDineroTarjetas => 'Cards';

  @override
  String get miDineroInversiones => 'Investments';

  @override
  String get abrirMenu => 'Open menu';

  @override
  String get volver => 'Back';

  @override
  String get cerrar => 'Close';

  @override
  String get guardar => 'Save';

  @override
  String get usar => 'Use';

  @override
  String get libroSoles => 'Soles book';

  @override
  String get libroDolares => 'Dollars book';

  @override
  String get cambiarMes => 'Change month';

  @override
  String get syncLeer => 'Read your email again';

  @override
  String get syncConectar => 'Connect your Gmail';

  @override
  String syncNuevos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n new transactions',
      one: '1 new transaction',
    );
    return '$_temp0';
  }

  @override
  String get syncNada => 'All up to date. Nothing new to record.';

  @override
  String get syncDetalle => 'Details';

  @override
  String get syncUltima => 'Last sync';

  @override
  String get registrarMovimiento => 'Add a transaction';

  @override
  String get idioma => 'Language';

  @override
  String get tema => 'Theme';

  @override
  String get saludoManana => 'Good morning';

  @override
  String get saludoTarde => 'Good afternoon';

  @override
  String get saludoNoche => 'Good evening';

  @override
  String saludoConNombre(String saludo, String nombre) {
    return '$saludo, $nombre';
  }

  @override
  String saludoSubActual(String fecha) {
    return '$fecha · how your month is going';
  }

  @override
  String saludoSubPasado(String mes) {
    return 'How $mes closed';
  }

  @override
  String get libreKicker => 'Yours to spend';

  @override
  String get libreKickerExcedido => 'Yours to spend · exceeded';

  @override
  String librePorDia(String monto) {
    return '$monto a day';
  }

  @override
  String libreHoyYMas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more days',
      one: '1 more day',
    );
    return ' · today and $_temp0';
  }

  @override
  String get libreUltimoDia => ' · today is the last day of the month';

  @override
  String deficitBase(String monto) {
    return 'Essentials are $monto over what you planned in Base.';
  }

  @override
  String deficitImpulso(String monto) {
    return 'You contributed $monto more than planned to Boost.';
  }

  @override
  String deficitDisfrute(String monto) {
    return 'You spent $monto more than planned on Joy.';
  }

  @override
  String get deDondeSale => 'Where does it come from?';

  @override
  String get segReservado => 'Reserved';

  @override
  String get segGastadoDisfrute => 'Spent on Joy';

  @override
  String get segLibre => 'Free';

  @override
  String notaReservado(String base, String imp) {
    return 'Reserved = Base $base + Boost $imp.';
  }

  @override
  String get notaSoloPlan =>
      'It comes from your plan: what you planned for Base and Boost stays reserved, and what you spent on Joy is already gone. Your balances aren\'t part of this figure yet.';

  @override
  String extraIngreso(String monto) {
    return '$monto more came in than planned. Raise it in your plan if you want it to count toward Yours to spend.';
  }

  @override
  String get enBancosHoy => 'In your banks today';

  @override
  String enBancosRegistro(String fecha) {
    return 'Your last record · $fecha';
  }

  @override
  String get enBancosSin => 'You haven\'t recorded your balances yet';

  @override
  String get enBancosNota =>
      'It\'s what you noted in My money, not a query to your bank.';

  @override
  String get sinDatosTitulo => 'We can\'t calculate it yet';

  @override
  String get sinDatosTexto =>
      'We need this month\'s income and your first expenses. Until then, we won\'t show a made-up number.';

  @override
  String get fijarIngreso => 'Set my income';

  @override
  String get registrarGasto => 'Add an expense';

  @override
  String pasadoKicker(String mes) {
    return '$mes close';
  }

  @override
  String pasadoDetalle(String ing, String gas, String apo) {
    return 'In $ing · spent $gas · contributed $apo';
  }

  @override
  String get pasadoQuedo => 'Left over';

  @override
  String get pasadoFalto => 'Short by';

  @override
  String get ojoMostrar => 'Show amounts';

  @override
  String get ojoOcultar => 'Hide amounts';

  @override
  String get tuEquilibrio => 'Your balance';

  @override
  String get distribucionPlanificada => 'Planned distribution';

  @override
  String get pilarBase => 'Base';

  @override
  String get pilarDisfrute => 'Joy';

  @override
  String get pilarImpulso => 'Boost';

  @override
  String get pilarBaseDesc => 'Needs and obligations';

  @override
  String get pilarDisfruteDesc => 'Treats and experiences';

  @override
  String get pilarImpulsoDesc => 'Savings, goals and investments';

  @override
  String get verboGastado => 'spent';

  @override
  String get verboAportado => 'contributed';

  @override
  String verPilarEnPlan(String pilar) {
    return 'See $pilar in Plan';
  }

  @override
  String get necesitaAtencion => 'Needs your attention';

  @override
  String verMas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'See $n more',
      one: 'See 1 more',
    );
    return '$_temp0';
  }

  @override
  String get verMenos => 'See less';

  @override
  String get todoEnOrden => 'All clear';

  @override
  String get nadaPendiente => 'Nothing pending for now.';

  @override
  String get cuandoHoy => 'today';

  @override
  String get cuandoManana => 'tomorrow';

  @override
  String cuandoEnDias(int n) {
    return 'in $n days';
  }

  @override
  String get chipHoy => 'Today';

  @override
  String chipDias(int n) {
    return '$n d';
  }

  @override
  String alTarjetaTitulo(String tarjeta) {
    return '$tarjeta payment is due';
  }

  @override
  String alTarjetaTexto(String cuando, String monto) {
    return 'Due $cuando · spent this month $monto';
  }

  @override
  String alExcedidoUno(String cat) {
    return 'Over budget in $cat';
  }

  @override
  String alExcedidoVarios(int n) {
    return '$n budgets over';
  }

  @override
  String alExcedidoTexto(String monto) {
    return '$monto over your limit';
  }

  @override
  String alExcedidoTextoVarios(String monto, String cats) {
    return '$monto over · $cats';
  }

  @override
  String get chipExcedido => 'Over';

  @override
  String alRevisar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n transactions to review',
      one: '1 transaction to review',
    );
    return '$_temp0';
  }

  @override
  String get alRevisarTexto => 'They came from email · confirm their category';

  @override
  String get chipRevisar => 'Review';

  @override
  String alSuscripcion(String comercio, String cuando) {
    return '$comercio charges $cuando';
  }

  @override
  String alSuscripcionTexto(String monto) {
    return 'Subscription · $monto';
  }

  @override
  String alImpulso(String monto) {
    return 'Left to contribute: $monto in Boost';
  }

  @override
  String get alImpulsoTexto => 'What you planned for goals and investments';

  @override
  String get tuProximoSalto => 'Your next leap';

  @override
  String metaDeObjetivo(String ahorrado, String objetivo) {
    return '$ahorrado of $objetivo';
  }

  @override
  String metaFalta(String monto) {
    return '$monto to go';
  }

  @override
  String get metaCumplida => 'You made it!';

  @override
  String get metaSinMetaTitulo => 'Name your next leap';

  @override
  String get metaSinMetaTexto =>
      'Create a goal and set money aside for it every month.';

  @override
  String get exploraTuMes => 'Explore your month';

  @override
  String get exploraActividad => 'This month\'s transactions';

  @override
  String get exploraActividadSub => 'Search, filter and fix them';

  @override
  String get exploraPlan => 'Your plan for the month';

  @override
  String get exploraPlanSub => 'Budget by category';

  @override
  String get eqAjustarTitulo => 'Adjust your balance';

  @override
  String get eqAjustarTexto =>
      'Split your monthly income between essentials, what you enjoy and what moves you forward.';

  @override
  String get eqIngresoPlanificado => 'Planned income';

  @override
  String get eqIngresoAyuda =>
      'How much you expect to come in each month in this book.';

  @override
  String eqSugerenciaIngreso(String monto) {
    return 'Last month $monto came in';
  }

  @override
  String get eqSugerido => 'Use 50 · 30 · 20';

  @override
  String eqSuma(int pct) {
    return 'Adds up to $pct%: it has to add up to 100%.';
  }

  @override
  String get eqGuardado => 'Your balance was saved.';

  @override
  String eqDelIngreso(String monto) {
    return '$monto a month';
  }
}
