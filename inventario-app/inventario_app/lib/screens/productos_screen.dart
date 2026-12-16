import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/producto.dart';
import '../providers/productos_provider.dart';
import '../services/catalogo_service.dart';
import '../widgets/estado_error.dart';
import 'producto_form_screen.dart';

/// Catálogo de productos: búsqueda, filtro por categoría, alta, modificación
/// y baja.
class ProductosScreen extends StatelessWidget {
  const ProductosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          ProductosProvider(context.read<CatalogoService>())..iniciar(),
      child: const _ProductosView(),
    );
  }
}

class _ProductosView extends StatefulWidget {
  const _ProductosView();

  @override
  State<_ProductosView> createState() => _ProductosViewState();
}

class _ProductosViewState extends State<_ProductosView> {
  final _buscador = TextEditingController();
  Timer? _espera;

  @override
  void dispose() {
    _espera?.cancel();
    _buscador.dispose();
    super.dispose();
  }

  /// Espera a que se deje de escribir para no hacer una petición por letra.
  void _alEscribir(String texto) {
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 400), () {
      context.read<ProductosProvider>().buscar(texto);
    });
  }

  Future<void> _abrirFormulario([Producto? producto]) async {
    final provider = context.read<ProductosProvider>();
    if (provider.categorias.isEmpty) {
      try {
        await provider.recargarCategorias();
      } catch (e) {
        _avisar('No se pudieron cargar las categorías: $e');
        return;
      }
    }
    if (!mounted) return;
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductoFormScreen(
          service: context.read<CatalogoService>(),
          categorias: provider.categorias,
          producto: producto,
        ),
      ),
    );
    if (guardado == true) await provider.cargar();
  }

  Future<void> _darDeBaja(Producto producto) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dar de baja'),
        content: Text(
          '¿Dar de baja «${producto.nombre}»? Dejará de aparecer en el '
          'catálogo, pero no se borra y se conserva su historial.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Dar de baja'),
          ),
        ],
      ),
    );
    if (confirmado != true || !mounted) return;
    try {
      await context.read<ProductosProvider>().darDeBaja(producto);
      _avisar('«${producto.nombre}» dado de baja.');
    } catch (e) {
      _avisar(e.toString());
    }
  }

  void _avisar(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductosProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: provider.cargar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo producto'),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              children: [
                _Filtros(buscador: _buscador, alEscribir: _alEscribir),
                if (provider.cargando) const LinearProgressIndicator(),
                // Si falla una búsqueda cuando ya había productos, se avisa de
                // que la lista que se ve es la anterior.
                if (provider.error != null && provider.productos.isNotEmpty)
                  MaterialBanner(
                    leading: const Icon(Icons.cloud_off),
                    content: Text(
                      'No se pudo actualizar la lista: ${provider.error} '
                      'Se muestran los resultados anteriores.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: provider.cargar,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                Expanded(child: _lista(provider)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _lista(ProductosProvider provider) {
    if (provider.error != null && provider.productos.isEmpty) {
      return EstadoError(
        mensaje: provider.error!,
        onReintentar: provider.cargar,
      );
    }
    if (provider.productos.isEmpty) {
      if (provider.cargando) return const SizedBox.shrink();
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            provider.hayFiltros
                ? 'No hay productos con esos filtros.'
                : 'Todavía no hay productos.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: provider.cargar,
      child: ListView.builder(
        // Deja sitio para que el botón flotante no tape el último producto.
        padding: const EdgeInsets.only(top: 4, bottom: 96),
        itemCount: provider.productos.length,
        itemBuilder: (context, i) {
          final producto = provider.productos[i];
          return _ProductoTile(
            producto: producto,
            onModificar: () => _abrirFormulario(producto),
            onDarDeBaja: () => _darDeBaja(producto),
          );
        },
      ),
    );
  }
}

class _Filtros extends StatelessWidget {
  const _Filtros({required this.buscador, required this.alEscribir});
  final TextEditingController buscador;
  final ValueChanged<String> alEscribir;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductosProvider>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: buscador,
            onChanged: alEscribir,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              hintText: 'Buscar por nombre o SKU',
              prefixIcon: Icon(Icons.search),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Todas'),
                  selected: provider.categoriaId == null,
                  onSelected: (_) => provider.filtrarPorCategoria(null),
                ),
                for (final categoria in provider.categorias) ...[
                  const SizedBox(width: 6),
                  ChoiceChip(
                    label: Text(categoria.nombre),
                    selected: provider.categoriaId == categoria.id,
                    onSelected: (_) =>
                        provider.filtrarPorCategoria(categoria.id),
                  ),
                ],
              ],
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text('Mostrar los dados de baja'),
            value: provider.verBajas,
            onChanged: provider.cambiarVerBajas,
          ),
        ],
      ),
    );
  }
}

class _ProductoTile extends StatelessWidget {
  const _ProductoTile({
    required this.producto,
    required this.onModificar,
    required this.onDarDeBaja,
  });
  final Producto producto;
  final VoidCallback onModificar;
  final VoidCallback onDarDeBaja;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final etiquetas = [
      if (!producto.activo)
        ('Dado de baja', theme.colorScheme.surfaceContainerHighest),
      if (producto.activo && producto.bajoMinimo)
        ('Bajo mínimo', theme.colorScheme.errorContainer),
    ];
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: producto.activo ? onModificar : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(producto.nombre, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${producto.sku} · ${producto.categoriaNombre}',
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      'Stock ${producto.stockActual} (mínimo '
                      '${producto.stockMinimo}) · '
                      '${producto.precioVenta.toStringAsFixed(2)} €',
                      style: theme.textTheme.bodySmall,
                    ),
                    if (etiquetas.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final (texto, color) in etiquetas)
                            Chip(
                              label: Text(texto),
                              backgroundColor: color,
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (producto.activo)
                PopupMenuButton<String>(
                  tooltip: 'Opciones',
                  onSelected: (opcion) =>
                      opcion == 'modificar' ? onModificar() : onDarDeBaja(),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'modificar', child: Text('Modificar')),
                    PopupMenuItem(value: 'baja', child: Text('Dar de baja')),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
