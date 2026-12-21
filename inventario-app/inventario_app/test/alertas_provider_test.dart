import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_app/providers/alertas_provider.dart';

import 'support/fake_inventario_service.dart';

void main() {
  test('cargar trae los productos y la valoración', () async {
    final servicio = FakeInventarioService(
      productos: [productoDePrueba()],
      valoracion: valoracionDePrueba(),
    );
    final provider = AlertasProvider(servicio);

    await provider.cargar();

    expect(provider.productos, hasLength(1));
    expect(provider.valoracion?.valorTotal, 8850);
    expect(provider.error, isNull);
    expect(provider.errorValoracion, isNull);
    expect(servicio.productosLlamadas, 1);
    expect(servicio.valoracionLlamadas, 1);
  });

  test('un refresco vuelve a pedir productos y valoración', () async {
    final servicio = FakeInventarioService(
      productos: [productoDePrueba()],
      valoracion: valoracionDePrueba(),
    );
    final provider = AlertasProvider(servicio);

    await provider.cargar();
    await provider.cargar();

    expect(servicio.productosLlamadas, 2);
    expect(servicio.valoracionLlamadas, 2);
  });

  test('si falla la valoración, los productos siguen visibles', () async {
    final servicio = FakeInventarioService(
      productos: [productoDePrueba()],
      errorValoracion: Exception('Valoración caída'),
    );
    final provider = AlertasProvider(servicio);

    await provider.cargar();

    expect(provider.productos, hasLength(1));
    expect(provider.valoracion, isNull);
    expect(provider.errorValoracion, isNotNull);
  });
}
