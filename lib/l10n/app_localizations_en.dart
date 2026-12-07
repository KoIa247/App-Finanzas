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
  String get secRevisar => 'From email';

  @override
  String get secCategorias => 'Categories';

  @override
  String get secSuscripciones => 'Subscriptions';

  @override
  String get secAccesibilidad => 'Accessibility';

  @override
  String get secPerfil => 'My profile';

  @override
  String get secFuentes => 'Data sources';

  @override
  String get secAjustes => 'Email & banks';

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
      'Without known balances in your accounts, it comes only from your plan. Fill them in in My money.';

  @override
  String extraIngreso(String monto) {
    return '$monto more came in than planned. Raise it in your plan if you want it to count toward Yours to spend.';
  }

  @override
  String get enBancosHoy => 'In your banks today';

  @override
  String get enBancosSin => 'You haven\'t added accounts with a balance yet';

  @override
  String get enBancosNota =>
      'Starting balance plus what you recorded. It isn\'t a query to your bank: confirm it in My money whenever you like.';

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

  @override
  String get noSePudoCargar => 'Couldn\'t load';

  @override
  String get planEsteMes => 'This month';

  @override
  String get planHistorial => 'History';

  @override
  String get planPresupuestoDisponible => 'Budget available';

  @override
  String get planPresupuestoExcedido => 'Budget exceeded';

  @override
  String get planGastoTotal => 'Total spent this month';

  @override
  String get planGastado => 'Spent';

  @override
  String planAsignadoEn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n categories',
      one: '1 category',
    );
    return 'Assigned across $_temp0';
  }

  @override
  String planAvanceMes(int pct, int n, String mes) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days of $mes ahead',
      one: '1 day of $mes ahead',
      zero: 'last day of $mes',
    );
    return '$pct% of the month · $_temp0';
  }

  @override
  String planExcedidas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n categories over',
      one: '1 category over',
    );
    return '$_temp0';
  }

  @override
  String get planCerrado => 'Month closed.';

  @override
  String planCerradoConLimites(String monto) {
    return 'Month closed · you assigned $monto.';
  }

  @override
  String get planSinLimites =>
      'You haven\'t set limits yet. Set them in «Spending by category» and you\'ll see here how much is left.';

  @override
  String planSinClasificar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n uncategorized transactions',
      one: '1 uncategorized transaction',
    );
    return '$_temp0';
  }

  @override
  String get planSinClasificarTexto =>
      'They count in Base until you categorize them';

  @override
  String planActivas(int n) {
    return '$n active';
  }

  @override
  String planProximoCobro(String nombre, String cuando) {
    return 'Next charge: $nombre · $cuando';
  }

  @override
  String get planAlMes => 'a month';

  @override
  String get planAjustar => 'Adjust';

  @override
  String planIngresoPlanificado(String monto) {
    return 'Planned income $monto';
  }

  @override
  String planSinAsignar(String monto) {
    return '$monto unassigned';
  }

  @override
  String planAsignadoDeMas(String monto) {
    return '$monto over-assigned';
  }

  @override
  String get planSinIngreso =>
      'Set this month\'s income and we\'ll split it between Base, Joy and Boost.';

  @override
  String get planLeyendaPlanificado => 'Planned';

  @override
  String get planLeyendaUsado => 'Spent or contributed';

  @override
  String planPendienteAportar(String monto) {
    return 'Left to contribute: $monto';
  }

  @override
  String get planCumpliste => 'Boost reached';

  @override
  String planDisponibles(String monto) {
    return '$monto available';
  }

  @override
  String planExcedidoPor(String monto) {
    return 'Over by $monto';
  }

  @override
  String get planRitmoAlto => 'Spending pace above plan';

  @override
  String get planPlanificado => 'Planned';

  @override
  String planPctIngreso(int pct) {
    return '$pct% of your income';
  }

  @override
  String get planRegistradoMes => 'Recorded this month';

  @override
  String get planComprometido => 'Committed';

  @override
  String get planNadaConFecha => 'Nothing scheduled this month';

  @override
  String get planDisponible => 'Available';

  @override
  String get planSinTocarComprometido => 'Without touching what is committed';

  @override
  String get planExcedido => 'Over';

  @override
  String get planContandoComprometido => 'Counting what is committed';

  @override
  String get planQueCuentaAqui => 'What counts here';

  @override
  String planTodoA(String pilar) {
    return 'All to $pilar';
  }

  @override
  String planMovidaCategoria(String cat, String pilar) {
    return 'All of $cat now counts in $pilar.';
  }

  @override
  String planMovidaSub(String sub, String pilar) {
    return '$sub now counts in $pilar.';
  }

  @override
  String get planMovimientos => 'Transactions';

  @override
  String planVerMovimientos(int n) {
    return 'See all $n transactions';
  }

  @override
  String get planAportado => 'Contributed';

  @override
  String get planAportesDelMes => 'This month\'s contributions';

  @override
  String get planPendienteAportarCorto => 'Left to contribute';

  @override
  String get planParaLlegar => 'To reach your plan';

  @override
  String get planAportesNoSonGasto =>
      'Your contributions aren\'t spending: they leave an account and stay saved in your goals or your portfolio.';

  @override
  String get planADondeVa => 'Where your Boost goes';

  @override
  String planEsteMesMonto(String monto) {
    return '$monto this month';
  }

  @override
  String planAcumulado(String ahorrado, String objetivo) {
    return 'Saved $ahorrado of $objetivo';
  }

  @override
  String get planAportesPortafolio => 'Contributions to your portfolio';

  @override
  String get planVerMetas => 'See my goals';

  @override
  String get planGastosPorCategoria => 'Spending by category';

  @override
  String planEsteMesTotal(String monto) {
    return '$monto this month';
  }

  @override
  String get planEditar => 'Edit';

  @override
  String get planDejarEditar => 'Done';

  @override
  String get planColCategoria => 'Category';

  @override
  String get planColGastado => 'Spent';

  @override
  String get planColAsignado => 'Assigned';

  @override
  String planVerCategorias(int n) {
    return 'See all $n categories';
  }

  @override
  String get planSinLimitesTexto =>
      'Give a category a limit to see how much is left. Categories without a limit still count in your balance.';

  @override
  String get planSinLimite => 'No limit';

  @override
  String get planSinLimiteTexto => 'They don\'t use up your budget';

  @override
  String get planMasLimite => '+ Limit';

  @override
  String planLimiteDe(String cat) {
    return '$cat limit';
  }

  @override
  String get planQuitarLimite => 'Remove limit';

  @override
  String planMenos(String monto) {
    return 'Lower by $monto';
  }

  @override
  String planMas(String monto) {
    return 'Raise by $monto';
  }

  @override
  String planCopiarLimites(String mes) {
    return 'Copy limits from $mes';
  }

  @override
  String get planNadaQueCopiar => 'There were no new limits to copy.';

  @override
  String planCopiadas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n limits copied.',
      one: '1 limit copied.',
    );
    return '$_temp0';
  }

  @override
  String get planTuHistoria => 'Your history';

  @override
  String planTuHistoriaTexto(String monto) {
    return 'You spend $monto a month on average';
  }

  @override
  String get histChip => 'Past analysis';

  @override
  String get histChipTexto =>
      'Closed months. It doesn\'t change this month\'s plan.';

  @override
  String get hist12Meses => '12 months';

  @override
  String get histPorAnio => 'By year';

  @override
  String get histVacio =>
      'There are no closed months in this book yet. Once your first month with transactions ends, you\'ll see here what came in against what went out.';

  @override
  String get histDoceMeses => 'Twelve months';

  @override
  String get histDoceMesesTextoPen =>
      'What came in against what went out, month by month, in soles.';

  @override
  String get histDoceMesesTextoUsd =>
      'What came in against what went out, month by month, in dollars.';

  @override
  String get histEntro => 'In';

  @override
  String get histSalio => 'Out';

  @override
  String get histEntroAlMes => 'In per month';

  @override
  String get histSalioAlMes => 'Out per month';

  @override
  String histPromedio(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'average of $n closed months',
      one: 'average of 1 closed month',
    );
    return '$_temp0';
  }

  @override
  String get histGuardaste => 'You saved per month';

  @override
  String get histTeFalto => 'Short per month';

  @override
  String histDeLoQueEntro(int pct) {
    return '$pct% of what came in';
  }

  @override
  String get histMejorMes => 'Your best month';

  @override
  String get histMasAjustado => 'The tightest';

  @override
  String get histAtipicos => 'Months off the curve';

  @override
  String get histAtipicosTexto =>
      'They\'re not a logging error: Peruvian payroll pays fourteen salaries a year.';

  @override
  String get histEntroMas => 'more came in';

  @override
  String get histIngresos => 'Income';

  @override
  String histYTambien(String a, String b) {
    return '$a and $b';
  }

  @override
  String get histAnioCompleto => 'full year';

  @override
  String histMesesCorridos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months so far',
      one: '1 month so far',
    );
    return '$_temp0';
  }

  @override
  String histGuardado(int pct) {
    return '$pct% saved';
  }

  @override
  String get histQuedo => 'Left over';

  @override
  String get histPrimerAnio => 'first year recorded';

  @override
  String histPuntos(String pts) {
    return '$pts points vs. the year before';
  }

  @override
  String histNotaParcial(int anio, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months so far',
      one: '1 month so far',
    );
    return '$anio has $_temp0, so its total doesn\'t compare head-on with closed years; the savings rate does.';
  }

  @override
  String get planCalendario => 'Calendar';

  @override
  String get planComprometidoNota =>
      'Subscriptions and scheduled payments to come';

  @override
  String get planProgramado => 'Scheduled';

  @override
  String get planProgramadoNota => 'Contributions dated this month';

  @override
  String get calTituloPen => 'Next 30 days · soles book';

  @override
  String get calTituloUsd => 'Next 30 days · dollars book';

  @override
  String get calSaldoHoy => 'Balance today';

  @override
  String get calEn30 => 'In 30 days';

  @override
  String get calSiTodoSale => 'If everything goes as scheduled';

  @override
  String get calSinIngresos => 'No scheduled income';

  @override
  String get calEntran => 'In';

  @override
  String get calSalen => 'Out';

  @override
  String get calSinSaldo =>
      'Record your balances in My money and we\'ll tell you how much you\'d have left each day.';

  @override
  String calSinImporte(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items without a confirmed amount aren\'t counted.',
      one: '1 item without a confirmed amount isn\'t counted.',
    );
    return '$_temp0';
  }

  @override
  String calFalta(String monto, String fecha) {
    return 'You might need $monto more to cover your payments on $fecha. It only uses confirmed amounts.';
  }

  @override
  String calPendientes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n email transactions to review. They aren\'t counted until you confirm them.',
      one:
          '1 email transaction to review. It isn\'t counted until you confirm it.',
    );
    return '$_temp0';
  }

  @override
  String get calSinIngresosTexto =>
      'No scheduled income: schedule your salary to see how much you\'d have left.';

  @override
  String get calVacio =>
      'Nothing dated in the next 30 days. Schedule your salary, rent or a contribution and you\'ll see here when each one comes in or goes out.';

  @override
  String get calPie =>
      'Scheduled items don\'t create transactions: when they happen, record them as usual. Card payments follow your statement. Soles and dollars are never added together.';

  @override
  String get calManana => 'Tomorrow';

  @override
  String calQuedaria(String monto) {
    return 'You\'d have $monto';
  }

  @override
  String calNeto(String monto) {
    return 'Net $monto';
  }

  @override
  String get calUnaVez => 'Once';

  @override
  String get calCadaMes => 'Every month';

  @override
  String get calCadaQuincena => 'Every two weeks';

  @override
  String get calCadaAnio => 'Every year';

  @override
  String get calSuscripcion => 'Subscription';

  @override
  String get calTarjeta => 'Payment due';

  @override
  String calAMeta(String meta) {
    return 'to $meta';
  }

  @override
  String get calSinImporteCorto => 'No amount';

  @override
  String get calSegunEstado => 'per your statement';

  @override
  String get calNoEntra => 'isn\'t counted';

  @override
  String get calPasaMeta => 'goes to your goal';

  @override
  String calPagoTarjeta(String tarjeta) {
    return '$tarjeta payment';
  }

  @override
  String get progTitulo => 'Schedule a transaction';

  @override
  String get progTituloEditar => 'Edit scheduled transaction';

  @override
  String get progSubPen =>
      'It\'s saved in your soles book. It doesn\'t create any transaction until it happens.';

  @override
  String get progSubUsd =>
      'It\'s saved in your dollars book. It doesn\'t create any transaction until it happens.';

  @override
  String get progIngreso => 'Income';

  @override
  String get progGasto => 'Expense';

  @override
  String get progAporte => 'Goal contribution';

  @override
  String get progMeta => 'Goal';

  @override
  String get progSinMetas =>
      'You don\'t have goals yet. Create one in Goals and come back to schedule its contribution.';

  @override
  String get progNombre => 'Name';

  @override
  String get progNombreIngreso => 'Salary, client, rent received…';

  @override
  String get progNombreGasto => 'Rent, school, installment…';

  @override
  String get progNombreAporte => 'Contribution to your goal';

  @override
  String get progMonto => 'Amount';

  @override
  String get progMontoNota =>
      'If you don\'t know the amount yet, leave it empty: it\'ll show as «No amount» and won\'t be counted.';

  @override
  String get progCategoria => 'Category';

  @override
  String get progSinCategoria => 'No category (counts in Base)';

  @override
  String get progCadaCuanto => 'How often';

  @override
  String get progUna => 'Once';

  @override
  String get progMensual => 'Monthly';

  @override
  String get progQuincenal => 'Biweekly';

  @override
  String get progAnual => 'Yearly';

  @override
  String get progDia => 'Day of the month';

  @override
  String progSeraEl(String fecha) {
    return 'It\'ll be on $fecha';
  }

  @override
  String progProximoCae(String fecha) {
    return 'The next one falls on $fecha';
  }

  @override
  String get progProgramar => 'Schedule';

  @override
  String get progGuardar => 'Save changes';

  @override
  String get progQuitar => 'Remove from calendar';

  @override
  String get progPrimeroMeta => 'Create a goal first';

  @override
  String get progPonleNombre => 'Give it a name';

  @override
  String progAporteA(String meta) {
    return 'Contribution to $meta';
  }

  @override
  String get progAgregado => 'Added to your calendar.';

  @override
  String get progActualizado => 'Calendar updated.';

  @override
  String get progQuitado => 'Removed from your calendar.';

  @override
  String get exploraProyeccion => 'How you\'ll close the month';

  @override
  String get exploraProyeccionSub => 'Estimated spending at month end';

  @override
  String get exploraCalendario => 'Your next 30 days';

  @override
  String get exploraCalendarioSub =>
      'What comes in and goes out on the calendar';

  @override
  String get proyVolver => 'Your plan for the month';

  @override
  String proyTitulo(String mes) {
    return 'How you\'ll close $mes';
  }

  @override
  String proyRango(String a, String b) {
    return 'Estimated spending at close · range $a – $b';
  }

  @override
  String get proyPreliminar =>
      'Estimated spending at close · preliminary projection';

  @override
  String get proySinRango =>
      'Estimated spending at close · no range: not enough variation to measure it';

  @override
  String get proyRegistrado => 'Recorded';

  @override
  String get proyConocidos => 'Known payments';

  @override
  String get proyEstimado => 'Estimated';

  @override
  String get proyEstimadoCorto => 'estimated';

  @override
  String proyPresupuesto(String monto) {
    return 'Budget $monto';
  }

  @override
  String get proyPresupuestoCorto => 'Budget';

  @override
  String get proyEnLinea => 'In line with your budget';

  @override
  String proyDebajo(String monto) {
    return '$monto under budget';
  }

  @override
  String proyEncima(String monto) {
    return '$monto over budget';
  }

  @override
  String get proyFilaSinPresupuesto => 'No category limits to compare against';

  @override
  String get proyDiaADia => 'Your spending, day by day';

  @override
  String get proyRealHoy => 'Actual so far';

  @override
  String proyExcediste(int dia, String mes) {
    return 'You went over your budget on $mes $dia.';
  }

  @override
  String proyExcederias(int dia, String mes) {
    return 'At this pace you\'d go over your budget around $mes $dia.';
  }

  @override
  String get proySinPresupuesto => 'No category budget';

  @override
  String get proyQuedaria => 'You\'d stay within budget by';

  @override
  String get proyExcederiasCorto => 'You\'d go over budget by';

  @override
  String get proyPresupuestoMenos => 'Budget minus estimated spending';

  @override
  String get proyAhorro => 'Estimated savings';

  @override
  String proyAhorroNota(String ing) {
    return 'Income $ing minus estimated spending';
  }

  @override
  String proyAhorroNotaAportes(String ing, String apo) {
    return 'Income $ing minus estimated spending. Includes $apo for goals and investments';
  }

  @override
  String get proySinIngresos => 'No income recorded or scheduled this month';

  @override
  String get proyEfectivo => 'Cash at month end';

  @override
  String get proyEfectivoNota =>
      'Your last recorded balance with scheduled payments and income. It doesn\'t subtract the estimated variable spending.';

  @override
  String get proyEquilibrioCierre => 'Your balance at close';

  @override
  String proyPlan(String monto) {
    return 'Plan $monto';
  }

  @override
  String proyAlCierre(String monto) {
    return 'At close $monto';
  }

  @override
  String proyBaseBien(String monto) {
    return 'Your essential spending would stay $monto under what you assigned';
  }

  @override
  String proyBaseMal(String monto) {
    return 'Your essential spending would exceed what you assigned by $monto';
  }

  @override
  String proyDisfBien(String monto) {
    return 'You can spend up to $monto more on Joy without going over plan';
  }

  @override
  String proyDisfMal(String monto) {
    return 'You\'d go over Joy by $monto';
  }

  @override
  String proyImpFalta(String actual, String cierre, String falta) {
    return 'Contributed $actual. With what\'s scheduled you\'d reach $cierre: $falta left to contribute';
  }

  @override
  String get proyImpBien => 'With what\'s scheduled you\'d reach your Boost';

  @override
  String get proyQuePasaria => 'What if…?';

  @override
  String get proySimGasto => 'Extra spending';

  @override
  String get proySimCuentaEn => 'Counts in';

  @override
  String get proySimRecorte => 'I cut Joy';

  @override
  String get proySimIngreso => 'Extra income';

  @override
  String get proySimAporte => 'Extra goal contribution';

  @override
  String get proySimNota =>
      'It\'s only a scenario: it doesn\'t change your transactions or budgets. To make it count, schedule it in your calendar.';

  @override
  String get proySimLimpiar => 'Back to actual';

  @override
  String get proyAtencion => 'Worth keeping in mind';

  @override
  String proyPosibleExceso(String cat) {
    return 'Possible overspend in $cat';
  }

  @override
  String proyPosibleExcesoTexto(String cat, String monto) {
    return 'If you keep this pace, you could go over your $cat budget by $monto.';
  }

  @override
  String get proyComo => 'How do we calculate this?';

  @override
  String proyComoUltimo(String mes) {
    return 'Today is the last day of $mes.';
  }

  @override
  String proyComoDias(int n, String mes, int dia, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days left',
      one: '1 day left',
    );
    return '$_temp0 in $mes: $dia of $total gone.';
  }

  @override
  String proyComoRegistrado(String monto, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n expenses',
      one: '1 expense',
    );
    return 'Recorded: $monto across $_temp0. Card payments, transfers between your accounts and contributions don\'t count as spending.';
  }

  @override
  String get proyComoSinConocidos =>
      'There are no known payments between now and month end.';

  @override
  String proyComoConocidos(String lista) {
    return 'Known payments between now and month end: $lista.';
  }

  @override
  String get proyComoSinEstimado => 'No variable spending to estimate.';

  @override
  String proyComoEstimado(String monto, String cat, String dia, int n) {
    return 'We estimate $monto more in $cat, from your recorded pace of $dia a day over the $n days left.';
  }

  @override
  String proyComoEstimadoMezcla(String monto, String cat, String dia, int pct) {
    return 'We estimate $monto more in $cat, from your pace of $dia a day. Since it\'s still early, we blend it with your budget ($pct% pace).';
  }

  @override
  String proyComoEstimadoPresupuesto(String monto, String cat) {
    return 'We estimate $monto more in $cat, using your remaining budget as the reference.';
  }

  @override
  String proyComoExtra(String nombre, String monto, String tipico) {
    return 'We don\'t project $nombre ($monto): it\'s more than 3 times your typical expense ($tipico), so we treat it as a one-off.';
  }

  @override
  String proyComoRango(String sigma, int n) {
    return 'The range comes from how much your variable spending changes from day to day: a deviation of $sigma a day, times the square root of the $n days left.';
  }

  @override
  String get proyComoSinRango =>
      'No range: it takes at least 7 days and 5 variable expenses to measure how much your spending varies.';

  @override
  String get proyComoFalta => 'To sharpen it';

  @override
  String get proyFaltaSinRitmo =>
      'No variable expenses recorded yet: we use your remaining budget as the reference, not your behavior.';

  @override
  String get proyFaltaPreliminar =>
      'With more days and recorded expenses, the projection stops being preliminary.';

  @override
  String get proyFaltaIngresos =>
      'Schedule your income in the calendar to estimate your savings better.';

  @override
  String proyFaltaImporte(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Confirm the amount of $n scheduled payments: they aren\'t counted today.',
      one:
          'Confirm the amount of 1 scheduled payment: it isn\'t counted today.',
    );
    return '$_temp0';
  }

  @override
  String proyFaltaLimite(String cats) {
    return 'No limit: $cats. Their spending counts against your total budget.';
  }

  @override
  String get secInsights => 'Insights';

  @override
  String get insSubtitulo =>
      'Calculated on this phone from your data. Nothing is sent to another service.';

  @override
  String get insTodos => 'All';

  @override
  String get insTipoGastos => 'Spending';

  @override
  String get insTipoPresupuesto => 'Budget';

  @override
  String get insTipoAhorro => 'Savings';

  @override
  String get insTipoOportunidades => 'Opportunities';

  @override
  String get insTipoAlertas => 'Alerts';

  @override
  String get insVacio =>
      'Nothing to highlight for now. Insights appear when something in your month deserves attention: a limit getting close, a goal falling behind, a month out of the ordinary.';

  @override
  String get insNuevo => 'New';

  @override
  String get insInsight => 'Insight';

  @override
  String get insPorQue => 'Why am I seeing this?';

  @override
  String get insOcultar => 'Hide explanation';

  @override
  String get insEvidencia => 'The transactions';

  @override
  String get insDescartar => 'Dismiss';

  @override
  String get insDescartado =>
      'Insight dismissed. It only comes back if its data changes.';

  @override
  String get insDeshacer => 'Undo';

  @override
  String insVerDescartados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'See $n dismissed',
      one: 'See 1 dismissed',
    );
    return '$_temp0';
  }

  @override
  String get insOcultarDescartados => 'Hide dismissed';

  @override
  String get insRestaurar => 'Restore';

  @override
  String get insNingunoCorto => 'Nothing to highlight for now';

  @override
  String insNuevosCorto(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n new to review',
      one: '1 new to review',
    );
    return '$_temp0';
  }

  @override
  String insTotalCorto(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n to review',
      one: '1 to review',
    );
    return '$_temp0';
  }

  @override
  String insPeriodo(int dia) {
    String _temp0 = intl.Intl.pluralLogic(
      dia,
      locale: localeName,
      other: 'Days 1–$dia of this month',
      one: 'Day 1 of this month',
    );
    return '$_temp0';
  }

  @override
  String insPeriodoMasEstimados(String periodo, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n estimated days',
      one: '1 estimated day',
    );
    return '$periodo + $_temp0';
  }

  @override
  String insDias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String insPctGastado(String pct) {
    return '$pct spent';
  }

  @override
  String insAlMes(String monto) {
    return '$monto/mo';
  }

  @override
  String insAsignadoDe(String monto, int pct, String ing) {
    return '$monto ($pct% of $ing)';
  }

  @override
  String get insKickerPresupuesto => 'Budget';

  @override
  String get insKickerEstimacion => 'Estimate';

  @override
  String get insKickerLiquidez => 'Cash';

  @override
  String get insKickerIngresos => 'Income';

  @override
  String get insKickerOportunidad => 'Opportunity';

  @override
  String get insFilaPeriodo => 'Period';

  @override
  String insFilaGastadoEn(String cat) {
    return 'Spent on $cat';
  }

  @override
  String get insFilaTuLimite => 'Your limit';

  @override
  String get insFilaGastadoPct => 'Spent';

  @override
  String get insFilaExceso => 'Over by';

  @override
  String get insFilaQuedan => 'Left';

  @override
  String get insFilaAlCierre => 'At close';

  @override
  String get insFilaAsignado => 'Assigned';

  @override
  String get insFilaPrimerDia => 'First day without balance';

  @override
  String get insFilaFaltaria => 'Short by';

  @override
  String get insFilaPromedio => 'Average';

  @override
  String get insFilaUltimo => 'Latest charge';

  @override
  String get insFilaDiferencia => 'Difference';

  @override
  String get insFilaEn12 => 'Over 12 months';

  @override
  String get insFilaActivas => 'Active subscriptions';

  @override
  String get insFilaAlMes => 'Per month';

  @override
  String get insFilaProporcion => 'Share';

  @override
  String get insFilaAportado => 'Contributed to goals and investments';

  @override
  String get insFilaCumplido => 'Done';

  @override
  String get insFilaAvanceMes => 'Month elapsed';

  @override
  String get insFilaAhorrado => 'Saved';

  @override
  String get insFilaObjetivo => 'Target';

  @override
  String get insFilaPendiente => 'Left';

  @override
  String get insFilaFecha => 'Target date';

  @override
  String get insFilaNecesario => 'Needed contribution';

  @override
  String get insFilaAportadoMes => 'Contributed this month';

  @override
  String get insFilaEstimadoCierre => 'This month, estimated at close';

  @override
  String get insFilaRegistradoMes => 'Recorded this month';

  @override
  String get insFilaMovimientos => 'Transactions';

  @override
  String get insFilaTotal => 'Total';

  @override
  String get insFilaSimulacion => 'Simulation';

  @override
  String insExcedidoTitulo(String cat) {
    return 'You went over your $cat limit';
  }

  @override
  String insExcedidoTexto(
      String gastado, String cat, String exceso, String limite) {
    return 'You spent $gastado on $cat: $exceso more than your $limite limit.';
  }

  @override
  String get insExcedidoRegla =>
      'We let you know when spending goes over the category limit.';

  @override
  String get insCercaTitulo => 'You\'re getting close to your limit';

  @override
  String insCercaTexto(String pct, String cat, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return 'You\'ve used $pct of your $cat budget with $_temp0 to go.';
  }

  @override
  String insCercaRegla(String pct) {
    return 'We let you know from $pct of the limit while the month isn\'t over. A category with a scheduled payment (rent) doesn\'t warn: it\'s already done.';
  }

  @override
  String insProyTitulo(String cat) {
    return 'You could go over your $cat limit';
  }

  @override
  String insProyTexto(String cat, String cierre, String exceso) {
    return 'It\'s an estimate: at your current pace you\'d close $cat at $cierre, $exceso over your limit.';
  }

  @override
  String get insPreliminar => 'Preliminary projection.';

  @override
  String get insProyRegla =>
      'The same calculation as «How you\'ll close the month»: recorded + known payments + estimated from your pace.';

  @override
  String insPilarExcedido(String pilar) {
    return 'You went over what you assigned to $pilar';
  }

  @override
  String insPilarCerca(String pilar) {
    return 'You\'re getting close to the $pilar limit';
  }

  @override
  String insPilarTexto(String pct, String pilar, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return 'You\'ve used $pct of $pilar with $_temp0 to go.';
  }

  @override
  String insPilarTextoFin(String pct, String pilar) {
    return 'You used $pct of $pilar.';
  }

  @override
  String insPilarReglaDisfrute(String pilar, String pct) {
    return 'Adds up the subcategories that count in $pilar and compares them with its share of your planned income. We let you know from $pct.';
  }

  @override
  String insPilarReglaBase(String pilar) {
    return 'Adds up the subcategories that count in $pilar and compares them with its share of your planned income. We only let you know if it goes over.';
  }

  @override
  String get insLiquidezTitulo => 'Your payments could exceed your balance';

  @override
  String insLiquidezTexto(String fecha, String monto) {
    return 'With what\'s scheduled, on $fecha you\'d be $monto short in your accounts. Only confirmed amounts count.';
  }

  @override
  String get insLiquidezRegla =>
      'Walks through your calendar: your last recorded balance + income − payments with a confirmed amount. It flags the first day with a negative balance.';

  @override
  String insSubeTitulo(String nombre) {
    return '$nombre costs more';
  }

  @override
  String insSubeTexto(String ultimo, String promedio, String anual) {
    return 'The latest charge was $ultimo, above its $promedio average. If it stays that way, it\'s $anual more a year.';
  }

  @override
  String get insSubeRegla =>
      'Compares the subscription\'s latest charge with the average of its charges. We don\'t know whether you use it: we only see what it costs.';

  @override
  String get insPesoTitulo => 'What your fixed payments add up to';

  @override
  String insPesoTexto(int n, String monto, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Your $n subscriptions come',
      one: 'Your subscription comes',
    );
    return '$_temp0 to $monto a month, $pct of your planned income.';
  }

  @override
  String insPesoRegla(String pct) {
    return 'Appears when your subscriptions go past $pct of your planned income.';
  }

  @override
  String get insImpCompleto => 'You reached this month\'s Boost';

  @override
  String get insImpAsiVa => 'How your Boost is going';

  @override
  String insImpCompletoTexto(String apo, String plan) {
    return 'You contributed $apo of the $plan planned for savings and investing.';
  }

  @override
  String insImpAsiVaTexto(String pct, String apo, String plan) {
    return 'You\'ve completed $pct of your planned monthly contribution: $apo of $plan.';
  }

  @override
  String get insImpRegla =>
      'Only contributions to goals and investments count. Transfers between your accounts aren\'t savings, and contributions aren\'t spending.';

  @override
  String insMetaCasi(String meta) {
    return 'You\'ve almost reached $meta';
  }

  @override
  String insMetaCasiTexto(String falta, String objetivo) {
    return 'Left to contribute: $falta to reach $objetivo.';
  }

  @override
  String get insMetaCasiRegla => 'Appears when an active goal goes past 90%.';

  @override
  String insMetaATiempo(String meta) {
    return 'To make it on time with $meta';
  }

  @override
  String insMetaAlDia(String meta) {
    return 'You\'re on track with $meta';
  }

  @override
  String insMetaRitmoTexto(String cuando, String porMes, String apo) {
    return 'To complete it by $cuando you need to contribute $porMes a month. This month you have $apo.';
  }

  @override
  String get insMetaRitmoRegla =>
      'What\'s left ÷ the months until the target date. If a goal has no date, we don\'t calculate a contribution.';

  @override
  String get insGastoArriba => 'This month you\'d close above your usual';

  @override
  String get insGastoAbajo => 'This month you\'d close below your usual';

  @override
  String insGastoArribaTexto(String dif) {
    return 'If you close as projected, you\'d spend $dif more than the average of your 3 previous months.';
  }

  @override
  String insGastoAbajoTexto(String dif) {
    return 'If you close as projected, you\'d spend $dif less than the average of your 3 previous months.';
  }

  @override
  String insGastoExtra(String nombre, String monto) {
    return 'It includes a purchase larger than your typical expense: $nombre ($monto).';
  }

  @override
  String insGastoRegla(String pct) {
    return 'Compares full months: the previous 3 against this month projected to close, not against what you have so far. It flags from ±$pct.';
  }

  @override
  String get insIngresoTitulo => 'More came in than usual this month';

  @override
  String insIngresoTexto(String dif) {
    return 'Your recorded income is already $dif above the average of your 3 previous months. We don\'t assume it repeats.';
  }

  @override
  String get insIngresoRegla =>
      'It only compares once what you\'ve received is above the average: a half-finished month can\'t be «below». Transfers between your accounts aren\'t income.';

  @override
  String insOpTitulo(String sub, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      one: 'once',
    );
    return '$sub: $_temp0 this month';
  }

  @override
  String insOpTexto(int n, String sub, String total, String red, String anual) {
    return 'You have $n $sub transactions for $total. Cutting $red a month would free up $anual over 12 months, if you keep it up.';
  }

  @override
  String insSimulacion(String red, String anual) {
    return '$red × 12 months = $anual';
  }

  @override
  String insOpRegla(int n, String pct) {
    return 'A Joy subcategory with $n or more transactions in the month and at least $pct of what\'s assigned to Joy. The cut is a simulation, not savings achieved.';
  }

  @override
  String get insVerPresupuesto => 'See budget';

  @override
  String get insVerProyeccion => 'See projection';

  @override
  String get insVerCalendario => 'See calendar';

  @override
  String get insVerSuscripciones => 'See subscriptions';

  @override
  String get insVerMetas => 'See goals';

  @override
  String insVerPilar(String pilar) {
    return 'See $pilar';
  }

  @override
  String get desDeseos => 'Wishes';

  @override
  String get desTitulo => 'Wish list';

  @override
  String desResumenProductos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String desResumenTotal(String monto) {
    return '$monto in this book';
  }

  @override
  String desResumenOtras(int n) {
    return '$n in another currency';
  }

  @override
  String get desPegaHint => 'Paste a link or shared text';

  @override
  String get desAnadir => 'Add';

  @override
  String get desAnadirMano => 'Add by hand';

  @override
  String get desNoSeLeyo =>
      'We didn\'t find a link or a price in what you pasted. Fill it in by hand.';

  @override
  String get desEnTuLista => 'On your list';

  @override
  String get desPlanificados => 'Planned';

  @override
  String get desComprados => 'Bought';

  @override
  String get desVacio =>
      'Save what you want to buy here: note its prices, set a target and plan when to buy it without breaking your plan.';

  @override
  String get desVacioFiltro => 'Nothing here yet.';

  @override
  String get desPie => 'Prices recorded by you · no automatic store lookups';

  @override
  String get desSinPrecio => 'No price';

  @override
  String desBajo(int pct) {
    return 'Down $pct%';
  }

  @override
  String desBajoA(int pct, String monto) {
    return 'Down $pct% · now $monto';
  }

  @override
  String desLlegoObjetivo(String monto) {
    return 'Reached your target price · $monto';
  }

  @override
  String get desObjetivoChip => 'Target';

  @override
  String desNovedades(int n) {
    return '$n updates on your wish list';
  }

  @override
  String get desNovedadesTexto => 'Prices that dropped or reached your target';

  @override
  String desObjetivoCorto(String monto) {
    return 'Target $monto';
  }

  @override
  String desPlanificadoEl(String fecha) {
    return 'Planned · $fecha';
  }

  @override
  String desCompradoEl(String fecha) {
    return 'Bought · $fecha';
  }

  @override
  String get desComprasPlanificadas => 'Planned purchases';

  @override
  String get desNuevo => 'New product';

  @override
  String get desEditar => 'Edit product';

  @override
  String get desNuevoSub =>
      'Fill in what you know. LEEP doesn\'t visit the store: you note the prices.';

  @override
  String get desNombre => 'Name';

  @override
  String get desNombreHint => 'What product it is';

  @override
  String get desTienda => 'Store';

  @override
  String get desTiendaHint => 'Where it is sold';

  @override
  String get desMarca => 'Brand';

  @override
  String get desOpcional => 'Optional';

  @override
  String get desVariante => 'Variant';

  @override
  String get desVarianteHint => 'Color, size, capacity…';

  @override
  String get desEnlace => 'Store link';

  @override
  String get desMoneda => 'Currency';

  @override
  String get desPrecioVisto => 'Price you saw';

  @override
  String get desDisponibilidad => 'Availability';

  @override
  String get desDisponible => 'Available';

  @override
  String get desAgotado => 'Sold out';

  @override
  String get desSinDato => 'Unknown';

  @override
  String get desObjetivo => 'Target price';

  @override
  String get desObjetivoAyuda =>
      'We\'ll let you know when you note a price at or below it.';

  @override
  String get desGuardado =>
      'Added to your wish list. It doesn\'t move your money.';

  @override
  String get desActualizado => 'Product updated.';

  @override
  String get desRegistrarPrecio => 'Record price';

  @override
  String desRegistrarPrecioSub(String nombre) {
    return 'What you see today for $nombre.';
  }

  @override
  String get desPrecioGuardado => 'Price recorded.';

  @override
  String get desUltimoPrecio => 'Latest price';

  @override
  String desRegistradoPorTi(String cuando) {
    return 'Recorded by you · $cuando';
  }

  @override
  String desHaceDias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get desAlGuardarlo => 'When saved';

  @override
  String get desTuObjetivo => 'Your target';

  @override
  String desFaltan(String monto) {
    return '$monto to go';
  }

  @override
  String get desLlegaste => 'reached!';

  @override
  String desHistorialPrecios(int n) {
    return 'Price history ($n)';
  }

  @override
  String get desAtento => 'Watch the price';

  @override
  String get desAtentoSub => 'Manual: compares the prices you record';

  @override
  String get desAvisoBaja => 'If it drops 3% or more';

  @override
  String get desAvisoObjetivo => 'Only at my target';

  @override
  String get desSinObjetivo =>
      'Set a target price with «Edit» so we can let you know when you reach it.';

  @override
  String get desPlanCompra => 'Purchase plan';

  @override
  String get desPlanCompraSub =>
      'When, up to how much and how you\'d pay. It doesn\'t move your money.';

  @override
  String get desPlanificar => 'Plan';

  @override
  String get desSinPlan =>
      'No plan yet: give it a date and see how it fits your month.';

  @override
  String get desCuando => 'When';

  @override
  String get desHasta => 'Up to';

  @override
  String get desComo => 'How';

  @override
  String get desAsignacion => 'Assigned to';

  @override
  String get desAsignacionNota =>
      'The category whose budget we compare it with, and where the expense would go.';

  @override
  String get desEsteMes => 'This month';

  @override
  String get desProximoMes => 'Next month';

  @override
  String get desEn1Mes => 'In 1 month';

  @override
  String get desEn3Meses => 'In 3 months';

  @override
  String get desElegirFecha => 'Pick a date';

  @override
  String get desEligeCuando => 'Choose when';

  @override
  String desUsarUltimo(String monto) {
    return 'Use $monto';
  }

  @override
  String get desContado => 'Upfront';

  @override
  String get desTarjeta => 'By card';

  @override
  String get desAunNoSe => 'Not sure yet';

  @override
  String get desPlanGuardado =>
      'Plan saved. Simulation: it doesn\'t change your balances.';

  @override
  String get desPlanQuitado => 'Purchase plan removed.';

  @override
  String get desQuitarPlan => 'Remove plan';

  @override
  String get desVerImpacto => 'See impact';

  @override
  String get desImpacto => 'Purchase impact';

  @override
  String get desImpactoSinPrecio =>
      'To see the impact we need a price. Record the one you saw.';

  @override
  String get desHoy => 'Today';

  @override
  String get desHoyMinus => 'today';

  @override
  String desTuFecha(String fecha) {
    return 'Your date · $fecha';
  }

  @override
  String get desConTarjeta => 'by card';

  @override
  String get desAlContado => 'upfront';

  @override
  String get desMedioSinDecidir => 'payment not decided';

  @override
  String desNoCabeEn(String cat) {
    return 'It doesn\'t fit in $cat';
  }

  @override
  String get desNoCabeLibre => 'It doesn\'t fit in Yours to spend';

  @override
  String desNoCabePilar(String pilar) {
    return 'It doesn\'t fit in $pilar';
  }

  @override
  String get desCabe => 'It fits your plan';

  @override
  String desPorEncimaDe(String cat, String mes) {
    return 'over $cat in $mes';
  }

  @override
  String get desPorEncimaLibre => 'over what\'s free for you this month';

  @override
  String desQuedanEn(String cat, String mes) {
    return 'would be left in $cat in $mes';
  }

  @override
  String get desQuedanLibre => 'would be left for you this month';

  @override
  String get desPrecioEstimado => 'Estimated price';

  @override
  String desSupuestoUltimo(String fecha) {
    return 'latest price you recorded ($fecha)';
  }

  @override
  String get desSupuestoMax => 'your plan max price';

  @override
  String get desSupuestoEnvio => 'no shipping';

  @override
  String get desSupuestoLimite =>
      'that month has no limits yet: we use this month\'s';

  @override
  String desSupuestoOtros(String monto) {
    return 'includes $monto of other planned purchases';
  }

  @override
  String get desSupuestoTarjeta =>
      'by card, the money leaves when you pay the statement';

  @override
  String get desAhoraODespues => 'Now or later';

  @override
  String get desTrasCompra => 'after buying';

  @override
  String get desExcede => 'over';

  @override
  String get desDisponibleCorto => 'available';

  @override
  String get desSinLimite => 'no limit';

  @override
  String get desSoloEsteMes => 'this month only';

  @override
  String get desSimulacion => 'Simulation: it doesn\'t change your balances.';

  @override
  String get desYaLoCompre => 'I bought it';

  @override
  String get desPagado => 'Paid';

  @override
  String get desRegistrarAhora => 'Record the expense now';

  @override
  String desRegistrarAhoraSub(String cat) {
    return 'Creates the transaction in $cat: it counts in your plan and balances.';
  }

  @override
  String get desSinMovimiento => 'No transaction for now';

  @override
  String get desSinMovimientoSub =>
      'If it comes through your bank\'s email or you note it later, it won\'t be counted twice.';

  @override
  String get desMarcarComprado => 'Mark as bought';

  @override
  String get desCompradoNota =>
      'You can keep watching the price: turn it off on the product page.';

  @override
  String get desComprado => 'Marked as bought.';

  @override
  String get desCompradoConGasto =>
      'Marked as bought and the expense recorded.';

  @override
  String desCompradoDetalle(String monto, String fecha) {
    return 'Bought for $monto on $fecha';
  }

  @override
  String get desNadaMueve =>
      'Saving, planning or simulating never moves your money. Only «I bought it» can record the expense.';

  @override
  String get desNoExiste => 'This product is no longer on your list.';

  @override
  String get desEnlaceCopiado => 'Link copied.';

  @override
  String get desBorrar => 'Delete';

  @override
  String get desBorrarTitulo => 'Delete this product?';

  @override
  String get desBorrarTexto => 'The prices you noted are deleted too.';

  @override
  String get desBorrarComprado =>
      'Its prices are deleted. The purchase transaction, if you recorded it, stays.';

  @override
  String notaCaja(String deuda) {
    return 'Limited by your balance: from what is in your accounts we subtract what you owe on cards ($deuda) and what Base and Boost still need.';
  }

  @override
  String notaCajaCobro(String monto) {
    return 'We count $monto of scheduled income that hasn\'t arrived yet.';
  }

  @override
  String get notaPlanManda =>
      'Your accounts cover it: your plan sets the figure.';

  @override
  String get enBancosRegistrado => 'Starting balance plus what you recorded';

  @override
  String enBancosConCobro(String monto) {
    return 'Recorded balance · $monto coming this month';
  }

  @override
  String get enBancosFaltaSaldo => 'Some account is missing its balance';

  @override
  String get mdPatrimonio => 'Net worth';

  @override
  String get mdInmediato => 'Ready to use';

  @override
  String get mdInmovilizado => 'Locked away';

  @override
  String get mdDeudaTarjetas => 'Card debt';

  @override
  String get mdParaUsarHoy => 'usable today';

  @override
  String mdDesconocidas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n accounts without a balance aren\'t counted: fill them in below.',
      one: '1 account without a balance isn\'t counted: fill it in below.',
    );
    return '$_temp0';
  }

  @override
  String get mdTransferir => 'Transfer';

  @override
  String get mdPagarTarjeta => 'Pay card';

  @override
  String get mdAportar => 'Contribute';

  @override
  String get mdAnadir => 'Add';

  @override
  String mdAjenas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n accounts you operate aren\'t yours: they don\'t count or record transactions.',
      one:
          '1 account you operate isn\'t yours: it doesn\'t count or record transactions.',
    );
    return '$_temp0';
  }

  @override
  String get mdParaUsar => 'Use whenever you want';

  @override
  String get mdGuardado => 'Saved until a date';

  @override
  String get mdAnadirCuenta => 'Add account';

  @override
  String get mdAnadirTarjeta => 'Add card';

  @override
  String get mdSinCuentas =>
      'Add your accounts with the balance you see in your bank today. From there, LEEP adds and subtracts what you record to know how much you have.';

  @override
  String get mdSinTarjetas =>
      'Add your cards with their last 4 digits: that way each bank email lands on the right one and you know what you owe.';

  @override
  String get mdSinSaldo => 'No balance';

  @override
  String get mdPlazoFijo => 'Fixed-term deposit';

  @override
  String get mdCorriente => 'Checking';

  @override
  String get mdAhorro => 'Savings';

  @override
  String get mdEfectivo => 'Cash';

  @override
  String get mdCredito => 'Credit';

  @override
  String get mdDebito => 'Debit';

  @override
  String get mdDebitoTitulo => 'Debit cards';

  @override
  String get mdDebitoNota =>
      'A debit card uses its account\'s money: it has no balance of its own.';

  @override
  String get mdDebesHoy => 'You owe today';

  @override
  String mdLineaLibre(String libre, String linea) {
    return '$libre free on your $linea line';
  }

  @override
  String mdPagasEl(String fecha, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'in $n days',
      one: 'tomorrow',
      zero: 'today',
    );
    return 'Due $fecha · $_temp0';
  }

  @override
  String get mdRegistrarPago => 'Record payment';

  @override
  String get mdVerDetalle => 'See details';

  @override
  String get mdCicloEnCurso => 'Current cycle: purchases and payments';

  @override
  String get mdEditarCuenta => 'Edit';

  @override
  String get mdNuevaCuenta => 'New account';

  @override
  String get mdNuevaTarjeta => 'New card';

  @override
  String get mdNuevaSub =>
      'With the balance you see in your bank today. If you don\'t know it, leave it empty: it stays unknown, never zero.';

  @override
  String get mdNombreHint => 'Salary account, Visa Gold…';

  @override
  String get mdBanco => 'Bank';

  @override
  String get mdTipo => 'Type';

  @override
  String get mdUltimos4 => 'Last 4 digits';

  @override
  String get mdUltimos4Ayuda =>
      'It\'s what links each bank email to this account.';

  @override
  String get mdSaldoHoy => 'Today\'s balance';

  @override
  String get mdSaldoAyuda =>
      'A starting balance never counts as income. Anything you record later with an earlier date won\'t change it.';

  @override
  String get mdDeudaHoy => 'Today\'s debt';

  @override
  String get mdDeudaAyuda =>
      'What you owe on the card today, per your bank. Empty starts at zero and adds what comes by email.';

  @override
  String get mdLinea => 'Credit line';

  @override
  String get mdDiaCierre => 'Closing day';

  @override
  String get mdDiaPago => 'Payment day';

  @override
  String get mdActiva => 'Active';

  @override
  String get mdNoEsMio => 'This money isn\'t mine';

  @override
  String get mdNoEsMioSub =>
      'For accounts you operate that belong to someone else. Their transactions aren\'t recorded.';

  @override
  String get mdCuentaCreada => 'Account added.';

  @override
  String get mdCuentaGuardada => 'Account saved.';

  @override
  String mdAnulados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n transactions removed from your totals.',
      one: '1 transaction removed from your totals.',
    );
    return '$_temp0';
  }

  @override
  String get mdSaldo => 'Balance';

  @override
  String get mdSinSaldoTexto =>
      'This account has no starting balance: it doesn\'t count toward your net worth or «Yours to spend». Enter the balance you see in your bank today.';

  @override
  String mdSaldoInicial(String cuando) {
    return 'Starting balance · $cuando';
  }

  @override
  String mdSaldoVerificado(String cuando) {
    return 'Verified balance · $cuando';
  }

  @override
  String get mdSinDeudaInicial => 'No starting debt';

  @override
  String get mdDesdeEntonces => 'Transactions since then';

  @override
  String mdMovimientosN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n transactions',
      one: '1 transaction',
      zero: 'none',
    );
    return '$_temp0';
  }

  @override
  String get mdAnteriores => 'Earlier entries';

  @override
  String get mdAnterioresSaldo =>
      'don\'t move the balance: they were already in it';

  @override
  String get mdAnterioresDeuda => 'were already in your debt';

  @override
  String get mdNoConsulta =>
      'Starting balance plus what you recorded. It isn\'t a query to your bank.';

  @override
  String get mdConfirmarSaldo => 'Confirm balance';

  @override
  String get mdPonerSaldo => 'Set balance';

  @override
  String get mdConfirmarTexto =>
      'Enter what you see in your bank today. It becomes the starting point: earlier entries won\'t move it.';

  @override
  String get mdSaldoConfirmado => 'Balance verified.';

  @override
  String get mdUltimosMovimientos => 'Latest transactions';

  @override
  String get mdTransferirSub =>
      'Between your accounts: it isn\'t income or spending.';

  @override
  String get mdPagoSub =>
      'Lowers your debt and your account. It isn\'t new spending: the purchases already counted.';

  @override
  String get mdTarjeta => 'Card';

  @override
  String get mdDesde => 'From';

  @override
  String get mdHacia => 'To';

  @override
  String mdTodoLoQueDebes(String monto) {
    return 'All you owe: $monto';
  }

  @override
  String get mdMismaCuenta => 'Choose two different accounts.';

  @override
  String get mdPagoRegistrado => 'Payment recorded.';

  @override
  String get mdTransferenciaRegistrada => 'Transfer recorded.';

  @override
  String metAlDia(String monto) {
    return 'On track: $monto this month';
  }

  @override
  String get metAlMes => 'Per month';

  @override
  String get metAnotado => 'Contribution noted.';

  @override
  String get metAportar => 'Contribute';

  @override
  String metAportarA(String meta) {
    return 'Contribute to $meta';
  }

  @override
  String metAportaste(String aportado, String plan) {
    return 'You contributed $aportado of $plan';
  }

  @override
  String get metAporte => 'Contribution';

  @override
  String get metAporteMovido => 'Contribution · moved to another account';

  @override
  String get metArchivar => 'Archive';

  @override
  String get metComoSeCompone => 'What it\'s made of';

  @override
  String metComposicion(String reservado, String aportado) {
    return '$reservado set aside · $aportado contributed';
  }

  @override
  String get metCreada => 'Goal created.';

  @override
  String get metCuanto => 'How much do you need?';

  @override
  String metDe(String monto) {
    return 'of $monto';
  }

  @override
  String metDeObjetivo(String ahorrado, String objetivo) {
    return '$ahorrado of $objetivo';
  }

  @override
  String get metEditar => 'Edit goal';

  @override
  String get metEn1Anio => 'In 1 year';

  @override
  String get metEn2Anios => 'In 2 years';

  @override
  String get metEn6Meses => 'In 6 months';

  @override
  String get metEnCuenta => 'In account';

  @override
  String metEsteMesLlevas(String monto) {
    return '$monto so far this month';
  }

  @override
  String get metGuardada => 'Goal saved.';

  @override
  String get metHacerPrincipal => 'Make it the main one';

  @override
  String get metIdeaCasa => 'A home';

  @override
  String get metIdeaEmergencia => 'Emergency fund';

  @override
  String get metIdeaEquipo => 'New laptop';

  @override
  String get metIdeaViaje => 'Trip';

  @override
  String get metIdeas => 'Ideas';

  @override
  String metImpulsoDe(String mes) {
    return '$mes Boost';
  }

  @override
  String get metLiberar => 'Release';

  @override
  String get metLogradas => 'Achieved';

  @override
  String get metModoAnotar => 'Just note it';

  @override
  String get metModoAnotarSinCuentas =>
      'We\'ll note it as a contribution. Once you add your accounts you can set it aside in one.';

  @override
  String get metModoAnotarTexto =>
      'We note it as a contribution without touching your accounts: you already moved it yourself.';

  @override
  String get metModoMover => 'Move';

  @override
  String get metModoMoverTexto =>
      'We record a transfer between your accounts and count it as a contribution.';

  @override
  String get metModoReservar => 'Set aside';

  @override
  String get metModoReservarTexto =>
      'The money stays in your account but now has a purpose: it no longer counts as free.';

  @override
  String get metMovido => 'Contribution moved.';

  @override
  String get metMovimientos => 'History';

  @override
  String get metNombreHint => 'What are you saving for?';

  @override
  String metNotaPorMes(String monto, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months',
      one: '1 month',
    );
    return 'That\'s $monto a month for $_temp0.';
  }

  @override
  String get metNotaSinFecha => 'Without a date, you go at your own pace.';

  @override
  String get metNotaSinMonto =>
      'Add an amount and we\'ll tell you how much to set aside each month.';

  @override
  String get metNueva => 'New goal';

  @override
  String get metNuevaSub =>
      'Give it a name, an amount and, if you like, a date.';

  @override
  String get metParaCuando => 'By when?';

  @override
  String metParaSalto(String monto) {
    return '$monto to the next leap';
  }

  @override
  String get metPorPrioridad => 'By priority';

  @override
  String get metReserva => 'Set aside';

  @override
  String get metReservado => 'Set aside for your goal.';

  @override
  String get metReservadoT => 'Set aside';

  @override
  String get metSalioDeCuentas => 'Already left your accounts';

  @override
  String get metSigueEnCuentas => 'Still in your accounts';

  @override
  String get metSinAporteMes => 'No contribution yet this month';

  @override
  String get metSinFecha => 'No date';

  @override
  String get metSinMetasTexto =>
      'A goal gives what you set aside a purpose. Start with one.';

  @override
  String metTeFalta(String monto) {
    return '$monto to go this month';
  }

  @override
  String get metTusOtras => 'Your other goals';

  @override
  String mdReservado(String monto) {
    return '$monto set aside for goals';
  }

  @override
  String get mdLibreEnCuenta => 'Free';

  @override
  String get actDetalle => 'Transaction details';

  @override
  String get actSinIdentificar => 'Unidentified';

  @override
  String get actDelCorreo => 'From email';

  @override
  String get actAMano => 'Manual';

  @override
  String get actPorRevisar => 'To review';

  @override
  String get actCategoria => 'Category';

  @override
  String get actSinCategoria => 'Uncategorized';

  @override
  String get actSubcategoria => 'Subcategory';

  @override
  String get actMedioPago => 'Payment method';

  @override
  String get actHacia => 'To';

  @override
  String get actEnTuEquilibrio => 'In your balance';

  @override
  String get actRelaciones => 'Links and status';

  @override
  String get actVerificacion => 'Verification';

  @override
  String get actVerificado => 'Confirmed';

  @override
  String get actOrigen => 'Source';

  @override
  String get actOrigenCorreo => 'Bank email';

  @override
  String actOrigenCorreoDe(String banco) {
    return '$banco email';
  }

  @override
  String get actOrigenManual => 'Entered manually';

  @override
  String get actOperacion => 'Operation no.';

  @override
  String get actRecurrente => 'Recurring';

  @override
  String get actSi => 'Yes';

  @override
  String get actNota => 'Note';

  @override
  String get actPorQueRevisar => 'Why review it';

  @override
  String get actEditar => 'Edit transaction';

  @override
  String get tmGasto => 'Expense';

  @override
  String get tmIngreso => 'Income';

  @override
  String get tmTransferencia => 'Transfer';

  @override
  String get tmPagoTarjeta => 'Card payment';

  @override
  String get tmDevolucion => 'Refund';

  @override
  String get tmRetiroEfectivo => 'Cash withdrawal';

  @override
  String get tmAporteInversion => 'Investment contribution';

  @override
  String get tmRetiroInversion => 'Investment withdrawal';

  @override
  String get tmComision => 'Fee';

  @override
  String get actBuscar => 'Merchant, category or amount';

  @override
  String get actLimpiarBusqueda => 'Clear search';

  @override
  String actResultados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get actQuitarFiltros => 'Clear filters';

  @override
  String get actVacioMesTitulo => 'No transactions this month';

  @override
  String get actVacioMesTexto =>
      'When a bank email arrives or you add something, it shows up here.';

  @override
  String get actVacioTitulo => 'Nothing matches those filters';

  @override
  String get actVacioTexto => 'Try another search or clear the filters.';

  @override
  String get actMesAnterior => 'Previous month';

  @override
  String get actMesSiguiente => 'Next month';

  @override
  String actMesEste(String mes) {
    return '$mes · this month';
  }

  @override
  String actPorRevisarN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n transactions to review',
      one: '1 transaction to review',
    );
    return '$_temp0';
  }

  @override
  String get actPorRevisarTexto =>
      'They came from email without a sure category.';

  @override
  String get actFiltros => 'Filters';

  @override
  String actFiltrosN(int n) {
    return 'Filters · $n';
  }

  @override
  String get actFecha => 'Date';

  @override
  String get actTodoElMes => 'Whole month';

  @override
  String get actUltimos7 => 'Last 7 days';

  @override
  String get actHoy => 'Today';

  @override
  String get actAyer => 'Yesterday';

  @override
  String get actTipo => 'Type';

  @override
  String get actTodo => 'All';

  @override
  String get actGastos => 'Expenses';

  @override
  String get actIngresos => 'Income';

  @override
  String get actTransferencias => 'Transfers';

  @override
  String get actFuente => 'Source';

  @override
  String get actTodas => 'All';

  @override
  String actParecidos(int n) {
    return '$n similar transactions';
  }

  @override
  String get actParecidosTexto =>
      'Same merchant and amount on consecutive days · check them';

  @override
  String get actViendoDuplicados => 'Showing possible duplicates';

  @override
  String get actVolverLista => 'Tap to go back to the full list';

  @override
  String get selTitulo => 'Choose a category';

  @override
  String get selTexto => 'Tap a category to see its subcategories.';

  @override
  String get edComercio => 'Merchant';

  @override
  String get edMonto => 'Amount';

  @override
  String edEquivale(String pen, String tc) {
    return 'Equals $pen (rate $tc)';
  }

  @override
  String get edOpcional => 'Optional';

  @override
  String get edSuscripcion => 'It\'s a subscription';

  @override
  String get edSuscripcionTexto =>
      'It charges itself every month and shows up in Subscriptions.';

  @override
  String get edRecordar => 'Remember this correction';

  @override
  String edRecordarTexto(String comercio) {
    return 'The next purchase at $comercio will be categorized automatically.';
  }

  @override
  String get edRecordarTextoSin =>
      'The next purchase at this merchant will be categorized automatically.';

  @override
  String get edDescartar => 'Discard';

  @override
  String get edGuardar => 'Save';

  @override
  String get edCancelar => 'Cancel';

  @override
  String get edElige => 'Choose a category.';

  @override
  String get edEligeCategoria => 'Choose category';

  @override
  String get edDescartarTitulo => 'Discard this transaction?';

  @override
  String get edDescartarTexto =>
      'It leaves your totals. It isn\'t fully deleted: it\'s kept so the same email isn\'t recorded again.';

  @override
  String get motRevisaDatos => 'Check that the details are right.';

  @override
  String get motTransferencia =>
      'Confirm whether it\'s an expense, a loan or an investment contribution.';

  @override
  String get motSinCategoria =>
      'No rule recognizes it yet. Choose its category and next time it comes in on its own.';

  @override
  String get motDevolucion =>
      'Link the refund to the original expense if it applies.';

  @override
  String get motSinCuenta => 'We didn\'t recognize the account or card.';

  @override
  String motSinCuentaDe(String cuenta) {
    return 'We didn\'t recognize the account or card $cuenta.';
  }

  @override
  String motEntradaAjena(String quien) {
    return 'Money came into your account from $quien.';
  }

  @override
  String motSalidaAjena(String quien) {
    return 'It went to an account that isn\'t yours: $quien.';
  }

  @override
  String get revIntro =>
      'What already has a rule came in on its own. These don\'t yet: when you choose the category, it becomes a rule and next time it happens without you.';

  @override
  String get revReaplicar => 'Reapply rules';

  @override
  String get revNadaQueReaplicar => 'There was nothing to recategorize.';

  @override
  String revResueltos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n transactions sorted themselves out.',
      one: '1 transaction sorted itself out.',
    );
    return '$_temp0';
  }

  @override
  String get revEntraronSolas => 'Came in on their own';

  @override
  String revEsteMes(int n) {
    return '$n this month';
  }

  @override
  String get revTodoEnOrden => 'All clear';

  @override
  String get revTodoEnOrdenTexto =>
      'Nothing is waiting on you. The rules you created already work on their own.';

  @override
  String get revSugerida => 'Suggested';

  @override
  String get revSinSugerencia => 'No suggestion';

  @override
  String get revCambiar => 'change';

  @override
  String get revElegir => 'choose';

  @override
  String get revEsMio => 'It\'s mine, categorize it';

  @override
  String get revNoEsMio => 'Not mine';

  @override
  String revClasificado(String categoria) {
    return 'Done: $categoria. Next time it comes in on its own.';
  }

  @override
  String get regNuevoGasto => 'New expense';

  @override
  String get regNuevoIngreso => 'New income';

  @override
  String get regSubGasto => 'What your bank doesn\'t email you about.';

  @override
  String get regSubIngreso =>
      'Your bank doesn\'t tell you when your pay arrives.';

  @override
  String regPaso(int n) {
    return 'Step $n of 2';
  }

  @override
  String get regComoPagaste => 'How did you pay?';

  @override
  String get regDondeEntro => 'Where did it go in?';

  @override
  String get regEfectivo => 'Cash';

  @override
  String get regSinCuentas =>
      'No accounts in this currency: it\'s noted without one.';

  @override
  String get regFecha => 'Date';

  @override
  String get regSiguiente => 'Next';

  @override
  String get regEscribeMonto => 'Enter an amount';

  @override
  String get regCambiar => 'Change';

  @override
  String get regEfectivoNota =>
      'In cash: it counts as this month\'s spending but doesn\'t come out of any account, since Leep doesn\'t track your cash as a balance.';

  @override
  String get regEnQue => 'On what?';

  @override
  String get regDeDonde => 'From where?';

  @override
  String get regCategoriaNota => 'Tap to see all categories';

  @override
  String get regLasDeSiempre => 'Your usual ones';

  @override
  String get regDonde => 'Where';

  @override
  String get regConcepto => 'Description';

  @override
  String get regRegistrar => 'Save expense';

  @override
  String get regAnotar => 'Save income';

  @override
  String regAnotado(String monto) {
    return 'Saved: $monto';
  }

  @override
  String get regComercioEfectivo => 'Cash expense';

  @override
  String get regComercioGasto => 'Expense';

  @override
  String get regComercioIngreso => 'Income';

  @override
  String get regSueldo => 'Salary';

  @override
  String get regQuincena => 'Half-month pay';

  @override
  String get regGratificacion => 'Bonus (gratificación)';

  @override
  String get regDividendos => 'Dividends';

  @override
  String get regIntereses => 'Interest';

  @override
  String get regAlquiler => 'Rent';

  @override
  String get regFreelance => 'Freelance';

  @override
  String get regReembolso => 'Reimbursement';

  @override
  String get regOtro => 'Other';

  @override
  String catIntro(int n) {
    return 'There are $n groups with their built-in subcategories. You can create your own and decide which category each one belongs to.';
  }

  @override
  String get catCrear => 'Create';

  @override
  String get catNotaReglas =>
      'When you correct a transaction\'s category, the correction is saved as a rule — even if you created the category yourself.';

  @override
  String get catQueCrear => 'What do you want to create?';

  @override
  String get catPrincipal => 'Main category';

  @override
  String get catPrincipalTexto => 'A new group, with its own budget limit';

  @override
  String get catSub => 'Subcategory';

  @override
  String get catSubTexto => 'A part inside a category you choose';

  @override
  String catPartes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n parts',
      one: '1 part',
      zero: 'no parts',
    );
    return '$_temp0';
  }

  @override
  String get catSinPartes => 'It has no parts yet.';

  @override
  String get catEditarGrupo => 'Edit category';

  @override
  String get catEditarSub => 'Edit subcategory';

  @override
  String get catEmojiTexto =>
      'Tap the circle and type any emoji from your keyboard.';

  @override
  String get catFaltaSub => 'Choose its category and give it a name.';

  @override
  String get catFaltaNombre => 'Give it a name.';

  @override
  String catQuitarTitulo(String nombre) {
    return 'Remove “$nombre”?';
  }

  @override
  String get catQuitarTexto =>
      'It stops showing up when choosing a category. Transactions that already use it don\'t change.';

  @override
  String get catQuitar => 'Remove';

  @override
  String get catQuitarSub => 'Remove this subcategory';

  @override
  String get catSubNueva => 'New subcategory';

  @override
  String get catGrupoNuevo => 'New category';

  @override
  String get catPaso1 => '1 · Which main category it belongs to';

  @override
  String get catPaso2 => '2 · What it\'s called';

  @override
  String get catPaso3 => '3 · Its emoji';

  @override
  String get catSubHint => 'Bakery, parking, vet…';

  @override
  String get catColorDelGrupo =>
      'The color comes from the main category, so parts of the same group read together in the budget.';

  @override
  String get catCrearSub => 'Create subcategory';

  @override
  String get catCrearGrupo => 'Create category';

  @override
  String get catComoSeLlama => 'What it\'s called';

  @override
  String get catGrupoHint => 'Pets, Studies, Kids…';

  @override
  String get catRenombrarNota =>
      'If you rename it, the change reaches the transactions, rules and limits that already used it.';

  @override
  String get catSuEmoji => 'Its emoji';

  @override
  String get catSuColor => 'Its color';

  @override
  String get catMasColores => 'More colors';

  @override
  String get catMenosColores => 'Fewer colors';

  @override
  String get subVacioTitulo => 'No subscriptions detected yet';

  @override
  String get subVacioTexto =>
      'The same charge needs to repeat for a few months with the same amount around the same day. Sync your email and check back in a couple of months.';

  @override
  String get subTodas => 'All';

  @override
  String get subActivas => 'Active';

  @override
  String get subPuedeQueNo => 'Maybe gone';

  @override
  String get subNota =>
      'They come from looking at your charges: one that stops charging disappears on its own. To add one, open its transaction and turn on “It\'s a subscription”. If the charge is already recorded as a transaction, it isn\'t counted again.';

  @override
  String get subFijo => 'Fixed every month';

  @override
  String subActivasN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n active',
      one: '1 active',
    );
    return '$_temp0';
  }

  @override
  String get subAlAnio => 'projected per year';

  @override
  String get subProximo => 'next charge';

  @override
  String subProximoDe(String nombre) {
    return 'next: $nombre';
  }

  @override
  String subDia(int d) {
    return 'Day $d';
  }

  @override
  String get subOrigenTuya => 'Yours';

  @override
  String get subOrigenRegla => 'By rule';

  @override
  String get subOrigenDetectada => 'Detected';

  @override
  String subMensualDia(int d) {
    return 'Monthly · day ~$d';
  }

  @override
  String subUltimo(String fecha) {
    return 'Last charge $fecha';
  }

  @override
  String subAlAnioDe(String monto) {
    return '$monto a year';
  }

  @override
  String subSinCobrar(int n) {
    return '$n days without a charge';
  }

  @override
  String subCargos(int cargos, int meses) {
    return '$cargos charges over $meses months';
  }

  @override
  String get subVerCobros => 'See its charges';

  @override
  String get subNoEs => 'Not a subscription';

  @override
  String get subYaNoLaTengo => 'I don\'t have it anymore';

  @override
  String subYaNoCuenta(String nombre) {
    return '$nombre no longer counts as a subscription.';
  }

  @override
  String get actEsSuscripcion => 'It\'s a subscription';

  @override
  String get a11yIntro =>
      'Everything here applies instantly and stays saved. Try it and watch the app change behind.';

  @override
  String get a11yTamanio => 'Text size';

  @override
  String get a11yTamanioSub =>
      'Scales the whole interface, not just the letters: buttons grow with it. It adds to what your phone already asks for.';

  @override
  String get a11yNormal => 'Normal';

  @override
  String get a11yGrande => 'Large';

  @override
  String get a11yMuyGrande => 'Extra large';

  @override
  String get a11yToque => 'Large touch targets';

  @override
  String get a11yToqueSub => 'Taller rows and buttons, easier to hit';

  @override
  String get a11yEtiquetas => 'Label income and expense';

  @override
  String get a11yEtiquetasSub =>
      'Don’t rely on color: every transaction says whether it adds or subtracts';

  @override
  String get a11yAnimaciones => 'Animations';

  @override
  String get a11yAnimacionesSub =>
      'Bars and rings grow in on entry. Turn it off if motion makes you dizzy';

  @override
  String get a11yPuesto => 'What’s already built in';

  @override
  String get a11yPuesto1 =>
      'No figure relies on color alone: every amount has a sign and, if you want, the word “expense” or “income”.';

  @override
  String get a11yPuesto2 =>
      'Every icon-only button has a name for screen readers.';

  @override
  String get a11yPuesto3 =>
      'If your phone asks to “reduce motion”, the app follows without you touching anything.';

  @override
  String get a11yPuesto4 =>
      'Tabular figures: a column of amounts never goes crooked.';

  @override
  String get a11yPuesto5 =>
      'The eye at the top hides and shows figures on any screen, without coming here.';

  @override
  String get a11yVerResumen => 'See the overview with these settings';

  @override
  String get a11yEsGasto => 'expense';

  @override
  String get a11yEsIngreso => 'income';

  @override
  String get fueIntro =>
      'What the app can’t work out on its own, it asks for outside. These are all the sources it queries today, and every figure in the app can be traced back here.';

  @override
  String get fueConectado => 'Connected';

  @override
  String get fueSinConectar => 'Not connected';

  @override
  String get fueEnUso => 'In use';

  @override
  String get fueEnReserva => 'Standby';

  @override
  String get fueSinConsultar => 'Not queried yet';

  @override
  String get fueNunca => 'Not yet';

  @override
  String get fueCorreoDato => 'Your banks’ emails';

  @override
  String get fueCorreoDetalle =>
      'Read-only permission and nothing else: it can’t write, send or delete.';

  @override
  String get fueSinRemitentes =>
      'You have no active senders yet, so it brings nothing in.';

  @override
  String fueRemitentes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'It only reads the $n senders you have active.',
      one: 'It only reads the one sender you have active.',
    );
    return '$_temp0';
  }

  @override
  String get fueCorreoAlimenta => 'Transactions';

  @override
  String get fueCorreoCadencia => 'When you tap sync';

  @override
  String get fueTcDato => 'USD/PEN exchange rate';

  @override
  String get fueTcDetalle => 'The first one tried. Free and keyless.';

  @override
  String get fueTcAlimenta => 'The soles equivalent';

  @override
  String get fueTcCadencia => 'Once a day, when reading email';

  @override
  String get fueRespaldoDato => 'Backup exchange rate';

  @override
  String get fueRespaldoDetalle =>
      'Only queried if the first one didn’t answer.';

  @override
  String get fueRespaldoCadencia => 'Only when needed';

  @override
  String get fueAlimenta => 'Feeds';

  @override
  String get fueUltima => 'Last read';

  @override
  String get fueFrecuencia => 'Frequency';

  @override
  String get fueOrigen => 'Source';

  @override
  String get fueOrden => 'Order of preference';

  @override
  String get fueOrden1 => 'What’s saved.';

  @override
  String get fueOrden1Sub =>
      'A March expense is valued at March’s rate, never today’s.';

  @override
  String get fueOrden2 => 'The online source.';

  @override
  String get fueOrden2Sub =>
      'open.er-api.com first; if it doesn’t answer, frankfurter.app.';

  @override
  String get fueOrden3 => 'The fallback.';

  @override
  String get fueOrden3Sub =>
      'With nothing saved and no network, the fallback value is used. An unconverted amount would break every total of the month, so it never fails silently.';

  @override
  String get fueActualizar => 'Refresh the exchange rate';

  @override
  String get fueActualizado => 'Today’s exchange rate saved';

  @override
  String get fueSinRespuesta =>
      'No source answered. The last saved one is still in use.';

  @override
  String get fueNadaSale =>
      'These sources only bring data in: the app doesn’t send your transactions anywhere.';

  @override
  String get perSinNombre => 'No name yet';

  @override
  String get perSinCuenta => 'No Google account connected';

  @override
  String get perCompletada => 'Information completed';

  @override
  String perLlenos(int n, int total) {
    return '$n of $total';
  }

  @override
  String get perNota =>
      'These details are optional and stay on this phone. They help fit the plan to your situation.';

  @override
  String get perPersonales => 'Personal details';

  @override
  String get perNombre => 'Preferred name';

  @override
  String get perNombreHint => 'What should we call you';

  @override
  String get perNacimiento => 'Date of birth';

  @override
  String get perCiudad => 'City';

  @override
  String get perOcupacion => 'Occupation';

  @override
  String get perOcupacionHint => 'E.g. engineer, teacher, student';

  @override
  String get perFinanciera => 'Financial information';

  @override
  String get perIngreso => 'Approximate monthly income';

  @override
  String get perTipo => 'Income type';

  @override
  String get perFijo => 'Fixed salary';

  @override
  String get perVariable => 'Variable';

  @override
  String get perMixto => 'Mixed';

  @override
  String get perDiaPago => 'Payday';

  @override
  String get perDiaPagoSub => 'The monthly cycle starts on this date';

  @override
  String get perHogar => 'Household';

  @override
  String get perConvivencia => 'Living situation';

  @override
  String get perSolo => 'Alone';

  @override
  String get perPareja => 'With partner';

  @override
  String get perFamilia => 'With family';

  @override
  String get perDependientes => 'Financial dependents';

  @override
  String get perDependientesSub => 'People in your care';

  @override
  String get perUnaMenos => 'One fewer';

  @override
  String get perUnaMas => 'One more';

  @override
  String get perBuscas => 'What you want from Leep';

  @override
  String get perBuscasSub => 'Pick as many as you like';

  @override
  String get perObjSaber => 'Know where my money goes';

  @override
  String get perObjAhorrar => 'Save for something';

  @override
  String get perObjDeudas => 'Get out of debt';

  @override
  String get perObjInvertir => 'Start investing';

  @override
  String get perObjAntojos => 'Spend less on impulse buys';

  @override
  String get perGuardar => 'Save changes';

  @override
  String get perTodoGuardado => 'All saved';

  @override
  String get perGuardado => 'Profile saved';

  @override
  String get perNota2 =>
      'Everything is saved on this phone, like the rest of your data. There’s no server to send it to.';

  @override
  String get perCerrarSesion => 'Sign out';

  @override
  String get cajLema => 'Take the next leap.';

  @override
  String get cajCerrar => 'Close settings';

  @override
  String get cajApariencia => 'Appearance';

  @override
  String get cajIdioma => 'Language';

  @override
  String get cajClaroT => 'Light';

  @override
  String get cajAuto => 'Auto';

  @override
  String get cajOscuroT => 'Dark';

  @override
  String get cajClaro => 'light';

  @override
  String get cajOscuro => 'dark';

  @override
  String cajTemaAuto(String modo) {
    return 'Follows your phone: it’s $modo right now.';
  }

  @override
  String cajTemaFijo(String modo) {
    return 'Always $modo, whatever your phone does.';
  }

  @override
  String get cajCorreo => 'Bank alerts by email';

  @override
  String get cajCorreoNota =>
      'Read-only permission. Leep will never ask for your email password.';

  @override
  String get cajSubRevision => 'What came in by email without a sure category';

  @override
  String get cajSubInsights => 'What’s worth a look this month';

  @override
  String get cajSubCategorias => 'Organize your spending your way';

  @override
  String get cajSubSuscripciones => 'What gets charged every month on its own';

  @override
  String get cajSubAjustes => 'Senders, cards and rules';

  @override
  String get cajSubFuentes => 'Where every figure comes from';

  @override
  String get cajSubAccesibilidad => 'Text size and motion';

  @override
  String get cajMonedas => 'Currencies';

  @override
  String get cajMonedasNota =>
      'We keep your soles and your dollars separate. Switch between them here or with the button at the top.';

  @override
  String get cajSoles => 'Soles';

  @override
  String get cajDolares => 'Dollars';

  @override
  String get cajCambioHoy => 'Today’s rate';

  @override
  String get cajVerOnboarding => 'See the onboarding';

  @override
  String get ajCorreo => 'Your email';

  @override
  String get ajCorreoNota =>
      'The app only reads emails from the banks you allow. Nothing else in your inbox is touched, and it can’t write, send or delete anything.';

  @override
  String get ajConectaNota =>
      'Connect your Gmail so your spending records itself. Until then you can use the app by entering everything by hand.';

  @override
  String get ajConectarGoogle => 'Connect with Google';

  @override
  String get ajDesconectarTitulo => 'Disconnect your email?';

  @override
  String get ajDesconectarNota =>
      'The read permission is removed. Transactions already recorded stay on the phone: nothing is deleted.';

  @override
  String get ajCancelar => 'Cancel';

  @override
  String get ajDesconectar => 'Disconnect';

  @override
  String get ajSync => 'Sync';

  @override
  String get ajSyncNota =>
      'A normal sync checks the last few days. If you just installed the app, process a past range to bring in your earlier months at once.';

  @override
  String ajDesde(String fecha) {
    return 'From $fecha';
  }

  @override
  String ajHasta(String fecha) {
    return 'To $fecha';
  }

  @override
  String get ajProcesando => 'Processing…';

  @override
  String get ajProcesar => 'Process past emails';

  @override
  String get ajUltimaCorrida => 'Last run';

  @override
  String get ajSyncFallo => 'Couldn’t sync';

  @override
  String get ajTarjetas => 'Which cards are recorded';

  @override
  String get ajTarjetasNota =>
      'By default only credit card purchases are recorded. Debit card emails are ignored. Plin payments are the built-in exception: they aren’t a card purchase, they’re money you send to a person.';

  @override
  String get ajDebito => 'Also record the debit card';

  @override
  String get ajTerceros => 'Transfers to someone else';

  @override
  String get ajTercerosNota =>
      'What to do when you send money to someone: your mom, a friend, a supplier. It doesn’t apply to transfers between your own accounts, which are always neutral.';

  @override
  String get ajTerIgnorar => 'Don’t record them';

  @override
  String get ajTerNeutro => 'Record as an internal transfer';

  @override
  String get ajTerGasto => 'Record as an expense';

  @override
  String get ajTerIgnorarSub => 'The email is ignored. This is the default.';

  @override
  String get ajTerNeutroSub =>
      'It’s noted but doesn’t count as a monthly expense.';

  @override
  String get ajTerGastoSub =>
      'It counts as an expense and goes to From email for review.';

  @override
  String get ajReglas => 'Classification rules';

  @override
  String get ajReglasNota =>
      'They’re checked in priority order and the first match wins. Learned ones came from your corrections.';

  @override
  String ajReglasCuenta(int n, int a) {
    return '$n rules · $a learned from your corrections';
  }

  @override
  String get ajReglasTop => 'The busiest ones';

  @override
  String get ajRemitentes => 'Allowed senders';

  @override
  String get ajRemitentesNota =>
      'Only emails from these addresses are read. BANKS ONLY: don’t add shops like Rappi or stores. The real expense is what the bank charges; if the store’s receipt came in too, the same purchase would count twice and your totals would be inflated without any warning.';

  @override
  String get ajDatos => 'Your data';

  @override
  String get ajDatosNota =>
      'Everything you see in this app lives only on this phone, in a local database. There’s no server, no account to create and nothing is uploaded anywhere. Emails are read straight from Gmail with the permission you gave, processed right here and not stored: all that’s left of each one is the transaction it produced.';

  @override
  String get ajBorrarTodo => 'Erase everything and start over';

  @override
  String get ajBorrarTitulo => 'Erase everything?';

  @override
  String get ajBorrarNota =>
      'Your transactions, budgets, accounts and learned rules are erased. Everything goes back to factory state. This can’t be undone.';

  @override
  String get ajBorrar => 'Erase everything';

  @override
  String get ajBorrado => 'Done, starting from scratch.';

  @override
  String get onbLema => 'Your money takes the next leap.';

  @override
  String onbPaso(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String get onbAtras => 'Back';

  @override
  String get onbSeguir => 'Continue';

  @override
  String get onbEntrar => 'Go to Leep';

  @override
  String get onbTitulo => 'Your finances, in order and in one place.';

  @override
  String get onbIntro =>
      'LEEP reads the alerts your bank already sends you and turns them into sorted transactions, so you can focus on understanding them.';

  @override
  String get onbMisFinanzas => 'My finances';

  @override
  String get onbEmpezar => 'Start with my data';

  @override
  String get onbEmpezarSub =>
      'Three short steps, none required. You can change everything later.';

  @override
  String get onbComenzar => 'Get started';

  @override
  String get onbPrivacidad =>
      'Your data is saved on this phone. LEEP doesn’t send it to any server.';

  @override
  String get onbMonedasTitulo => 'Language and currency';

  @override
  String get onbMonedasSub =>
      'Sets how dates and amounts look. You can change them anytime from the menu.';

  @override
  String get onbMonedaLibro => 'Start by viewing';

  @override
  String get onbMonedasNota =>
      'Each currency keeps its own books: its transactions, budget and goals. Nothing is added across currencies without telling you.';

  @override
  String get onbCorreoTitulo => 'How your transactions arrive';

  @override
  String get onbCorreoSub =>
      'It’s best to connect the email where your bank alerts arrive. Otherwise, you enter them by hand with the + button.';

  @override
  String get onbFuenteCorreo => 'Bank alerts by email';

  @override
  String get onbFuenteCorreoSub =>
      'Gmail, read-only. Today it fully reads BCP alerts.';

  @override
  String get onbConGoogle => 'Continue with Google';

  @override
  String get onbFuenteMano => 'Manual entry';

  @override
  String get onbFuenteManoSub =>
      'With the + button on any screen, in two steps.';

  @override
  String get onbSiempre => 'Always';

  @override
  String get onbCorreoNota =>
      'LEEP will never ask for your bank or email passwords, and never marks anything as connected when it isn’t.';

  @override
  String get onbPlanTitulo => 'Your monthly plan';

  @override
  String get onbPlanSub =>
      'Optional. If you leave it blank, LEEP won’t make up numbers: it’ll ask when they’re needed.';

  @override
  String get onbIngreso => 'Expected monthly income';

  @override
  String get onbPresupuesto => 'Budget by category';

  @override
  String get onbPresupuestoSub =>
      'We build it from your last three months of transactions.';

  @override
  String get onbPresupuestoVacio =>
      'There’s no history to work it out yet. Set it by hand in Plan whenever you like.';

  @override
  String onbPresupuestoListo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Done: $n categories with limits based on what you already spend.',
      one: 'Done: 1 category with a limit based on what you already spend.',
    );
    return '$_temp0';
  }

  @override
  String get onbArmar => 'Build it from my history';

  @override
  String get onbPlanNota =>
      'Your income splits the plan into Base, Joy and Boost. Adjust it anytime in Plan.';

  @override
  String get invPortafolio => 'Portfolio';

  @override
  String get invVacio => 'You haven’t recorded any investments yet';

  @override
  String get invVacioSub =>
      'If you already have money invested, use the button below: it asks how much you put in and what it’s worth today, and that’s it. No need to rebuild every purchase.';

  @override
  String get invYaTengo => 'I already have investments';

  @override
  String get invEnDolares => 'dollars';

  @override
  String get invEnSoles => 'soles';

  @override
  String invOtraMoneda(int n, String moneda) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'You have $n investments in $moneda: they show in that book, using the button at the top.',
      one:
          'You have 1 investment in $moneda: it shows in that book, using the button at the top.',
    );
    return '$_temp0';
  }

  @override
  String get invInvertido => 'Invested';

  @override
  String get invValeHoy => 'Worth today';

  @override
  String get invGanancia => 'Gain';

  @override
  String get invRendimiento => 'Return';

  @override
  String get invPosiciones => 'Holdings';

  @override
  String get invAgregar => 'Add';

  @override
  String invCosto(String monto) {
    return 'Cost $monto';
  }

  @override
  String get invDistribucion => 'Allocation';

  @override
  String get invFormSub =>
      'No need to rebuild every purchase: just how much you put in and what it’s worth today.';

  @override
  String get invQueEs => 'What it is';

  @override
  String get invQueEsHint => 'Trii fund, stocks, term deposits…';

  @override
  String get invCodigo => 'Short code';

  @override
  String get invPusiste => 'How much you put in';

  @override
  String get invValeHoyForm => 'What it’s worth today';

  @override
  String get invMoneda => 'Currency';

  @override
  String get invGuardar => 'Save';

  @override
  String get invFalta => 'The code or the amount invested is missing.';

  @override
  String get errCargar => 'Couldn’t load';

  @override
  String get errReintentar => 'Try again';

  @override
  String grafOtras(int n) {
    return '$n others';
  }

  @override
  String get grafIngresos => 'Income';

  @override
  String get grafGastos => 'Expenses';

  @override
  String get expTitulo => 'Download my transactions';

  @override
  String get expSub => 'CSV file for Excel or Google Sheets';

  @override
  String get expVacio => 'There are no transactions to download yet.';

  @override
  String get expFallo => 'Couldn’t create the file. Please try again.';

  @override
  String get expAsunto => 'My Leep transactions';

  @override
  String get expFecha => 'Date';

  @override
  String get expHora => 'Time';

  @override
  String get expTipo => 'Type';

  @override
  String get expComercio => 'Merchant';

  @override
  String get expCategoria => 'Category';

  @override
  String get expSubcategoria => 'Subcategory';

  @override
  String get expMonto => 'Amount';

  @override
  String get expMoneda => 'Currency';

  @override
  String get expMontoSoles => 'Amount in soles';

  @override
  String get expCuenta => 'Account';

  @override
  String get expBanco => 'Bank';

  @override
  String get expOrigen => 'Source';

  @override
  String get expNotas => 'Notes';
}
