import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/alertas_provider.dart';

class ValoracionCard extends StatelessWidget {
  const ValoracionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Consumer<AlertasProvider>(
          builder: (context, provider, _) {
            if (provider.cargando && provider.valoracion == null) {
              return const Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text('Calculando valoración...'),
                ],
              );
            }

            if (provider.errorValoracion != null &&
                provider.valoracion == null) {
              return Row(
                children: [
                  Icon(Icons.error_outline, color: theme.colorScheme.error),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('No se pudo cargar la valoración.'),
                  ),
                  IconButton(
                    tooltip: 'Reintentar',
                    onPressed: provider.cargando ? null : provider.cargar,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              );
            }

            final valoracion = provider.valoracion;
            if (valoracion == null) {
              return const SizedBox.shrink();
            }

            return Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.assessment_outlined,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Valor del stock',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        '${valoracion.valorTotal.toStringAsFixed(2)} €',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${valoracion.unidadesTotales} unidades · '
                        '${valoracion.porCategoria.length} categorías',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Actualizar valoración',
                  onPressed: provider.cargando ? null : provider.cargar,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
