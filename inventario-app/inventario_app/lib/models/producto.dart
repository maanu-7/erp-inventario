class Producto {
  final int id;
  final String sku;
  final String nombre;
  final String? descripcion;
  final int categoriaId;
  final String categoriaNombre;
  final double precioCoste;
  final double precioVenta;
  final int iva;
  final int stockActual;
  final int stockMinimo;
  final String? ubicacion;
  final bool activo;
  final bool bajoMinimo;

  const Producto({
    required this.id,
    required this.sku,
    required this.nombre,
    this.descripcion,
    required this.categoriaId,
    required this.categoriaNombre,
    required this.precioCoste,
    required this.precioVenta,
    required this.iva,
    required this.stockActual,
    required this.stockMinimo,
    this.ubicacion,
    required this.activo,
    required this.bajoMinimo,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: (json['id'] as num).toInt(),
      sku: json['sku'] as String,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      categoriaId: (json['categoriaId'] as num).toInt(),
      categoriaNombre: json['categoriaNombre'] as String,
      precioCoste: (json['precioCoste'] as num).toDouble(),
      precioVenta: (json['precioVenta'] as num).toDouble(),
      iva: (json['iva'] as num).toInt(),
      stockActual: (json['stockActual'] as num).toInt(),
      stockMinimo: (json['stockMinimo'] as num).toInt(),
      ubicacion: json['ubicacion'] as String?,
      activo: json['activo'] as bool,
      bajoMinimo: json['bajoMinimo'] as bool,
    );
  }

  int get unidadesQueFaltan => stockMinimo - stockActual;
}
