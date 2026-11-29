// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class L10nEs extends L10n {
  L10nEs([String locale = 'es']) : super(locale);

  @override
  String get navInicio => 'Inicio';

  @override
  String get navActividad => 'Actividad';

  @override
  String get navPlan => 'Plan';

  @override
  String get navMetas => 'Metas';

  @override
  String get navMiDinero => 'Mi dinero';

  @override
  String get secRevisar => 'Revisar';

  @override
  String get secCategorias => 'Categorías';

  @override
  String get secSuscripciones => 'Suscripciones';

  @override
  String get secAccesibilidad => 'Accesibilidad';

  @override
  String get secPerfil => 'Perfil';

  @override
  String get secFuentes => 'Fuentes de datos';

  @override
  String get secAjustes => 'Ajustes';

  @override
  String get miDineroCuentas => 'Cuentas';

  @override
  String get miDineroTarjetas => 'Tarjetas';

  @override
  String get miDineroInversiones => 'Inversiones';

  @override
  String get abrirMenu => 'Abrir el menú';

  @override
  String get volver => 'Volver';

  @override
  String get cerrar => 'Cerrar';

  @override
  String get guardar => 'Guardar';

  @override
  String get usar => 'Usar';

  @override
  String get libroSoles => 'Libro en soles';

  @override
  String get libroDolares => 'Libro en dólares';

  @override
  String get cambiarMes => 'Cambiar de mes';

  @override
  String get syncLeer => 'Volver a leer tu correo';

  @override
  String get syncConectar => 'Conecta tu Gmail';

  @override
  String syncNuevos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n movimientos nuevos',
      one: '1 movimiento nuevo',
    );
    return '$_temp0';
  }

  @override
  String get syncNada => 'Todo al día. Nada nuevo que registrar.';

  @override
  String get syncDetalle => 'Detalle';

  @override
  String get syncUltima => 'Última sincronización';

  @override
  String get registrarMovimiento => 'Registrar un movimiento';

  @override
  String get idioma => 'Idioma';

  @override
  String get tema => 'Tema';

  @override
  String get saludoManana => 'Buenos días';

  @override
  String get saludoTarde => 'Buenas tardes';

  @override
  String get saludoNoche => 'Buenas noches';

  @override
  String saludoConNombre(String saludo, String nombre) {
    return '$saludo, $nombre';
  }

  @override
  String saludoSubActual(String fecha) {
    return '$fecha · así va tu mes';
  }

  @override
  String saludoSubPasado(String mes) {
    return 'Así cerró $mes';
  }

  @override
  String get libreKicker => 'Libre para ti';

  @override
  String get libreKickerExcedido => 'Libre para ti · excedido';

  @override
  String librePorDia(String monto) {
    return '$monto al día';
  }

  @override
  String libreHoyYMas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n días más',
      one: '1 día más',
    );
    return ' · hoy y $_temp0';
  }

  @override
  String get libreUltimoDia => ' · hoy es el último día del mes';

  @override
  String deficitBase(String monto) {
    return 'Lo esencial va $monto por encima de lo planificado en Base.';
  }

  @override
  String deficitImpulso(String monto) {
    return 'Aportaste $monto más de lo planificado en Impulso.';
  }

  @override
  String deficitDisfrute(String monto) {
    return 'Gastaste $monto más de lo planificado en Disfrute.';
  }

  @override
  String get deDondeSale => '¿De dónde sale?';

  @override
  String get segReservado => 'Reservado';

  @override
  String get segGastadoDisfrute => 'Gastado en Disfrute';

  @override
  String get segLibre => 'Libre';

  @override
  String notaReservado(String base, String imp) {
    return 'Reservado = Base $base + Impulso $imp.';
  }

  @override
  String get notaSoloPlan =>
      'Sale de tu plan: lo que planificaste para Base e Impulso queda reservado y lo que gastaste en Disfrute ya salió. Tus saldos todavía no entran en esta cifra.';

  @override
  String extraIngreso(String monto) {
    return 'Entró $monto más de lo planificado. Súbelo en tu plan si quieres sumarlo a Libre para ti.';
  }

  @override
  String get enBancosHoy => 'En bancos hoy';

  @override
  String enBancosRegistro(String fecha) {
    return 'Tu último registro · $fecha';
  }

  @override
  String get enBancosSin => 'Aún no registras tus saldos';

  @override
  String get enBancosNota =>
      'Es lo que anotaste en Mi dinero, no una consulta a tu banco.';

  @override
  String get sinDatosTitulo => 'Aún no podemos calcularlo';

  @override
  String get sinDatosTexto =>
      'Necesitamos tu ingreso del mes y tus primeros gastos. Mientras tanto, no te mostramos una cifra inventada.';

  @override
  String get fijarIngreso => 'Fijar mi ingreso';

  @override
  String get registrarGasto => 'Registrar un gasto';

  @override
  String pasadoKicker(String mes) {
    return 'Cierre de $mes';
  }

  @override
  String pasadoDetalle(String ing, String gas, String apo) {
    return 'Entró $ing · gastaste $gas · aportaste $apo';
  }

  @override
  String get pasadoQuedo => 'Te quedó';

  @override
  String get pasadoFalto => 'Te faltó';

  @override
  String get ojoMostrar => 'Mostrar montos';

  @override
  String get ojoOcultar => 'Ocultar montos';

  @override
  String get tuEquilibrio => 'Tu equilibrio';

  @override
  String get distribucionPlanificada => 'Distribución planificada';

  @override
  String get pilarBase => 'Base';

  @override
  String get pilarDisfrute => 'Disfrute';

  @override
  String get pilarImpulso => 'Impulso';

  @override
  String get pilarBaseDesc => 'Necesidades y obligaciones';

  @override
  String get pilarDisfruteDesc => 'Gustos y experiencias';

  @override
  String get pilarImpulsoDesc => 'Ahorro, metas e inversiones';

  @override
  String get verboGastado => 'gastado';

  @override
  String get verboAportado => 'aportado';

  @override
  String verPilarEnPlan(String pilar) {
    return 'Ver $pilar en Plan';
  }

  @override
  String get necesitaAtencion => 'Necesita tu atención';

  @override
  String verMas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ver $n más',
      one: 'Ver 1 más',
    );
    return '$_temp0';
  }

  @override
  String get verMenos => 'Ver menos';

  @override
  String get todoEnOrden => 'Todo en orden';

  @override
  String get nadaPendiente => 'No tienes nada pendiente por ahora.';

  @override
  String get cuandoHoy => 'hoy';

  @override
  String get cuandoManana => 'mañana';

  @override
  String cuandoEnDias(int n) {
    return 'en $n días';
  }

  @override
  String get chipHoy => 'Hoy';

  @override
  String chipDias(int n) {
    return '$n d';
  }

  @override
  String alTarjetaTitulo(String tarjeta) {
    return 'Vence el pago de $tarjeta';
  }

  @override
  String alTarjetaTexto(String cuando, String monto) {
    return 'Vence $cuando · consumo del mes $monto';
  }

  @override
  String alExcedidoUno(String cat) {
    return 'Excedido en $cat';
  }

  @override
  String alExcedidoVarios(int n) {
    return '$n presupuestos excedidos';
  }

  @override
  String alExcedidoTexto(String monto) {
    return '$monto por encima de tu límite';
  }

  @override
  String alExcedidoTextoVarios(String monto, String cats) {
    return '$monto por encima · $cats';
  }

  @override
  String get chipExcedido => 'Excedido';

  @override
  String alRevisar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n movimientos por revisar',
      one: '1 movimiento por revisar',
    );
    return '$_temp0';
  }

  @override
  String get alRevisarTexto => 'Llegaron del correo · confirma su categoría';

  @override
  String get chipRevisar => 'Revisar';

  @override
  String alSuscripcion(String comercio, String cuando) {
    return '$comercio se cobra $cuando';
  }

  @override
  String alSuscripcionTexto(String monto) {
    return 'Suscripción · $monto';
  }

  @override
  String alImpulso(String monto) {
    return 'Pendiente de aportar: $monto en Impulso';
  }

  @override
  String get alImpulsoTexto => 'Lo que planificaste para metas e inversiones';

  @override
  String get tuProximoSalto => 'Tu próximo salto';

  @override
  String metaDeObjetivo(String ahorrado, String objetivo) {
    return '$ahorrado de $objetivo';
  }

  @override
  String metaFalta(String monto) {
    return 'Faltan $monto';
  }

  @override
  String get metaCumplida => '¡Lo lograste!';

  @override
  String get metaSinMetaTitulo => 'Ponle nombre a tu próximo salto';

  @override
  String get metaSinMetaTexto => 'Crea una meta y aparta para ella cada mes.';

  @override
  String get exploraTuMes => 'Explora tu mes';

  @override
  String get exploraActividad => 'Tus movimientos del mes';

  @override
  String get exploraActividadSub => 'Búscalos, fíltralos y corrígelos';

  @override
  String get exploraPlan => 'Tu plan del mes';

  @override
  String get exploraPlanSub => 'Presupuesto por categoría';

  @override
  String get eqAjustarTitulo => 'Ajustar tu equilibrio';

  @override
  String get eqAjustarTexto =>
      'Reparte tu ingreso del mes entre lo esencial, lo que disfrutas y lo que te impulsa.';

  @override
  String get eqIngresoPlanificado => 'Ingreso planificado';

  @override
  String get eqIngresoAyuda =>
      'Cuánto esperas que entre cada mes en este libro.';

  @override
  String eqSugerenciaIngreso(String monto) {
    return 'El mes pasado entraron $monto';
  }

  @override
  String get eqSugerido => 'Usar 50 · 30 · 20';

  @override
  String eqSuma(int pct) {
    return 'Suma $pct%: tiene que sumar 100%.';
  }

  @override
  String get eqGuardado => 'Tu equilibrio quedó guardado.';

  @override
  String eqDelIngreso(String monto) {
    return '$monto al mes';
  }
}
