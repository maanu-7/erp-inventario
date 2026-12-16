import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movimiento.dart';
import '../providers/movimientos_provider.dart';
import '../widgets/estado_error.dart';
import 'registrar_movimiento_screen.dart';

class MovimientosScreen extends StatefulWidget {
  final int? productoInicialId;

  const MovimientosScreen({super.key, this.productoInicialId});

  @override
  State<MovimientosScreen> createState() => _MovimientosScreenState();
}

class _MovimientosScreenState extends State<MovimientosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MovimientosProvider>().cargarInicial(
        productoId: widget.productoInicialId,
      );
    });
  }

  Future<void> _abrirRegistro() async {
    final provider = context.read<MovimientosProvider>();
    final creado = await Navigator.of(context).push<Movimiento>(
      MaterialPageRoute<Movimiento>(
        builder: (_) => RegistrarMovimientoScreen(
          productosIniciales: provider.productos,
          productoInicialId: provider.productoFiltroId,
        ),
      ),
    );

    if (creado != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${creado.tipo.etiqueta} registrada (${creado.productoSku}) · '
            'Stock resultante: ${creado.stockResultante}',
          ),
        ),
      );
      await provider.refrescarTodo();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Movimientos de stock'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: () => context.read<MovimientosProvider>().refrescarTodo(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirRegistro,
        icon: const Icon(Icons.add),
        label: const Text('Registrar'),
      ),
      body: Consumer<MovimientosProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              _BarraFiltros(provider: provider),
              Expanded(child: _construirContenido(provider)),
            ],
          );
        },
      ),
    );
  }

  Widget _construirContenido(MovimientosProvider provider) {
    if (provider.cargando && provider.movimientos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.movimientos.isEmpty) {
      return EstadoError(
        mensaje: provider.error!,
        onReintentar: provider.refrescarTodo,
      );
    }

    return RefreshIndicator(
      onRefresh: provider.refrescarTodo,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
        children: [
          if (provider.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: MaterialBanner(
                content: Text(provider.error!),
                actions: [
                  TextButton(
                    onPressed: provider.refrescarTodo,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          if (provider.movimientos.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(Icons.history, size: 56),
                  SizedBox(height: 12),
                  Text(
                    'No hay movimientos registrados para el filtro seleccionado.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            for (final movimiento in provider.movimientos)
              _MovimientoCard(movimiento: movimiento),
        ],
      ),
    );
  }
}

class _BarraFiltros extends StatelessWidget {
  final MovimientosProvider provider;

  const _BarraFiltros({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Filtrar por producto',
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int?>(
                isExpanded: true,
                isDense: true,
                value: provider.productoFiltroId,
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Todos los productos'),
                  ),
                  for (final p in provider.productos)
                    DropdownMenuItem<int?>(
                      value: p.id,
                      child: Text(
                        '${p.sku} · ${p.nombre} (Stock: ${p.stockActual})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: provider.seleccionarProducto,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              ChoiceChip(
                label: const Text('Todos'),
                selected: provider.tipoFiltro == null,
                onSelected: (_) => provider.seleccionarTipo(null),
              ),
              for (final tipo in TipoMovimiento.values)
                ChoiceChip(
                  label: Text(tipo.etiqueta),
                  selected: provider.tipoFiltro == tipo,
                  onSelected: (_) => provider.seleccionarTipo(tipo),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MovimientoCard extends StatelessWidget {
  final Movimiento movimiento;

  const _MovimientoCard({required this.movimiento});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esSalida = movimiento.tipo == TipoMovimiento.salida;
    final signo = esSalida ? '-' : '+';

    final (IconData icono, Color fondo, Color textoColor) = switch (movimiento.tipo) {
      TipoMovimiento.entrada => (
        Icons.arrow_downward,
        const Color(0xFFE0F2F1),
        const Color(0xFF00695C),
      ),
      TipoMovimiento.salida => (
        Icons.arrow_upward,
        theme.colorScheme.errorContainer,
        theme.colorScheme.onErrorContainer,
      ),
      TipoMovimiento.ajuste => (
        Icons.tune,
        const Color(0xFFE3F2FD),
        const Color(0xFF1565C0),
      ),
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: fondo,
              foregroundColor: textoColor,
              child: Icon(icono),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${movimiento.productoSku} · ${movimiento.productoNombre}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '$signo${movimiento.cantidad}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: textoColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${movimiento.tipo.etiqueta} (${movimiento.origen.etiqueta}) · '
                    'Stock resultante: ${movimiento.stockResultante}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatearFecha(movimiento.fecha),
                    style: theme.textTheme.bodySmall,
                  ),
                  if (movimiento.motivo != null &&
                      movimiento.motivo!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      movimiento.motivo!,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (movimiento.referenciaExterna != null &&
                      movimiento.referenciaExterna!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      movimiento.referenciaLinea != null &&
                              movimiento.referenciaLinea!.isNotEmpty
                          ? 'Ref.: ${movimiento.referenciaExterna} (${movimiento.referenciaLinea})'
                          : 'Ref.: ${movimiento.referenciaExterna}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    String dos(int n) => n.toString().padLeft(2, '0');
    return '${dos(fecha.day)}/${dos(fecha.month)}/${fecha.year} '
        '${dos(fecha.hour)}:${dos(fecha.minute)}';
  }
}