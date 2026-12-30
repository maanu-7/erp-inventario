// Valores límite del precio en la API (plan.md, apartado 2.2).
import { test, expect, datosProducto, esperarError } from '../../apoyo/datos.js';

test('API-PRE-01 el precio mínimo, 0.01, se acepta', async ({ api }) => {
  const producto = await api.crearProducto({ precioVenta: 0.01 });
  expect(producto.precioVenta).toBe(0.01);
});

const noValidos = [
  ['API-PRE-02 precio de venta 0', { precioVenta: 0 }, /precioVenta/],
  ['API-PRE-03 precio de venta con 3 decimales', { precioVenta: 1.999 }, /precioVenta/],
  ['API-PRE-04 precio de coste con 9 cifras enteras', { precioCoste: 100000000 }, /precioCoste/],
];
for (const [nombre, cambios, mensaje] of noValidos) {
  test(`${nombre} → 400 y no se crea`, async ({ api }) => {
    const data = datosProducto(cambios);
    await esperarError(await api.http.post('/api/productos', { data }), 400, mensaje);
    expect(await api.buscar(data.sku)).toEqual([]);
  });
}
