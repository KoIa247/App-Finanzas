import 'package:flutter_test/flutter_test.dart';
import 'package:leep/data/repos/vistas.dart';
import 'package:leep/domain/deseo.dart';
import 'package:leep/domain/equilibrio.dart';

PrecioDeseo _p(String id, double v,
        [Disponibilidad d = Disponibilidad.disponible]) =>
    PrecioDeseo(
        id: id,
        deseoId: 'd',
        fecha: '2026-11-0${id.length}',
        precio: v,
        disponibilidad: d);

void main() {
  impacto();
  group('leer un enlace', () {
    test('deduce tienda, moneda y nombre, y quita el rastreo', () {
      final e = leerEnlace(
          'Mira esto https://www.falabella.com.pe/falabella-pe/product/123/audifonos-sony-wh-1000xm5?utm_source=ig&color=negro');
      expect(e, isNotNull);
      expect(e!.tienda, 'Falabella');
      expect(e.moneda, 'PEN');
      expect(e.nombre, 'Audifonos sony wh 1000xm5');
      expect(e.url, isNot(contains('utm_source')));
      expect(e.url, contains('color=negro'));
    });

    test('una tienda de afuera queda en dolares', () {
      final e = leerEnlace('https://www.amazon.com/dp/B0BX/mochila-viaje-40l');
      expect(e!.tienda, 'Amazon');
      expect(e.moneda, 'USD');
    });

    test('no acepta direcciones privadas ni con usuario', () {
      expect(leerEnlace('http://192.168.0.1/x'), isNull);
      expect(leerEnlace('http://localhost:3000/a'), isNull);
      expect(leerEnlace('https://user:clave@tienda.pe/a'), isNull);
      expect(leerEnlace('https://tienda.pe:8443/a'), isNull);
      expect(leerEnlace('sin enlace'), isNull);
    });
  });

  group('leer un precio', () {
    test('soles con miles y decimales', () {
      final r = leerPrecio('Silla ergonómica a S/ 1,299.90 en Promart');
      expect(r!.precio, 1299.90);
      expect(r.moneda, 'PEN');
    });

    test('dolares', () {
      expect(leerPrecio('Now \$129 only')!.moneda, 'USD');
      expect(leerPrecio('USD 45.50')!.precio, 45.5);
    });

    test('sin precio claro', () {
      expect(leerPrecio('modelo 2026, talla 42'), isNull);
    });
  });

  group('un deseo', () {
    test('la baja se mide contra el precio al guardarlo', () {
      final d = Deseo(
          id: 'd',
          nombre: 'Audifonos',
          precios: [_p('a', 1349), _p('ab', 1199)]);
      expect(d.baja, closeTo(0.111, 0.001));
      expect(d.minimo!.precio, 1199);
    });

    test('si sube no es baja', () {
      final d =
          Deseo(id: 'd', nombre: 'x', precios: [_p('a', 100), _p('ab', 120)]);
      expect(d.baja, 0);
    });

    test('avisa al llegar al objetivo, o con 3 % de baja si lo pediste', () {
      final base = Deseo(
        id: 'd',
        nombre: 'x',
        objetivo: 750,
        precios: [_p('a', 899), _p('ab', 860)],
      );
      expect(base.hayNovedad, isFalse); // 4 % pero solo avisa al objetivo
      expect(base.copyWith(aviso: AvisoPrecio.baja).hayNovedad, isTrue);
      expect(base.copyWith(precios: [_p('a', 899), _p('ab', 749)]).hayNovedad,
          isTrue);
      expect(
          base.copyWith(
              precios: [_p('a', 899), _p('ab', 749)], seguir: false).hayNovedad,
          isFalse);
    });

    test('planificado deja de serlo al comprarlo', () {
      const d = Deseo(id: 'd', nombre: 'x', planFecha: '2026-12-15');
      expect(d.planificado, isTrue);
      expect(d.copyWith(compradoFecha: '2026-12-10').planificado, isFalse);
    });

    test('se guarda y se lee igual', () {
      const d = Deseo(
        id: 'd',
        nombre: 'Silla',
        objetivo: 750,
        planMax: 900,
        planMedio: MedioCompra.tarjeta,
        aviso: AvisoPrecio.baja,
      );
      final r = Deseo.fromMap(d.toMap());
      expect(r.objetivo, 750);
      expect(r.planMedio, MedioCompra.tarjeta);
      expect(r.aviso, AvisoPrecio.baja);
    });
  });
}

ImpactoDeseo _imp({
  double limite = 500,
  double gastado = 300,
  double precio = 150,
  double? resto = 400,
  double? libre,
}) =>
    ImpactoDeseo(
      periodo: '2026-12',
      moneda: 'PEN',
      categoria: 'Compras',
      limite: limite,
      limitePrestado: false,
      gastado: gastado,
      comprometido: 0,
      otrosPlanificados: 0,
      precio: precio,
      pilar: Pilar.disfrute,
      restoPilar: resto,
      libre: libre,
    );

void impacto() {
  group('impacto de una compra', () {
    test('cabe si queda limite, pilar y libre', () {
      final i = _imp(libre: 300);
      expect(i.disponibleTras, 50);
      expect(i.veredicto, VeredictoDeseo.cabe);
    });

    test('manda el presupuesto de la categoria', () {
      expect(_imp(precio: 250, libre: 1000).veredicto,
          VeredictoDeseo.presupuesto);
    });

    test('sin limite, manda Libre para ti en el mes en curso', () {
      expect(_imp(limite: 0, libre: 100).veredicto, VeredictoDeseo.libre);
    });

    test('en un mes futuro sin limite, manda el pilar', () {
      expect(_imp(limite: 0, resto: 100).veredicto, VeredictoDeseo.pilar);
    });
  });
}
