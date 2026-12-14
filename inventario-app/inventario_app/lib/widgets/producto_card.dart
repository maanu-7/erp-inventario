import 'package:flutter/material.dart';

import '../models/producto.dart';

class ProductoCard extends StatelessWidget {
  final Producto producto;
  final VoidCallback onTap;

  const ProductoCard({
    super.key,
    required this.producto,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(child: Icon(Icons.inventory_2_outlined)),
        title: Text(producto.nombre),
        subtitle: Text(
          '${producto.sku} · ${producto.categoriaNombre}\n'
          'Stock ${producto.stockActual} / mínimo ${producto.stockMinimo}',
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Chip(
              label: Text('Faltan ${producto.unidadesQueFaltan}'),
              visualDensity: VisualDensity.compact,
              backgroundColor: theme.colorScheme.errorContainer,
            ),
            const SizedBox(height: 4),
            Text('${producto.stockActual} uds.', style: theme.textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
