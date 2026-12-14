import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

/// Cliente compartido. Las rutas son relativas a la URL de la API, por ejemplo
/// /productos. En el emulador Android se puede usar http://10.0.2.2:8082/api.
class ApiClient {
  static const defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8082/api',
  );

  final http.Client _client;
  final Duration timeout;
  final Uri _base;

  ApiClient({
    String baseUrl = defaultBaseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _base = parseBase(baseUrl),
       _client = client ?? http.Client();

  static Uri parseBase(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const ApiException('La URL de la API no es válida.');
    }
    return uri.replace(path: uri.path.replaceFirst(RegExp(r'/+$'), ''));
  }

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Object?> post(String path, Object body) =>
      _send('POST', path, body: body);

  Future<Object?> put(String path, Object body) =>
      _send('PUT', path, body: body);

  Future<Object?> delete(String path) => _send('DELETE', path);

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final uri = _base.replace(
      path: '${_base.path}/${path.replaceFirst(RegExp(r'^/+'), '')}',
      queryParameters: query,
    );
    final request = http.Request(method, uri);
    request.headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.bodyBytes = utf8.encode(jsonEncode(body));
    }

    final http.Response response;
    try {
      response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
    } on TimeoutException {
      throw const ApiException('Inventario tarda demasiado en responder.');
    } on http.ClientException {
      throw const ApiException('No se puede conectar con Inventario.');
    }

    final status = response.statusCode;
    final success = status >= 200 && status < 300;
    Object? data;
    if (response.bodyBytes.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        if (success) {
          throw ApiException(
            'La respuesta del servidor no es JSON válido.',
            status,
          );
        }
      }
    }
    if (success) return data;

    final message = data is Map<String, dynamic> ? data['message'] : null;
    throw ApiException(
      message is String && message.trim().isNotEmpty
          ? message
          : 'Error $status al consultar Inventario.',
      status,
    );
  }

  void close() => _client.close();
}
