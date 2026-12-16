/// Categoría tal como la devuelve `GET /api/categorias`.
class Categoria {
  final int id;
  final String nombre;
  final String? descripcion;
  final int numProductos;

  const Categoria({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.numProductos = 0,
  });

  factory Categoria.fromJson(Map<String, dynamic> json) {
    return Categoria(
      id: (json['id'] as num).toInt(),
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      numProductos: (json['numProductos'] as num?)?.toInt() ?? 0,
    );
  }
}
