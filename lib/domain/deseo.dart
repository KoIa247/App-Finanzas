import 'dart:math' as math;

/// Como esta un producto en la tienda la ultima vez que lo miraste.
enum Disponibilidad {
  sinDato(''),
  disponible('SI'),
  agotado('NO');

  const Disponibilidad(this.valor);

  final String valor;

  static Disponibilidad desde(Object? v) => Disponibilidad.values
      .firstWhere((d) => d.valor == v, orElse: () => Disponibilidad.sinDato);
}

/// Cuando avisar de un precio: si baja algo, o solo al llegar al objetivo.
enum AvisoPrecio {
  baja('BAJA'),
  objetivo('OBJETIVO');

  const AvisoPrecio(this.valor);

  final String valor;

  static AvisoPrecio desde(Object? v) => AvisoPrecio.values
      .firstWhere((a) => a.valor == v, orElse: () => AvisoPrecio.objetivo);
}

/// Como se pagaria lo que se planifica comprar.
enum MedioCompra {
  sinDecidir(''),
  contado('CONTADO'),
  tarjeta('TARJETA');

  const MedioCompra(this.valor);

  final String valor;

  static MedioCompra desde(Object? v) => MedioCompra.values
      .firstWhere((m) => m.valor == v, orElse: () => MedioCompra.sinDecidir);
}

/// Un precio que anotaste, con su fecha. LEEP no consulta tiendas: todo lo
/// que sabe de un precio es esto.
class PrecioDeseo {
  const PrecioDeseo({
    required this.id,
    required this.deseoId,
    required this.fecha,
    required this.precio,
    this.disponibilidad = Disponibilidad.sinDato,
  });

  final String id;
  final String deseoId;

  /// `yyyy-MM-dd`.
  final String fecha;
  final double precio;
  final Disponibilidad disponibilidad;

  Map<String, Object?> toMap() => {
        'id': id,
        'deseo_id': deseoId,
        'fecha': fecha,
        'precio': precio,
        'disponible': disponibilidad.valor,
      };

  factory PrecioDeseo.fromMap(Map<String, Object?> m) => PrecioDeseo(
        id: (m['id'] ?? '') as String,
        deseoId: (m['deseo_id'] ?? '') as String,
        fecha: (m['fecha'] ?? '') as String,
        precio: (m['precio'] as num?)?.toDouble() ?? 0,
        disponibilidad: Disponibilidad.desde(m['disponible']),
      );
}

/// Algo que quieres comprar: su precio, cuando lo comprarias y como.
///
/// Guardarlo, planificarlo o simularlo no mueve plata. Solo «Ya lo compre»,
/// si eliges registrar el gasto, crea un movimiento real.
class Deseo {
  const Deseo({
    required this.id,
    required this.nombre,
    this.marca = '',
    this.tienda = '',
    this.url = '',
    this.variante = '',
    this.moneda = 'PEN',
    this.objetivo,
    this.aviso = AvisoPrecio.objetivo,
    this.seguir = true,
    this.creado = '',
    this.planFecha = '',
    this.planMax,
    this.planMedio = MedioCompra.sinDecidir,
    this.planCategoria = '',
    this.compradoFecha = '',
    this.compradoMonto,
    this.compradoMovimiento = '',
    this.precios = const [],
  });

  final String id;
  final String nombre;
  final String marca;
  final String tienda;
  final String url;
  final String variante;
  final String moneda;

  /// El precio al que te gustaria comprarlo.
  final double? objetivo;
  final AvisoPrecio aviso;

  /// Si sigues pendiente del precio (tambien despues de comprarlo).
  final bool seguir;
  final String creado;

  /// El plan de compra: cuando, hasta cuanto, como y contra que categoria.
  final String planFecha;
  final double? planMax;
  final MedioCompra planMedio;
  final String planCategoria;

  final String compradoFecha;
  final double? compradoMonto;
  final String compradoMovimiento;

  /// Del mas viejo al mas nuevo.
  final List<PrecioDeseo> precios;

  bool get comprado => compradoFecha.isNotEmpty;
  bool get planificado => planFecha.isNotEmpty && !comprado;

  PrecioDeseo? get ultimo => precios.isEmpty ? null : precios.last;
  PrecioDeseo? get primero => precios.isEmpty ? null : precios.first;

  /// El menor precio que anotaste.
  PrecioDeseo? get minimo => precios.isEmpty
      ? null
      : precios.reduce((a, b) => b.precio < a.precio ? b : a);

  /// El precio con el que se estima: el ultimo, o el maximo del plan.
  double? get precioEstimado => ultimo?.precio ?? planMax;

  /// Cuanto bajo el ultimo precio frente al que tenia al guardarlo. 0.11 es
  /// un 11 %. Nunca negativo: si subio, no es una baja.
  double get baja {
    final a = primero?.precio, b = ultimo?.precio;
    if (a == null || b == null || a <= 0 || precios.length < 2) return 0;
    return math.max(0, (a - b) / a);
  }

