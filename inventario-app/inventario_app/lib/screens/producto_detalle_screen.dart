import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/producto.dart';
import '../models/proveedor_producto.dart';
import '../services/inventario_service.dart';
import '../widgets/estado_error.dart';

class ProductoDetalleScreen extends StatefulWidget {
  final Producto producto;

  const ProductoDetalleScreen({super.key, required this.producto});

  @override
  State<ProductoDetalleScreen> createState() => _ProductoDetalleScreenState();
}

class _ProductoDetalleScreenState extends State<ProductoDetalleScreen> {
  late Future<List<ProveedorProducto>> _proveedores;

  @override
  void initState() {
    super.initState();
    _proveedores = _cargarProveedores();
  }

  Future<List<ProveedorProducto>> _cargarProveedores() {
    return context.read<InventarioService>().obtenerProveedores(widget.producto.id);
  }

  void _recargar() {
    setState(() {
      _proveedores = _cargarProveedores();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.producto.nombre)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DatosProducto(producto: widget.producto),
          const SizedBox(height: 24),
          Text('Proveedores', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          FutureBuilder<List<ProveedorProducto>>(
            future: _proveedores,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return EstadoError(
                  mensaje: snapshot.error.toString(),
                  onReintentar: _recargar,
                );
              }

              final proveedores = snapshot.data ?? const <ProveedorProducto>[];
              if (proveedores.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('No hay proveedores para este producto.'),
                  ),
                );
              }

              return Column(
                children: [
                  for (final proveedor in proveedores)
                    _ProveedorCard(proveedor: proveedor),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DatosProducto extends StatelessWidget {
  final Producto producto;

  const _DatosProducto({required this.producto});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(producto.nombre, style: theme.textTheme.titleLarge),
                ),
                if (producto.bajoMinimo)
                  Chip(
                    label: const Text('Bajo mínimo'),
                    backgroundColor: theme.colorScheme.errorContainer,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text('SKU: ${producto.sku}'),
            Text('Categoría: ${producto.categoriaNombre}'),
            if (producto.descripcion != null) Text(producto.descripcion!),
            const Divider(height: 24),
            _fila('Stock actual', '${producto.stockActual}'),
            _fila('Stock mínimo', '${producto.stockMinimo}'),
            _fila('Precio de venta', '${producto.precioVenta.toStringAsFixed(2)} €'),
            _fila('IVA', '${producto.iva} %'),
            if (producto.ubicacion != null) _fila('Ubicación', producto.ubicacion!),
          ],
        ),
      ),
    );
  }

  Widget _fila(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(etiqueta)),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ProveedorCard extends StatelessWidget {
  final ProveedorProducto proveedor;

  const _ProveedorCard({required this.proveedor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.local_shipping_outlined)),
        title: Text(proveedor.proveedorNombre),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (proveedor.cif != null) Text('CIF: ${proveedor.cif}'),
            Text('Precio de compra: ${proveedor.precioCompra.toStringAsFixed(2)} €'),
            Text('Entrega: ${proveedor.plazoEntregaDias} días'),
            if (proveedor.referenciaProveedor != null)
              Text('Referencia: ${proveedor.referenciaProveedor}'),
          ],
        ),
        trailing: proveedor.preferente
            ? Chip(
                label: const Text('Preferente'),
                backgroundColor: theme.colorScheme.primaryContainer,
              )
            : null,
      ),
    );
  }
}
