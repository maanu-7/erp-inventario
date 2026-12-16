import 'package:flutter/foundation.dart';

import '../models/categoria.dart';
import '../models/producto.dart';
import '../services/catalogo_service.dart';

/// Estado de la pantalla de productos: la lista, las categorías y los filtros.
class ProductosProvider extends ChangeNotifier {
  final CatalogoService _service;

  ProductosProvider(this._service);

  List<Producto> _productos = [];
  List<Categoria> _categorias = [];
  String _texto = '';
  int? _categoriaId;
  bool _verBajas = false;
  bool _cargando = false;
  String? _error;
  bool _disposed = false;

  /// Número de la última búsqueda. Si llega tarde la respuesta de una
  /// búsqueda anterior, se descarta para no pisar la lista actual.
  int _ultimaPeticion = 0;

  List<Producto> get productos => _productos;
  List<Categoria> get categorias => _categorias;
  String get texto => _texto;
  int? get categoriaId => _categoriaId;
  bool get verBajas => _verBajas;
  bool get cargando => _cargando;
  String? get error => _error;
  bool get hayFiltros => _texto.isNotEmpty || _categoriaId != null;

  /// Carga las categorías (para el filtro y el formulario) y los productos.
  Future<void> iniciar() async {
    try {
      _categorias = await _service.listarCategorias();
    } catch (_) {
      // Si fallan, la lista de productos mostrará el error al cargar.
    }
    await cargar();
  }

  Future<void> cargar() async {
    final peticion = ++_ultimaPeticion;
    _cargando = true;
    _error = null;
    _avisar();

    try {
      final productos = await _service.listarProductos(
        texto: _texto,
        categoriaId: _categoriaId,
        activo: _verBajas ? null : true,
      );
      if (peticion != _ultimaPeticion) return;
      _productos = productos;
    } catch (e) {
      if (peticion != _ultimaPeticion) return;
      _error = e.toString();
    }
    _cargando = false;
    _avisar();
  }

  Future<void> buscar(String texto) {
    _texto = texto.trim();
    return cargar();
  }

  Future<void> filtrarPorCategoria(int? categoriaId) {
    _categoriaId = categoriaId;
    return cargar();
  }

  Future<void> cambiarVerBajas(bool valor) {
    _verBajas = valor;
    return cargar();
  }

  /// Vuelve a pedir las categorías, por ejemplo antes de abrir el formulario
  /// si la primera vez fallaron.
  Future<void> recargarCategorias() async {
    _categorias = await _service.listarCategorias();
    _avisar();
  }

  Future<void> darDeBaja(Producto producto) async {
    await _service.darDeBaja(producto.id);
    await cargar();
  }

  void _avisar() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