  bool get agotado => ultimo?.disponibilidad == Disponibilidad.agotado;

  bool get llegoAlObjetivo =>
      objetivo != null && ultimo != null && ultimo!.precio <= objetivo! + 0.005;

  /// Si hay algo que avisar: una baja de 3 % o mas, o el objetivo, segun lo
  /// que el usuario eligio. Lo que no se sigue no avisa.
  bool get hayNovedad {
    if (!seguir || comprado || ultimo == null) return false;
    if (llegoAlObjetivo) return true;
    return aviso == AvisoPrecio.baja && baja >= 0.03;
  }

  /// La marca que identifica la novedad: cambia si llega un precio nuevo.
  String get firmaNovedad => ultimo?.id ?? '';

  /// La inicial del nenufar cuando no hay foto.
  String get inicial =>
      nombre.trim().isEmpty ? '?' : nombre.trim()[0].toUpperCase();

  Deseo copyWith({
    String? nombre,
    String? marca,
    String? tienda,
    String? url,
    String? variante,
    String? moneda,
    double? objetivo,
    bool quitarObjetivo = false,
    AvisoPrecio? aviso,
    bool? seguir,
    String? planFecha,
    double? planMax,
    bool quitarPlanMax = false,
    MedioCompra? planMedio,
    String? planCategoria,
    String? compradoFecha,
    double? compradoMonto,
    String? compradoMovimiento,
    List<PrecioDeseo>? precios,
  }) =>
      Deseo(
        id: id,
        nombre: nombre ?? this.nombre,
        marca: marca ?? this.marca,
        tienda: tienda ?? this.tienda,
        url: url ?? this.url,
        variante: variante ?? this.variante,
        moneda: moneda ?? this.moneda,
        objetivo: quitarObjetivo ? null : (objetivo ?? this.objetivo),
        aviso: aviso ?? this.aviso,
        seguir: seguir ?? this.seguir,
        creado: creado,
        planFecha: planFecha ?? this.planFecha,
        planMax: quitarPlanMax ? null : (planMax ?? this.planMax),
        planMedio: planMedio ?? this.planMedio,
        planCategoria: planCategoria ?? this.planCategoria,
        compradoFecha: compradoFecha ?? this.compradoFecha,
        compradoMonto: compradoMonto ?? this.compradoMonto,
        compradoMovimiento: compradoMovimiento ?? this.compradoMovimiento,
        precios: precios ?? this.precios,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'nombre': nombre,
        'marca': marca,
        'tienda': tienda,
        'url': url,
        'variante': variante,
        'moneda': moneda,
        'objetivo': objetivo,
        'aviso': aviso.valor,
        'seguir': seguir ? 1 : 0,
        'creado': creado,
        'plan_fecha': planFecha,
        'plan_max': planMax,
        'plan_medio': planMedio.valor,
        'plan_categoria': planCategoria,
        'comprado_fecha': compradoFecha,
        'comprado_monto': compradoMonto,
        'comprado_mov': compradoMovimiento,
      };

  factory Deseo.fromMap(Map<String, Object?> m,
          [List<PrecioDeseo> precios = const []]) =>
      Deseo(
        id: (m['id'] ?? '') as String,
        nombre: (m['nombre'] ?? '') as String,
        marca: (m['marca'] ?? '') as String,
        tienda: (m['tienda'] ?? '') as String,
        url: (m['url'] ?? '') as String,
        variante: (m['variante'] ?? '') as String,
        moneda: (m['moneda'] ?? 'PEN') as String,
        objetivo: (m['objetivo'] as num?)?.toDouble(),
        aviso: AvisoPrecio.desde(m['aviso']),
        seguir: (m['seguir'] as int? ?? 1) == 1,
        creado: (m['creado'] ?? '') as String,
        planFecha: (m['plan_fecha'] ?? '') as String,
        planMax: (m['plan_max'] as num?)?.toDouble(),
        planMedio: MedioCompra.desde(m['plan_medio']),
        planCategoria: (m['plan_categoria'] ?? '') as String,
        compradoFecha: (m['comprado_fecha'] ?? '') as String,
        compradoMonto: (m['comprado_monto'] as num?)?.toDouble(),
        compradoMovimiento: (m['comprado_mov'] ?? '') as String,
        precios: precios,
      );
}

/// Lo que se puede sacar de un enlace sin visitar la tienda.
class EnlaceLeido {
  const EnlaceLeido({
    required this.url,
    required this.tienda,
    required this.nombre,
    required this.moneda,
  });

  /// Sin parametros de rastreo.
  final String url;
  final String tienda;

  /// Sugerido a partir del texto de la direccion. Puede venir vacio.
  final String nombre;

  /// La moneda probable segun el dominio.
  final String moneda;
}

