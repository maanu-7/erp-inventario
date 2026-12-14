import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/valoracion.dart';
import '../services/inventario_service.dart';

class ValoracionCard extends StatefulWidget {
  const ValoracionCard({super.key});

  @override
  State<ValoracionCard> createState() => _ValoracionCardState();
}

class _ValoracionCardState extends State<ValoracionCard> {
  late Future<Valoracion> _valoracion;

  @override
  void initState() {
    super.initState();
    _valoracion = _cargar();
  }

  Future<Valoracion> _cargar() {
    return context.read<InventarioService>().obtenerValoracion();
  }

  void _recargar() {
    setState(() {
      _valoracion = _cargar();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<Valoracion>(
          future: _valoracion,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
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

            if (snapshot.hasError) {
              return Row(
                children: [
                  Icon(Icons.error_outline, color: theme.colorScheme.error),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('No se pudo cargar la valoración.'),
                  ),
                  IconButton(
                    tooltip: 'Reintentar',
                    onPressed: _recargar,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              );
            }

            final valoracion = snapshot.data!;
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
                        '${valoracion.unidadesTotales} unidades · '
                        '${valoracion.porCategoria.length} categorías',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  '${valoracion.valorTotal.toStringAsFixed(2)} €',
                  style: theme.textTheme.titleMedium,
                ),
                IconButton(
                  tooltip: 'Actualizar valoración',
                  onPressed: _recargar,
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
