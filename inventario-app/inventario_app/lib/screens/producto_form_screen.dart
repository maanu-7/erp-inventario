import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/producto.dart';
import '../models/producto_datos.dart';
import '../services/catalogo_service.dart';

/// Formulario para crear un producto o, si se pasa [producto], modificarlo.
///
/// Las validaciones son las mismas que hace la API, para avisar antes de
/// enviar. Devuelve `true` al cerrarse si se ha guardado.
class ProductoFormScreen extends StatefulWidget {
  const ProductoFormScreen({
    super.key,
    required this.service,
    required this.categorias,
    this.producto,
  });

  final CatalogoService service;
  final List<Categoria> categorias;
  final Producto? producto;

  @override
  State<ProductoFormScreen> createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  static const ivasValidos = [21, 10, 4];

  final _form = GlobalKey<FormState>();
  late final Producto? _p = widget.producto;
  late final _sku = TextEditingController(text: _p?.sku);
  late final _nombre = TextEditingController(text: _p?.nombre);
  late final _descripcion = TextEditingController(text: _p?.descripcion);
  late final _precioCoste = TextEditingController(
    text: _precio(_p?.precioCoste),
  );
  late final _precioVenta = TextEditingController(
    text: _precio(_p?.precioVenta),
  );
  late final _stockMinimo = TextEditingController(
    text: _p == null ? '0' : '${_p.stockMinimo}',
  );
  late final _ubicacion = TextEditingController(text: _p?.ubicacion);
  late int? _categoriaId = _p?.categoriaId;
  late int _iva = _p?.iva ?? 21;
  bool _guardando = false;

  bool get _esNuevo => _p == null;

  static String _precio(double? valor) =>
      valor == null ? '' : valor.toStringAsFixed(2);

  @override
  void dispose() {
    for (final c in [
      _sku,
      _nombre,
      _descripcion,
      _precioCoste,
      _precioVenta,
      _stockMinimo,
      _ubicacion,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ---------- Validaciones (las mismas reglas que la API) ----------

  static String? _obligatorio(String? valor, int maximo) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Campo obligatorio.';
    if (texto.length > maximo) return 'Máximo $maximo caracteres.';
    return null;
  }

  static String? _opcional(String? valor, int maximo) {
    final texto = valor?.trim() ?? '';
    return texto.length > maximo ? 'Máximo $maximo caracteres.' : null;
  }

  /// Precio positivo con 2 decimales como máximo. Acepta coma o punto.
  static String? _validarPrecio(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Campo obligatorio.';
    if (!RegExp(r'^\d{1,8}([.,]\d{1,2})?$').hasMatch(texto)) {
      return 'Número con 2 decimales como máximo, por ejemplo 149,90.';
    }
    if (_leerPrecio(texto) <= 0) return 'Debe ser mayor que 0.';
    return null;
  }

  static double _leerPrecio(String texto) =>
      double.parse(texto.trim().replaceAll(',', '.'));

  static String? _validarStockMinimo(String? valor) {
    final numero = int.tryParse(valor?.trim() ?? '');
    if (numero == null || numero < 0) return 'Número entero de 0 en adelante.';
    return null;
  }

  static String? _textoOpcional(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  // ---------- Guardar ----------

  Future<void> _guardar() async {
    if (_guardando || !_form.currentState!.validate()) return;
    setState(() => _guardando = true);

    final datos = ProductoDatos(
      sku: _sku.text.trim(),
      nombre: _nombre.text.trim(),
      descripcion: _textoOpcional(_descripcion),
      categoriaId: _categoriaId!,
      precioCoste: _leerPrecio(_precioCoste.text),
      precioVenta: _leerPrecio(_precioVenta.text),
      iva: _iva,
      stockMinimo: int.parse(_stockMinimo.text.trim()),
      ubicacion: _textoOpcional(_ubicacion),
    );

    try {
      if (_esNuevo) {
        await widget.service.crearProducto(datos);
      } else {
        await widget.service.modificarProducto(_p!.id, datos);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      // Por ejemplo, el 409 de un SKU repetido: se muestra el mensaje de la API.
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    const separacion = SizedBox(height: 14);
    return Scaffold(
      appBar: AppBar(
        title: Text(_esNuevo ? 'Nuevo producto' : 'Modificar producto'),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Form(
              key: _form,
              // SingleChildScrollView y no ListView: ListView solo construye los
              // campos visibles, y el formulario no validaría los demás.
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _sku,
                      enabled: !_guardando,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(labelText: 'SKU *'),
                      validator: (v) => _obligatorio(v, 30),
                    ),
                    separacion,
                    TextFormField(
                      controller: _nombre,
                      enabled: !_guardando,
                      decoration: const InputDecoration(labelText: 'Nombre *'),
                      validator: (v) => _obligatorio(v, 120),
                    ),
                    separacion,
                    TextFormField(
                      controller: _descripcion,
                      enabled: !_guardando,
                      maxLines: 3,
                      minLines: 1,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                      ),
                      validator: (v) => _opcional(v, 500),
                    ),
                    separacion,
                    DropdownButtonFormField<int>(
                      initialValue: _categoriaId,
                      decoration: const InputDecoration(
                        labelText: 'Categoría *',
                      ),
                      items: [
                        for (final c in widget.categorias)
                          DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                      ],
                      onChanged: _guardando
                          ? null
                          : (v) => setState(() => _categoriaId = v),
                      validator: (v) =>
                          v == null ? 'Elige una categoría.' : null,
                    ),
                    separacion,
                    _dosCampos(
                      TextFormField(
                        controller: _precioCoste,
                        enabled: !_guardando,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Precio de coste (€) *',
                        ),
                        validator: _validarPrecio,
                      ),
                      TextFormField(
                        controller: _precioVenta,
                        enabled: !_guardando,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Precio de venta (€) *',
                        ),
                        validator: _validarPrecio,
                      ),
                    ),
                    separacion,
                    _dosCampos(
                      DropdownButtonFormField<int>(
                        initialValue: _iva,
                        decoration: const InputDecoration(labelText: 'IVA *'),
                        items: [
                          for (final iva in ivasValidos)
                            DropdownMenuItem(value: iva, child: Text('$iva %')),
                        ],
                        onChanged: _guardando
                            ? null
                            : (v) => setState(() => _iva = v ?? _iva),
                      ),
                      TextFormField(
                        controller: _stockMinimo,
                        enabled: !_guardando,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Stock mínimo *',
                        ),
                        validator: _validarStockMinimo,
                      ),
                    ),
                    separacion,
                    TextFormField(
                      controller: _ubicacion,
                      enabled: !_guardando,
                      decoration: const InputDecoration(
                        labelText: 'Ubicación',
                        hintText: 'Por ejemplo, A-03',
                      ),
                      validator: (v) => _opcional(v, 30),
                    ),
                    separacion,
                    Text(
                      _esNuevo
                          ? 'El producto empieza con stock 0. El stock cambia '
                                'con las entradas y salidas de Movimientos.'
                          : 'Stock actual: ${_p!.stockActual}. Solo cambia con '
                                'las entradas y salidas de Movimientos.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _guardando ? null : _guardar,
                      icon: _guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: Text(
                        _esNuevo ? 'Crear producto' : 'Guardar cambios',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Dos campos en la misma fila si hay sitio; si no, uno debajo del otro.
  Widget _dosCampos(Widget a, Widget b) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 420) {
          return Column(children: [a, const SizedBox(height: 14), b]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: a),
            const SizedBox(width: 12),
            Expanded(child: b),
          ],
        );
      },
    );
  }
}
