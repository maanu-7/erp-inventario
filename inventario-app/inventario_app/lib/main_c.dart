import 'package:flutter/material.dart';

import 'app_base.dart';
import 'screens/alertas_stock_screen.dart';

/// Acceso directo al paquete C: flutter run -t lib/main_c.dart
void main() => runApp(const InventarioCApp());

class InventarioCApp extends StatelessWidget {
  const InventarioCApp({super.key});

  @override
  Widget build(BuildContext context) =>
      const AppBase(home: AlertasStockScreen());
}
