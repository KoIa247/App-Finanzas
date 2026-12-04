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

  @override
  String get noSePudoCargar => 'No se pudo cargar';

  @override
  String get planEsteMes => 'Este mes';

  @override
  String get planHistorial => 'Historial';

  @override
  String get planPresupuestoDisponible => 'Presupuesto disponible';

  @override
  String get planPresupuestoExcedido => 'Presupuesto excedido';

  @override
  String get planGastoTotal => 'Gasto total del mes';

  @override
  String get planGastado => 'Gastado';

  @override
  String planAsignadoEn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n categorías',
      one: '1 categoría',
    );
    return 'Asignado en $_temp0';
  }

  @override
  String planAvanceMes(int pct, int n, String mes) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n días de $mes por delante',
      one: '1 día de $mes por delante',
      zero: 'último día de $mes',
    );
    return '$pct% del mes · $_temp0';
  }

  @override
  String planExcedidas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n categorías excedidas',
      one: '1 categoría excedida',
    );
    return '$_temp0';
  }

  @override
  String get planCerrado => 'Mes cerrado.';

  @override
  String planCerradoConLimites(String monto) {
    return 'Mes cerrado · asignaste $monto.';
  }

  @override
  String get planSinLimites =>
      'Aún no pones límites. Ponlos en «Gastos por categoría» y aquí verás cuánto te queda.';

  @override
  String planSinClasificar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n movimientos sin clasificar',
      one: '1 movimiento sin clasificar',
    );
    return '$_temp0';
  }

  @override
  String get planSinClasificarTexto =>
      'Cuentan en Base hasta que les pongas categoría';

  @override
  String planActivas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n activas',
      one: '1 activa',
    );
    return '$_temp0';
  }

  @override
  String planProximoCobro(String nombre, String cuando) {
    return 'Próximo cobro: $nombre · $cuando';
  }

  @override
  String get planAlMes => 'al mes';

  @override
  String get planAjustar => 'Ajustar';

  @override
  String planIngresoPlanificado(String monto) {
    return 'Ingreso planificado $monto';
  }

  @override
  String planSinAsignar(String monto) {
    return '$monto sin asignar';
  }

  @override
  String planAsignadoDeMas(String monto) {
    return '$monto asignado de más';
  }

  @override
  String get planSinIngreso =>
      'Fija tu ingreso del mes y lo repartimos entre Base, Disfrute e Impulso.';

  @override
  String get planLeyendaPlanificado => 'Planificado';

  @override
  String get planLeyendaUsado => 'Gastado o aportado';

  @override
  String planPendienteAportar(String monto) {
    return 'Pendiente de aportar: $monto';
  }

  @override
  String get planCumpliste => 'Cumpliste tu Impulso';

  @override
  String planDisponibles(String monto) {
    return '$monto disponibles';
  }

  @override
  String planExcedidoPor(String monto) {
    return 'Excedido por $monto';
  }

  @override
  String get planRitmoAlto => 'Ritmo de gasto superior al previsto';

  @override
  String get planPlanificado => 'Planificado';

  @override
  String planPctIngreso(int pct) {
    return '$pct% de tu ingreso';
  }

  @override
  String get planRegistradoMes => 'Registrado este mes';

  @override
  String get planComprometido => 'Comprometido';

  @override
  String get planNadaConFecha => 'Nada con fecha este mes';

  @override
  String get planDisponible => 'Disponible';

  @override
  String get planSinTocarComprometido => 'Sin tocar lo comprometido';

  @override
  String get planExcedido => 'Excedido';

  @override
  String get planContandoComprometido => 'Contando lo comprometido';

  @override
  String get planQueCuentaAqui => 'Qué cuenta aquí';

  @override
  String planTodoA(String pilar) {
    return 'Todo a $pilar';
  }

  @override
  String planMovidaCategoria(String cat, String pilar) {
    return 'Todo $cat ahora cuenta en $pilar.';
  }

  @override
  String planMovidaSub(String sub, String pilar) {
    return '$sub ahora cuenta en $pilar.';
  }

  @override
  String get planMovimientos => 'Movimientos';

  @override
  String planVerMovimientos(int n) {
    return 'Ver los $n movimientos';
  }

  @override
  String get planAportado => 'Aportado';

  @override
  String get planAportesDelMes => 'Aportes de este mes';

  @override
  String get planPendienteAportarCorto => 'Pendiente de aportar';

  @override
  String get planParaLlegar => 'Para llegar a tu plan';

  @override
  String get planAportesNoSonGasto =>
      'Tus aportes no son gasto: salen de una cuenta y quedan guardados en tus metas o tu portafolio.';

  @override
  String get planADondeVa => 'A dónde va tu Impulso';

  @override
  String planEsteMesMonto(String monto) {
    return '$monto este mes';
  }

  @override
  String planAcumulado(String ahorrado, String objetivo) {
    return 'Acumulado $ahorrado de $objetivo';
  }

  @override
  String get planAportesPortafolio => 'Aportes a tu portafolio';

  @override
  String get planVerMetas => 'Ver mis metas';

  @override
  String get planGastosPorCategoria => 'Gastos por categoría';

  @override
  String planEsteMesTotal(String monto) {
    return '$monto este mes';
  }

  @override
  String get planEditar => 'Editar';

  @override
  String get planDejarEditar => 'Dejar de editar';

  @override
  String get planColCategoria => 'Categoría';

  @override
  String get planColGastado => 'Gastado';

  @override
  String get planColAsignado => 'Asignado';

  @override
  String planVerCategorias(int n) {
    return 'Ver las $n categorías';
  }

  @override
  String get planSinLimitesTexto =>
      'Ponle un límite a una categoría para ver cuánto te queda. Las que no tienen límite igual cuentan en tu equilibrio.';

  @override
  String get planSinLimite => 'Sin límite';

  @override
  String get planSinLimiteTexto => 'No consumen tu presupuesto';

  @override
  String get planMasLimite => '+ Límite';

  @override
  String planLimiteDe(String cat) {
    return 'Límite de $cat';
  }

  @override
  String get planQuitarLimite => 'Quitar límite';

  @override
  String planMenos(String monto) {
    return 'Bajar $monto';
  }

  @override
  String planMas(String monto) {
    return 'Subir $monto';
  }

  @override
  String planCopiarLimites(String mes) {
    return 'Copiar límites de $mes';
  }

  @override
  String get planNadaQueCopiar => 'No había límites nuevos que copiar.';

  @override
  String planCopiadas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Se copiaron $n límites.',
      one: 'Se copió 1 límite.',
    );
    return '$_temp0';
  }

  @override
  String get planTuHistoria => 'Tu historia';

  @override
  String planTuHistoriaTexto(String monto) {
    return 'Gastas $monto al mes en promedio';
  }

  @override
  String get histChip => 'Análisis histórico';

  @override
  String get histChipTexto => 'Meses cerrados. No cambia tu plan de este mes.';

  @override
  String get hist12Meses => '12 meses';

  @override
  String get histPorAnio => 'Por año';

  @override
  String get histVacio =>
      'Aún no hay meses cerrados en este libro. Cuando termine tu primer mes con movimientos, aquí verás lo que entró contra lo que salió.';

  @override
  String get histDoceMeses => 'Doce meses';

  @override
  String get histDoceMesesTextoPen =>
      'Lo que entró contra lo que salió, mes a mes, en soles.';

  @override
  String get histDoceMesesTextoUsd =>
      'Lo que entró contra lo que salió, mes a mes, en dólares.';

  @override
  String get histEntro => 'Entró';

  @override
  String get histSalio => 'Salió';

  @override
  String get histEntroAlMes => 'Entró al mes';

  @override
  String get histSalioAlMes => 'Salió al mes';

  @override
  String histPromedio(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'promedio de $n meses cerrados',
      one: 'promedio de 1 mes cerrado',
    );
    return '$_temp0';
  }

  @override
  String get histGuardaste => 'Guardaste al mes';

  @override
  String get histTeFalto => 'Te faltó al mes';

  @override
  String histDeLoQueEntro(int pct) {
    return '$pct% de lo que entró';
  }

  @override
  String get histMejorMes => 'Tu mejor mes';

  @override
  String get histMasAjustado => 'El más ajustado';

  @override
  String get histAtipicos => 'Los meses que se salen de la curva';

  @override
  String get histAtipicosTexto =>
      'No son un error de registro: el régimen peruano paga catorce sueldos al año.';

  @override
  String get histEntroMas => 'entró más';

  @override
  String get histIngresos => 'Ingresos';

  @override
  String histYTambien(String a, String b) {
    return '$a y $b';
  }

  @override
  String get histAnioCompleto => 'año completo';

  @override
  String histMesesCorridos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n meses corridos',
      one: '1 mes corrido',
    );
    return '$_temp0';
  }

  @override
  String histGuardado(int pct) {
    return '$pct% guardado';
  }

  @override
  String get histQuedo => 'Quedó';

  @override
  String get histPrimerAnio => 'primer año registrado';

  @override
  String histPuntos(String pts) {
    return '$pts puntos vs. el anterior';
  }

  @override
  String histNotaParcial(int anio, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n meses corridos',
      one: '1 mes corrido',
    );
    return '$anio va con $_temp0, así que su total no se compara de frente con los años cerrados; la tasa de ahorro sí.';
  }

  @override
  String get planCalendario => 'Calendario';

  @override
  String get planComprometidoNota =>
      'Suscripciones y pagos programados por venir';

  @override
  String get planProgramado => 'Programado';

  @override
  String get planProgramadoNota => 'Aportes con fecha este mes';

  @override
  String get calTituloPen => 'Próximos 30 días · libro en soles';

  @override
  String get calTituloUsd => 'Próximos 30 días · libro en dólares';

  @override
  String get calSaldoHoy => 'Saldo hoy';

  @override
  String get calEn30 => 'En 30 días';

  @override
  String get calSiTodoSale => 'Si todo sale como está programado';

  @override
  String get calSinIngresos => 'Sin ingresos programados';

  @override
  String get calEntran => 'Entran';

  @override
  String get calSalen => 'Salen';

  @override
  String get calSinSaldo =>
      'Registra tus saldos en Mi dinero y te diremos cuánto te quedaría cada día.';

  @override
  String calSinImporte(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n movimientos sin importe confirmado no entran en la cuenta.',
      one: '1 movimiento sin importe confirmado no entra en la cuenta.',
    );
    return '$_temp0';
  }

  @override
  String calFalta(String monto, String fecha) {
    return 'Podrías necesitar $monto adicionales para cubrir tus pagos del $fecha. Sale solo de montos confirmados.';
  }

  @override
  String calPendientes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n movimientos del correo por revisar. No entran hasta que los confirmes.',
      one:
          '1 movimiento del correo por revisar. No entra hasta que lo confirmes.',
    );
    return '$_temp0';
  }

  @override
  String get calSinIngresosTexto =>
      'Sin ingresos programados: programa tu sueldo para ver cuánto te quedaría.';

  @override
  String get calVacio =>
      'Nada con fecha en los próximos 30 días. Programa tu sueldo, el alquiler o un aporte y aquí verás cuándo entra y sale cada cosa.';

  @override
  String get calPie =>
      'Lo programado no crea movimientos: cuando llegue, regístralo como siempre. Los pagos de tarjeta salen según tu estado de cuenta. Soles y dólares nunca se suman.';

  @override
  String get calManana => 'Mañana';

  @override
  String calQuedaria(String monto) {
    return 'Quedaría $monto';
  }

  @override
  String calNeto(String monto) {
    return 'Neto $monto';
  }

  @override
  String get calUnaVez => 'Una vez';

  @override
  String get calCadaMes => 'Cada mes';

  @override
  String get calCadaQuincena => 'Cada quincena';

  @override
  String get calCadaAnio => 'Cada año';

  @override
  String get calSuscripcion => 'Suscripción';

  @override
  String get calTarjeta => 'Vence el pago';

  @override
  String calAMeta(String meta) {
    return 'a $meta';
  }

  @override
  String get calSinImporteCorto => 'Sin importe';

  @override
  String get calSegunEstado => 'según tu estado de cuenta';

  @override
  String get calNoEntra => 'no entra en la cuenta';

  @override
  String get calPasaMeta => 'pasa a tu meta';

  @override
  String calPagoTarjeta(String tarjeta) {
    return 'Pago de $tarjeta';
  }

  @override
  String get progTitulo => 'Programar un movimiento';

  @override
  String get progTituloEditar => 'Editar movimiento programado';

  @override
  String get progSubPen =>
      'Se guarda en tu libro en soles. No crea ningún movimiento hasta que ocurra.';

  @override
  String get progSubUsd =>
      'Se guarda en tu libro en dólares. No crea ningún movimiento hasta que ocurra.';

  @override
  String get progIngreso => 'Ingreso';

  @override
  String get progGasto => 'Gasto';

  @override
  String get progAporte => 'Aporte a meta';

  @override
  String get progMeta => 'Meta';

  @override
  String get progSinMetas =>
      'Aún no tienes metas. Créala en Metas y vuelve a programar su aporte.';

  @override
  String get progNombre => 'Nombre';

  @override
  String get progNombreIngreso => 'Sueldo, cliente, alquiler cobrado…';

  @override
  String get progNombreGasto => 'Alquiler, colegio, cuota…';

  @override
  String get progNombreAporte => 'Aporte a tu meta';

  @override
  String get progMonto => 'Monto';

  @override
  String get progMontoNota =>
      'Si aún no sabes el monto, déjalo vacío: se verá como «Sin importe» y no entrará en la cuenta.';

  @override
  String get progCategoria => 'Categoría';

  @override
  String get progSinCategoria => 'Sin categoría (cuenta en Base)';

  @override
  String get progCadaCuanto => 'Cada cuánto';

  @override
  String get progUna => 'Una vez';

  @override
  String get progMensual => 'Mensual';

  @override
  String get progQuincenal => 'Quincenal';

  @override
  String get progAnual => 'Anual';

  @override
  String get progDia => 'Día del mes';

  @override
  String progSeraEl(String fecha) {
    return 'Será el $fecha';
  }

  @override
  String progProximoCae(String fecha) {
    return 'El próximo cae el $fecha';
  }

  @override
  String get progProgramar => 'Programar';

  @override
  String get progGuardar => 'Guardar cambios';

  @override
  String get progQuitar => 'Quitar del calendario';

  @override
  String get progPrimeroMeta => 'Primero crea una meta';

  @override
  String get progPonleNombre => 'Ponle nombre';

  @override
  String progAporteA(String meta) {
    return 'Aporte a $meta';
  }

  @override
  String get progAgregado => 'Lo agregamos a tu calendario.';

  @override
  String get progActualizado => 'Calendario actualizado.';

  @override
  String get progQuitado => 'Lo quitamos del calendario.';
}
