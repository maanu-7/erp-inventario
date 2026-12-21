import '../models/categoria.dart';
import '../models/producto.dart';
import '../models/producto_datos.dart';
import 'api_client.dart';
import 'api_exception.dart';

/// Llamadas del catálogo (paquete A): categorías y productos.
class CatalogoService {
  final ApiClient _api;

  CatalogoService(this._api);

  Future<List<Categoria>> listarCategorias() async {
    final datos = await _leerLista('categorias');
    return datos.map(Categoria.fromJson).toList();
  }

  /// Lista los productos. Los filtros vacíos no se envían.
  /// Con [activo] a `null` se devuelven también los dados de baja.
  Future<List<Producto>> listarProductos({
    String? texto,
    int? categoriaId,
    bool? activo = true,
  }) async {
    final query = <String, String>{
      if (texto != null && texto.trim().isNotEmpty) 'q': texto.trim(),
      if (categoriaId != null) 'categoriaId': '$categoriaId',
      if (activo != null) 'activo': '$activo',
    };
    final datos = await _leerLista('productos', query: query);
    return datos.map(Producto.fromJson).toList();
  }

  Future<Producto> crearProducto(ProductoDatos datos) async {
    return _leerProducto(await _api.post('productos', datos.toJson()));
  }

  Future<Producto> modificarProducto(int id, ProductoDatos datos) async {
    return _leerProducto(await _api.put('productos/$id', datos.toJson()));
  }

  /// Baja lógica: el producto deja de estar activo, pero no se borra.
  Future<void> darDeBaja(int id) async {
    await _api.delete('productos/$id');
  }

  Producto _leerProducto(Object? datos) {
    if (datos is Map<String, dynamic>) return Producto.fromJson(datos);
    throw const ApiException('La respuesta del producto no es válida.');
  }

  Future<List<Map<String, dynamic>>> _leerLista(
    String path, {
    Map<String, String>? query,
  }) async {
    final datos = await _api.get(path, query: query);
    if (datos is! List || datos.any((item) => item is! Map<String, dynamic>)) {
      throw const ApiException(
        'La respuesta del servidor no es una lista válida.',
      );
    }
    return datos.cast<Map<String, dynamic>>();
  }
}
