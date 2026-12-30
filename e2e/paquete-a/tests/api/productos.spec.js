// CRUD de productos con sus errores (plan.md, apartado 3.2).
import {
  test, expect, SEMILLA, ID_INEXISTENTE, datosProducto, esperarError,
} from '../../apoyo/datos.js';

const RUTA = '/api/productos';
const NO_EXISTE = `Producto no encontrado con ID: ${ID_INEXISTENTE}`;

test('API-PRO-01 crear un producto → 201, activo y con stock 0', async ({ api }) => {
  const producto = await api.crearProducto({ stockMinimo: 5 });
  expect(producto).toMatchObject({
    stockActual: 0, stockMinimo: 5, activo: true, bajoMinimo: true, iva: 21,
  });
  expect(producto.id).toBeGreaterThan(0);
});

test('API-PRO-02 SKU repetido con otras mayúsculas → 409', async ({ api }) => {
  const sku = SEMILLA.producto.sku.toLowerCase();
  await esperarError(
    await api.http.post(RUTA, { data: datosProducto({ sku }) }),
    409,
    `Ya existe un producto con el SKU ${sku}`,
  );
});

test('API-PRO-03 categoría que no existe → 404', async ({ api }) => {
  await esperarError(
    await api.http.post(RUTA, { data: datosProducto({ categoriaId: ID_INEXISTENTE }) }),
    404,
    `Categoría no encontrada con ID: ${ID_INEXISTENTE}`,
  );
});

test('API-PRO-04 sin categoría → 400', async ({ api }) => {
  await esperarError(
    await api.http.post(RUTA, { data: datosProducto({ categoriaId: null }) }),
    400,
    /categoriaId/,
  );
});

test('API-PRO-05 IVA 7 → 400', async ({ api }) => {
  await esperarError(await api.http.post(RUTA, { data: datosProducto({ iva: 7 }) }), 400, /iva/);
});

test('API-PRO-06 consultar un producto por id', async ({ api }) => {
  const r = await api.http.get(`${RUTA}/${SEMILLA.producto.id}`);
  expect(r.status()).toBe(200);
  expect(await r.json()).toMatchObject(SEMILLA.producto);
});

test('API-PRO-07 consultar un producto que no existe → 404', async ({ api }) => {
  await esperarError(await api.http.get(`${RUTA}/${ID_INEXISTENTE}`), 404, NO_EXISTE);
});

test('API-PRO-08 consultar por SKU sin distinguir mayúsculas', async ({ api }) => {
  const r = await api.http.get(`${RUTA}/sku/${SEMILLA.producto.sku.toLowerCase()}`);
  expect(r.status()).toBe(200);
  expect(await r.json()).toMatchObject(SEMILLA.producto);
});

test('API-PRO-09 buscar «monitor» solo devuelve productos que lo contienen', async ({ api }) => {
  const lista = await api.buscar('monitor');
  expect(lista.map((p) => p.sku)).toContain(SEMILLA.producto.sku);
  for (const p of lista) expect(`${p.nombre} ${p.sku}`.toLowerCase()).toContain('monitor');
});

test('API-PRO-10 modificar el precio → 200 y el stock no cambia', async ({ api }) => {
  const antes = await api.crearProducto();
  const data = datosProducto({ sku: antes.sku, nombre: antes.nombre, precioVenta: 33.3 });
  const r = await api.http.put(`${RUTA}/${antes.id}`, { data: { ...data, stockActual: 500 } });
  expect(r.status()).toBe(200);
  const despues = await (await api.http.get(`${RUTA}/${antes.id}`)).json();
  expect(despues).toMatchObject({ precioVenta: 33.3, stockActual: antes.stockActual });
});

test('API-PRO-11 ponerle el SKU de otro producto → 409', async ({ api }) => {
  const { id } = await api.crearProducto();
  const { sku } = SEMILLA.producto;
  await esperarError(
    await api.http.put(`${RUTA}/${id}`, { data: datosProducto({ sku }) }),
    409,
    `Ya existe un producto con el SKU ${sku}`,
  );
});

test('API-PRO-12 modificar un producto que no existe → 404', async ({ api }) => {
  await esperarError(
    await api.http.put(`${RUTA}/${ID_INEXISTENTE}`, { data: datosProducto() }), 404, NO_EXISTE,
  );
});

test('API-PRO-13 dar de baja → 204 y el producto se conserva inactivo', async ({ api }) => {
  const { id, sku } = await api.crearProducto();
  expect((await api.http.delete(`${RUTA}/${id}`)).status()).toBe(204);
  const r = await api.http.get(`${RUTA}/${id}`);
  expect(r.status()).toBe(200);
  expect(await r.json()).toMatchObject({ id, sku, activo: false });
});

test('API-PRO-14 dar de baja un producto que no existe → 404', async ({ api }) => {
  await esperarError(await api.http.delete(`${RUTA}/${ID_INEXISTENTE}`), 404, NO_EXISTE);
});
