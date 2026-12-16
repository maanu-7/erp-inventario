import 'package:http/http.dart' as http;

import '../models/movimiento.dart';
import '../models/producto.dart';
import '../models/proveedor_producto.dart';
import '../models/valoracion.dart';
import 'api_client.dart';
import 'api_exception.dart';

typedef _JsonMap = Map<String, dynamic>;

class InventarioService {
  final ApiClient _api;

  InventarioService({http.Client? client}) : _api = ApiClient(client: client);

  InventarioService.conApi(this._api);

  Future<List<Producto>> obtenerProductos({bool? activo}) async {
    final query = <String, String>{};
    if (activo != null) query['activo'] = activo.toString();
    final datos = await _leerLista(
      'productos',
      query: query.isEmpty ? null : query,
    );
    return datos.map(Producto.fromJson).toList();
  }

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
    if (datos is _JsonMap) return Valoracion.fromJson(datos);
    throw const ApiException('La respuesta de valoración no es válida.');
  }

  Future<List<Movimiento>> obtenerMovimientos({
    int? productoId,
    TipoMovimiento? tipo,
  }) async {
    final query = <String, String>{};
    if (productoId != null) query['productoId'] = productoId.toString();
    if (tipo != null) query['tipo'] = tipo.apiValue;

    final datos = await _leerLista(
      'movimientos',
      query: query.isEmpty ? null : query,
    );
    return datos.map(Movimiento.fromJson).toList();
  }

  Future<Movimiento> registrarMovimiento(MovimientoRequest request) async {
    final datos = await _api.post('movimientos', request.toJson());
    if (datos is _JsonMap) return Movimiento.fromJson(datos);
    throw const ApiException('La respuesta del movimiento no es válida.');
  }

  Future<List<_JsonMap>> _leerLista(
    String path, {
    Map<String, String>? query,
  }) async {
    final datos = await _api.get(path, query: query);
    if (datos is! List || datos.any((item) => item is! _JsonMap)) {
      throw const ApiException(
        'La respuesta del servidor no es una lista válida.',
      );
    }
    return datos.cast<_JsonMap>();
  }
}