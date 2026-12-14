import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_app/main.dart';
import 'package:inventario_app/screens/ajustes_screen.dart';
import 'package:inventario_app/screens/alertas_stock_screen.dart';
import 'package:inventario_app/screens/inventario_screen.dart';

void main() {
  for (final size in [const Size(360, 740), const Size(1280, 800)]) {
    testWidgets('Navegación en ${size.width} px', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const InventarioApp());
      expect(find.text('Productos'), findsOneWidget);
      expect(find.text('Movimientos'), findsOneWidget);
      final ajustes = tester.getCenter(find.text('Ajustes'));
      final alertas = tester.getCenter(find.text('Alertas'));
      expect(ajustes.dy == alertas.dy, size.width > 700);
      await tester.tap(find.text('Ajustes'));
      await tester.pumpAndSettle();
      expect(find.byType(AjustesScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Alertas'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertasStockScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(InventarioScreen), findsOneWidget);
    });
  }

  testWidgets('Ajustes valida la URL antes de guardarla', (tester) async {
    String? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: InventarioScreen(
          url: 'http://localhost:8082/api',
          onSave: (url) async {
            saved = url;
          },
        ),
      ),
    );
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'sin-protocolo');
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(saved, isNull);
    expect(find.text('La URL de la API no es válida.'), findsOneWidget);
    await tester.tap(find.text('Emulador Android'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(saved, 'http://10.0.2.2:8082/api');
    expect(find.text('Inventario'), findsOneWidget);
  });
}
