import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inventario_app/services/api_client.dart';
import 'package:inventario_app/services/api_exception.dart';
import 'package:inventario_app/services/inventario_service.dart';

void main() {
  ApiClient cliente(MockClientHandler handler) {
    final api = ApiClient(
      baseUrl: 'http://10.0.2.2:8082/api/',
      client: MockClient(handler),
    );
    addTearDown(api.close);
    return api;
  }

  test('conserva /api y codifica filtros de búsqueda', () async {
    final api = cliente((request) async {
      expect(request.url.path, '/api/productos');
      expect(request.url.queryParameters['nombre'], 'Ratón & teclado');
      return http.Response('[]', 200);
    });
    expect(
      await api.get('/productos', query: {'nombre': 'Ratón & teclado'}),
      isEmpty,
    );
  });

  test('las alertas utilizan la URL del cliente compartido', () async {
    final api = cliente((request) async {
      expect(
        request.url.toString(),
        'http://10.0.2.2:8082/api/productos/bajo-minimo',
      );
      return http.Response('[]', 200);
    });
    expect(await InventarioService.conApi(api).obtenerBajoMinimo(), isEmpty);
  });

  test(
    'POST y PUT envían JSON en UTF-8 y aceptan respuestas 201 y 200',
    () async {
      const datos = {'nombre': 'Ratón'};
      final metodos = <String>[];
      final api = cliente((request) async {
        metodos.add(request.method);
        expect(request.headers['content-type'], contains('application/json'));
        expect(jsonDecode(utf8.decode(request.bodyBytes)), datos);
        return http.Response.bytes(
          request.bodyBytes,
          request.method == 'POST' ? 201 : 200,
        );
      });
      expect(await api.post('productos', datos), datos);
      expect(await api.put('productos/1', datos), datos);
      expect(metodos, ['POST', 'PUT']);
    },
  );

  test('DELETE acepta 204 sin cuerpo', () async {
    final api = cliente((request) async {
      expect(request.method, 'DELETE');
      return http.Response('', 204);
    });
    expect(await api.delete('/productos/1'), isNull);
  });

  test('mantiene el mensaje y el estado de error de Spring', () async {
    final api = cliente(
      (_) async => http.Response.bytes(
        utf8.encode('{"message":"El código ya existe"}'),
        409,
      ),
    );
    await expectLater(
      api.get('productos'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.message, 'message', 'El código ya existe')
            .having((e) => e.statusCode, 'status', 409),
      ),
    );
  });

  test('un error HTML conserva el código HTTP', () async {
    final api = cliente((_) async => http.Response('<html>', 503));
    await expectLater(
      api.get('productos'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 503)),
    );
  });

  test('rechaza JSON mal formado en una respuesta correcta', () async {
    final api = cliente((_) async => http.Response('{', 200));
    await expectLater(api.get('productos'), throwsA(isA<ApiException>()));
  });

  test('limita el tiempo de espera', () async {
    final api = ApiClient(
      client: MockClient((_) => Completer<http.Response>().future),
      timeout: const Duration(milliseconds: 10),
    );
    addTearDown(api.close);
    await expectLater(
      api.get('productos'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          contains('tarda demasiado'),
        ),
      ),
    );
  });

  test('una URL sin protocolo no es válida', () {
    expect(
      () => ApiClient(baseUrl: 'localhost:8082/api'),
      throwsA(isA<ApiException>()),
    );
  });
}
