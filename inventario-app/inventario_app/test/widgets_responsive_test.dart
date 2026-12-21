import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:inventario_app/providers/alertas_provider.dart';
import 'package:inventario_app/widgets/producto_card.dart';
import 'package:inventario_app/widgets/valoracion_card.dart';

import 'support/fake_inventario_service.dart';

void main() {
  Future<void> pantallaDeMovil(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('la tarjeta de producto cabe en 360 px', (tester) async {
    await pantallaDeMovil(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              ProductoCard(
                producto: productoDePrueba(),
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Faltan 4'), findsOneWidget);
  });

  testWidgets('la tarjeta de valoración cabe en 360 px', (tester) async {
    await pantallaDeMovil(tester);
    final provider = AlertasProvider(
      FakeInventarioService(
        productos: [productoDePrueba()],
        valoracion: valoracionDePrueba(),
      ),
    );
    await provider.cargar();

    await tester.pumpWidget(
      ChangeNotifierProvider<AlertasProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: ListView(children: const [ValoracionCard()]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('8850.00 €'), findsOneWidget);
  });
}
