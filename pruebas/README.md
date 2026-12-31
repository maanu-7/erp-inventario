# Pruebas e informes · Inventario (Grupo 2)

Índice de lo entregado del cuaderno *Pruebas e informes automatizados* y
declaración de uso de asistentes de IA. El trabajo es individual: cada paquete
tiene su propia carpeta y su propio apartado en este archivo.

## Paquete A · Categorías y productos (@maanu-7)

### Entregas

| Ejercicio | Contenido | Archivos |
|---|---|---|
| 1 | Plan de pruebas, casos, umbrales y trazabilidad | [`plan.md`](paquete-a/plan.md) · [`umbrales.json`](../rendimiento/paquete-a/umbrales.json) |
| 2 | Pruebas unitarias y de componentes, informes y cobertura | [`lib/modelo/`](../inventario-app/inventario_app/lib/modelo) · [`test/modelo/`](../inventario-app/inventario_app/test/modelo) · [`formulario_producto_test.dart`](../inventario-app/inventario_app/test/formulario_producto_test.dart) · [`tool/pruebas.dart`](../inventario-app/inventario_app/tool/pruebas.dart) |
| 3 | Pruebas de API y de extremo a extremo con Playwright | [`e2e/paquete-a/`](../e2e/paquete-a) |
| 4 | Carga, hora punta y estrés con JMeter | [`paquete-a.jmx`](../rendimiento/paquete-a/paquete-a.jmx) · [`sembrar.mjs`](../rendimiento/paquete-a/sembrar.mjs) · [`ejecutar.mjs`](../rendimiento/paquete-a/ejecutar.mjs) · [`comprobar-umbrales.mjs`](../rendimiento/paquete-a/comprobar-umbrales.mjs) · [resultados e interpretación](paquete-a/plan.md#6-pruebas-de-rendimiento-ejercicio-4) |

Para pasar las pruebas de la app y generar los informes (JUnit y cobertura en
`informes/flutter/`), desde `inventario-app/inventario_app/`:

```
flutter pub get
dart run tool/pruebas.dart
```

Para pasar las de API y extremo a extremo (informes en `informes/playwright/`),
con el entorno arrancado (`docker compose up -d --build --wait` desde la raíz),
desde `e2e/paquete-a/`:

```
npm install
npx playwright install chromium
npm test
```

`npm run test:repetir` las pasa tres veces en paralelo. `BASE_URL` (app) y `API_URL`
(microservicio) permiten probar otro entorno. Al terminar, las pruebas borran las
categorías que crean y dan de baja los productos, que la API no borra.

Para las de rendimiento hacen falta Java y [JMeter 5.6.3](https://jmeter.apache.org/download_jmeter.cgi).
Se usa un entorno aparte (`-p pruebas`) para no llenar de productos de prueba la
base de datos habitual; usa los mismos puertos, así que hay que parar antes el
otro. En PowerShell, desde la raíz:

```
docker compose -p pruebas up -d --build --wait inventario-service
$env:JMETER_HOME = "C:\src\apache-jmeter-5.6.3"
$env:CONTENEDOR_BD = "pruebas-inventario-db-1"
node rendimiento/paquete-a/sembrar.mjs
node rendimiento/paquete-a/ejecutar.mjs normal
node rendimiento/paquete-a/ejecutar.mjs punta
node rendimiento/paquete-a/ejecutar.mjs estres
docker compose -p pruebas down -v
```

Cada ejecución deja su panel en `informes/jmeter/<escenario>/panel/index.html`.
El equipo no debe suspenderse ni usarse para otra cosa mientras se mide.

### Uso de asistentes de IA

He usado Claude (chat y Claude Code) como apoyo en estos ejercicios:

| Ejercicio | Herramienta | Para qué |
|---|---|---|
| 1 | Claude | Apoyo en la redacción del plan (riesgos, casos, umbrales y trazabilidad) y en la comprobación de los cálculos. |
| 2 | Claude | Apoyo en la programación de `lib/modelo/`, las pruebas y el script de informes, y en la revisión y subida de los cambios. |
| 3 | Claude | Apoyo en la programación de las pruebas de Playwright, en el diagnóstico y la corrección del error 500 en altas simultáneas, y en la subida de los cambios. |
| 4 | Claude | Apoyo en el plan de JMeter y los scripts, en la ejecución de las pruebas y en el análisis de la causa de la ruptura, y en la subida de los cambios. |
