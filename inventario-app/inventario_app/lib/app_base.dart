import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/movimientos_provider.dart';
import 'providers/alertas_provider.dart';
import 'services/api_client.dart';
import 'services/catalogo_service.dart';
import 'services/inventario_service.dart';

class AppBase extends StatelessWidget {
  const AppBase({
    super.key,
    required this.home,
    this.url = ApiClient.defaultBaseUrl,
  });
  final Widget home;
  final String url;

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(seedColor: const Color(0xFF00695C));
    return MultiProvider(
      providers: [
        Provider<ApiClient>(
          create: (_) => ApiClient(baseUrl: url),
          dispose: (_, api) => api.close(),
        ),
        Provider<InventarioService>(
          create: (context) =>
              InventarioService.conApi(context.read<ApiClient>()),
        ),
        Provider<CatalogoService>(
          create: (context) => CatalogoService(context.read<ApiClient>()),
        ),
        ChangeNotifierProvider<AlertasProvider>(
          create: (context) =>
              AlertasProvider(context.read<InventarioService>())..cargar(),
        ),
        ChangeNotifierProvider<MovimientosProvider>(
          create: (context) =>
              MovimientosProvider(context.read<InventarioService>()),
        ),
      ],
      child: MaterialApp(
        title: 'Meseta · Inventario',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: colors,
          scaffoldBackgroundColor: const Color(0xFFF4F7F6),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Color(0xFF123B35),
            centerTitle: false,
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: Color(0xFFDCE6E2)),
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
        home: home,
      ),
    );
  }
}
