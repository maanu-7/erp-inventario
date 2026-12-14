import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_app/main.dart';

void main() {
  testWidgets('Muestra el módulo de Inventario de Meseta', (tester) async {
    await tester.pumpWidget(const InventarioApp());

    expect(find.text('Meseta'), findsOneWidget);
    expect(find.text('Inventario'), findsOneWidget);
  });
}
