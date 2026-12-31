// Ejecuta el plan JMeter sin interfaz gráfica y comprueba los umbrales.
//
//   node rendimiento/paquete-a/ejecutar.mjs normal     JM-01: 5 usuarios
//   node rendimiento/paquete-a/ejecutar.mjs punta      JM-02: 20 usuarios
//   node rendimiento/paquete-a/ejecutar.mjs estres     JM-03: sube usuarios hasta incumplir un umbral
//   node rendimiento/paquete-a/ejecutar.mjs estres 160 igual, pero empezando en 160
//   node rendimiento/paquete-a/ejecutar.mjs escalon 320 solo ese escalón, una vez (para investigar)
//
// BUSQUEDA=0 quita las búsquedas del catálogo (por defecto, 60 % de las vueltas).
//
// Necesita JMETER_HOME, el servicio arrancado y los datos de sembrar.mjs.
// Con CONTENEDOR_BD=<contenedor de MySQL> borra al final las altas de la prueba.
// Deja en informes/jmeter/<escenario>/ el panel HTML, resultados.jtl y, si hay
// Docker, el consumo de los contenedores (docker-stats.csv).
import { spawn, spawnSync, execFile } from 'node:child_process';
import { appendFileSync, existsSync, mkdirSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

const aqui = fileURLToPath(new URL('.', import.meta.url));
const informes = join(aqui, '../../informes/jmeter');
const { JMETER_HOME, HOST = 'localhost', PUERTO = '8082', BUSQUEDA = '60', CONTENEDOR_BD } = process.env;
const API = `http://${HOST}:${PUERTO}`;

// Segundos de duración total y de rampa (tiempo en el que entran los usuarios).
const ESCENARIOS = {
  normal: { usuarios: 5, duracion: 120, rampa: 10 },
  punta: { usuarios: 20, duracion: 180, rampa: 20 },
};
const ESCALONES = [40, 80, 160, 320, 640];
const ESCALON = { duracion: 75, rampa: 15 };

function salir(mensaje) {
  console.error(`ERROR: ${mensaje}`);
  process.exit(2);
}

/** Apunta cada 3 s la CPU y la memoria de los contenedores. */
function vigilarDocker(fichero) {
  writeFileSync(fichero, 'segundo,contenedor,cpu,memoria\n');
  const inicio = Date.now();
  const medir = () =>
    execFile('docker', ['stats', '--no-stream', '--format', '{{.Name}},{{.CPUPerc}},{{.MemUsage}}'], (e, salida) => {
      if (e) return;
      const s = Math.round((Date.now() - inicio) / 1000);
      for (const l of salida.trim().split('\n')) if (l) appendFileSync(fichero, `${s},${l}\n`);
    });
  medir();
  const reloj = setInterval(medir, 3000);
  return () => clearInterval(reloj);
}

/**
 * Quita los productos creados por la prueba (SKU JM-...). La API solo los da de
 * baja, y cada ejecución partiría de una tabla más grande que la anterior: con
 * CONTENEDOR_BD se borran de verdad, con el usuario que ya tiene el contenedor.
 */
async function retirarAltas() {
  if (CONTENEDOR_BD) {
    const sql = "DELETE FROM producto WHERE sku LIKE 'JM-%'";
    const r = spawnSync('docker', ['exec', CONTENEDOR_BD, 'sh', '-c',
      `MYSQL_PWD="$MYSQL_PASSWORD" mysql -u"$MYSQL_USER" "$MYSQL_DATABASE" -e "${sql}"`], { stdio: 'inherit' });
    if (r.status !== 0) salir('No se han podido borrar las altas de la prueba.');
    return;
  }
  const lista = await (await fetch(`${API}/api/productos?q=JM-&activo=true`)).json();
  for (const p of lista.filter((x) => x.sku.startsWith('JM-'))) {
    await fetch(`${API}/api/productos/${p.id}`, { method: 'DELETE' });
  }
}

async function medir(nombre, { usuarios, duracion, rampa }, ...opciones) {
  const carpeta = join(informes, nombre);
  rmSync(carpeta, { recursive: true, force: true });
  mkdirSync(carpeta, { recursive: true });
  console.log(`\n=== ${nombre}: ${usuarios} usuarios, ${duracion} s ===`);
  const parar = vigilarDocker(join(carpeta, 'docker-stats.csv'));
  const java = process.env.JAVA_HOME ? join(process.env.JAVA_HOME, 'bin/java') : 'java';
  const codigo = await new Promise((fin, error) => {
    spawn(java, [
      '-Xms256m', '-Xmx768m', '-jar', join(JMETER_HOME, 'bin/ApacheJMeter.jar'),
      '-n', '-t', join(aqui, 'paquete-a.jmx'),
      '-l', join(carpeta, 'resultados.jtl'), '-j', join(carpeta, 'jmeter.log'),
      '-e', '-o', join(carpeta, 'panel'),
      `-Jhost=${HOST}`, `-Jpuerto=${PUERTO}`, `-Jusuarios=${usuarios}`,
      `-Jduracion=${duracion}`, `-Jrampa=${rampa}`, `-Jbusqueda=${BUSQUEDA}`, `-Jdatos=${join(informes, 'productos.csv')}`,
      '-Jjmeter.reportgenerator.overall_granularity=5000',
    ], { stdio: 'inherit' }).on('error', error).on('close', fin);
  });
  parar();
  if (codigo !== 0) salir(`JMeter ha terminado con código ${codigo}.`);
  await retirarAltas();
  const r = spawnSync(process.execPath,
    [join(aqui, 'comprobar-umbrales.mjs'), join(carpeta, 'panel'), ...opciones], { stdio: 'inherit' });
  return r.status === 0;
}

const [escenario, desde = 0] = process.argv.slice(2);
if (!JMETER_HOME || !existsSync(join(JMETER_HOME, 'bin/ApacheJMeter.jar'))) salir('Falta JMETER_HOME.');
if (!existsSync(join(informes, 'productos.csv'))) salir('Faltan los datos: ejecuta antes sembrar.mjs.');

if (escenario === 'normal') {
  process.exit((await medir('normal', ESCENARIOS.normal, '--sin-rendimiento')) ? 0 : 1);
} else if (escenario === 'punta') {
  process.exit((await medir('punta', ESCENARIOS.punta)) ? 0 : 1);
} else if (escenario === 'estres') {
  // En el estrés incumplir un umbral es lo que se busca: no es un fallo.
  // Un escalón solo se da por roto si falla dos veces: con todo en el mismo PC,
  // otro programa puede estropear una medida suelta.
  for (const usuarios of ESCALONES.filter((u) => u >= Number(desde))) {
    const cumple =
      (await medir(`estres-${usuarios}`, { usuarios, ...ESCALON })) ||
      (await medir(`estres-${usuarios}-repetido`, { usuarios, ...ESCALON }));
    if (!cumple) {
      console.log(`\nPunto de ruptura: con ${usuarios} usuarios se incumple algún umbral.`);
      process.exit(0);
    }
  }
  console.log(`\nSe cumplen todos los umbrales con ${ESCALONES.at(-1)} usuarios.`);
} else if (escenario === 'escalon' && Number(desde) > 0) {
  const nombre = `escalon-${desde}-busqueda-${BUSQUEDA}`;
  process.exit((await medir(nombre, { usuarios: Number(desde), ...ESCALON })) ? 0 : 1);
} else {
  salir('Indica un escenario: normal, punta, estres o escalon <usuarios>.');
}
