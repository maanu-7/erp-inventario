// Compara el panel de JMeter con los umbrales del plan de pruebas.
//
//   node rendimiento/paquete-a/comprobar-umbrales.mjs <carpeta del panel> [--sin-rendimiento]
//
// Termina con código 1 si se incumple algún umbral, para que falle el workflow.
// --sin-rendimiento: no exige el mínimo de peticiones/s, que solo se definió
// para la hora punta (en carga normal hay pocos usuarios y no se alcanza).
import { readFileSync } from 'node:fs';
import { join } from 'node:path';

const args = process.argv.slice(2);
const panel = args.find((a) => !a.startsWith('--'));
if (!panel) {
  console.error('Uso: node comprobar-umbrales.mjs <carpeta del panel> [--sin-rendimiento]');
  process.exit(2);
}
const leer = (ruta) => JSON.parse(readFileSync(ruta, 'utf8'));
const medidas = leer(join(panel, 'statistics.json'));
const rutaUmbrales = process.env.UMBRALES ?? new URL('./umbrales.json', import.meta.url);
const umbrales = leer(rutaUmbrales).jmeter;

const filas = [];
const anotar = (que, valor, limite, ok) =>
  filas.push({ comprobación: que, medido: valor, umbral: limite, resultado: ok ? 'OK' : 'INCUMPLE' });

for (const [peticion, { p95Ms }] of Object.entries(umbrales.peticiones)) {
  const m = medidas[peticion];
  // Si falta una petición, el plan no la ha medido: no se puede dar por buena.
  if (!m) anotar(`${peticion} · p95`, 'sin datos', `<= ${p95Ms} ms`, false);
  else anotar(`${peticion} · p95`, `${Math.round(m.pct2ResTime)} ms`, `<= ${p95Ms} ms`, m.pct2ResTime <= p95Ms);
}
const total = medidas.Total;
anotar('Errores', `${total.errorPct.toFixed(2)} %`, `<= ${umbrales.errorPctMax} %`, total.errorPct <= umbrales.errorPctMax);
if (!args.includes('--sin-rendimiento')) {
  const min = umbrales.rendimientoMinPorSegundo;
  anotar('Rendimiento', `${total.throughput.toFixed(1)} pet./s`, `>= ${min} pet./s`, total.throughput >= min);
}

console.table(filas);
const fallos = filas.filter((f) => f.resultado !== 'OK').length;
console.log(fallos ? `${fallos} umbral(es) incumplido(s).` : 'Se cumplen todos los umbrales.');
process.exit(fallos ? 1 : 0);
