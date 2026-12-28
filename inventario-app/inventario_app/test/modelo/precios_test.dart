// Pruebas unitarias de las reglas de precios del paquete A.
// Cada nombre empieza por el identificador del plan de pruebas
// (pruebas/paquete-a/plan.md, apartado 2) para la matriz de trazabilidad.

import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_app/modelo/precios.dart';

void main() {
  group('precioConIva · casos válidos (REQ-A01)', () {
    test('U-IVA-01 IVA 4 %: 100,00 € → 104,00 €', () {
      expect(precioConIva(10000, 4), 10400);
    });

    test('U-IVA-02 IVA 10 %: 100,00 € → 110,00 €', () {
      expect(precioConIva(10000, 10), 11000);
    });

    test('U-IVA-03 IVA 21 % con redondeo: 149,90 € → 181,38 €', () {
      expect(precioConIva(14990, 21), 18138);
    });

    test('U-IVA-04 justo por debajo de medio céntimo: 0,04 € al 10 % → 0,04 €', () {
      expect(precioConIva(4, 10), 4);
    });

    test('U-IVA-05 exactamente medio céntimo: 0,05 € al 10 % → 0,06 €', () {
      expect(precioConIva(5, 10), 6);
    });

    test('U-IVA-06 justo por encima de medio céntimo: 0,06 € al 10 % → 0,07 €', () {
      expect(precioConIva(6, 10), 7);
    });

    test('U-IVA-07 medio céntimo que falla con double: 0,50 € al 21 % → 0,61 €', () {
      expect(precioConIva(50, 21), 61);
    });

    test('U-IVA-08 precio mínimo: 0,01 € al 21 % → 0,01 €', () {
      expect(precioConIva(1, 21), 1);
    });

    test('U-IVA-09 precio máximo: 99.999.999,99 € al 21 % → 120.999.999,99 €', () {
      expect(precioConIva(precioMaximoCentimos, 21), 12099999999);
    });
  });

  group('precioConIva · casos no válidos (REQ-A02)', () {
    test('U-IVA-10 precio 0,00 € (vecino del mínimo) → ArgumentError', () {
      expect(() => precioConIva(0, 21), throwsArgumentError);
    });

    test('U-IVA-11 precio negativo → ArgumentError', () {
      expect(() => precioConIva(-100, 21), throwsArgumentError);
    });

    test('U-IVA-12 precio 100.000.000,00 € (vecino del máximo) → ArgumentError', () {
      expect(
        () => precioConIva(precioMaximoCentimos + 1, 21),
        throwsArgumentError,
      );
    });

    test('U-IVA-13 IVA 0 → ArgumentError', () {
      expect(() => precioConIva(10000, 0), throwsArgumentError);
    });

    test('U-IVA-14 IVA 7, entre tipos permitidos → ArgumentError', () {
      expect(() => precioConIva(10000, 7), throwsArgumentError);
    });

    test('U-IVA-15 IVA 22, por encima del máximo → ArgumentError', () {
      expect(() => precioConIva(10000, 22), throwsArgumentError);
    });
  });

  group('formatearEuros y textoPrecioConIva (REQ-A01)', () {
    test('U-EUR-01 importe pequeño con decimales: 6 céntimos → «0,06 €»', () {
      expect(formatearEuros(6), '0,06 €');
    });

    test('U-EUR-02 separador de miles: 12099999999 → «120.999.999,99 €»', () {
      expect(formatearEuros(12099999999), '120.999.999,99 €');
    });

    test('U-EUR-03 texto con precio válido: «149,90» al 21 % → 181,38 €', () {
      expect(textoPrecioConIva('149,90', 21), 'Precio con IVA: 181,38 €');
    });

    test('U-EUR-04 texto con precio no válido: «1,999» → guion', () {
      expect(textoPrecioConIva('1,999', 21), 'Precio con IVA: —');
    });
  });

  group('validarPrecio · clases válidas y límites (REQ-A03)', () {
    final validos = {
      'U-PRE-01 entero': '149',
      'U-PRE-02 punto y 2 decimales': '149.90',
      'U-PRE-03 coma y 2 decimales': '149,90',
      'U-PRE-04 1 decimal': '149,9',
      'U-PRE-05 espacios alrededor': ' 12,50 ',
      'U-PRE-06 límite inferior del valor': '0,01',
      'U-PRE-09 límite de decimales': '1,99',
      'U-PRE-11 límite de cifras enteras': '99999999,99',
    };
    validos.forEach((nombre, entrada) {
      test('$nombre: «$entrada» es válido', () {
        expect(validarPrecio(entrada), isNull);
      });
    });
  });

  group('validarPrecio · clases no válidas y vecinos de los límites (REQ-A03)', () {
    final noValidos = {
      'U-PRE-07 vecino del límite inferior': ('0,00', mensajeMayorQueCero),
      'U-PRE-08 cero': ('0', mensajeMayorQueCero),
      'U-PRE-10 vecino del límite de decimales': ('1,999', mensajeFormatoPrecio),
      'U-PRE-12 vecino del límite de cifras enteras': (
        '100000000',
        mensajeFormatoPrecio,
      ),
      'U-PRE-13 vacío': ('', mensajeObligatorio),
      'U-PRE-14 solo espacios': ('   ', mensajeObligatorio),
      'U-PRE-15 negativo': ('-5', mensajeFormatoPrecio),
      'U-PRE-16 letras': ('12a', mensajeFormatoPrecio),
      'U-PRE-17 separador de miles': ('1.000,50', mensajeFormatoPrecio),
      'U-PRE-18 separador sin decimales': ('12,', mensajeFormatoPrecio),
    };
    noValidos.forEach((nombre, caso) {
      final (entrada, mensaje) = caso;
      test('$nombre: «$entrada» → «$mensaje»', () {
        expect(validarPrecio(entrada), mensaje);
      });
    });

    test('U-PRE-19 valor nulo → «$mensajeObligatorio»', () {
      expect(validarPrecio(null), mensajeObligatorio);
    });
  });

  group('leerPrecioEnCentimos (REQ-A03)', () {
    test('U-PRE-20 convierte coma, punto y entero a céntimos sin double', () {
      expect(leerPrecioEnCentimos('149,90'), 14990);
      expect(leerPrecioEnCentimos('149.9'), 14990);
      expect(leerPrecioEnCentimos(' 8,5 '), 850);
      expect(leerPrecioEnCentimos('149'), 14900);
    });

    test('U-PRE-21 un texto que no es un precio lanza FormatException', () {
      expect(() => leerPrecioEnCentimos('12a'), throwsFormatException);
    });
  });
}
