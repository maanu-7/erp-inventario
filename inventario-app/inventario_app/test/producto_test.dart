import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_app/models/producto.dart';
import 'package:inventario_app/models/proveedor_producto.dart';

void main() {
  test('Producto.fromJson lee los campos del contrato', () {
    final producto = Producto.fromJson({
      'id': 2,
      'sku': 'MON-024',
      'nombre': 'Monitor 24"',
      'descripcion': 'Monitor 24 pulgadas Full HD',
      'categoriaId': 2,
      'categoriaNombre': 'Periféricos',
      'precioCoste': 95.00,
      'precioVenta': 149.90,
      'iva': 21,
      'stockActual': 1,
      'stockMinimo': 5,
      'ubicacion': 'A-03',
      'activo': true,
      'bajoMinimo': true,
    });

    expect(producto.sku, 'MON-024');
    expect(producto.categoriaNombre, 'Periféricos');
    expect(producto.stockActual, 1);
    expect(producto.bajoMinimo, isTrue);
    expect(producto.unidadesQueFaltan, 4);
  });

  test('ProveedorProducto.fromJson lee los campos de G4', () {
    final proveedor = ProveedorProducto.fromJson({
      'proveedorId': 1,
      'cif': 'B12345678',
      'razonSocial': 'Distrinfo Castilla',
      'proveedorNombre': 'Distrinfo Castilla',
      'productoId': 2,
      'referenciaProveedor': 'MON-024-DI',
      'precioCompra': 92.50,
      'plazoEntregaDias': 3,
      'preferente': true,
    });

    expect(proveedor.proveedorNombre, 'Distrinfo Castilla');
    expect(proveedor.precioCompra, 92.50);
    expect(proveedor.preferente, isTrue);
  });
}
