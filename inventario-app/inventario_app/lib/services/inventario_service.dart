import 'package:http/http.dart' as http;

import '../models/producto.dart';
import '../models/proveedor_producto.dart';
import '../models/valoracion.dart';
import 'api_client.dart';
import 'api_exception.dart';

class InventarioService {
  final ApiClient _api;

  InventarioService({http.Client? client}) : _api = ApiClient(client: client);

  InventarioService.conApi(this._api);

  Future<List<Producto>> obtenerBajoMinimo() async {
    final datos = await _leerLista('productos/bajo-minimo');
    return datos.map(Producto.fromJson).toList();
  }

  Future<List<ProveedorProducto>> obtenerProveedores(int productoId) async {
    final datos = await _leerLista('productos/$productoId/proveedores');
    return datos.map(ProveedorProducto.fromJson).toList();
  }

  Future<Valoracion> obtenerValoracion() async {
    final datos = await _api.get('inventario/valoracion');
    if (datos is Map<String, dynamic>) return Valoracion.fromJson(datos);
    throw const ApiException('La respuesta de valoración no es válida.');
  }

  Future<List<Map<String, dynamic>>> _leerLista(String path) async {
    final datos = await _api.get(path);
    if (datos is! List || datos.any((item) => item is! Map<String, dynamic>)) {
      throw const ApiException(
        'La respuesta del servidor no es una lista válida.',
      );
    }
    return datos.cast<Map<String, dynamic>>();
  }
}
