// Carga el volumen de datos de las pruebas de rendimiento: 2.000 productos
// (justificado en pruebas/paquete-a/plan.md, apartado 6.1).
//
//   node rendimiento/paquete-a/sembrar.mjs
//
// Los crea con la propia API, así que pasan por las mismas reglas que un alta
// real. Se puede repetir: los que ya existen (409) no se duplican. Al terminar
// escribe informes/jmeter/productos.csv, los datos variables del plan JMeter.
import { mkdirSync, writeFileSync } from 'node:fs';

const API = process.env.API_URL ?? 'http://localhost:8082';
const TOTAL = Number(process.env.PRODUCTOS ?? 2000);
const A_LA_VEZ = 8;
const CSV = new URL('../../informes/jmeter/productos.csv', import.meta.url);

const TIPOS = [
  ['Monitor', 2], ['Teclado', 2], ['Ratón', 2], ['Auriculares', 2], ['Webcam', 2],
  ['Portátil', 1], ['Sobremesa', 1], ['Disco SSD', 1], ['Memoria RAM', 1], ['Router', 1],
  ['Tóner', 3], ['Folios', 3], ['Archivador', 3], ['Bolígrafo', 3], ['Grapadora', 3],
];

// Siempre los mismos datos para el mismo número: las ejecuciones son comparables.
function producto(n) {
  const [tipo, categoriaId] = TIPOS[n % TIPOS.length];
  const coste = 5 + ((n * 37) % 50000) / 100;
  return {
    sku: `VOL-${String(n).padStart(5, '0')}`,
    nombre: `${tipo} modelo ${String(n).padStart(5, '0')}`,
    descripcion: `${tipo} de catálogo para las pruebas de rendimiento, referencia ${n}`,
    categoriaId,
    precioCoste: Number(coste.toFixed(2)),
    precioVenta: Number((coste * 1.4).toFixed(2)),
    iva: 21,
    stockMinimo: n % 20,
    ubicacion: `${'ABCDEF'[n % 6]}-${String(n % 100).padStart(2, '0')}`,
  };
}

let siguiente = 1;
let creados = 0;
async function crearEnSerie() {
  while (siguiente <= TOTAL) {
    const datos = producto(siguiente++);
    const r = await fetch(`${API}/api/productos`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(datos),
    });
    if (r.status === 201) creados += 1;
    else if (r.status !== 409) throw new Error(`${datos.sku}: ${r.status} ${await r.text()}`);
    else await r.arrayBuffer();
  }
}
await Promise.all(Array.from({ length: A_LA_VEZ }, crearEnSerie));

const lista = await (await fetch(`${API}/api/productos?q=VOL-&activo=true`)).json();
if (lista.length < TOTAL) throw new Error(`Solo hay ${lista.length} productos de ${TOTAL}`);

// Una de cada 10 búsquedas va vacía: es el listado completo que pide la app al abrirse.
const filas = lista.map((p, i) => {
  const termino = i % 10 === 0 ? '' : TIPOS[(i * 7) % TIPOS.length][0];
  return `${p.id},${termino}`;
});
mkdirSync(new URL('.', CSV), { recursive: true });
writeFileSync(CSV, `id,termino\n${filas.join('\n')}\n`);
console.log(`${creados} productos creados; ${lista.length} en el catálogo de pruebas.`);
