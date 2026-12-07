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
  String get secRevisar => 'Del correo';

  @override
  String get secCategorias => 'Categorías';

  @override
  String get secSuscripciones => 'Suscripciones';

  @override
  String get secAccesibilidad => 'Accesibilidad';

  @override
  String get secPerfil => 'Mi perfil';

  @override
  String get secFuentes => 'Fuentes de datos';

  @override
  String get secAjustes => 'Correo y bancos';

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
      'Sin saldos conocidos en tus cuentas, sale solo de tu plan. Complétalos en Mi dinero.';

  @override
  String extraIngreso(String monto) {
    return 'Entró $monto más de lo planificado. Súbelo en tu plan si quieres sumarlo a Libre para ti.';
  }

  @override
  String get enBancosHoy => 'En bancos hoy';

  @override
  String get enBancosSin => 'Aún no añades cuentas con saldo';

  @override
  String get enBancosNota =>
      'Saldo inicial más lo que registraste. No es una consulta a tu banco: confírmalo en Mi dinero cuando quieras.';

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

  @override
  String get exploraProyeccion => 'Así cerrarás tu mes';

  @override
  String get exploraProyeccionSub => 'Gasto estimado al cierre';

  @override
  String get exploraCalendario => 'Tus próximos 30 días';

  @override
  String get exploraCalendarioSub => 'Lo que entra y sale en el calendario';

  @override
  String get proyVolver => 'Tu plan del mes';

  @override
  String proyTitulo(String mes) {
    return 'Así cerrarás $mes';
  }

  @override
  String proyRango(String a, String b) {
    return 'Gasto estimado al cierre · rango $a – $b';
  }

  @override
  String get proyPreliminar =>
      'Gasto estimado al cierre · proyección preliminar';

  @override
  String get proySinRango =>
      'Gasto estimado al cierre · sin rango: falta variación para medirlo';

  @override
  String get proyRegistrado => 'Registrado';

  @override
  String get proyConocidos => 'Pagos conocidos';

  @override
  String get proyEstimado => 'Estimado';

  @override
  String get proyEstimadoCorto => 'estimado';

  @override
  String proyPresupuesto(String monto) {
    return 'Presupuesto $monto';
  }

  @override
  String get proyPresupuestoCorto => 'Presupuesto';

  @override
  String get proyEnLinea => 'En línea con tu presupuesto';

  @override
  String proyDebajo(String monto) {
    return '$monto por debajo del presupuesto';
  }

  @override
  String proyEncima(String monto) {
    return '$monto por encima del presupuesto';
  }

  @override
  String get proyFilaSinPresupuesto =>
      'Sin límites por categoría con qué comparar';

  @override
  String get proyDiaADia => 'Tu gasto, día a día';

  @override
  String get proyRealHoy => 'Real hasta hoy';

  @override
  String proyExcediste(int dia, String mes) {
    return 'Excediste tu presupuesto el $dia de $mes.';
  }

  @override
  String proyExcederias(int dia, String mes) {
    return 'A este ritmo excederías tu presupuesto alrededor del $dia de $mes.';
  }

  @override
  String get proySinPresupuesto => 'Sin presupuesto por categoría';

  @override
  String get proyQuedaria => 'Quedaría en tu presupuesto';

  @override
  String get proyExcederiasCorto => 'Excederías tu presupuesto';

  @override
  String get proyPresupuestoMenos => 'Presupuesto menos gasto estimado';

  @override
  String get proyAhorro => 'Ahorro estimado';

  @override
  String proyAhorroNota(String ing) {
    return 'Ingresos $ing menos gasto estimado';
  }

  @override
  String proyAhorroNotaAportes(String ing, String apo) {
    return 'Ingresos $ing menos gasto estimado. Incluye $apo para metas e inversiones';
  }

  @override
  String get proySinIngresos =>
      'Sin ingresos registrados ni programados este mes';

  @override
  String get proyEfectivo => 'Efectivo al cierre';

  @override
  String get proyEfectivoNota =>
      'Tu último saldo registrado con los pagos e ingresos programados. No resta el gasto variable estimado.';

  @override
  String get proyEquilibrioCierre => 'Tu equilibrio al cierre';

  @override
  String proyPlan(String monto) {
    return 'Plan $monto';
  }

  @override
  String proyAlCierre(String monto) {
    return 'Al cierre $monto';
  }

  @override
  String proyBaseBien(String monto) {
    return 'Tus gastos esenciales quedarían $monto por debajo de lo asignado';
  }

  @override
  String proyBaseMal(String monto) {
    return 'Tus gastos esenciales superarían lo asignado por $monto';
  }

  @override
  String proyDisfBien(String monto) {
    return 'Puedes gastar hasta $monto más en Disfrute sin exceder lo planificado';
  }

  @override
  String proyDisfMal(String monto) {
    return 'Superarías Disfrute por $monto';
  }

  @override
  String proyImpFalta(String actual, String cierre, String falta) {
    return 'Aportado $actual. Con lo programado llegarías a $cierre: quedarían $falta pendientes de aportar';
  }

  @override
  String get proyImpBien => 'Con lo programado cumplirías tu Impulso';

  @override
  String get proyQuePasaria => '¿Qué pasaría si…?';

  @override
  String get proySimGasto => 'Gasto adicional';

  @override
  String get proySimCuentaEn => 'Cuenta en';

  @override
  String get proySimRecorte => 'Recorto Disfrute';

  @override
  String get proySimIngreso => 'Ingreso adicional';

  @override
  String get proySimAporte => 'Aporte extra a una meta';

  @override
  String get proySimNota =>
      'Es solo un escenario: no cambia tus movimientos ni tus presupuestos. Para que cuente, prográmalo en tu calendario.';

  @override
  String get proySimLimpiar => 'Volver a lo real';

  @override
  String get proyAtencion => 'Para tener en cuenta';

  @override
  String proyPosibleExceso(String cat) {
    return 'Posible exceso en $cat';
  }

  @override
  String proyPosibleExcesoTexto(String cat, String monto) {
    return 'Si mantienes este ritmo, podrías superar tu presupuesto de $cat en $monto.';
  }

  @override
  String get proyComo => '¿Cómo calculamos esto?';

  @override
  String proyComoUltimo(String mes) {
    return 'Hoy es el último día de $mes.';
  }

  @override
  String proyComoDias(int n, String mes, int dia, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Quedan $n días',
      one: 'Queda 1 día',
    );
    return '$_temp0 de $mes: van $dia de $total.';
  }

  @override
  String proyComoRegistrado(String monto, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n gastos',
      one: '1 gasto',
    );
    return 'Registrado: $monto en $_temp0 de consumo. Los pagos de tarjeta, las transferencias entre tus cuentas y los aportes no cuentan como gasto.';
  }

  @override
  String get proyComoSinConocidos =>
      'No hay pagos conocidos de aquí a fin de mes.';

  @override
  String proyComoConocidos(String lista) {
    return 'Pagos conocidos de aquí a fin de mes: $lista.';
  }

  @override
  String get proyComoSinEstimado => 'Sin gasto variable por estimar.';

  @override
  String proyComoEstimado(String monto, String cat, String dia, int n) {
    return 'Estimamos $monto adicionales en $cat, con tu ritmo registrado de $dia por día y los $n días que faltan.';
  }

  @override
  String proyComoEstimadoMezcla(String monto, String cat, String dia, int pct) {
    return 'Estimamos $monto adicionales en $cat, con tu ritmo de $dia por día. Como aún es temprano, lo mezclamos con tu presupuesto ($pct% ritmo).';
  }

  @override
  String proyComoEstimadoPresupuesto(String monto, String cat) {
    return 'Estimamos $monto adicionales en $cat, usando tu presupuesto restante como referencia.';
  }

  @override
  String proyComoExtra(String nombre, String monto, String tipico) {
    return 'No proyectamos $nombre ($monto): es más de 3 veces tu gasto típico ($tipico) y lo tratamos como extraordinario.';
  }

  @override
  String proyComoRango(String sigma, int n) {
    return 'El rango sale de cuánto varía tu gasto variable de un día a otro: desviación de $sigma por día, multiplicada por la raíz de los $n días que faltan.';
  }

  @override
  String get proyComoSinRango =>
      'Sin rango: hacen falta al menos 7 días y 5 gastos variables para medir cuánto varía tu gasto.';

  @override
  String get proyComoFalta => 'Para afinarla';

  @override
  String get proyFaltaSinRitmo =>
      'Sin gastos variables registrados todavía: usamos tu presupuesto restante como referencia, no tu comportamiento.';

  @override
  String get proyFaltaPreliminar =>
      'Con más días y gastos registrados, la proyección deja de ser preliminar.';

  @override
  String get proyFaltaIngresos =>
      'Programa tus ingresos en el calendario para estimar mejor tu ahorro.';

  @override
  String proyFaltaImporte(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Confirma el importe de $n pagos programados: hoy no entran en la cuenta.',
      one:
          'Confirma el importe de 1 pago programado: hoy no entra en la cuenta.',
    );
    return '$_temp0';
  }

  @override
  String proyFaltaLimite(String cats) {
    return 'Sin límite: $cats. Su gasto cuenta contra tu presupuesto total.';
  }

  @override
  String get secInsights => 'Insights';

  @override
  String get insSubtitulo =>
      'Calculados en este teléfono con tus datos. Nada se envía a otro servicio.';

  @override
  String get insTodos => 'Todos';

  @override
  String get insTipoGastos => 'Gastos';

  @override
  String get insTipoPresupuesto => 'Presupuesto';

  @override
  String get insTipoAhorro => 'Ahorro';

  @override
  String get insTipoOportunidades => 'Oportunidades';

  @override
  String get insTipoAlertas => 'Alertas';

  @override
  String get insVacio =>
      'Nada que destacar por ahora. Los Insights aparecen cuando algo de tu mes merece atención: un límite que se acerca, una meta que se atrasa, un mes que se sale de lo habitual.';

  @override
  String get insNuevo => 'Nuevo';

  @override
  String get insInsight => 'Insight';

  @override
  String get insPorQue => '¿Por qué veo esto?';

  @override
  String get insOcultar => 'Ocultar explicación';

  @override
  String get insEvidencia => 'Los movimientos';

  @override
  String get insDescartar => 'Descartar';

  @override
  String get insDescartado =>
      'Insight descartado. Vuelve solo si sus datos cambian.';

  @override
  String get insDeshacer => 'Deshacer';

  @override
  String insVerDescartados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ver $n descartados',
      one: 'Ver 1 descartado',
    );
    return '$_temp0';
  }

  @override
  String get insOcultarDescartados => 'Ocultar descartados';

  @override
  String get insRestaurar => 'Restaurar';

  @override
  String get insNingunoCorto => 'Nada que destacar por ahora';

  @override
  String insNuevosCorto(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nuevos para revisar',
      one: '1 nuevo para revisar',
    );
    return '$_temp0';
  }

  @override
  String insTotalCorto(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n para revisar',
      one: '1 para revisar',
    );
    return '$_temp0';
  }

  @override
  String insPeriodo(int dia) {
    String _temp0 = intl.Intl.pluralLogic(
      dia,
      locale: localeName,
      other: 'Del 1 al $dia de este mes',
      one: '1 de este mes',
    );
    return '$_temp0';
  }

  @override
  String insPeriodoMasEstimados(String periodo, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n días estimados',
      one: '1 día estimado',
    );
    return '$periodo + $_temp0';
  }

  @override
  String insDias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String insPctGastado(String pct) {
    return '$pct gastado';
  }

  @override
  String insAlMes(String monto) {
    return '$monto/mes';
  }

  @override
  String insAsignadoDe(String monto, int pct, String ing) {
    return '$monto ($pct% de $ing)';
  }

  @override
  String get insKickerPresupuesto => 'Presupuesto';

  @override
  String get insKickerEstimacion => 'Estimación';

  @override
  String get insKickerLiquidez => 'Liquidez';

  @override
  String get insKickerIngresos => 'Ingresos';

  @override
  String get insKickerOportunidad => 'Oportunidad';

  @override
  String get insFilaPeriodo => 'Periodo';

  @override
  String insFilaGastadoEn(String cat) {
    return 'Gastado en $cat';
  }

  @override
  String get insFilaTuLimite => 'Tu límite';

  @override
  String get insFilaGastadoPct => 'Gastado';

  @override
  String get insFilaExceso => 'Exceso';

  @override
  String get insFilaQuedan => 'Quedan';

  @override
  String get insFilaAlCierre => 'Al cierre';

  @override
  String get insFilaAsignado => 'Asignado';

  @override
  String get insFilaPrimerDia => 'Primer día sin saldo';

  @override
  String get insFilaFaltaria => 'Faltaría';

  @override
  String get insFilaPromedio => 'Promedio';

  @override
  String get insFilaUltimo => 'Último cargo';

  @override
  String get insFilaDiferencia => 'Diferencia';

  @override
  String get insFilaEn12 => 'En 12 meses';

  @override
  String get insFilaActivas => 'Suscripciones activas';

  @override
  String get insFilaAlMes => 'Al mes';

  @override
  String get insFilaProporcion => 'Proporción';

  @override
  String get insFilaAportado => 'Aportado a metas e inversiones';

  @override
  String get insFilaCumplido => 'Cumplido';

  @override
  String get insFilaAvanceMes => 'Avance del mes';

  @override
  String get insFilaAhorrado => 'Ahorrado';

  @override
  String get insFilaObjetivo => 'Objetivo';

  @override
  String get insFilaPendiente => 'Pendiente';

  @override
  String get insFilaFecha => 'Fecha objetivo';

  @override
  String get insFilaNecesario => 'Aporte necesario';

  @override
  String get insFilaAportadoMes => 'Aportado este mes';

  @override
  String get insFilaEstimadoCierre => 'Este mes, estimado al cierre';

  @override
  String get insFilaRegistradoMes => 'Registrado este mes';

  @override
  String get insFilaMovimientos => 'Movimientos';

  @override
  String get insFilaTotal => 'Total';

  @override
  String get insFilaSimulacion => 'Simulación';

  @override
  String insExcedidoTitulo(String cat) {
    return 'Excediste tu límite de $cat';
  }

  @override
  String insExcedidoTexto(
      String gastado, String cat, String exceso, String limite) {
    return 'Gastaste $gastado en $cat: $exceso más que tu límite de $limite.';
  }

  @override
  String get insExcedidoRegla =>
      'Avisamos cuando lo gastado supera el límite de la categoría.';

  @override
  String get insCercaTitulo => 'Te estás acercando a tu límite';

  @override
  String insCercaTexto(String pct, String cat, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'quedan $n días',
      one: 'queda 1 día',
    );
    return 'Ya usaste el $pct de tu presupuesto de $cat y $_temp0.';
  }

  @override
  String insCercaRegla(String pct) {
    return 'Avisamos desde el $pct del límite mientras el mes no termina. Una categoría con un pago programado (el alquiler) no avisa: ya lo cumplió.';
  }

  @override
  String insProyTitulo(String cat) {
    return 'Podrías pasar tu límite de $cat';
  }

  @override
  String insProyTexto(String cat, String cierre, String exceso) {
    return 'Es una estimación: a tu ritmo actual cerrarías $cat en $cierre, $exceso sobre tu límite.';
  }

  @override
  String get insPreliminar => 'Proyección preliminar.';

  @override
  String get insProyRegla =>
      'El mismo cálculo que «Así cerrarás tu mes»: registrado + pagos conocidos + estimado por tu ritmo.';

  @override
  String insPilarExcedido(String pilar) {
    return 'Excediste lo asignado a $pilar';
  }

  @override
  String insPilarCerca(String pilar) {
    return 'Te acercas al límite de $pilar';
  }

  @override
  String insPilarTexto(String pct, String pilar, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'quedan $n días',
      one: 'queda 1 día',
    );
    return 'Ya utilizaste el $pct de $pilar y $_temp0.';
  }

  @override
  String insPilarTextoFin(String pct, String pilar) {
    return 'Utilizaste el $pct de $pilar.';
  }

  @override
  String insPilarReglaDisfrute(String pilar, String pct) {
    return 'Suma los gastos de las subcategorías que cuentan en $pilar y los compara con su parte de tu ingreso planificado. Avisamos desde el $pct.';
  }

  @override
  String insPilarReglaBase(String pilar) {
    return 'Suma los gastos de las subcategorías que cuentan en $pilar y los compara con su parte de tu ingreso planificado. Avisamos solo si se supera.';
  }

  @override
  String get insLiquidezTitulo => 'Tus pagos podrían superar tu saldo';

  @override
  String insLiquidezTexto(String fecha, String monto) {
    return 'Con lo programado, el $fecha te faltarían $monto en tus cuentas. Solo cuenta montos confirmados.';
  }

  @override
  String get insLiquidezRegla =>
      'Recorre tu calendario: tu último saldo registrado + ingresos − pagos con importe confirmado. Avisa el primer día con saldo negativo.';

  @override
  String insSubeTitulo(String nombre) {
    return '$nombre cuesta más';
  }

  @override
  String insSubeTexto(String ultimo, String promedio, String anual) {
    return 'El último cargo fue de $ultimo, por encima de su promedio de $promedio. Si se queda así, son $anual más al año.';
  }

  @override
  String get insSubeRegla =>
      'Compara el último cargo de la suscripción con el promedio de sus cargos. No sabemos si la usas: solo vemos cuánto cuesta.';

  @override
  String get insPesoTitulo => 'Lo que suman tus pagos fijos';

  @override
  String insPesoTexto(int n, String monto, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tus $n suscripciones equivalen',
      one: 'Tu suscripción equivale',
    );
    return '$_temp0 a $monto al mes, el $pct de tu ingreso planificado.';
  }

  @override
  String insPesoRegla(String pct) {
    return 'Aparece cuando tus suscripciones pasan el $pct de tu ingreso planificado.';
  }

  @override
  String get insImpCompleto => 'Completaste tu Impulso del mes';

  @override
  String get insImpAsiVa => 'Así va tu Impulso';

  @override
  String insImpCompletoTexto(String apo, String plan) {
    return 'Aportaste $apo de los $plan planificados para ahorro e inversión.';
  }

  @override
  String insImpAsiVaTexto(String pct, String apo, String plan) {
    return 'Completaste el $pct de tu aporte mensual planificado: $apo de $plan.';
  }

  @override
  String get insImpRegla =>
      'Solo cuentan los aportes a metas e inversiones. Las transferencias entre tus cuentas no son ahorro y los aportes no son gasto.';

  @override
  String insMetaCasi(String meta) {
    return 'Casi completas $meta';
  }

  @override
  String insMetaCasiTexto(String falta, String objetivo) {
    return 'Pendiente de aportar: $falta para llegar a $objetivo.';
  }

  @override
  String get insMetaCasiRegla => 'Aparece cuando una meta activa pasa el 90%.';

  @override
  String insMetaATiempo(String meta) {
    return 'Para llegar a tiempo con $meta';
  }

  @override
  String insMetaAlDia(String meta) {
    return 'Vas al día con $meta';
  }

  @override
  String insMetaRitmoTexto(String cuando, String porMes, String apo) {
    return 'Para completarla en $cuando necesitas aportar $porMes al mes. Este mes llevas $apo.';
  }

  @override
  String get insMetaRitmoRegla =>
      'Lo que falta ÷ los meses hasta la fecha objetivo. Si una meta no tiene fecha, no calculamos un aporte.';

  @override
  String get insGastoArriba => 'Este mes cerrarías por encima de lo habitual';

  @override
  String get insGastoAbajo => 'Este mes cerrarías por debajo de lo habitual';

  @override
  String insGastoArribaTexto(String dif) {
    return 'Si cierras como proyectamos, gastarías $dif más que el promedio de tus 3 meses anteriores.';
  }

  @override
  String insGastoAbajoTexto(String dif) {
    return 'Si cierras como proyectamos, gastarías $dif menos que el promedio de tus 3 meses anteriores.';
  }

  @override
  String insGastoExtra(String nombre, String monto) {
    return 'Incluye una compra mayor que tu gasto típico: $nombre ($monto).';
  }

  @override
  String insGastoRegla(String pct) {
    return 'Compara meses completos: los 3 anteriores contra la proyección de este mes al cierre, no contra lo que llevas. Avisa desde ±$pct.';
  }

  @override
  String get insIngresoTitulo => 'Este mes entró más de lo habitual';

  @override
  String insIngresoTexto(String dif) {
    return 'Tus ingresos registrados ya superan en $dif el promedio de tus 3 meses anteriores. No asumimos que se repita.';
  }

  @override
  String get insIngresoRegla =>
      'Solo compara cuando lo ya recibido supera el promedio: un mes a medias no puede quedar «por debajo». Las transferencias entre tus cuentas no son ingreso.';

  @override
  String insOpTitulo(String sub, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n veces',
      one: '1 vez',
    );
    return '$sub: $_temp0 este mes';
  }

  @override
  String insOpTexto(int n, String sub, String total, String red, String anual) {
    return 'Llevas $n movimientos de $sub por $total. Reducir $red al mes liberaría $anual en 12 meses, si mantienes la reducción.';
  }

  @override
  String insSimulacion(String red, String anual) {
    return '$red × 12 meses = $anual';
  }

  @override
  String insOpRegla(int n, String pct) {
    return 'Subcategoría de Disfrute con $n o más movimientos en el mes y al menos el $pct de lo asignado a Disfrute. La reducción es una simulación, no un ahorro conseguido.';
  }

  @override
  String get insVerPresupuesto => 'Ver presupuesto';

  @override
  String get insVerProyeccion => 'Ver proyección';

  @override
  String get insVerCalendario => 'Ver calendario';

  @override
  String get insVerSuscripciones => 'Ver suscripciones';

  @override
  String get insVerMetas => 'Ver metas';

  @override
  String insVerPilar(String pilar) {
    return 'Ver $pilar';
  }

  @override
  String get desDeseos => 'Deseos';

  @override
  String get desTitulo => 'Lista de deseos';

  @override
  String desResumenProductos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n productos',
      one: '1 producto',
    );
    return '$_temp0';
  }

  @override
  String desResumenTotal(String monto) {
    return '$monto en este libro';
  }

  @override
  String desResumenOtras(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n en otra moneda',
      one: '1 en otra moneda',
    );
    return '$_temp0';
  }

  @override
  String get desPegaHint => 'Pega un enlace o texto compartido';

  @override
  String get desAnadir => 'Añadir';

  @override
  String get desAnadirMano => 'Añadir a mano';

  @override
  String get desNoSeLeyo =>
      'No encontramos un enlace ni un precio en lo que pegaste. Complétalo a mano.';

  @override
  String get desEnTuLista => 'En tu lista';

  @override
  String get desPlanificados => 'Planificados';

  @override
  String get desComprados => 'Comprados';

  @override
  String get desVacio =>
      'Guarda aquí lo que quieres comprar: anota sus precios, ponle un objetivo y planifica cuándo comprarlo sin salirte de tu plan.';

  @override
  String get desVacioFiltro => 'Nada por aquí todavía.';

  @override
  String get desPie =>
      'Precios registrados por ti · sin consulta automática a tiendas';

  @override
  String get desSinPrecio => 'Sin precio';

  @override
  String desBajo(int pct) {
    return 'Bajó $pct %';
  }

  @override
  String desBajoA(int pct, String monto) {
    return 'Bajó $pct % · ahora $monto';
  }

  @override
  String desLlegoObjetivo(String monto) {
    return 'Llegó a tu precio objetivo · $monto';
  }

  @override
  String get desObjetivoChip => 'Objetivo';

  @override
  String desNovedades(int n) {
    return '$n novedades en tu lista de deseos';
  }

  @override
  String get desNovedadesTexto =>
      'Precios que bajaron o llegaron a tu objetivo';

  @override
  String desObjetivoCorto(String monto) {
    return 'Objetivo $monto';
  }

  @override
  String desPlanificadoEl(String fecha) {
    return 'Planificado · $fecha';
  }

  @override
  String desCompradoEl(String fecha) {
    return 'Comprado · $fecha';
  }

  @override
  String get desComprasPlanificadas => 'Compras planificadas';

  @override
  String get desNuevo => 'Nuevo producto';

  @override
  String get desEditar => 'Editar producto';

  @override
  String get desNuevoSub =>
      'Completa lo que sepas. LEEP no visita la tienda: los precios los anotas tú.';

  @override
  String get desNombre => 'Nombre';

  @override
  String get desNombreHint => 'Qué producto es';

  @override
  String get desTienda => 'Tienda';

  @override
  String get desTiendaHint => 'Dónde se vende';

  @override
  String get desMarca => 'Marca';

  @override
  String get desOpcional => 'Opcional';

  @override
  String get desVariante => 'Variante';

  @override
  String get desVarianteHint => 'Color, talla, capacidad…';

  @override
  String get desEnlace => 'Enlace de la tienda';

  @override
  String get desMoneda => 'Moneda';

  @override
  String get desPrecioVisto => 'Precio que viste';

  @override
  String get desDisponibilidad => 'Disponibilidad';

  @override
  String get desDisponible => 'Disponible';

  @override
  String get desAgotado => 'Agotado';

  @override
  String get desSinDato => 'Sin dato';

  @override
  String get desObjetivo => 'Precio objetivo';

  @override
  String get desObjetivoAyuda =>
      'Te avisamos cuando anotes un precio igual o menor.';

  @override
  String get desGuardado =>
      'Lo agregamos a tu lista de deseos. No mueve tu plata.';

  @override
  String get desActualizado => 'Producto actualizado.';

  @override
  String get desRegistrarPrecio => 'Registrar precio';

  @override
  String desRegistrarPrecioSub(String nombre) {
    return 'Lo que ves hoy para $nombre.';
  }

  @override
  String get desPrecioGuardado => 'Precio registrado.';

  @override
  String get desUltimoPrecio => 'Último precio';

  @override
  String desRegistradoPorTi(String cuando) {
    return 'Registrado por ti · $cuando';
  }

  @override
  String desHaceDias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'hace $n días',
      one: 'hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String get desAlGuardarlo => 'Al guardarlo';

  @override
  String get desTuObjetivo => 'Tu objetivo';

  @override
  String desFaltan(String monto) {
    return 'faltan $monto';
  }

  @override
  String get desLlegaste => '¡llegaste!';

  @override
  String desHistorialPrecios(int n) {
    return 'Historial de precios ($n)';
  }

  @override
  String get desAtento => 'Atento al precio';

  @override
  String get desAtentoSub => 'Manual: compara los precios que registras';

  @override
  String get desAvisoBaja => 'Si baja 3 % o más';

  @override
  String get desAvisoObjetivo => 'Solo al llegar a mi objetivo';

  @override
  String get desSinObjetivo =>
      'Ponle un precio objetivo con «Editar» para que te avisemos al llegar.';

  @override
  String get desPlanCompra => 'Plan de compra';

  @override
  String get desPlanCompraSub =>
      'Cuándo, hasta cuánto y cómo lo pagarías. No mueve tu plata.';

  @override
  String get desPlanificar => 'Planificar';

  @override
  String get desSinPlan =>
      'Sin plan todavía: ponle fecha y mira cómo encaja en tu mes.';

  @override
  String get desCuando => 'Cuándo';

  @override
  String get desHasta => 'Hasta';

  @override
  String get desComo => 'Cómo';

  @override
  String get desAsignacion => 'Asignación';

  @override
  String get desAsignacionNota =>
      'La categoría con cuyo presupuesto lo comparamos y en la que quedaría el gasto.';

  @override
  String get desEsteMes => 'Este mes';

  @override
  String get desProximoMes => 'El próximo mes';

  @override
  String get desEn1Mes => 'En 1 mes';

  @override
  String get desEn3Meses => 'En 3 meses';

  @override
  String get desElegirFecha => 'Elegir fecha';

  @override
  String get desEligeCuando => 'Elige cuándo';

  @override
  String desUsarUltimo(String monto) {
    return 'Usar $monto';
  }

  @override
  String get desContado => 'Al contado';

  @override
  String get desTarjeta => 'Con tarjeta';

  @override
  String get desAunNoSe => 'Aún no sé';

  @override
  String get desPlanGuardado =>
      'Plan guardado. Simulación: no cambia tus saldos.';

  @override
  String get desPlanQuitado => 'Quitamos el plan de compra.';

  @override
  String get desQuitarPlan => 'Quitar plan';

  @override
  String get desVerImpacto => 'Ver impacto';

  @override
  String get desImpacto => 'Impacto de compra';

  @override
  String get desImpactoSinPrecio =>
      'Para ver el impacto hace falta un precio. Registra el que viste.';

  @override
  String get desHoy => 'Hoy';

  @override
  String get desHoyMinus => 'hoy';

  @override
  String desTuFecha(String fecha) {
    return 'Tu fecha · $fecha';
  }

  @override
  String get desConTarjeta => 'con tarjeta';

  @override
  String get desAlContado => 'al contado';

  @override
  String get desMedioSinDecidir => 'medio sin decidir';

  @override
  String desNoCabeEn(String cat) {
    return 'No cabe en $cat';
  }

  @override
  String get desNoCabeLibre => 'No cabe en Libre para ti';

  @override
  String desNoCabePilar(String pilar) {
    return 'No cabe en $pilar';
  }

  @override
  String get desCabe => 'Cabe en tu plan';

  @override
  String desPorEncimaDe(String cat, String mes) {
    return 'por encima de $cat en $mes';
  }

  @override
  String get desPorEncimaLibre => 'por encima de lo que tienes libre este mes';

  @override
  String desQuedanEn(String cat, String mes) {
    return 'quedarían en $cat en $mes';
  }

  @override
  String get desQuedanLibre => 'quedarían libres para ti este mes';

  @override
  String get desPrecioEstimado => 'Precio estimado';

  @override
  String desSupuestoUltimo(String fecha) {
    return 'último precio que registraste ($fecha)';
  }

  @override
  String get desSupuestoMax => 'tu precio máximo del plan';

  @override
  String get desSupuestoEnvio => 'sin envío';

  @override
  String get desSupuestoLimite =>
      'ese mes aún no tiene límites: usamos los de este';

  @override
  String desSupuestoOtros(String monto) {
    return 'incluye $monto de otras compras planificadas';
  }

  @override
  String get desSupuestoTarjeta =>
      'con tarjeta, el dinero sale cuando pagues el estado de cuenta';

  @override
  String get desAhoraODespues => 'Ahora o después';

  @override
  String get desTrasCompra => 'tras la compra';

  @override
  String get desExcede => 'excede';

  @override
  String get desDisponibleCorto => 'disponible';

  @override
  String get desSinLimite => 'sin límite';

  @override
  String get desSoloEsteMes => 'solo este mes';

  @override
  String get desSimulacion => 'Simulación: no cambia tus saldos.';

  @override
  String get desYaLoCompre => 'Ya lo compré';

  @override
  String get desPagado => 'Pagado';

  @override
  String get desRegistrarAhora => 'Registrar el gasto ahora';

  @override
  String desRegistrarAhoraSub(String cat) {
    return 'Crea el movimiento en $cat: cuenta en tu plan y en tus saldos.';
  }

  @override
  String get desSinMovimiento => 'Sin movimiento por ahora';

  @override
  String get desSinMovimientoSub =>
      'Si llega por el correo del banco o lo anotas después, no se cuenta dos veces.';

  @override
  String get desMarcarComprado => 'Marcar como comprado';

  @override
  String get desCompradoNota =>
      'Sigue atento al precio si quieres: lo puedes apagar en la ficha.';

  @override
  String get desComprado => 'Lo marcamos como comprado.';

  @override
  String get desCompradoConGasto =>
      'Lo marcamos como comprado y registramos el gasto.';

  @override
  String desCompradoDetalle(String monto, String fecha) {
    return 'Comprado por $monto el $fecha';
  }

  @override
  String get desNadaMueve =>
      'Guardar, planificar o simular no mueve tu plata. Solo «Ya lo compré» puede registrar el gasto.';

  @override
  String get desNoExiste => 'Este producto ya no está en tu lista.';

  @override
  String get desEnlaceCopiado => 'Enlace copiado.';

  @override
  String get desBorrar => 'Borrar';

  @override
  String get desBorrarTitulo => '¿Borrar este producto?';

  @override
  String get desBorrarTexto => 'Se borran también los precios que anotaste.';

  @override
  String get desBorrarComprado =>
      'Se borran sus precios. El movimiento de la compra, si lo registraste, se queda.';

  @override
  String notaCaja(String deuda) {
    return 'Limitado por tu saldo: de lo que tienes en tus cuentas descontamos lo que debes en tarjetas ($deuda) y lo que falta de Base e Impulso.';
  }

  @override
  String notaCajaCobro(String monto) {
    return 'Contamos $monto de ingreso programado que aún no llega.';
  }

  @override
  String get notaPlanManda => 'Tus cuentas alcanzan: la cifra la pone tu plan.';

  @override
  String get enBancosRegistrado => 'Saldo inicial más lo que registraste';

  @override
  String enBancosConCobro(String monto) {
    return 'Saldo registrado · llegan $monto este mes';
  }

  @override
  String get enBancosFaltaSaldo => 'Falta el saldo de alguna cuenta';

  @override
  String get mdPatrimonio => 'Patrimonio neto';

  @override
  String get mdInmediato => 'De uso inmediato';

  @override
  String get mdInmovilizado => 'Inmovilizado';

  @override
  String get mdDeudaTarjetas => 'Deuda tarjetas';

  @override
  String get mdParaUsarHoy => 'para usar hoy';

  @override
  String mdDesconocidas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cuentas sin saldo no suman: complétalas abajo.',
      one: '1 cuenta sin saldo no suma: complétala abajo.',
    );
    return '$_temp0';
  }

  @override
  String get mdTransferir => 'Transferir';

  @override
  String get mdPagarTarjeta => 'Pagar tarjeta';

  @override
  String get mdAportar => 'Aportar';

  @override
  String get mdAnadir => 'Añadir';

  @override
  String mdAjenas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n cuentas que operas no son tuyas: no suman ni registran movimientos.',
      one: '1 cuenta que operas no es tuya: no suma ni registra movimientos.',
    );
    return '$_temp0';
  }

  @override
  String get mdParaUsar => 'Para usar cuando quieras';

  @override
  String get mdGuardado => 'Guardado hasta una fecha';

  @override
  String get mdAnadirCuenta => 'Añadir cuenta';

  @override
  String get mdAnadirTarjeta => 'Añadir tarjeta';

  @override
  String get mdSinCuentas =>
      'Añade tus cuentas con el saldo que ves hoy en tu banco. Desde ahí, LEEP suma y resta lo que registras para saber cuánto tienes.';

  @override
  String get mdSinTarjetas =>
      'Añade tus tarjetas con sus últimos 4 dígitos: así cada correo del banco cae en la suya y sabes cuánto debes.';

  @override
  String get mdSinSaldo => 'Sin saldo';

  @override
  String get mdPlazoFijo => 'Plazo fijo';

  @override
  String get mdCorriente => 'Día a día';

  @override
  String get mdAhorro => 'Ahorro';

  @override
  String get mdEfectivo => 'Efectivo';

  @override
  String get mdCredito => 'Crédito';

  @override
  String get mdDebito => 'Débito';

  @override
  String get mdDebitoTitulo => 'Tarjetas de débito';

  @override
  String get mdDebitoNota =>
      'Una tarjeta de débito usa la plata de su cuenta: no lleva saldo propio.';

  @override
  String get mdDebesHoy => 'Debes hoy';

  @override
  String mdLineaLibre(String libre, String linea) {
    return '$libre libres de tu línea de $linea';
  }

  @override
  String mdPagasEl(String fecha, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'en $n días',
      one: 'mañana',
      zero: 'hoy',
    );
    return 'Pagas el $fecha · $_temp0';
  }

  @override
  String get mdRegistrarPago => 'Registrar pago';

  @override
  String get mdVerDetalle => 'Ver detalle';

  @override
  String get mdCicloEnCurso => 'Ciclo en curso: consumos y pagos';

  @override
  String get mdEditarCuenta => 'Editar';

  @override
  String get mdNuevaCuenta => 'Nueva cuenta';

  @override
  String get mdNuevaTarjeta => 'Nueva tarjeta';

  @override
  String get mdNuevaSub =>
      'Con el saldo que ves hoy en tu banco. Si no lo sabes, déjalo vacío: queda como desconocido, nunca como cero.';

  @override
  String get mdNombreHint => 'Cuenta sueldo, Visa Oro…';

  @override
  String get mdBanco => 'Banco';

  @override
  String get mdTipo => 'Tipo';

  @override
  String get mdUltimos4 => 'Últimos 4 dígitos';

  @override
  String get mdUltimos4Ayuda =>
      'Es lo que conecta cada correo del banco con esta cuenta.';

  @override
  String get mdSaldoHoy => 'Saldo de hoy';

  @override
  String get mdSaldoAyuda =>
      'El saldo inicial no cuenta como ingreso. Lo que registres después con fecha anterior no lo cambia.';

  @override
  String get mdDeudaHoy => 'Deuda de hoy';

  @override
  String get mdDeudaAyuda =>
      'Lo que debes hoy en la tarjeta, según tu banco. Vacío arranca en cero y suma lo que llega por el correo.';

  @override
  String get mdLinea => 'Línea de crédito';

  @override
  String get mdDiaCierre => 'Día de cierre';

  @override
  String get mdDiaPago => 'Día de pago';

  @override
  String get mdActiva => 'Activa';

  @override
  String get mdNoEsMio => 'Este dinero no es mío';

  @override
  String get mdNoEsMioSub =>
      'Para cuentas que operas pero son de otra persona. Sus operaciones no se registran.';

  @override
  String get mdCuentaCreada => 'Cuenta añadida.';

  @override
  String get mdCuentaGuardada => 'Cuenta guardada.';

  @override
  String mdAnulados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Se quitaron $n movimientos de tus totales.',
      one: 'Se quitó 1 movimiento de tus totales.',
    );
    return '$_temp0';
  }

  @override
  String get mdSaldo => 'Saldo';

  @override
  String get mdSinSaldoTexto =>
      'Esta cuenta no tiene saldo inicial: no suma a tu patrimonio ni a «Libre para ti». Ponle el saldo que ves hoy en tu banco.';

  @override
  String mdSaldoInicial(String cuando) {
    return 'Saldo inicial · $cuando';
  }

  @override
  String mdSaldoVerificado(String cuando) {
    return 'Saldo verificado · $cuando';
  }

  @override
  String get mdSinDeudaInicial => 'Sin deuda inicial';

  @override
  String get mdDesdeEntonces => 'Movimientos desde entonces';

  @override
  String mdMovimientosN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n movimientos',
      one: '1 movimiento',
      zero: 'ninguno',
    );
    return '$_temp0';
  }

  @override
  String get mdAnteriores => 'Registros anteriores';

  @override
  String get mdAnterioresSaldo => 'no mueven el saldo: ya estaban en él';

  @override
  String get mdAnterioresDeuda => 'ya estaban en tu deuda';

  @override
  String get mdNoConsulta =>
      'Saldo inicial más lo que registraste. No es una consulta a tu banco.';

  @override
  String get mdConfirmarSaldo => 'Confirmar saldo';

  @override
  String get mdPonerSaldo => 'Poner saldo';

  @override
  String get mdConfirmarTexto =>
      'Escribe lo que ves hoy en tu banco. Pasa a ser el punto de partida: lo anterior ya no lo mueve.';

  @override
  String get mdSaldoConfirmado => 'Saldo verificado.';

  @override
  String get mdUltimosMovimientos => 'Últimos movimientos';

  @override
  String get mdTransferirSub => 'Entre tus cuentas: no es ingreso ni gasto.';

  @override
  String get mdPagoSub =>
      'Baja tu deuda y tu cuenta. No es un gasto nuevo: las compras ya contaron.';

  @override
  String get mdTarjeta => 'Tarjeta';

  @override
  String get mdDesde => 'Desde';

  @override
  String get mdHacia => 'Hacia';

  @override
  String mdTodoLoQueDebes(String monto) {
    return 'Todo lo que debes: $monto';
  }

  @override
  String get mdMismaCuenta => 'Elige dos cuentas distintas.';

  @override
  String get mdPagoRegistrado => 'Pago registrado.';

  @override
  String get mdTransferenciaRegistrada => 'Transferencia registrada.';

  @override
  String metAlDia(String monto) {
    return 'Al día: este mes llevas $monto';
  }

  @override
  String get metAlMes => 'Al mes';

  @override
  String get metAnotado => 'Aporte anotado.';

  @override
  String get metAportar => 'Aportar';

  @override
  String metAportarA(String meta) {
    return 'Aportar a $meta';
  }

  @override
  String metAportaste(String aportado, String plan) {
    return 'Aportaste $aportado de $plan';
  }

  @override
  String get metAporte => 'Aporte';

  @override
  String get metAporteMovido => 'Aporte · movido a otra cuenta';

  @override
  String get metArchivar => 'Archivar';

  @override
  String get metComoSeCompone => 'Cómo se compone';

  @override
  String metComposicion(String reservado, String aportado) {
    return '$reservado reservado · $aportado aportado';
  }

  @override
  String get metCreada => 'Meta creada.';

  @override
  String get metCuanto => '¿Cuánto necesitas?';

  @override
  String metDe(String monto) {
    return 'de $monto';
  }

  @override
  String metDeObjetivo(String ahorrado, String objetivo) {
    return '$ahorrado de $objetivo';
  }

  @override
  String get metEditar => 'Editar meta';

  @override
  String get metEn1Anio => 'En 1 año';

  @override
  String get metEn2Anios => 'En 2 años';

  @override
  String get metEn6Meses => 'En 6 meses';

  @override
  String get metEnCuenta => 'En la cuenta';

  @override
  String metEsteMesLlevas(String monto) {
    return 'Este mes llevas $monto';
  }

  @override
  String get metGuardada => 'Meta guardada.';

  @override
  String get metHacerPrincipal => 'Hacer principal';

  @override
  String get metIdeaCasa => 'Casa propia';

  @override
  String get metIdeaEmergencia => 'Fondo de emergencia';

  @override
  String get metIdeaEquipo => 'Laptop nueva';

  @override
  String get metIdeaViaje => 'Viaje';

  @override
  String get metIdeas => 'Ideas';

  @override
  String metImpulsoDe(String mes) {
    return 'Impulso de $mes';
  }

  @override
  String get metLiberar => 'Liberar';

  @override
  String get metLogradas => 'Logradas';

  @override
  String get metModoAnotar => 'Solo anotar';

  @override
  String get metModoAnotarSinCuentas =>
      'Lo anotamos como aporte. Cuando agregues tus cuentas podrás reservarlo en una.';

  @override
  String get metModoAnotarTexto =>
      'Lo anotamos como aporte sin tocar tus cuentas: ya lo moviste por tu lado.';

  @override
  String get metModoMover => 'Mover';

  @override
  String get metModoMoverTexto =>
      'Registramos una transferencia entre tus cuentas y la contamos como aporte.';

  @override
  String get metModoReservar => 'Reservar';

  @override
  String get metModoReservarTexto =>
      'La plata se queda en tu cuenta, pero ya tiene destino: deja de contar como libre.';

  @override
  String get metMovido => 'Aporte movido.';

  @override
  String get metMovimientos => 'Movimientos';

  @override
  String get metNombreHint => '¿Para qué ahorras?';

  @override
  String metNotaPorMes(String monto, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n meses',
      one: '1 mes',
    );
    return 'Son $monto al mes durante $_temp0.';
  }

  @override
  String get metNotaSinFecha => 'Sin fecha, avanzas a tu ritmo.';

  @override
  String get metNotaSinMonto =>
      'Ponle un monto y te decimos cuánto apartar al mes.';

  @override
  String get metNueva => 'Nueva meta';

  @override
  String get metNuevaSub => 'Ponle nombre, monto y, si quieres, una fecha.';

  @override
  String get metParaCuando => '¿Para cuándo?';

  @override
  String metParaSalto(String monto) {
    return 'Faltan $monto para el próximo salto';
  }

  @override
  String get metPorPrioridad => 'Por prioridad';

  @override
  String get metReserva => 'Reserva';

  @override
  String get metReservado => 'Reservado para tu meta.';

  @override
  String get metReservadoT => 'Reservado';

  @override
  String get metSalioDeCuentas => 'Ya salió de tus cuentas';

  @override
  String get metSigueEnCuentas => 'Sigue en tus cuentas';

  @override
  String get metSinAporteMes => 'Este mes todavía no aportas';

  @override
  String get metSinFecha => 'Sin fecha';

  @override
  String get metSinMetasTexto =>
      'Una meta le da destino a lo que apartas. Empieza con una.';

  @override
  String metTeFalta(String monto) {
    return 'Te faltan $monto este mes';
  }

  @override
  String get metTusOtras => 'Tus otras metas';

  @override
  String mdReservado(String monto) {
    return '$monto reservado para metas';
  }

  @override
  String get mdLibreEnCuenta => 'Libre';

  @override
  String get actDetalle => 'Detalle del movimiento';

  @override
  String get actSinIdentificar => 'Sin identificar';

  @override
  String get actDelCorreo => 'Del correo';

  @override
  String get actAMano => 'A mano';

  @override
  String get actPorRevisar => 'Por revisar';

  @override
  String get actCategoria => 'Categoría';

  @override
  String get actSinCategoria => 'Sin clasificar';

  @override
  String get actSubcategoria => 'Subcategoría';

  @override
  String get actMedioPago => 'Medio de pago';

  @override
  String get actHacia => 'Hacia';

  @override
  String get actEnTuEquilibrio => 'En tu equilibrio';

  @override
  String get actRelaciones => 'Relaciones y estado';

  @override
  String get actVerificacion => 'Verificación';

  @override
  String get actVerificado => 'Confirmado';

  @override
  String get actOrigen => 'Origen';

  @override
  String get actOrigenCorreo => 'Correo del banco';

  @override
  String actOrigenCorreoDe(String banco) {
    return 'Correo de $banco';
  }

  @override
  String get actOrigenManual => 'Registrado a mano';

  @override
  String get actOperacion => 'N.º de operación';

  @override
  String get actRecurrente => 'Recurrente';

  @override
  String get actSi => 'Sí';

  @override
  String get actNota => 'Nota';

  @override
  String get actPorQueRevisar => 'Por qué revisarlo';

  @override
  String get actEditar => 'Editar movimiento';

  @override
  String get tmGasto => 'Gasto';

  @override
  String get tmIngreso => 'Ingreso';

  @override
  String get tmTransferencia => 'Transferencia';

  @override
  String get tmPagoTarjeta => 'Pago de tarjeta';

  @override
  String get tmDevolucion => 'Devolución';

  @override
  String get tmRetiroEfectivo => 'Retiro de efectivo';

  @override
  String get tmAporteInversion => 'Aporte a inversión';

  @override
  String get tmRetiroInversion => 'Retiro de inversión';

  @override
  String get tmComision => 'Comisión';

  @override
  String get actBuscar => 'Comercio, categoría o monto';

  @override
  String get actLimpiarBusqueda => 'Borrar búsqueda';

  @override
  String actResultados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n movimientos',
      one: '1 movimiento',
    );
    return '$_temp0';
  }

  @override
  String get actQuitarFiltros => 'Quitar filtros';

  @override
  String get actVacioMesTitulo => 'Sin movimientos este mes';

  @override
  String get actVacioMesTexto =>
      'Cuando llegue un correo de tu banco o registres algo, aparece aquí.';

  @override
  String get actVacioTitulo => 'Nada con esos filtros';

  @override
  String get actVacioTexto => 'Prueba con otra búsqueda o quita los filtros.';

  @override
  String get actMesAnterior => 'Mes anterior';

  @override
  String get actMesSiguiente => 'Mes siguiente';

  @override
  String actMesEste(String mes) {
    return '$mes · este mes';
  }

  @override
  String actPorRevisarN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n movimientos por revisar',
      one: '1 movimiento por revisar',
    );
    return '$_temp0';
  }

  @override
  String get actPorRevisarTexto =>
      'Llegaron del correo sin una categoría segura.';

  @override
  String get actFiltros => 'Filtros';

  @override
  String actFiltrosN(int n) {
    return 'Filtros · $n';
  }

  @override
  String get actFecha => 'Fecha';

  @override
  String get actTodoElMes => 'Todo el mes';

  @override
  String get actUltimos7 => 'Últimos 7 días';

  @override
  String get actHoy => 'Hoy';

  @override
  String get actAyer => 'Ayer';

  @override
  String get actTipo => 'Tipo';

  @override
  String get actTodo => 'Todo';

  @override
  String get actGastos => 'Gastos';

  @override
  String get actIngresos => 'Ingresos';

  @override
  String get actTransferencias => 'Transferencias';

  @override
  String get actFuente => 'Fuente';

  @override
  String get actTodas => 'Todas';

  @override
  String actParecidos(int n) {
    return '$n movimientos parecidos';
  }

  @override
  String get actParecidosTexto =>
      'Mismo comercio y monto en días seguidos · revísalos';

  @override
  String get actViendoDuplicados => 'Viendo posibles duplicados';

  @override
  String get actVolverLista => 'Toca para volver a la lista completa';

  @override
  String get selTitulo => 'Elige la categoría';

  @override
  String get selTexto => 'Toca una categoría para ver sus subcategorías.';

  @override
  String get edComercio => 'Comercio';

  @override
  String get edMonto => 'Monto';

  @override
  String edEquivale(String pen, String tc) {
    return 'Equivale a $pen (TC $tc)';
  }

  @override
  String get edOpcional => 'Opcional';

  @override
  String get edSuscripcion => 'Es una suscripción';

  @override
  String get edSuscripcionTexto =>
      'Se cobra sola cada mes y aparece en Suscripciones.';

  @override
  String get edRecordar => 'Recordar esta corrección';

  @override
  String edRecordarTexto(String comercio) {
    return 'La próxima compra en $comercio se clasificará sola.';
  }

  @override
  String get edRecordarTextoSin =>
      'La próxima compra en este comercio se clasificará sola.';

  @override
  String get edDescartar => 'Descartar';

  @override
  String get edGuardar => 'Guardar';

  @override
  String get edCancelar => 'Cancelar';

  @override
  String get edElige => 'Elige una categoría.';

  @override
  String get edEligeCategoria => 'Elegir categoría';

  @override
  String get edDescartarTitulo => '¿Descartar este movimiento?';

  @override
  String get edDescartarTexto =>
      'Sale de tus totales. No se borra del todo: queda guardado para que el mismo correo no se vuelva a registrar.';

  @override
  String get motRevisaDatos => 'Revisa que los datos estén bien.';

  @override
  String get motTransferencia =>
      'Confirma si es un gasto, un préstamo o un aporte a inversión.';

  @override
  String get motSinCategoria =>
      'Ninguna regla lo reconoce todavía. Elige su categoría y la próxima vez entra solo.';

  @override
  String get motDevolucion =>
      'Vincula la devolución con el gasto original si corresponde.';

  @override
  String get motSinCuenta => 'No reconocimos la cuenta o tarjeta.';

  @override
  String motSinCuentaDe(String cuenta) {
    return 'No reconocimos la cuenta o tarjeta $cuenta.';
  }

  @override
  String motEntradaAjena(String quien) {
    return 'Entró plata a tu cuenta desde $quien.';
  }

  @override
  String motSalidaAjena(String quien) {
    return 'Salió hacia una cuenta que no es tuya: $quien.';
  }

  @override
  String get revIntro =>
      'Lo que ya tiene regla entró solo. Esto no la tiene todavía: cuando eliges la categoría, se vuelve regla y la próxima vez lo hace sin ti.';

  @override
  String get revReaplicar => 'Reaplicar reglas';

  @override
  String get revNadaQueReaplicar => 'No hubo nada que reclasificar.';

  @override
  String revResueltos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n movimientos se resolvieron solos.',
      one: '1 movimiento se resolvió solo.',
    );
    return '$_temp0';
  }

  @override
  String get revEntraronSolas => 'Entraron solas';

  @override
  String revEsteMes(int n) {
    return '$n este mes';
  }

  @override
  String get revTodoEnOrden => 'Todo en orden';

  @override
  String get revTodoEnOrdenTexto =>
      'Nada espera tu decisión. Las reglas que creaste ya trabajan solas.';

  @override
  String get revSugerida => 'Sugerida';

  @override
  String get revSinSugerencia => 'Sin sugerencia';

  @override
  String get revCambiar => 'cambiar';

  @override
  String get revElegir => 'elegir';

  @override
  String get revEsMio => 'Es mío, clasifícalo';

  @override
  String get revNoEsMio => 'No es mío';

  @override
  String revClasificado(String categoria) {
    return 'Listo: $categoria. La próxima vez entra solo.';
  }

  @override
  String get regNuevoGasto => 'Nuevo gasto';

  @override
  String get regNuevoIngreso => 'Nuevo ingreso';

  @override
  String get regSubGasto => 'Lo que el banco no te avisa por correo.';

  @override
  String get regSubIngreso => 'El banco no avisa cuando te cae el sueldo.';

  @override
  String regPaso(int n) {
    return 'Paso $n de 2';
  }

  @override
  String get regComoPagaste => '¿Cómo pagaste?';

  @override
  String get regDondeEntro => '¿Dónde entró?';

  @override
  String get regEfectivo => 'Efectivo';

  @override
  String get regSinCuentas =>
      'Sin cuentas en esta moneda: queda anotado sin cuenta.';

  @override
  String get regFecha => 'Fecha';

  @override
  String get regSiguiente => 'Siguiente';

  @override
  String get regEscribeMonto => 'Escribe un monto';

  @override
  String get regCambiar => 'Cambiar';

  @override
  String get regEfectivoNota =>
      'En efectivo: cuenta como gasto del mes, pero no descuenta de ninguna cuenta porque Leep no lleva tu efectivo como saldo.';

  @override
  String get regEnQue => '¿En qué?';

  @override
  String get regDeDonde => '¿De dónde?';

  @override
  String get regCategoriaNota => 'Toca para ver todas las categorías';

  @override
  String get regLasDeSiempre => 'Las de siempre';

  @override
  String get regDonde => 'Dónde';

  @override
  String get regConcepto => 'Concepto';

  @override
  String get regRegistrar => 'Registrar gasto';

  @override
  String get regAnotar => 'Anotar ingreso';

  @override
  String regAnotado(String monto) {
    return 'Anotado: $monto';
  }

  @override
  String get regComercioEfectivo => 'Gasto en efectivo';

  @override
  String get regComercioGasto => 'Gasto';

  @override
  String get regComercioIngreso => 'Ingreso';

  @override
  String get regSueldo => 'Sueldo';

  @override
  String get regQuincena => 'Quincena';

  @override
  String get regGratificacion => 'Gratificación';

  @override
  String get regDividendos => 'Dividendos';

  @override
  String get regIntereses => 'Intereses';

  @override
  String get regAlquiler => 'Alquiler';

  @override
  String get regFreelance => 'Freelance';

  @override
  String get regReembolso => 'Reembolso';

  @override
  String get regOtro => 'Otro';

  @override
  String catIntro(int n) {
    return 'Vienen $n grupos con sus subcategorías de fábrica. Puedes crear las tuyas y decidir a qué categoría pertenece cada parte.';
  }

  @override
  String get catCrear => 'Crear';

  @override
  String get catNotaReglas =>
      'Cuando corriges la categoría de un movimiento, esa corrección se guarda como regla — también si la categoría la creaste tú.';

  @override
  String get catQueCrear => '¿Qué quieres crear?';

  @override
  String get catPrincipal => 'Categoría principal';

  @override
  String get catPrincipalTexto =>
      'Un grupo nuevo, con su límite en el presupuesto';

  @override
  String get catSub => 'Subcategoría';

  @override
  String get catSubTexto => 'Una parte dentro de una categoría que tú eliges';

  @override
  String catPartes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n partes',
      one: '1 parte',
      zero: 'sin partes',
    );
    return '$_temp0';
  }

  @override
  String get catSinPartes => 'Todavía no tiene partes.';

  @override
  String get catEditarGrupo => 'Editar categoría';

  @override
  String get catEditarSub => 'Editar subcategoría';

  @override
  String get catEmojiTexto =>
      'Toca el círculo y escribe el emoji que quieras desde tu teclado.';

  @override
  String get catFaltaSub => 'Elige su categoría y ponle nombre.';

  @override
  String get catFaltaNombre => 'Ponle un nombre.';

  @override
  String catQuitarTitulo(String nombre) {
    return '¿Quitar «$nombre»?';
  }

  @override
  String get catQuitarTexto =>
      'Deja de aparecer al elegir una categoría. Los movimientos que ya la usan no cambian.';

  @override
  String get catQuitar => 'Quitar';

  @override
  String get catQuitarSub => 'Quitar esta subcategoría';

  @override
  String get catSubNueva => 'Nueva subcategoría';

  @override
  String get catGrupoNuevo => 'Nueva categoría';

  @override
  String get catPaso1 => '1 · A qué categoría principal pertenece';

  @override
  String get catPaso2 => '2 · Cómo se llama';

  @override
  String get catPaso3 => '3 · Su emoji';

  @override
  String get catSubHint => 'Panadería, cochera, veterinaria…';

  @override
  String get catColorDelGrupo =>
      'El color lo pone la categoría principal: así las partes de un mismo grupo se leen juntas en el presupuesto.';

  @override
  String get catCrearSub => 'Crear subcategoría';

  @override
  String get catCrearGrupo => 'Crear categoría';

  @override
  String get catComoSeLlama => 'Cómo se llama';

  @override
  String get catGrupoHint => 'Mascota, Estudios, Chibolos…';

  @override
  String get catRenombrarNota =>
      'Si le cambias el nombre, el cambio llega a los movimientos, reglas y límites que ya la usaban.';

  @override
  String get catSuEmoji => 'Su emoji';

  @override
  String get catSuColor => 'Su color';

  @override
  String get catMasColores => 'Más colores';

  @override
  String get catMenosColores => 'Menos colores';

  @override
  String get subVacioTitulo => 'Todavía no detectamos suscripciones';

  @override
  String get subVacioTexto =>
      'Hace falta que un mismo cargo se repita unos meses con el mismo monto y cerca del mismo día. Sincroniza el correo y vuelve en un par de meses.';

  @override
  String get subTodas => 'Todas';

  @override
  String get subActivas => 'Activas';

  @override
  String get subPuedeQueNo => 'Puede que ya no';

  @override
  String get subNota =>
      'Salen de mirar tus cobros: una que deja de cobrarse deja de aparecer sola. Para sumar una, abre su movimiento y marca «Es una suscripción». Si el cobro ya está registrado como movimiento, no se suma otra vez.';

  @override
  String get subFijo => 'Fijo cada mes';

  @override
  String subActivasN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n activas',
      one: '1 activa',
    );
    return '$_temp0';
  }

  @override
  String get subAlAnio => 'proyectado al año';

  @override
  String get subProximo => 'próximo cobro';

  @override
  String subProximoDe(String nombre) {
    return 'próximo: $nombre';
  }

  @override
  String subDia(int d) {
    return 'Día $d';
  }

  @override
  String get subOrigenTuya => 'Tuya';

  @override
  String get subOrigenRegla => 'Por regla';

  @override
  String get subOrigenDetectada => 'Detectada';

  @override
  String subMensualDia(int d) {
    return 'Mensual · día ~$d';
  }

  @override
  String subUltimo(String fecha) {
    return 'Último cobro $fecha';
  }

  @override
  String subAlAnioDe(String monto) {
    return '$monto al año';
  }

  @override
  String subSinCobrar(int n) {
    return '$n días sin cobrarte';
  }

  @override
  String subCargos(int cargos, int meses) {
    return '$cargos cobros en $meses meses';
  }

  @override
  String get subVerCobros => 'Ver sus cobros';

  @override
  String get subNoEs => 'No es suscripción';

  @override
  String get subYaNoLaTengo => 'Ya no la tengo';

  @override
  String subYaNoCuenta(String nombre) {
    return '$nombre ya no cuenta como suscripción.';
  }

  @override
  String get actEsSuscripcion => 'Es una suscripción';

  @override
  String get a11yIntro =>
      'Todo lo de acá se aplica al instante y se queda guardado. Pruébalo y mira cómo cambia la app detrás.';

  @override
  String get a11yTamanio => 'Tamaño de texto';

  @override
  String get a11yTamanioSub =>
      'Escala toda la interfaz, no solo las letras: los botones crecen con ella. Se suma a lo que ya pida tu teléfono.';

  @override
  String get a11yNormal => 'Normal';

  @override
  String get a11yGrande => 'Grande';

  @override
  String get a11yMuyGrande => 'Muy grande';

  @override
  String get a11yToque => 'Áreas de toque grandes';

  @override
  String get a11yToqueSub =>
      'Filas y botones más altos, más fáciles de acertar';

  @override
  String get a11yEtiquetas => 'Nombrar ingreso y gasto';

  @override
  String get a11yEtiquetasSub =>
      'No depender del color: cada movimiento dice si suma o resta';

  @override
  String get a11yAnimaciones => 'Animaciones';

  @override
  String get a11yAnimacionesSub =>
      'Las barras y anillos crecen al entrar. Apágalo si el movimiento te marea';

  @override
  String get a11yPuesto => 'Lo que ya viene puesto';

  @override
  String get a11yPuesto1 =>
      'Ninguna cifra se explica solo con color: todo monto lleva signo y, si lo pides, la palabra «gasto» o «ingreso».';

  @override
  String get a11yPuesto2 =>
      'Cada botón de solo ícono tiene su nombre para el lector de pantalla.';

  @override
  String get a11yPuesto3 =>
      'Si tu teléfono pide «reducir movimiento», la app le hace caso sin que toques nada.';

  @override
  String get a11yPuesto4 =>
      'Cifras tabulares: una columna de montos nunca queda torcida.';

  @override
  String get a11yPuesto5 =>
      'El ojo de arriba tapa y destapa las cifras en cualquier pantalla, sin entrar acá.';

  @override
  String get a11yVerResumen => 'Ver el resumen con estos ajustes';

  @override
  String get a11yEsGasto => 'gasto';

  @override
  String get a11yEsIngreso => 'ingreso';

  @override
  String get fueIntro =>
      'Lo que la app no calcula sola lo pide afuera. Estas son todas las fuentes que consulta hoy, y cada número de la app puede rastrearse hasta acá.';

  @override
  String get fueConectado => 'Conectado';

  @override
  String get fueSinConectar => 'Sin conectar';

  @override
  String get fueEnUso => 'En uso';

  @override
  String get fueEnReserva => 'En reserva';

  @override
  String get fueSinConsultar => 'Sin consultar';

  @override
  String get fueNunca => 'Todavía no';

  @override
  String get fueCorreoDato => 'Los correos de tus bancos';

  @override
  String get fueCorreoDetalle =>
      'Permiso de lectura y nada más: no puede escribir, enviar ni borrar.';

  @override
  String get fueSinRemitentes =>
      'Todavía no tienes remitentes activos, así que no trae nada.';

  @override
  String fueRemitentes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Solo lee los $n remitentes que tienes activos.',
      one: 'Solo lee el remitente que tienes activo.',
    );
    return '$_temp0';
  }

  @override
  String get fueCorreoAlimenta => 'Los movimientos';

  @override
  String get fueCorreoCadencia => 'Cuando tocas sincronizar';

  @override
  String get fueTcDato => 'Tipo de cambio USD/PEN';

  @override
  String get fueTcDetalle => 'La primera que se prueba. Gratuita y sin llave.';

  @override
  String get fueTcAlimenta => 'El equivalente en soles';

  @override
  String get fueTcCadencia => 'Una vez al día, al leer el correo';

  @override
  String get fueRespaldoDato => 'Tipo de cambio de respaldo';

  @override
  String get fueRespaldoDetalle =>
      'Solo se consulta si la primera no respondió.';

  @override
  String get fueRespaldoCadencia => 'Solo si hace falta';

  @override
  String get fueAlimenta => 'Alimenta';

  @override
  String get fueUltima => 'Última lectura';

  @override
  String get fueFrecuencia => 'Frecuencia';

  @override
  String get fueOrigen => 'Origen';

  @override
  String get fueOrden => 'Orden de preferencia';

  @override
  String get fueOrden1 => 'Lo guardado.';

  @override
  String get fueOrden1Sub =>
      'Un gasto de marzo se valúa con el cambio de marzo, nunca con el de hoy.';

  @override
  String get fueOrden2 => 'La fuente en línea.';

  @override
  String get fueOrden2Sub =>
      'open.er-api.com primero; si no responde, frankfurter.app.';

  @override
  String get fueOrden3 => 'El respaldo.';

  @override
  String get fueOrden3Sub =>
      'Si no hay nada guardado ni red, se usa el valor de respaldo. Un importe sin convertir rompería todas las sumas del mes, así que nunca falla en silencio.';

  @override
  String get fueActualizar => 'Actualizar el tipo de cambio';

  @override
  String get fueActualizado => 'Tipo de cambio de hoy guardado';

  @override
  String get fueSinRespuesta =>
      'Ninguna fuente respondió. Se sigue usando el último guardado.';

  @override
  String get fueNadaSale =>
      'Estas fuentes son de entrada: la app no manda tus movimientos a ningún lado.';

  @override
  String get perSinNombre => 'Sin nombre todavía';

  @override
  String get perSinCuenta => 'Sin cuenta de Google conectada';

  @override
  String get perCompletada => 'Información completada';

  @override
  String perLlenos(int n, int total) {
    return '$n de $total';
  }

  @override
  String get perNota =>
      'Estos datos son opcionales y se quedan en este teléfono. Sirven para ajustar el plan a tu situación.';

  @override
  String get perPersonales => 'Datos personales';

  @override
  String get perNombre => 'Nombre preferido';

  @override
  String get perNombreHint => 'Cómo quieres que te llamemos';

  @override
  String get perNacimiento => 'Fecha de nacimiento';

  @override
  String get perCiudad => 'Ciudad';

  @override
  String get perOcupacion => 'Ocupación';

  @override
  String get perOcupacionHint => 'Ej. ingeniero, docente, estudiante';

  @override
  String get perFinanciera => 'Información financiera';

  @override
  String get perIngreso => 'Ingreso mensual aproximado';

  @override
  String get perTipo => 'Tipo de ingreso';

  @override
  String get perFijo => 'Sueldo fijo';

  @override
  String get perVariable => 'Variable';

  @override
  String get perMixto => 'Mixto';

  @override
  String get perDiaPago => 'Día de pago';

  @override
  String get perDiaPagoSub => 'El ciclo mensual inicia en esta fecha';

  @override
  String get perHogar => 'Hogar';

  @override
  String get perConvivencia => 'Convivencia';

  @override
  String get perSolo => 'Solo';

  @override
  String get perPareja => 'En pareja';

  @override
  String get perFamilia => 'Con familia';

  @override
  String get perDependientes => 'Dependientes económicos';

  @override
  String get perDependientesSub => 'Personas a tu cargo';

  @override
  String get perUnaMenos => 'Una menos';

  @override
  String get perUnaMas => 'Una más';

  @override
  String get perBuscas => 'Qué buscas con Leep';

  @override
  String get perBuscasSub => 'Elige las que quieras';

  @override
  String get perObjSaber => 'Saber en qué se me va';

  @override
  String get perObjAhorrar => 'Ahorrar para algo';

  @override
  String get perObjDeudas => 'Salir de deudas';

  @override
  String get perObjInvertir => 'Empezar a invertir';

  @override
  String get perObjAntojos => 'Gastar menos en antojos';

  @override
  String get perGuardar => 'Guardar cambios';

  @override
  String get perTodoGuardado => 'Todo guardado';

  @override
  String get perGuardado => 'Perfil guardado';

  @override
  String get perNota2 =>
      'Todo se guarda en este teléfono, como el resto de tus datos. No hay servidor al que mandarlo.';

  @override
  String get perCerrarSesion => 'Cerrar sesión';

  @override
  String get cajLema => 'Da el siguiente salto.';

  @override
  String get cajCerrar => 'Cerrar ajustes';

  @override
  String get cajApariencia => 'Apariencia';

  @override
  String get cajIdioma => 'Idioma';

  @override
  String get cajClaroT => 'Claro';

  @override
  String get cajAuto => 'Auto';

  @override
  String get cajOscuroT => 'Oscuro';

  @override
  String get cajClaro => 'claro';

  @override
  String get cajOscuro => 'oscuro';

  @override
  String cajTemaAuto(String modo) {
    return 'Sigue a tu teléfono: ahora está en $modo.';
  }

  @override
  String cajTemaFijo(String modo) {
    return 'Fijo en $modo, pase lo que pase en tu teléfono.';
  }

  @override
  String get cajCorreo => 'Avisos del banco por correo';

  @override
  String get cajCorreoNota =>
      'Permiso de solo lectura. Leep nunca te pedirá la contraseña de tu correo.';

  @override
  String get cajSubRevision =>
      'Lo que llegó del correo sin una categoría segura';

  @override
  String get cajSubInsights => 'Lo que vale la pena mirar este mes';

  @override
  String get cajSubCategorias => 'Organiza tus gastos a tu manera';

  @override
  String get cajSubSuscripciones => 'Lo que se cobra solo cada mes';

  @override
  String get cajSubAjustes => 'Remitentes, tarjetas y reglas';

  @override
  String get cajSubFuentes => 'De dónde sale cada número';

  @override
  String get cajSubAccesibilidad => 'Tamaño de texto y movimiento';

  @override
  String get cajMonedas => 'Monedas';

  @override
  String get cajMonedasNota =>
      'Llevamos tus soles y tus dólares por separado. Cambia entre ellos desde aquí o desde el botón de arriba.';

  @override
  String get cajSoles => 'Soles';

  @override
  String get cajDolares => 'Dólares';

  @override
  String get cajCambioHoy => 'Cambio de hoy';

  @override
  String get cajVerOnboarding => 'Ver el onboarding';

  @override
  String get ajCorreo => 'Tu correo';

  @override
  String get ajCorreoNota =>
      'La app solo lee los correos de los bancos que autorices. Nada más de tu bandeja se toca, y no puede escribir, enviar ni borrar nada.';

  @override
  String get ajConectaNota =>
      'Conecta tu Gmail para que tus gastos se registren solos. Hasta entonces puedes usar la app registrando todo a mano.';

  @override
  String get ajConectarGoogle => 'Conectar con Google';

  @override
  String get ajDesconectarTitulo => '¿Desconectar tu correo?';

  @override
  String get ajDesconectarNota =>
      'Se quita el permiso de lectura. Tus movimientos ya registrados se quedan en el teléfono: no se borra nada.';

  @override
  String get ajCancelar => 'Cancelar';

  @override
  String get ajDesconectar => 'Desconectar';

  @override
  String get ajSync => 'Sincronización';

  @override
  String get ajSyncNota =>
      'La sincronización normal revisa los últimos días. Si acabas de instalar la app, procesa un rango histórico para traer tus meses anteriores de una vez.';

  @override
  String ajDesde(String fecha) {
    return 'Desde $fecha';
  }

  @override
  String ajHasta(String fecha) {
    return 'Hasta $fecha';
  }

  @override
  String get ajProcesando => 'Procesando…';

  @override
  String get ajProcesar => 'Procesar histórico';

  @override
  String get ajUltimaCorrida => 'Última corrida';

  @override
  String get ajSyncFallo => 'No se pudo sincronizar';

  @override
  String get ajTarjetas => 'Qué tarjetas se registran';

  @override
  String get ajTarjetasNota =>
      'De fábrica solo se registran los consumos con tarjeta de crédito. Los correos de la tarjeta de débito se ignoran. Los Plin son la excepción que viene puesta: no son una compra con la tarjeta, es plata que le mandas a una persona.';

  @override
  String get ajDebito => 'Registrar también la tarjeta de débito';

  @override
  String get ajTerceros => 'Transferencias a otra persona';

  @override
  String get ajTercerosNota =>
      'Qué hacer cuando envías dinero a alguien: tu mamá, un amigo, un proveedor. No aplica a las transferencias entre tus propias cuentas, que siempre son neutras.';

  @override
  String get ajTerIgnorar => 'No registrarlas';

  @override
  String get ajTerNeutro => 'Registrar como movimiento interno';

  @override
  String get ajTerGasto => 'Registrar como gasto';

  @override
  String get ajTerIgnorarSub =>
      'El correo se ignora. Es lo que viene de fábrica.';

  @override
  String get ajTerNeutroSub =>
      'Queda anotado pero no cuenta como gasto del mes.';

  @override
  String get ajTerGastoSub =>
      'Cuenta como gasto y pasa por Del correo para revisarlo.';

  @override
  String get ajReglas => 'Reglas de clasificación';

  @override
  String get ajReglasNota =>
      'Se evalúan en orden de prioridad y gana la primera que calza. Las aprendidas salieron de correcciones tuyas.';

  @override
  String ajReglasCuenta(int n, int a) {
    return '$n reglas · $a aprendidas de tus correcciones';
  }

  @override
  String get ajReglasTop => 'Las que más trabajan';

  @override
  String get ajRemitentes => 'Remitentes autorizados';

  @override
  String get ajRemitentesNota =>
      'Solo se leen correos de estas direcciones. SOLO BANCOS: no agregues comercios como Rappi o tiendas. El gasto real es el que cobra el banco; si entrara también la boleta del comercio, la misma compra se contaría dos veces y tus totales saldrían inflados sin que nada avise.';

  @override
  String get ajDatos => 'Tus datos';

  @override
  String get ajDatosNota =>
      'Todo lo que ves en esta app vive solo en este teléfono, en una base de datos local. No hay servidor, no hay cuenta que crear y nada se sube a ningún lado. Los correos se leen directamente desde Gmail con el permiso que le diste, se procesan aquí mismo y no se guardan: de cada uno solo queda el movimiento que generó.';

  @override
  String get ajBorrarTodo => 'Borrar todo y empezar de cero';

  @override
  String get ajBorrarTitulo => '¿Borrar todo?';

  @override
  String get ajBorrarNota =>
      'Se borran tus movimientos, presupuestos, cuentas y reglas aprendidas. Vuelve todo al estado de fábrica. Esto no se puede deshacer.';

  @override
  String get ajBorrar => 'Borrar todo';

  @override
  String get ajBorrado => 'Listo, todo de cero.';

  @override
  String get onbLema => 'Tu dinero da el siguiente salto.';

  @override
  String onbPaso(int n, int total) {
    return 'Paso $n de $total';
  }

  @override
  String get onbAtras => 'Atrás';

  @override
  String get onbSeguir => 'Seguir';

  @override
  String get onbEntrar => 'Entrar a Leep';

  @override
  String get onbTitulo => 'Tus finanzas, en orden y en un solo lugar.';

  @override
  String get onbIntro =>
      'LEEP lee los avisos que tu banco ya te manda y los convierte en movimientos clasificados, para que tú te concentres en entenderlos.';

  @override
  String get onbMisFinanzas => 'Mis finanzas';

  @override
  String get onbEmpezar => 'Empezar con mis datos';

  @override
  String get onbEmpezarSub =>
      'Tres pasos cortos, ninguno obligatorio. Puedes cambiar todo después.';

  @override
  String get onbComenzar => 'Comenzar';

  @override
  String get onbPrivacidad =>
      'Tus datos se guardan en este teléfono. LEEP no los envía a ningún servidor.';

  @override
  String get onbMonedasTitulo => 'Idioma y moneda';

  @override
  String get onbMonedasSub =>
      'Define cómo se ven las fechas y los importes. Puedes cambiarlos cuando quieras desde el cajón.';

  @override
  String get onbMonedaLibro => 'Empiezas viendo';

  @override
  String get onbMonedasNota =>
      'Cada moneda lleva su propia cuenta: sus movimientos, su presupuesto y sus metas. Nada se suma entre monedas sin decírtelo.';

  @override
  String get onbCorreoTitulo => 'Cómo llegan tus movimientos';

  @override
  String get onbCorreoSub =>
      'Lo mejor es conectar el correo donde te llegan los avisos del banco. Si no, los registras a mano con el botón +.';

  @override
  String get onbFuenteCorreo => 'Avisos del banco por correo';

  @override
  String get onbFuenteCorreoSub =>
      'Gmail, con permiso de solo lectura. Hoy lee completo los avisos del BCP.';

  @override
  String get onbConGoogle => 'Continuar con Google';

  @override
  String get onbFuenteMano => 'Registro manual';

  @override
  String get onbFuenteManoSub =>
      'Con el botón + de cualquier pantalla, en dos pasos.';

  @override
  String get onbSiempre => 'Siempre';

  @override
  String get onbCorreoNota =>
      'LEEP nunca te pedirá contraseñas de tu banco ni de tu correo, y no marca nada como conectado si no lo está.';

  @override
  String get onbPlanTitulo => 'Tu plan del mes';

  @override
  String get onbPlanSub =>
      'Opcional. Si lo dejas en blanco, LEEP no inventa cifras: te las pedirá cuando hagan falta.';

  @override
  String get onbIngreso => 'Ingreso mensual esperado';

  @override
  String get onbPresupuesto => 'Presupuesto por categoría';

  @override
  String get onbPresupuestoSub =>
      'Lo armamos con tus últimos tres meses de movimientos.';

  @override
  String get onbPresupuestoVacio =>
      'Todavía no hay historial para calcularlo. Lo pones a mano desde Plan cuando quieras.';

  @override
  String onbPresupuestoListo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Listo: $n categorías con límite sacado de lo que ya gastas.',
      one: 'Listo: 1 categoría con límite sacado de lo que ya gastas.',
    );
    return '$_temp0';
  }

  @override
  String get onbArmar => 'Armarlo con mi historial';

  @override
  String get onbPlanNota =>
      'El ingreso reparte tu plan en Base, Disfrute e Impulso. Lo ajustas cuando quieras desde Plan.';

  @override
  String get invPortafolio => 'Portafolio';

  @override
  String get invVacio => 'Todavía no registraste inversiones';

  @override
  String get invVacioSub =>
      'Si ya tienes plata invertida, usa el botón de abajo: te pide cuánto pusiste y cuánto vale hoy, y listo. No necesitas reconstruir cada compra.';

  @override
  String get invYaTengo => 'Ya tengo invertido';

  @override
  String get invEnDolares => 'dólares';

  @override
  String get invEnSoles => 'soles';

  @override
  String invOtraMoneda(int n, String moneda) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Tienes $n inversiones en $moneda: se ven en ese libro, con el botón de arriba.',
      one:
          'Tienes 1 inversión en $moneda: se ve en ese libro, con el botón de arriba.',
    );
    return '$_temp0';
  }

  @override
  String get invInvertido => 'Invertido';

  @override
  String get invValeHoy => 'Vale hoy';

  @override
  String get invGanancia => 'Ganancia';

  @override
  String get invRendimiento => 'Rendimiento';

  @override
  String get invPosiciones => 'Posiciones';

  @override
  String get invAgregar => 'Agregar';

  @override
  String invCosto(String monto) {
    return 'Costo $monto';
  }

  @override
  String get invDistribucion => 'Distribución';

  @override
  String get invFormSub =>
      'Sin reconstruir cada compra: solo cuánto pusiste y cuánto vale hoy.';

  @override
  String get invQueEs => 'Qué es';

  @override
  String get invQueEsHint => 'Fondo Trii, acciones, depósitos a plazo…';

  @override
  String get invCodigo => 'Código corto';

  @override
  String get invPusiste => 'Cuánto pusiste';

  @override
  String get invValeHoyForm => 'Cuánto vale hoy';

  @override
  String get invMoneda => 'Moneda';

  @override
  String get invGuardar => 'Guardar';

  @override
  String get invFalta => 'Falta el código o el monto invertido.';

  @override
  String get errCargar => 'No se pudo cargar';

  @override
  String get errReintentar => 'Reintentar';

  @override
  String grafOtras(int n) {
    return 'Otras $n';
  }

  @override
  String get grafIngresos => 'Ingresos';

  @override
  String get grafGastos => 'Gastos';

  @override
  String get expTitulo => 'Descargar mis movimientos';

  @override
  String get expSub => 'Archivo CSV para Excel o Google Sheets';

  @override
  String get expVacio => 'Todavía no hay movimientos para descargar.';

  @override
  String get expFallo => 'No se pudo armar el archivo. Inténtalo de nuevo.';

  @override
  String get expAsunto => 'Mis movimientos de Leep';

  @override
  String get expFecha => 'Fecha';

  @override
  String get expHora => 'Hora';

  @override
  String get expTipo => 'Tipo';

  @override
  String get expComercio => 'Comercio';

  @override
  String get expCategoria => 'Categoría';

  @override
  String get expSubcategoria => 'Subcategoría';

  @override
  String get expMonto => 'Monto';

  @override
  String get expMoneda => 'Moneda';

  @override
  String get expMontoSoles => 'Monto en soles';

  @override
  String get expCuenta => 'Cuenta';

  @override
  String get expBanco => 'Banco';

  @override
  String get expOrigen => 'Origen';

  @override
  String get expNotas => 'Notas';
}
