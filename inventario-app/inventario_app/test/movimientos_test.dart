import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inventario_app/models/movimiento.dart';
import 'package:inventario_app/models/producto.dart';
import 'package:inventario_app/providers/alertas_provider.dart';
import 'package:inventario_app/providers/movimientos_provider.dart';
import 'package:inventario_app/screens/movimientos_screen.dart';
import 'package:inventario_app/screens/registrar_movimiento_screen.dart';
import 'package:inventario_app/services/api_client.dart';
import 'package:inventario_app/services/inventario_service.dart';
import 'package:provider/provider.dart';

http.Response _jsonResponse(Object body, [int statusCode = 200]) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    statusCode,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

const _productoMonitor = Producto(
  id: 2,
  sku: 'MON-024',
  nombre: 'Monitor 24"',
  categoriaId: 2,
  categoriaNombre: 'Periféricos',
  precioCoste: 95.0,
  precioVenta: 149.9,
  iva: 21,
  stockActual: 2,
  stockMinimo: 5,
  ubicacion: 'A-03',
  activo: true,
  bajoMinimo: true,
);

Widget _envolverConProviders(InventarioService service, Widget child) {
  return MultiProvider(
    providers: [
      Provider<InventarioService>.value(value: service),
      ChangeNotifierProvider<AlertasProvider>(
        create: (_) => AlertasProvider(service),
      ),
      ChangeNotifierProvider<MovimientosProvider>(
        create: (_) => MovimientosProvider(service),
      ),
    ],
    child: MaterialApp(home: child),
  );
}

Finder _scrollableFormulario() {
  return find.byType(Scrollable).first;
}