/// Lee un enlace de tienda como el prototipo (`leerEnlace`): valida que sea
/// una direccion web publica, deduce la tienda, sugiere un nombre y quita
/// el rastreo. No hace ninguna peticion.
///
/// Devuelve null si no es un enlace que valga la pena guardar: otro
/// protocolo, una IP, `localhost` o algo con usuario y clave.
EnlaceLeido? leerEnlace(String texto) {
  final crudo = RegExp(r'https?://\S+').firstMatch(texto.trim())?.group(0);
  if (crudo == null) return null;
  final uri = Uri.tryParse(crudo);
  if (uri == null || !uri.hasAuthority || uri.userInfo.isNotEmpty) return null;
  final host = uri.host.toLowerCase();
  if (host.isEmpty ||
      host == 'localhost' ||
      host.endsWith('.local') ||
      RegExp(r'^\d+(\.\d+){3}$').hasMatch(host) ||
      host.contains(':') ||
      (uri.hasPort && uri.port != 80 && uri.port != 443)) {
    return null;
  }

  // Sin rastreo: utm_*, gclid, fbclid y compania.
  final limpios = Map.of(uri.queryParameters)
    ..removeWhere((k, _) =>
        k.startsWith('utm_') ||
        const {
          'gclid',
          'fbclid',
          'ref',
          'ref_',
          'tag',
          'srsltid',
          'mc_cid',
          'mc_eid'
        }.contains(k));
  final url = uri
      .replace(queryParameters: limpios.isEmpty ? null : limpios, fragment: '')
      .toString()
      .replaceAll(RegExp(r'[?#]$'), '');

  final partes = host.replaceFirst(RegExp(r'^(www|m|www2)\.'), '').split('.');
  final marca = partes.first;
  const conocidas = {
    'falabella': 'Falabella',
    'ripley': 'Ripley',
    'promart': 'Promart',
    'sodimac': 'Sodimac',
    'plazavea': 'Plaza Vea',
    'oechsle': 'Oechsle',
    'mercadolibre': 'Mercado Libre',
    'amazon': 'Amazon',
    'aliexpress': 'AliExpress',
    'shein': 'Shein',
    'adidas': 'Adidas',
    'nike': 'Nike',
    'hiraoka': 'Hiraoka',
    'linio': 'Linio',
    'coolbox': 'Coolbox',
    'tottus': 'Tottus',
    'wong': 'Wong',
    'metro': 'Metro',
    'inkafarma': 'Inkafarma',
    'apple': 'Apple',
    'ebay': 'eBay',
  };
  final tienda = conocidas[marca] ??
      (marca.isEmpty ? host : marca[0].toUpperCase() + marca.substring(1));

  // Peru y su .pe, o una tienda peruana conocida: soles. Lo demas, dolares.
  const peruanas = {
    'falabella',
    'ripley',
    'promart',
    'sodimac',
    'plazavea',
    'oechsle',
    'hiraoka',
    'coolbox',
    'tottus',
    'wong',
    'metro',
    'inkafarma',
  };
  final moneda =
      host.endsWith('.pe') || peruanas.contains(marca) ? 'PEN' : 'USD';

  // El tramo mas largo de la ruta con guiones suele ser el nombre.
  final tramos = uri.pathSegments
      .map(Uri.decodeComponent)
      .where((s) => s.contains('-') && RegExp(r'[a-zA-Z]').hasMatch(s))
      .toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  var nombre = '';
  if (tramos.isNotEmpty) {
    nombre = tramos.first
        .replaceAll(RegExp(r'\.(html?|php|aspx?)$'), '')
        .split(RegExp(r'[-_]+'))
        .where((w) => w.isNotEmpty && !RegExp(r'^\d{5,}$').hasMatch(w))
        .join(' ')
        .trim();
    if (nombre.isNotEmpty) {
      nombre = nombre[0].toUpperCase() + nombre.substring(1);
    }
  }

  return EnlaceLeido(url: url, tienda: tienda, nombre: nombre, moneda: moneda);
}

/// Busca un precio en un texto compartido: "S/ 1,299.90", "$129", "USD 45".
/// Devuelve null si no hay uno claro.
({double precio, String moneda})? leerPrecio(String texto) {
  final m = RegExp(
    r'(S/\.?|PEN|US\$|USD|\$|€|EUR)\s?(\d{1,3}(?:[,\s]\d{3})*(?:\.\d{1,2})?|\d+(?:\.\d{1,2})?)',
    caseSensitive: false,
  ).firstMatch(texto);
  if (m == null) return null;
  final simbolo = m.group(1)!.toUpperCase();
  final valor = double.tryParse(m.group(2)!.replaceAll(RegExp(r'[,\s]'), ''));
  if (valor == null || valor <= 0) return null;
  final moneda = simbolo.startsWith('S/') || simbolo == 'PEN'
      ? 'PEN'
      : simbolo == '€' || simbolo == 'EUR'
          ? 'EUR'
          : 'USD';
  return (precio: valor, moneda: moneda);
}
