import 'package:flutter/foundation.dart';

import '../models/producto.dart';
import '../models/valoracion.dart';
import '../services/inventario_service.dart';

class AlertasProvider extends ChangeNotifier {
  final InventarioService _service;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  AlertasProvider(this._service);

  List<Producto> _productos = [];
  Valoracion? _valoracion;
  bool _cargando = false;
  String? _error;
  String? _errorValoracion;

  List<Producto> get productos => _productos;
  Valoracion? get valoracion => _valoracion;
  bool get cargando => _cargando;
  String? get error => _error;
  String? get errorValoracion => _errorValoracion;
  bool get vacio => !_cargando && _error == null && _productos.isEmpty;

  Future<void> cargar() async {
    _cargando = true;
    _error = null;
    _errorValoracion = null;
    notifyListeners();

    await Future.wait([
      _cargarProductos(),
      _cargarValoracion(),
    ]);

    if (_disposed) return;
    _cargando = false;
    notifyListeners();
  }

  Future<void> _cargarProductos() async {
    try {
      _productos = await _service.obtenerBajoMinimo();
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<void> _cargarValoracion() async {
    try {
      _valoracion = await _service.obtenerValoracion();
    } catch (e) {
      _errorValoracion = e.toString();
    }
  }
}
