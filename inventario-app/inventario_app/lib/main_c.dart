import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/alertas_provider.dart';
import 'screens/alertas_stock_screen.dart';
import 'services/inventario_service.dart';

/// Entrada de desarrollo del paquete C.
///
/// Permite probar las pantallas de bajo mínimo y valoración sin esperar a la
/// navegación común del paquete D:
///
/// ```bash
/// flutter run -t lib/main_c.dart
/// ```
void main() {
  runApp(const InventarioCApp());
}

class InventarioCApp extends StatelessWidget {
  const InventarioCApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<InventarioService>(create: (_) => InventarioService()),
        ChangeNotifierProvider<AlertasProvider>(
          create: (context) =>
              AlertasProvider(context.read<InventarioService>())..cargar(),
        ),
      ],
      child: MaterialApp(
        title: 'Inventario Meseta · Paquete C',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF00695C),
          useMaterial3: true,
        ),
        home: const AlertasStockScreen(),
      ),
    );
  }
}
