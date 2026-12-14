import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/producto.dart';
import '../models/proveedor_producto.dart';
import '../models/valoracion.dart';
import 'api_exception.dart';

class InventarioService {
  // En Android emulador, usar --dart-define=API_BASE_URL=http://10.0.2.2:8082/api
  static const String _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8082/api',
  );

  final http.Client _client;

  InventarioService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Producto>> obtenerBajoMinimo() async {
    final response = await _get(Uri.parse('$_baseUrl/productos/bajo-minimo'));
    final datos = _leerLista(response);
    return datos
        .map((item) => Producto.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<ProveedorProducto>> obtenerProveedores(int productoId) async {
    final response = await _get(
      Uri.parse('$_baseUrl/productos/$productoId/proveedores'),
    );
    final datos = _leerLista(response);
    return datos
        .map((item) => ProveedorProducto.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Valoracion> obtenerValoracion() async {
    final response = await _get(
      Uri.parse('$_baseUrl/inventario/valoracion'),
    );
    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        return Valoracion.fromJson(decoded);
      }
      throw const ApiException('La respuesta de valoración no es válida.');
    }
    throw _error(response);
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      return await _client.get(uri);
    } on http.ClientException {
      throw const ApiException('No se puede conectar con Inventario.');
    }
  }

  List<dynamic> _leerLista(http.Response response) {
    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is List) {
        return decoded;
      }
      throw const ApiException('La respuesta del servidor no es una lista.');
    }
    throw _error(response);
  }

  ApiException _error(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic> && decoded['message'] is String) {
        return ApiException(decoded['message'] as String, response.statusCode);
      }
    } catch (_) {
      // Si el cuerpo no es JSON, se usa el mensaje genérico.
    }
    return ApiException(
      'Error ${response.statusCode} al consultar Inventario.',
      response.statusCode,
    );
  }
}
