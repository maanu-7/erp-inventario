import 'package:inventario_app/models/producto.dart';
import 'package:inventario_app/models/valoracion.dart';
import 'package:inventario_app/services/inventario_service.dart';

/// Servicio falso para los tests: no hace peticiones HTTP.
class FakeInventarioService extends InventarioService {
  FakeInventarioService({
    this.productos = const [],
    this.valoracion,
    this.error,
    this.errorValoracion,
  });

  final List<Producto> productos;
  final Valoracion? valoracion;
  final Object? error;
  final Object? errorValoracion;

  int productosLlamadas = 0;
  int valoracionLlamadas = 0;

  @override
  Future<List<Producto>> obtenerBajoMinimo() async {
    productosLlamadas++;
    if (error != null) {
      throw error!;
    }
    return productos;
  }

  @override
  Future<Valoracion> obtenerValoracion() async {
    valoracionLlamadas++;
    if (errorValoracion != null) {
      throw errorValoracion!;
    }
    return valoracion ??
        Valoracion(
          generadoEn: DateTime(2026, 12, 14),
          valorTotal: 0,
          unidadesTotales: 0,
          porCategoria: const [],
        );
  }
}

Producto productoDePrueba({
  int id = 2,
  String sku = 'MON-024',
  String nombre = 'Monitor 24"',
  String categoriaNombre = 'Periféricos',
  int stockActual = 1,
  int stockMinimo = 5,
}) {
  return Producto(
    id: id,
    sku: sku,
    nombre: nombre,
    descripcion: 'Monitor 24 pulgadas Full HD',
    categoriaId: 2,
    categoriaNombre: categoriaNombre,
    precioCoste: 95,
    precioVenta: 149.9,
    iva: 21,
    stockActual: stockActual,
    stockMinimo: stockMinimo,
    ubicacion: 'A-03',
    activo: true,
    bajoMinimo: stockActual < stockMinimo,
  );
}

Valoracion valoracionDePrueba() {
  return Valoracion(
    generadoEn: DateTime(2026, 12, 14, 10),
    valorTotal: 8850,
    unidadesTotales: 301,
    porCategoria: const [],
  );
}
