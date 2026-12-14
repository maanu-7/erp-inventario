import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_app/models/valoracion.dart';

void main() {
  test('Valoracion.fromJson lee total, unidades y categorías', () {
    final valoracion = Valoracion.fromJson({
      'generadoEn': '2026-12-11T10:00:00',
      'valorTotal': 8850.00,
      'unidadesTotales': 301,
      'porCategoria': [
        {
          'categoriaId': 1,
          'categoriaNombre': 'Informática',
          'unidades': 12,
          'valor': 6600.00,
        },
        {
          'categoriaId': 3,
          'categoriaNombre': 'Papelería',
          'unidades': 208,
          'valor': 920.00,
        },
      ],
    });

    expect(valoracion.valorTotal, 8850.00);
    expect(valoracion.unidadesTotales, 301);
    expect(valoracion.porCategoria.length, 2);
    expect(valoracion.porCategoria.first.categoriaNombre, 'Informática');
    expect(valoracion.porCategoria.last.valor, 920.00);
  });
}
