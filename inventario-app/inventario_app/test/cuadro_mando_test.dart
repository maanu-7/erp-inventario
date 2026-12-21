import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inventario_app/models/estadisticas.dart';
import 'package:inventario_app/screens/inventario_screen.dart';
import 'package:inventario_app/services/api_client.dart';
import 'package:provider/provider.dart';

Map<String, dynamic> respuesta({bool serie = false}) => {
  'modulo': 'inventario',
  'generadoEn': '2026-12-15T17:50:26',
  'kpis': [
    {'clave': 'valorStock', 'valor': 8850.0},
    {'clave': 'productosBajoMinimo', 'valor': 0},
    {'clave': 'numProductos', 'valor': 6},
  ],
  'series': [
    if (serie)
      {
        'nombre': 'movimientosPorDia',
        'puntos': [
          for (var i = 1; i <= 30; i++)
            {'etiqueta': '2026-11-${i.toString().padLeft(2, '0')}', 'valor': i},
        ],
      },
  ],
};

void main() {
  test('Un indicador ausente no se presenta como cero', () {
    expect(
      () => Estadisticas.fromJson({...respuesta(), 'kpis': []}),
      throwsFormatException,
    );
  });
  for (final ancho in [320.0, 1280.0]) {
    testWidgets('Cuadro de mando en ${ancho}px, reintento y actualización', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(ancho, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      int llamadas = 0;
      final api = ApiClient(
        client: MockClient((req) async {
          expect(req.url.path, '/api/estadisticas');
          llamadas++;
          if (llamadas == 1) return http.Response('{}', 404);
          return http.Response(
            jsonEncode(respuesta(serie: llamadas == 3)),
            200,
          );
        }),
      );
      addTearDown(api.close);
      await tester.pumpWidget(
        Provider.value(
          value: api,
          child: MaterialApp(
            home: InventarioScreen(
              url: ApiClient.defaultBaseUrl,
              onSave: (_) async {},
            ),
          ),
        ),
      );
      await tester.ensureVisible(find.text('Cuadro de mando'));
      await tester.tap(find.text('Cuadro de mando'));
      await tester.pumpAndSettle();
      expect(find.textContaining('aún no ofrece'), findsOneWidget);
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('6'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.textContaining('8.850,00'), findsOneWidget);
      expect(find.textContaining('Todavía no hay'), findsOneWidget);
      await tester.tap(find.byTooltip('Actualizar'));
      await tester.pumpAndSettle();
      expect(find.byType(BarChart), findsOneWidget);
      expect(find.text('Total de movimientos: 465'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
