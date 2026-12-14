import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/alertas_provider.dart';
import '../widgets/estado_error.dart';
import '../widgets/producto_card.dart';
import '../widgets/valoracion_card.dart';
import 'producto_detalle_screen.dart';

class AlertasStockScreen extends StatelessWidget {
  const AlertasStockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas de stock'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: () => context.read<AlertasProvider>().cargar(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Consumer<AlertasProvider>(
        builder: (context, provider, _) {
          if (provider.cargando && provider.productos.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.productos.isEmpty) {
            return EstadoError(
              mensaje: provider.error!,
              onReintentar: () => provider.cargar(),
            );
          }

          final hayError = provider.error != null;
          return RefreshIndicator(
            onRefresh: provider.cargar,
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                const ValoracionCard(),
                if (hayError)
                  MaterialBanner(
                    content: Text(provider.error!),
                    actions: [
                      TextButton(
                        onPressed: () => provider.cargar(),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                if (provider.productos.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(Icons.check_circle_outline, size: 56),
                        SizedBox(height: 12),
                        Text(
                          'No hay productos bajo mínimo.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else
                  for (final producto in provider.productos)
                    ProductoCard(
                      producto: producto,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ProductoDetalleScreen(producto: producto),
                          ),
                        );
                      },
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}