void main() {
  testWidgets('MovimientosScreen muestra historial y filtra por producto', (
    tester,
  ) async {
    final mockClient = MockClient((request) async {
      if (request.url.path.endsWith('/productos')) {
        return _jsonResponse([
          {
            'id': 1,
            'sku': 'PORT-001',
            'nombre': 'Portátil 15"',
            'categoriaId': 1,
            'categoriaNombre': 'Informática',
            'precioCoste': 550.0,
            'precioVenta': 799.0,
            'iva': 21,
            'stockActual': 12,
            'stockMinimo': 5,
            'activo': true,
            'bajoMinimo': false,
          },
          {
            'id': 2,
            'sku': 'MON-024',
            'nombre': 'Monitor 24"',
            'categoriaId': 2,
            'categoriaNombre': 'Periféricos',
            'precioCoste': 95.0,
            'precioVenta': 149.9,
            'iva': 21,
            'stockActual': 6,
            'stockMinimo': 5,
            'activo': true,
            'bajoMinimo': false,
          },
        ]);
      }

      if (request.url.path.endsWith('/movimientos')) {
        final mov1 = {
          'id': 10,
          'productoId': 1,
          'productoSku': 'PORT-001',
          'productoNombre': 'Portátil 15"',
          'tipo': 'ENTRADA',
          'origen': 'COMPRA',
          'cantidad': 4,
          'fecha': '2026-11-17T10:00:00',
          'motivo': 'Reposición',
          'stockResultante': 12,
        };
        final mov2 = {
          'id': 11,
          'productoId': 2,
          'productoSku': 'MON-024',
          'productoNombre': 'Monitor 24"',
          'tipo': 'SALIDA',
          'origen': 'VENTA',
          'cantidad': 2,
          'fecha': '2026-11-17T11:30:00',
          'motivo': 'Pedido servido',
          'referenciaExterna': 'PV-2026-0007',
          'referenciaLinea': 'PV-2026-0007-1',
          'stockResultante': 6,
        };

        final productoId = request.url.queryParameters['productoId'];
        if (productoId == '2') return _jsonResponse([mov2]);
        return _jsonResponse([mov2, mov1]);
      }

      return _jsonResponse([]);
    });

    final service = InventarioService.conApi(ApiClient(client: mockClient));

    await tester.pumpWidget(
      _envolverConProviders(service, const MovimientosScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('PORT-001 · Portátil 15"'), findsOneWidget);
    expect(find.text('MON-024 · Monitor 24"'), findsOneWidget);

    await tester.tap(find.text('Todos los productos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('MON-024 · Monitor 24" (Stock: 6)').last);
    await tester.pumpAndSettle();

    expect(find.text('MON-024 · Monitor 24"'), findsOneWidget);
    expect(find.text('PORT-001 · Portátil 15"'), findsNothing);
  });

  testWidgets('RegistrarMovimientoScreen muestra el aviso 409 de stock insuficiente', (
    tester,
  ) async {
    const mensaje409 =
        'Stock insuficiente para MON-024: disponible 2, solicitado 5';

    final mockClient = MockClient((request) async {
      if (request.method == 'POST' && request.url.path.endsWith('/movimientos')) {
        return _jsonResponse({
          'timestamp': '2026-11-17T10:15:30',
          'status': 409,
          'error': 'Conflict',
          'message': mensaje409,
          'path': '/api/movimientos',
        }, 409);
      }
      return _jsonResponse([]);
    });

    final service = InventarioService.conApi(ApiClient(client: mockClient));

    await tester.pumpWidget(
      _envolverConProviders(
        service,
        const RegistrarMovimientoScreen(
          productosIniciales: [_productoMonitor],
          productoInicialId: 2,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salida'));
    await tester.pump();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Cantidad *'),
      '5',
    );

    final botonGuardar = find.byIcon(Icons.save_outlined);
    await tester.scrollUntilVisible(
      botonGuardar,
      200,
      scrollable: _scrollableFormulario(),
    );
    await tester.tap(botonGuardar);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Operación no permitida (409)'),
      -200,
      scrollable: _scrollableFormulario(),
    );

    expect(find.text('Operación no permitida (409)'), findsOneWidget);
    expect(find.text(mensaje409), findsOneWidget);
  });

  testWidgets('RegistrarMovimientoScreen registra una entrada y devuelve el movimiento', (
    tester,
  ) async {
    Map<String, dynamic>? payloadEnviado;

    final mockClient = MockClient((request) async {
      if (request.method == 'POST' && request.url.path.endsWith('/movimientos')) {
        payloadEnviado =
            jsonDecode(utf8.decode(request.bodyBytes)) as Map<String, dynamic>;
        return _jsonResponse({
          'id': 25,
          'productoId': 2,
          'productoSku': 'MON-024',
          'productoNombre': 'Monitor 24"',
          'tipo': 'ENTRADA',
          'origen': 'MANUAL',
          'cantidad': 4,
          'fecha': '2026-11-17T12:00:00',
          'motivo': 'Reposición manual',
          'stockResultante': 6,
        }, 201);
      }
      return _jsonResponse([]);
    });

    final service = InventarioService.conApi(ApiClient(client: mockClient));
    Movimiento? resultado;

    await tester.pumpWidget(
      _envolverConProviders(
        service,
        Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                resultado = await Navigator.of(context).push<Movimiento>(
                  MaterialPageRoute<Movimiento>(
                    builder: (_) => const RegistrarMovimientoScreen(
                      productosIniciales: [_productoMonitor],
                      productoInicialId: 2,
                    ),
                  ),
                );
              },
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Cantidad *'),
      '4',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Motivo (opcional)'),
      'Reposición manual',
    );

    final botonGuardar = find.byIcon(Icons.save_outlined);
    await tester.scrollUntilVisible(
      botonGuardar,
      200,
      scrollable: _scrollableFormulario(),
    );
    await tester.tap(botonGuardar);
    await tester.pumpAndSettle();

    expect(payloadEnviado?['productoId'], 2);
    expect(payloadEnviado?['tipo'], 'ENTRADA');
    expect(payloadEnviado?['origen'], 'MANUAL');
    expect(payloadEnviado?['cantidad'], 4);
    expect(resultado, isNotNull);
    expect(resultado!.stockResultante, 6);
  });
}