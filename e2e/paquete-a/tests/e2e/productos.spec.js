// Recorridos de la app en un navegador real (plan.md, apartado 5).
import { test, expect, datosProducto, SEMILLA } from '../../apoyo/datos.js';
import { abrirProductos, buscar, rellenarAlta } from '../../apoyo/app.js';

/** Datos del alta tal como los escribe una persona: con coma decimal. */
function altaEnPantalla() {
  const { sku, nombre } = datosProducto();
  return { sku, nombre, categoria: SEMILLA.categoriaParaAltas.nombre, coste: '95', venta: '149,90' };
}

test('E2E-01 dar de alta un producto y encontrarlo con el buscador', async ({ page, api }) => {
  const alta = altaEnPantalla();
  api.retirarSku(alta.sku);
  await abrirProductos(page);
  await rellenarAlta(page, alta);
  await expect(page.getByText('Precio con IVA: 181,38 €')).toBeVisible();
  await page.getByRole('button', { name: 'Crear producto' }).click();

  await expect(page.getByRole('heading', { name: 'Productos' })).toBeVisible();
  await buscar(page, alta.sku);
  const ficha = page.getByRole('group', { name: alta.sku });
  await expect(ficha).toHaveAccessibleName(/Papelería.*Stock 0 \(mínimo 0\).*149\.90 €/s);
  await expect(page.getByRole('button', { name: 'Opciones' })).toHaveCount(1);

  const [guardado] = await api.buscar(alta.sku);
  expect(guardado).toMatchObject({ nombre: alta.nombre, precioVenta: 149.9, activo: true });
});

test('E2E-02 dar de baja un producto: desaparece de los activos', async ({ page, api }) => {
  const { id, sku, nombre } = await api.crearProducto();
  await abrirProductos(page);
  await buscar(page, sku);
  const ficha = page.getByRole('group', { name: sku });
  await expect(page.getByRole('button', { name: 'Opciones' })).toHaveCount(1);
  await ficha.getByRole('button', { name: 'Opciones' }).click();
  await page.getByRole('menuitem', { name: 'Dar de baja' }).click();
  await page.getByRole('button', { name: 'Dar de baja' }).click();

  // El texto está dos veces: el anuncio para lectores de pantalla y el aviso visible.
  await expect(page.getByText(`«${nombre}» dado de baja.`).last()).toBeVisible();
  await expect(page.getByText('No hay productos con esos filtros.')).toBeVisible();
  await expect(ficha).toHaveCount(0);

  await page.getByRole('switch', { name: 'Mostrar los dados de baja' }).click();
  // Flutter publica la etiqueta «Dado de baja» con el rol checkbox.
  await expect(ficha.getByRole('checkbox', { name: 'Dado de baja' })).toBeVisible();
  expect(await (await api.http.get(`/api/productos/${id}`)).json()).toMatchObject({ activo: false });
});

test('E2E-03 pulsar dos veces «Crear producto» envía una sola alta', async ({ page, api }) => {
  const alta = altaEnPantalla();
  api.retirarSku(alta.sku);
  let altasEnviadas = 0;
  // Se retrasa la respuesta para que el segundo clic llegue mientras se guarda.
  await page.route('**/api/productos', async (ruta) => {
    if (ruta.request().method() === 'POST') {
      altasEnviadas += 1;
      await new Promise((r) => setTimeout(r, 1500));
    }
    await ruta.continue();
  });
  await abrirProductos(page);
  await rellenarAlta(page, alta);
  await page.getByRole('button', { name: 'Crear producto' }).dblclick();

  await expect(page.getByRole('heading', { name: 'Productos' })).toBeVisible();
  const creados = await api.buscar(alta.sku);
  expect(creados).toHaveLength(1);
  expect(altasEnviadas).toBe(1);
});
