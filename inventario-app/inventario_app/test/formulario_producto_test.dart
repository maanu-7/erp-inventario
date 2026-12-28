// Pruebas de componente del formulario de producto (paquete A) con la API
// simulada (MockClient). Los identificadores C-… están en
// pruebas/paquete-a/plan.md, apartado 2.3.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inventario_app/models/categoria.dart';
import 'package:inventario_app/models/producto.dart';
import 'package:inventario_app/screens/producto_form_screen.dart';
import 'package:inventario_app/services/api_client.dart';
import 'package:inventario_app/services/catalogo_service.dart';

const _monitor = Producto(
  id: 2,
  sku: 'MON-024',
  nombre: 'Monitor 24"',
  categoriaId: 2,
  categoriaNombre: 'Periféricos',
  precioCoste: 95.00,
  precioVenta: 149.90,
  iva: 21,
  stockActual: 6,
  stockMinimo: 5,
  ubicacion: 'A-02',
  activo: true,
  bajoMinimo: false,
);

const _categorias = [
  Categoria(id: 1, nombre: 'Informática'),
  Categoria(id: 2, nombre: 'Periféricos'),
];

/// Abre el formulario para modificar el monitor y devuelve la lista de
/// peticiones que recibe la API simulada. [respuesta] es lo que contesta.
Future<List<http.Request>> abrirFormulario(
  WidgetTester tester, {
  http.Response? respuesta,
}) async {
  await tester.binding.setSurfaceSize(const Size(500, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  final peticiones = <http.Request>[];
  final cliente = MockClient((request) async {
    peticiones.add(request);
    return respuesta ??
        http.Response.bytes(utf8.encode(jsonEncode({'id': 2})), 200);
  });
  final service = CatalogoService(
    ApiClient(baseUrl: 'http://api.test/api', client: cliente),
  );

  await tester.pumpWidget(
    MaterialApp(
      home: ProductoFormScreen(
        service: service,
        categorias: _categorias,
        producto: _monitor,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return peticiones;
}

Finder get _precioVenta =>
    find.widgetWithText(TextFormField, 'Precio de venta (€) *');

Future<void> _guardar(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Guardar cambios'));
  await tester.tap(find.text('Guardar cambios'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('C-IVA-01 muestra el precio con IVA y lo recalcula al escribir', (
    tester,
  ) async {
    await abrirFormulario(tester);
    expect(find.text('Precio con IVA: 181,38 €'), findsOneWidget);

    await tester.enterText(_precioVenta, '100');
    await tester.pump();
    expect(find.text('Precio con IVA: 121,00 €'), findsOneWidget);

    await tester.enterText(_precioVenta, '1,999');
    await tester.pump();
    expect(find.text('Precio con IVA: —'), findsOneWidget);
  });

  testWidgets('C-FRM-01 con el precio de venta vacío muestra «Campo obligatorio.»', (
    tester,
  ) async {
    final peticiones = await abrirFormulario(tester);
    await tester.enterText(_precioVenta, '');
    await _guardar(tester);

    expect(find.text('Campo obligatorio.'), findsOneWidget);
    expect(peticiones, isEmpty);
  });

  testWidgets('C-FRM-02 con un precio de 3 decimales no envía ninguna petición', (
    tester,
  ) async {
    final peticiones = await abrirFormulario(tester);
    await tester.enterText(_precioVenta, '1,999');
    await _guardar(tester);

    expect(
      find.text('Número con 2 decimales como máximo, por ejemplo 149,90.'),
      findsOneWidget,
    );
    expect(peticiones, hasLength(0), reason: 'no debe llamar a la API');
  });

  testWidgets('C-FRM-03 si la API responde 400 muestra su mensaje y no se cierra', (
    tester,
  ) async {
    const mensaje = 'precioVenta: debe ser mayor que 0';
    final peticiones = await abrirFormulario(
      tester,
      respuesta: http.Response.bytes(
        utf8.encode(jsonEncode({'status': 400, 'message': mensaje})),
        400,
      ),
    );
    await _guardar(tester);

    expect(peticiones, hasLength(1));
    expect(peticiones.single.method, 'PUT');
    expect(peticiones.single.url.path, '/api/productos/2');
    expect(find.text(mensaje), findsOneWidget);
    expect(find.byType(ProductoFormScreen), findsOneWidget);
  });
}
