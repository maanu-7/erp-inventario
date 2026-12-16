import 'package:flutter/foundation.dart';

import '../models/movimiento.dart';
import '../models/producto.dart';
import '../services/inventario_service.dart';

class MovimientosProvider extends ChangeNotifier {
  final InventarioService _service;
  bool _disposed = false;

  MovimientosProvider(this._service);

  List<Producto> _productos = [];
  List<Movimiento> _movimientos = [];
  int? _productoFiltroId;
  TipoMovimiento? _tipoFiltro;
  bool _cargando = false;
  String? _error;

  List<Producto> get productos => _productos;
  List<Movimiento> get movimientos => _movimientos;
  int? get productoFiltroId => _productoFiltroId;
  TipoMovimiento? get tipoFiltro => _tipoFiltro;
  bool get cargando => _cargando;
  String? get error => _error;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _notificar() {
    if (!_disposed) notifyListeners();
  }

  Future<void> cargarInicial({int? productoId}) async {
    if (productoId != null) {
      _productoFiltroId = productoId;
    }
    await refrescarTodo();
  }

  Future<void> refrescarTodo() async {
    _cargando = true;
    _error = null;
    _notificar();

    await Future.wait([
      _cargarProductos(),
      _cargarMovimientos(),
    ]);

    _cargando = false;
    _notificar();
  }

  Future<void> seleccionarProducto(int? productoId) async {
    if (_productoFiltroId == productoId) return;
    _productoFiltroId = productoId;
    await recargarHistorial();
  }

  Future<void> seleccionarTipo(TipoMovimiento? tipo) async {
    if (_tipoFiltro == tipo) return;
    _tipoFiltro = tipo;
    await recargarHistorial();
  }

  Future<void> recargarHistorial() async {
    _cargando = true;
    _error = null;
    _notificar();

    await _cargarMovimientos();

    _cargando = false;
    _notificar();
  }

  Future<void> _cargarProductos() async {
    try {
      _productos = await _service.obtenerProductos();
      if (_productoFiltroId != null &&
          !_productos.any((p) => p.id == _productoFiltroId)) {
        _productoFiltroId = null;
      }
    } catch (_) {
    }
  }

  Future<void> _cargarMovimientos() async {
    try {
      _movimientos = await _service.obtenerMovimientos(
        productoId: _productoFiltroId,
        tipo: _tipoFiltro,
      );
    } catch (e) {
      _error = e.toString();
    }
  }
}