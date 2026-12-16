import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/movimiento.dart';
import '../models/producto.dart';
import '../providers/alertas_provider.dart';
import '../services/api_exception.dart';
import '../services/inventario_service.dart';

class RegistrarMovimientoScreen extends StatefulWidget {
  final List<Producto> productosIniciales;
  final int? productoInicialId;

  const RegistrarMovimientoScreen({
    super.key,
    this.productosIniciales = const [],
    this.productoInicialId,
  });

  @override
  State<RegistrarMovimientoScreen> createState() =>
      _RegistrarMovimientoScreenState();
}

class _RegistrarMovimientoScreenState extends State<RegistrarMovimientoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadCtrl = TextEditingController();
  final _motivoCtrl = TextEditingController();
  final _refExternaCtrl = TextEditingController();
  final _refLineaCtrl = TextEditingController();

  List<Producto> _productos = [];
  int? _productoId;
  TipoMovimiento _tipo = TipoMovimiento.entrada;
  OrigenMovimiento _origen = OrigenMovimiento.manual;

  bool _cargandoProductos = false;
  bool _enviando = false;
  String? _errorServidor;
  int? _errorStatusCode;

  @override
  void initState() {
    super.initState();
    _productos = List<Producto>.from(widget.productosIniciales);
    if (widget.productoInicialId != null &&
        _productos.any((p) => p.id == widget.productoInicialId)) {
      _productoId = widget.productoInicialId;
    } else if (_productos.isNotEmpty) {
      _productoId = _productos.first.id;
    }

    if (_productos.isEmpty) {
      _cargarProductos();
    }
  }

  @override
  void dispose() {
    _cantidadCtrl.dispose();
    _motivoCtrl.dispose();
    _refExternaCtrl.dispose();
    _refLineaCtrl.dispose();
    super.dispose();
  }

  Producto? get _productoActual {
    for (final p in _productos) {
      if (p.id == _productoId) return p;
    }
    return null;
  }

  Future<void> _cargarProductos() async {
    setState(() {
      _cargandoProductos = true;
      _errorServidor = null;
      _errorStatusCode = null;
    });
    try {
      final lista = await context.read<InventarioService>().obtenerProductos();
      if (!mounted) return;
      setState(() {
        _productos = lista;
        if (widget.productoInicialId != null &&
            lista.any((p) => p.id == widget.productoInicialId)) {
          _productoId = widget.productoInicialId;
        } else if (lista.isNotEmpty) {
          _productoId = lista.first.id;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorServidor = e.toString();
        _errorStatusCode = e is ApiException ? e.statusCode : null;
      });
    } finally {
      if (mounted) {
        setState(() => _cargandoProductos = false);
      }
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final productoId = _productoId;
    if (productoId == null) return;

    setState(() {
      _enviando = true;
      _errorServidor = null;
      _errorStatusCode = null;
    });

    final request = MovimientoRequest(
      productoId: productoId,
      tipo: _tipo,
      origen: _origen,
      cantidad: int.parse(_cantidadCtrl.text.trim()),
      motivo: _motivoCtrl.text,
      referenciaExterna: _refExternaCtrl.text,
      referenciaLinea: _refLineaCtrl.text,
    );

    try {
      final servicio = context.read<InventarioService>();
      final alertas = context.read<AlertasProvider>();
      final creado = await servicio.registrarMovimiento(request);
      alertas.cargar();
      if (!mounted) return;
      Navigator.of(context).pop(creado);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorServidor = e.message;
        _errorStatusCode = e.statusCode;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorServidor = e.toString();
        _errorStatusCode = null;
      });
    } finally {
      if (mounted) {
        setState(() => _enviando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final producto = _productoActual;

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar movimiento')),
      body: _cargandoProductos
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_errorServidor != null) ...[
                    _AvisoError(
                      mensaje: _errorServidor!,
                      esConflicto409: _errorStatusCode == 409,
                    ),
                    const SizedBox(height: 16),
                  ],
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Producto',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          FormField<int>(
                            initialValue: _productoId,
                            validator: (_) => _productoId == null
                                ? 'Selecciona un producto'
                                : null,
                            builder: (state) {
                              return InputDecorator(
                                decoration: InputDecoration(
                                  labelText: 'Producto',
                                  errorText: state.errorText,
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<int>(
                                    isExpanded: true,
                                    isDense: true,
                                    value: _productoId,
                                    hint: const Text('Elige un producto'),
                                    items: _productos.map((p) {
                                      final sufijoInactivo =
                                          p.activo ? '' : ' (Inactivo)';
                                      return DropdownMenuItem<int>(
                                        value: p.id,
                                        child: Text(
                                          '${p.sku} · ${p.nombre} (Stock: ${p.stockActual})$sufijoInactivo',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: _enviando
                                        ? null
                                        : (valor) {
                                            setState(() {
                                              _productoId = valor;
                                              _errorServidor = null;
                                              _errorStatusCode = null;
                                            });
                                            state.didChange(valor);
                                          },
                                  ),
                                ),
                              );
                            },
                          ),
                          if (producto != null) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                Chip(
                                  avatar: const Icon(
                                    Icons.inventory_2_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    'Stock actual: ${producto.stockActual}',
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    'Mínimo: ${producto.stockMinimo}',
                                  ),
                                ),
                                if (!producto.activo)
                                  Chip(
                                    label: const Text('Inactivo'),
                                    backgroundColor:
                                        theme.colorScheme.errorContainer,
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Datos del movimiento',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<TipoMovimiento>(
                              segments: const [
                                ButtonSegment(
                                  value: TipoMovimiento.entrada,
                                  label: Text('Entrada'),
                                  icon: Icon(Icons.arrow_downward),
                                ),
                                ButtonSegment(
                                  value: TipoMovimiento.salida,
                                  label: Text('Salida'),
                                  icon: Icon(Icons.arrow_upward),
                                ),
                                ButtonSegment(
                                  value: TipoMovimiento.ajuste,
                                  label: Text('Ajuste'),
                                  icon: Icon(Icons.tune),
                                ),
                              ],
                              selected: {_tipo},
                              onSelectionChanged: _enviando
                                  ? null
                                  : (seleccion) {
                                      setState(() {
                                        _tipo = seleccion.first;
                                        _errorServidor = null;
                                        _errorStatusCode = null;
                                      });
                                    },
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _tipo == TipoMovimiento.salida
                                ? 'La salida resta unidades del stock actual.'
                                : 'La ${_tipo.etiqueta.toLowerCase()} suma unidades al stock actual.',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<OrigenMovimiento>(
                              segments: const [
                                ButtonSegment(
                                  value: OrigenMovimiento.manual,
                                  label: Text('Manual'),
                                ),
                                ButtonSegment(
                                  value: OrigenMovimiento.compra,
                                  label: Text('Compra'),
                                ),
                                ButtonSegment(
                                  value: OrigenMovimiento.venta,
                                  label: Text('Venta'),
                                ),
                              ],
                              selected: {_origen},
                              onSelectionChanged: _enviando
                                  ? null
                                  : (seleccion) {
                                      setState(() => _origen = seleccion.first);
                                    },
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _cantidadCtrl,
                            enabled: !_enviando,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Cantidad *',
                              hintText: 'Ej. 5',
                            ),
                            validator: (valor) {
                              final texto = valor?.trim() ?? '';
                              final n = int.tryParse(texto);
                              if (n == null || n < 1) {
                                return 'Introduce una cantidad mayor que 0';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _motivoCtrl,
                            enabled: !_enviando,
                            maxLength: 255,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Motivo (opcional)',
                              hintText: 'Ej. Corrección tras recuento de almacén',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: ExpansionTile(
                      title: const Text('Referencias de documento (opcional)'),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        TextFormField(
                          controller: _refExternaCtrl,
                          enabled: !_enviando,
                          maxLength: 30,
                          decoration: const InputDecoration(
                            labelText: 'Referencia externa',
                            hintText: 'Ej. PV-2026-0007 o PC-2026-0003',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _refLineaCtrl,
                          enabled: !_enviando,
                          maxLength: 30,
                          decoration: const InputDecoration(
                            labelText: 'Referencia de línea',
                            hintText: 'Ej. PV-2026-0007-1',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _enviando || _productos.isEmpty ? null : _guardar,
                    icon: _enviando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      _enviando ? 'Guardando...' : 'Registrar movimiento',
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _AvisoError extends StatelessWidget {
  final String mensaje;
  final bool esConflicto409;

  const _AvisoError({
    required this.mensaje,
    required this.esConflicto409,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final titulo = esConflicto409
        ? 'Operación no permitida (409)'
        : 'No se pudo registrar el movimiento';

    return Card(
      color: colors.errorContainer,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.error),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              esConflicto409
                  ? Icons.warning_amber_rounded
                  : Icons.error_outline,
              color: colors.onErrorContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: colors.onErrorContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    mensaje,
                    style: TextStyle(color: colors.onErrorContainer),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}