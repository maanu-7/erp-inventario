import 'package:flutter/material.dart';

import 'screens/inventario_screen.dart';

void main() => runApp(const InventarioApp());

class InventarioApp extends StatelessWidget {
  const InventarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventario',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF00695C)),
      home: const InventarioScreen(),
    );
  }
}
