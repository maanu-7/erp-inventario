// CRUD de categorías con sus errores (plan.md, apartado 3.1).
import {
  test, expect, SEMILLA, ID_INEXISTENTE, unico, esperarError,
} from '../../apoyo/datos.js';

const RUTA = '/api/categorias';

test('API-CAT-01 listar devuelve las categorías semilla con su número de productos', async ({ api }) => {
  const r = await api.http.get(RUTA);
  expect(r.status()).toBe(200);
  const lista = await r.json();
  for (const nombre of ['Informática', 'Periféricos', 'Papelería']) {
    const categoria = lista.find((c) => c.nombre === nombre);
    expect(categoria, nombre).toBeDefined();
    expect(categoria.numProductos).toBeGreaterThan(0);
  }
});

test('API-CAT-02 crear una categoría → 201 con su id', async ({ api }) => {
  const nombre = unico('CAT');
  const categoria = await api.crearCategoria(nombre);
  expect(categoria).toMatchObject({ nombre, numProductos: 0 });
  expect(categoria.id).toBeGreaterThan(0);
});

test('API-CAT-03 nombre vacío → 400', async ({ api }) => {
  await esperarError(await api.http.post(RUTA, { data: { nombre: '' } }), 400, /nombre/);
});

test('API-CAT-04 nombre de 81 caracteres → 400; con 80 se crea', async ({ api }) => {
  const nombre80 = unico('CAT').padEnd(80, 'X');
  await esperarError(await api.http.post(RUTA, { data: { nombre: `${nombre80}X` } }), 400, /nombre/);
  expect((await api.crearCategoria(nombre80)).nombre).toHaveLength(80);
});

test('API-CAT-05 nombre repetido con otras mayúsculas → 409', async ({ api }) => {
  const nombre = SEMILLA.otraCategoria.nombre.toLowerCase();
  await esperarError(
    await api.http.post(RUTA, { data: { nombre } }),
    409,
    `Ya existe una categoría con el nombre ${nombre}`,
  );
});

test('API-CAT-06 consultar una categoría que no existe → 404', async ({ api }) => {
  await esperarError(
    await api.http.get(`${RUTA}/${ID_INEXISTENTE}`),
    404,
    `Categoría no encontrada con ID: ${ID_INEXISTENTE}`,
  );
});

test('API-CAT-07 modificar la descripción → 200 y queda guardada', async ({ api }) => {
  const { id, nombre } = await api.crearCategoria();
  const r = await api.http.put(`${RUTA}/${id}`, { data: { nombre, descripcion: 'Nueva' } });
  expect(r.status()).toBe(200);
  const guardada = await (await api.http.get(`${RUTA}/${id}`)).json();
  expect(guardada).toMatchObject({ id, nombre, descripcion: 'Nueva' });
});

test('API-CAT-08 ponerle el nombre de otra categoría → 409', async ({ api }) => {
  const { id } = await api.crearCategoria();
  const { nombre } = SEMILLA.categoria;
  await esperarError(
    await api.http.put(`${RUTA}/${id}`, { data: { nombre } }),
    409,
    `Ya existe una categoría con el nombre ${nombre}`,
  );
});

test('API-CAT-09 borrar una categoría sin productos → 204 y después 404', async ({ api }) => {
  const { id } = await api.crearCategoria();
  expect((await api.http.delete(`${RUTA}/${id}`)).status()).toBe(204);
  await esperarError(await api.http.get(`${RUTA}/${id}`), 404, `Categoría no encontrada con ID: ${id}`);
});

test('API-CAT-10 borrar una categoría con productos → 409 y no se borra', async ({ api }) => {
  const { id, nombre } = SEMILLA.categoria;
  await esperarError(
    await api.http.delete(`${RUTA}/${id}`),
    409,
    /^No se puede borrar la categoría Informática: tiene \d+ producto\(s\)$/,
  );
  expect(await (await api.http.get(`${RUTA}/${id}`)).json()).toMatchObject({ id, nombre });
});

test('API-CAT-11 borrar una categoría que no existe → 404', async ({ api }) => {
  await esperarError(
    await api.http.delete(`${RUTA}/${ID_INEXISTENTE}`),
    404,
    `Categoría no encontrada con ID: ${ID_INEXISTENTE}`,
  );
});
