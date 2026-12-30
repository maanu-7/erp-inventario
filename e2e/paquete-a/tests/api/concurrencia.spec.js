// Dos personas de Compras dan de alta el mismo producto a la vez.
import { test, expect, datosProducto, unico } from '../../apoyo/datos.js';

const A_LA_VEZ = 6;

test('API-CON-01 altas simultáneas con el mismo SKU: una 201 y las demás 409', async ({ api }) => {
  const data = datosProducto();
  const respuestas = await Promise.all(
    Array.from({ length: A_LA_VEZ }, () => api.http.post('/api/productos', { data })),
  );
  const creados = await api.buscar(data.sku);
  creados.forEach((p) => api.retirarProducto(p.id));

  expect(creados).toHaveLength(1);
  expect(respuestas.map((r) => r.status()).sort()).toEqual([201, ...Array(A_LA_VEZ - 1).fill(409)]);
});

test('API-CON-02 altas simultáneas de la misma categoría: una 201 y las demás 409', async ({ api }) => {
  const nombre = unico('CAT');
  const respuestas = await Promise.all(
    Array.from({ length: A_LA_VEZ }, () => api.http.post('/api/categorias', { data: { nombre } })),
  );
  const lista = await (await api.http.get('/api/categorias')).json();
  const creadas = lista.filter((c) => c.nombre === nombre);
  creadas.forEach((c) => api.retirarCategoria(c.id));

  expect(creadas).toHaveLength(1);
  expect(respuestas.map((r) => r.status()).sort()).toEqual([201, ...Array(A_LA_VEZ - 1).fill(409)]);
});
