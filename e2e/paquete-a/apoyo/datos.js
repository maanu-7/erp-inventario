import { randomUUID } from 'node:crypto';
import { test as base, expect } from '@playwright/test';

export { expect };

// Datos semilla (data.sql). Las pruebas solo los leen: ninguna los modifica.
export const SEMILLA = {
  categoria: { id: 1, nombre: 'Informática' },
  otraCategoria: { id: 2, nombre: 'Periféricos' },
  categoriaParaAltas: { id: 3, nombre: 'Papelería' },
  producto: { id: 2, sku: 'MON-024' },
};
export const ID_INEXISTENTE = 999999;

/** Texto que no se repite: permite ejecutar las pruebas a la vez y sin orden. */
export const unico = (prefijo) =>
  `${prefijo}-${randomUUID().slice(0, 8)}`.toUpperCase();

/** Datos válidos de un producto; [cambios] sustituye los campos que se prueban. */
export function datosProducto(cambios = {}) {
  const sku = unico('E2E');
  return {
    sku,
    nombre: `Producto ${sku}`,
    descripcion: 'Creado por las pruebas automáticas',
    categoriaId: SEMILLA.categoriaParaAltas.id,
    precioCoste: 10.5,
    precioVenta: 20.95,
    iva: 21,
    stockMinimo: 0,
    ubicacion: 'Z-99',
    ...cambios,
  };
}

/**
 * Añade a `test` el objeto `api`, que crea datos y los retira al terminar:
 * borra las categorías y da de baja los productos (la API no los borra).
 */
export const test = base.extend({
  apiURL: [undefined, { option: true }],
  api: async ({ playwright, baseURL, apiURL }, use) => {
    const http = await playwright.request.newContext({ baseURL: apiURL ?? baseURL });
    const productos = [];
    const skus = [];
    const categorias = [];
    const api = {
      http,
      async crearProducto(cambios) {
        const r = await http.post('/api/productos', { data: datosProducto(cambios) });
        expect(r.status(), await r.text()).toBe(201);
        const producto = await r.json();
        productos.push(producto.id);
        return producto;
      },
      async crearCategoria(nombre = unico('CAT')) {
        const r = await http.post('/api/categorias', {
          data: { nombre, descripcion: 'Creada por las pruebas' },
        });
        expect(r.status(), await r.text()).toBe(201);
        const categoria = await r.json();
        categorias.push(categoria.id);
        return categoria;
      },
      /** Al terminar, aunque la prueba falle, da de baja lo creado con ese SKU. */
      retirarSku: (sku) => skus.push(sku),
      retirarCategoria: (id) => categorias.push(id),
      async buscar(q) {
        const r = await http.get('/api/productos', { params: { q } });
        expect(r.status()).toBe(200);
        return r.json();
      },
    };
    await use(api);
    for (const sku of skus) productos.push(...(await api.buscar(sku)).map((p) => p.id));
    for (const id of productos) await http.delete(`/api/productos/${id}`);
    for (const id of categorias) await http.delete(`/api/categorias/${id}`);
    await http.dispose();
  },
});

/** Comprueba el código y el cuerpo de un error de la API. */
export async function esperarError(respuesta, status, mensaje) {
  expect(respuesta.status(), await respuesta.text()).toBe(status);
  const cuerpo = await respuesta.json();
  expect(cuerpo.status).toBe(status);
  expect(cuerpo.path).toBe(new URL(respuesta.url()).pathname);
  if (mensaje instanceof RegExp) expect(cuerpo.message).toMatch(mensaje);
  else expect(cuerpo.message).toBe(mensaje);
}
