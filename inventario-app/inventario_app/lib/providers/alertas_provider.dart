import 'package:flutter/foundation.dart';

import '../models/producto.dart';
import '../services/inventario_service.dart';

class AlertasProvider extends ChangeNotifier {
  final InventarioService _service;

  AlertasProvider(this._service);

  List<Producto> _productos = [];
  bool _cargando = false;
  String? _error;

  List<Producto> get productos => _productos;
  bool get cargando => _cargando;
  String? get error => _error;
  bool get vacio => !_cargando && _error == null && _productos.isEmpty;

  Future<void> cargar() async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      _productos = await _service.obtenerBajoMinimo();
    } catch (e) {
      _error = e.toString();
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }
}
