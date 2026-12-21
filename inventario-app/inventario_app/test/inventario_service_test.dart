import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inventario_app/services/api_exception.dart';
import 'package:inventario_app/services/inventario_service.dart';

void main() {
  InventarioService servicioSinConexion() {
    return InventarioService(
      client: MockClient((request) async {
        throw http.ClientException('Connection refused', request.url);
      }),
    );
  }

  test('traduce la conexión rechazada al cargar alertas', () async {
    await expectLater(
      servicioSinConexion().obtenerBajoMinimo(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          'No se puede conectar con Inventario.',
        ),
      ),
    );
  });

  test('traduce la conexión rechazada al cargar la valoración', () async {
    await expectLater(
      servicioSinConexion().obtenerValoracion(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          'No se puede conectar con Inventario.',
        ),
      ),
    );
  });

  test('traduce la conexión rechazada al cargar proveedores', () async {
    await expectLater(
      servicioSinConexion().obtenerProveedores(2),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          'No se puede conectar con Inventario.',
        ),
      ),
    );
  });
}
