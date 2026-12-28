// Pruebas unitarias de las validaciones de texto y stock mínimo del
// formulario de producto (paquete A). Los identificadores están en
// pruebas/paquete-a/plan.md.

import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_app/modelo/precios.dart' show mensajeObligatorio;
import 'package:inventario_app/modelo/validaciones_producto.dart';

void main() {
  group('Campos de texto (REQ-A20)', () {
    test('U-TXT-01 obligatorio vacío o con espacios → «Campo obligatorio.»', () {
      expect(validarTextoObligatorio('', 30), mensajeObligatorio);
      expect(validarTextoObligatorio('   ', 30), mensajeObligatorio);
      expect(validarTextoObligatorio(null, 30), mensajeObligatorio);
    });

    test('U-TXT-02 SKU de 30 caracteres (límite) es válido', () {
      expect(validarTextoObligatorio('A' * 30, 30), isNull);
    });

    test('U-TXT-03 SKU de 31 caracteres (vecino) → «Máximo 30 caracteres.»', () {
      expect(validarTextoObligatorio('A' * 31, 30), 'Máximo 30 caracteres.');
    });

    test('U-TXT-04 los espacios de los extremos no cuentan para el máximo', () {
      expect(validarTextoObligatorio('  ${'A' * 30}  ', 30), isNull);
    });

    test('U-TXT-05 opcional vacío es válido; 501 caracteres no', () {
      expect(validarTextoOpcional('', 500), isNull);
      expect(validarTextoOpcional(null, 500), isNull);
      expect(validarTextoOpcional('a' * 500, 500), isNull);
      expect(validarTextoOpcional('a' * 501, 500), 'Máximo 500 caracteres.');
    });
  });

  group('Stock mínimo (REQ-A21)', () {
    test('U-STK-01 0 (límite inferior) es válido', () {
      expect(validarStockMinimo('0'), isNull);
    });

    test('U-STK-02 -1 (vecino del límite) → error', () {
      expect(validarStockMinimo('-1'), mensajeStockMinimo);
    });

    test('U-STK-03 decimales, letras o vacío → error', () {
      expect(validarStockMinimo('2,5'), mensajeStockMinimo);
      expect(validarStockMinimo('cinco'), mensajeStockMinimo);
      expect(validarStockMinimo(''), mensajeStockMinimo);
      expect(validarStockMinimo(null), mensajeStockMinimo);
    });

    test('U-STK-04 entero positivo con espacios es válido', () {
      expect(validarStockMinimo(' 5 '), isNull);
    });
  });
}
