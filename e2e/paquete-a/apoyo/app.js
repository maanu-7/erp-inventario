import { expect } from '@playwright/test';

/**
 * Abre la app en la pantalla de Productos.
 *
 * Flutter Web dibuja en un lienzo: hasta que no se activa la accesibilidad no
 * hay botones ni campos que un lector de pantalla (o Playwright) pueda leer.
 * Flutter ofrece para eso un botón oculto, «Enable accessibility».
 */
export async function abrirProductos(page) {
  await page.goto('/');
  await page.getByRole('button', { name: 'Enable accessibility' }).dispatchEvent('click');
  await page.getByRole('button', { name: /Productos/ }).click();
  await expect(page.getByRole('button', { name: 'Nuevo producto' })).toBeVisible();
}

/**
 * Escribe en un campo como una persona: clic, foco y teclas.
 * Con fill() directo, Flutter puede perder el texto si aún no ha enlazado el campo.
 */
async function escribir(campo, texto) {
  await campo.click();
  await expect(campo).toBeFocused();
  await campo.pressSequentially(texto, { delay: 15 });
  await expect(campo).toHaveValue(texto);
}

/** Escribe en el buscador de la lista. */
export async function buscar(page, texto) {
  await escribir(page.getByRole('textbox', { name: 'Buscar por nombre o SKU' }), texto);
}

/** Rellena el alta de un producto con los datos obligatorios. */
export async function rellenarAlta(page, { sku, nombre, coste, venta, categoria }) {
  await page.getByRole('button', { name: 'Nuevo producto' }).click();
  await escribir(page.getByLabel('SKU *'), sku);
  await escribir(page.getByLabel('Nombre *'), nombre);
  await page.getByRole('button', { name: /Categoría/ }).click();
  await page.getByRole('menuitem', { name: categoria }).click();
  await escribir(page.getByLabel('Precio de coste (€) *'), coste);
  await escribir(page.getByLabel('Precio de venta (€) *'), venta);
}
