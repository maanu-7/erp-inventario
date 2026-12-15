import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inventario_app/screens/producto_form_screen.dart';
import 'package:inventario_app/screens/productos_screen.dart';
import 'package:inventario_app/services/api_client.dart';
import 'package:inventario_app/services/catalogo_service.dart';
import 'package:provider/provider.dart';

/// API falsa: guarda las peticiones y responde como el backend.
class ApiFalsa {
  final peticiones = <http.Request>[];
  final productos = <Map<String, dynamic>>[
    _producto(1, 'POR-001', 'Portátil 15"', 1, 'Informática', 12, 3),
    _producto(2, 'MON-024', 'Monitor 24"', 2, 'Periféricos', 1, 5),
  ];
  http.Response? respuestaGuardar;
  bool fallarListado = false;

  static Map<String, dynamic> _producto(
    int id,
    String sku,
    String nombre,
    int categoriaId,
    String categoria,
    int stock,
    int minimo,
  ) {
    return {
      'id': id,
      'sku': sku,
      'nombre': nombre,
      'descripcion': null,
      'categoriaId': categoriaId,
      'categoriaNombre': categoria,
      'precioCoste': 95.0,
      'precioVenta': 149.9,
      'iva': 21,
      'stockActual': stock,
      'stockMinimo': minimo,
      'ubicacion': 'A-03',
      'activo': true,
      'bajoMinimo': stock < minimo,
    };
  }

  static http.Response json(Object? cuerpo, [int estado = 200]) =>
      http.Response.bytes(utf8.encode(jsonEncode(cuerpo)), estado);

  Iterable<http.Request> de(String metodo, String ruta) =>
      peticiones.where((r) => r.method == metodo && r.url.path.endsWith(ruta));

  late final cliente = MockClient((request) async {
    peticiones.add(request);
    final ruta = request.url.path;
    if (ruta.endsWith('/categorias')) {
      return json([
        {'id': 1, 'nombre': 'Informática', 'numProductos': 1},
        {'id': 2, 'nombre': 'Periféricos', 'numProductos': 1},
      ]);
    }
    if (request.method == 'GET' && ruta.endsWith('/productos')) {
      if (fallarListado) {
        return json({'message': 'Inventario no responde.'}, 503);
      }
      final q = request.url.queryParameters['q']?.toLowerCase();
      final cat = request.url.queryParameters['categoriaId'];
      return json(
        productos
            .where(
              (p) =>
                  q == null ||
                  '${p['sku']} ${p['nombre']}'.toLowerCase().contains(q),
            )
            .where((p) => cat == null || '${p['categoriaId']}' == cat)
            .toList(),
      );
    }
    if (request.method == 'DELETE') return http.Response('', 204);
    return respuestaGuardar ??
        json({...productos[1], ...jsonDecode(request.body) as Map}, 201);
  });
}

Future<ApiFalsa> abrirProductos(
  WidgetTester tester, {
  Size tamano = const Size(400, 800),
}) async {
  await tester.binding.setSurfaceSize(tamano);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final api = ApiFalsa();
  final catalogo = CatalogoService(
    ApiClient(baseUrl: 'http://api.test/api', client: api.cliente),
  );
  await tester.pumpWidget(
    Provider<CatalogoService>.value(
      value: catalogo,
      child: const MaterialApp(home: ProductosScreen()),
    ),
  );
  await tester.pumpAndSettle();
  return api;
}

