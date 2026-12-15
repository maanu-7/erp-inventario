/// Datos que se envían para crear o modificar un producto
/// (`POST /api/productos` y `PUT /api/productos/{id}`).
///
/// No lleva el stock actual: solo cambia con movimientos (paquete B).
class ProductoDatos {
  final String sku;
  final String nombre;
  final String? descripcion;
  final int categoriaId;
  final double precioCoste;
  final double precioVenta;
  final int iva;
  final int stockMinimo;
  final String? ubicacion;

  const ProductoDatos({
    required this.sku,
    required this.nombre,
    this.descripcion,
    required this.categoriaId,
    required this.precioCoste,
    required this.precioVenta,
    required this.iva,
    required this.stockMinimo,
    this.ubicacion,
  });

  Map<String, dynamic> toJson() => {
    'sku': sku,
    'nombre': nombre,
    'descripcion': descripcion,
    'categoriaId': categoriaId,
    'precioCoste': precioCoste,
    'precioVenta': precioVenta,
    'iva': iva,
    'stockMinimo': stockMinimo,
    'ubicacion': ubicacion,
  };
}