void main() {
  testWidgets('Lista los productos activos con su stock y avisos', (
    tester,
  ) async {
    final api = await abrirProductos(tester);
    expect(find.text('Portátil 15"'), findsOneWidget);
    expect(find.text('Monitor 24"'), findsOneWidget);
    expect(find.text('Bajo mínimo'), findsOneWidget);
    expect(api.de('GET', '/productos').last.url.queryParameters, {
      'activo': 'true',
    });
  });

  testWidgets('Busca por texto y filtra por categoría', (tester) async {
    final api = await abrirProductos(tester);
    await tester.enterText(find.byType(TextField).first, 'mon');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(api.de('GET', '/productos').last.url.queryParameters['q'], 'mon');
    expect(find.text('Portátil 15"'), findsNothing);

    await tester.enterText(find.byType(TextField).first, '');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Informática'));
    await tester.pumpAndSettle();
    expect(
      api.de('GET', '/productos').last.url.queryParameters['categoriaId'],
      '1',
    );
    expect(find.text('Monitor 24"'), findsNothing);
    expect(find.text('Portátil 15"'), findsOneWidget);

    await tester.tap(find.text('Mostrar los dados de baja'));
    await tester.pumpAndSettle();
    expect(
      api
          .de('GET', '/productos')
          .last
          .url
          .queryParameters
          .containsKey('activo'),
      isFalse,
    );
  });

  testWidgets('Avisa si falla una búsqueda y mantiene la lista anterior', (
    tester,
  ) async {
    final api = await abrirProductos(tester);
    api.fallarListado = true;
    await tester.enterText(find.byType(TextField).first, 'mon');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialBanner), findsOneWidget);
    expect(find.textContaining('Inventario no responde.'), findsOneWidget);
    expect(find.text('Portátil 15"'), findsOneWidget);

    api.fallarListado = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.byType(MaterialBanner), findsNothing);
    expect(find.text('Portátil 15"'), findsNothing);
    expect(find.text('Monitor 24"'), findsOneWidget);
  });

  testWidgets('El formulario valida antes de enviar', (tester) async {
    final api = await abrirProductos(tester);
    await tester.tap(find.text('Nuevo producto'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductoFormScreen), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Precio de coste (€) *'),
      '1,234',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Precio de venta (€) *'),
      '0',
    );
    await tester.ensureVisible(find.text('Crear producto'));
    await tester.tap(find.text('Crear producto'));
    await tester.pumpAndSettle();

    expect(find.text('Campo obligatorio.'), findsNWidgets(2));
    expect(find.text('Elige una categoría.'), findsOneWidget);
    expect(
      find.text('Número con 2 decimales como máximo, por ejemplo 149,90.'),
      findsOneWidget,
    );
    expect(find.text('Debe ser mayor que 0.'), findsOneWidget);
    expect(api.de('POST', '/productos'), isEmpty);
  });

  testWidgets('Crea un producto y vuelve a la lista', (tester) async {
    final api = await abrirProductos(tester);
    await tester.tap(find.text('Nuevo producto'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'SKU *'),
      ' RAT-010 ',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombre *'),
      'Ratón',
    );
    await tester.tap(
      find.widgetWithText(DropdownButtonFormField<int>, 'Categoría *'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Periféricos').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Precio de coste (€) *'),
      '8,5',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Precio de venta (€) *'),
      '14.90',
    );
    await tester.ensureVisible(find.text('Crear producto'));
    await tester.tap(find.text('Crear producto'));
    await tester.pumpAndSettle();

    final cuerpo = jsonDecode(api.de('POST', '/productos').single.body);
    expect(cuerpo, {
      'sku': 'RAT-010',
      'nombre': 'Ratón',
      'descripcion': null,
      'categoriaId': 2,
      'precioCoste': 8.5,
      'precioVenta': 14.9,
      'iva': 21,
      'stockMinimo': 0,
      'ubicacion': null,
    });
    expect(find.byType(ProductoFormScreen), findsNothing);
    expect(api.de('GET', '/productos').length, 2, reason: 'recarga la lista');
  });

  testWidgets('Muestra el mensaje de la API si el SKU está repetido', (
    tester,
  ) async {
    final api = await abrirProductos(tester);
    api.respuestaGuardar = ApiFalsa.json({
      'status': 409,
      'message': 'Ya existe un producto con el SKU MON-024.',
    }, 409);
    await tester.tap(find.text('Monitor 24"'));
    await tester.pumpAndSettle();
    expect(find.text('Modificar producto'), findsOneWidget);
    expect(
      find.text(
        'Stock actual: 1. Solo cambia con las entradas y salidas de Movimientos.',
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Guardar cambios'));
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(api.de('PUT', '/productos/2'), hasLength(1));
    expect(
      find.text('Ya existe un producto con el SKU MON-024.'),
      findsOneWidget,
    );
    expect(find.byType(ProductoFormScreen), findsOneWidget);
  });

  testWidgets('Da de baja solo tras confirmar', (tester) async {
    final api = await abrirProductos(tester);
    Future<void> pedirBaja() async {
      await tester.tap(find.byTooltip('Opciones').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dar de baja').last);
      await tester.pumpAndSettle();
    }

    await pedirBaja();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(api.de('DELETE', '/productos/2'), isEmpty);

    await pedirBaja();
    await tester.tap(find.widgetWithText(FilledButton, 'Dar de baja'));
    await tester.pumpAndSettle();
    expect(api.de('DELETE', '/productos/2'), hasLength(1));
    expect(find.text('«Monitor 24"» dado de baja.'), findsOneWidget);
  });

  for (final ancho in [320.0, 360.0, 1280.0]) {
    testWidgets('Lista y formulario caben en $ancho px', (tester) async {
      await abrirProductos(tester, tamano: Size(ancho, 740));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Nuevo producto'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
