# Diario de trabajo · maanu-7

**Grupo 2 — Inventario**
**Paquete:** A (categorías y productos) + rol de Coordinación e Integración.

He usado Claude como apoyo durante el trabajo. El detalle está en el apartado
«Uso de asistentes de IA» del [README](../../README.md).

## Resumen de horas

| Semana | Fechas | Horas |
|---|---|---|
| 1 | 27 nov – 3 dic | 4 h |
| 2 | 4 dic – 10 dic | 7 h |
| 3 | 11 dic – 17 dic | 13 h |
| 4 | 18 dic – 22 dic | 6 h |
| **Total** | | **30 h** |

---

## Semana 1 · Sprint 0 (27 nov – 3 dic 2026)

### Qué he hecho

**Organización del grupo**

- Organicé el repositorio y las ramas, y creé el tablero en GitHub Projects.
- Creé los issues del Sprint 0 (#2 a #16) y los repartí entre los cuatro.
- Añadí el equipo, los paquetes y los roles al README (PR #1).
- Comuniqué los roles al profesor (#4).

**Contrato de la API (PR #17)**

- Preparé la versión 1.0 en `docs/openapi.yaml` y en Word: categorías, productos,
  movimientos, valoración, estadísticas y formato común de error.
- Incluí las integraciones con Ventas (I2) y Compras (I4 e I8).
- Añadí los precios de los datos semilla y actualicé la valoración del ejemplo.

**Diagramas UML (PR #18)**

- Diagrama de clases: `Categoria`, `Producto` y `MovimientoStock`.
- Diagrama de casos de uso, con cuatro actores: encargado de almacén, Dirección,
  Ventas y Compras.

**Revisión y seguimiento**

- Revisé y aprobé los datos semilla y el diagrama de estados de Oli358 (PR #19).
- Abrí el PR #20 con la tabla de estado del Sprint 0 en el README.

### Problemas y soluciones

- **El contrato dependía de otros grupos.** Faltaba confirmar con Compras (G4) qué datos
  devuelve de cada proveedor.
  - Solución: publiqué la versión 1.0 para poder avanzar y dejé la validación en un issue
    aparte (#6), asignado a Oli358.
- **Los datos semilla debían coincidir con el contrato.** La ubicación de MON-024 podía
  quedar distinta en cada sitio.
  - Solución: la fijé en A-03, como en la guía, y lo avisé en el issue #7.

### Evidencias

- PRs #1, #17, #18 y #20.
- Revisión del PR #19.
- [Tablero del proyecto](https://github.com/users/maanu-7/projects/1).

---

## Semana 2 · Cierre del contrato (4 dic – 10 dic 2026)

### Qué he hecho

- Revisé, aprobé y fusioné los cambios del contrato que pidieron Ventas (G3) y Compras (G4),
  preparados por Oli358 (PR #24).
- Pasé esos cambios al Word y al diagrama de clases (PR #25): `referenciaLinea`, la respuesta
  200 al repetir un movimiento, los filtros del historial y los datos del proveedor.
- Actualicé el estado del Sprint 0 en el README (PR #20).
- Cerré la organización del repositorio (#2). El profesor confirmó que se queda en mi cuenta.

### Problemas y soluciones

- **El contrato está en dos formatos** y el PR #24 solo cambiaba el YAML.
  - Solución: actualicé el Word en el PR #25 y avisé de que se fusionara después del #24,
    para que los dos dijeran lo mismo.
- **Una regla del contrato no encajaba.** Decía que los errores se corrigen con un AJUSTE,
  pero el AJUSTE solo suma.
  - Solución: lo señalé en la revisión del #24. Si sobra stock, se corrige con una SALIDA
    manual.

### Evidencias

- PR #25 y PR #20.
- Revisión del PR #24.

---

## Semana 3 · Cierre del Sprint 0 e inicio del Sprint 1 (11 dic – 17 dic 2026)

### Qué he hecho

**Revisión del trabajo de los compañeros**

- Aprobé el esqueleto del backend (#22), el análisis de Odoo (#30), el esqueleto de
  Flutter (#31) y dos actualizaciones del README (#27 y #29).
- Pedí cambios en la gestión de errores (#32). Pacitochocolatero los hizo y después se
  comprobó que los errores devolvían el código correcto.
- Pedí cambios en el paquete C de Oli358: backend (#49) y pantallas (#51). Cuando los corrigió,
  se repitieron las pruebas, los aprobé y los fusioné.

**Paquete A: backend**

- Entidades `Categoria` y `Producto` con sus repositorios (PR #34).
- CRUD de categorías y productos, con sus validaciones y tests (PR #35). El proyecto quedó
  con 36 tests en verde.
- Reglas principales:
  - El SKU y el nombre de la categoría no se pueden repetir.
  - No se puede borrar una categoría que tiene productos.
  - Los productos se dan de baja, no se borran.
  - El stock no se cambia desde el CRUD, solo con movimientos.

**Prueba con MySQL (#45)**

- El servicio arrancó con MySQL 8.0.41 y cargó 3 categorías y 6 productos.
- Al reiniciar, los datos no se duplicaron y los cambios se conservaron.
- Abrí el PR #50, que explica en el README cómo ejecutar el backend.

**Paquete A: pantallas de productos (PR #56)**

- Lista de productos con búsqueda, filtro por categoría y aviso de stock bajo.
- Formulario para crear y modificar productos, con las mismas validaciones que el backend.
- Corregí lo que pidió Drassxv en la revisión: si falla una búsqueda, la app avisa y mantiene
  la lista anterior. Añadí un test para ese caso.

**Revisión de los paquetes B y D**

- Paquete B de Pacitochocolatero (movimientos): pedí cambios en el backend (#58) porque una
  entrada muy grande desbordaba el stock y lo dejaba negativo. Cuando lo corrigió, repetí las
  pruebas y lo fusioné. Aprobé las pantallas (#59).
- Paquete D de Drassxv (Docker, #60): lo probé con Docker Compose. Arrancaron los tres
  contenedores y los datos se conservaron al reiniciar. Lo aprobé con cuatro sugerencias, que
  aplicó, y lo fusioné.
- Colección Postman de Pacitochocolatero (#62): lancé todas las peticiones y pedí cambios,
  porque varias usaban ids que no existen en los datos semilla. Cuando lo corrigió, la volví a
  lanzar entera (24 de 24 correctas), la aprobé y la fusioné.

**Coordinación y documentación**

- Uní los análisis de ERP en `docs/analisis.pdf` (PR #47) y lo regeneré con el capítulo de
  Odoo ampliado (PR #55).
- Actualicé el estado del Sprint 1 en el README (PRs #57 y #61). Los cuatro paquetes quedaron
  fusionados en `develop`, con 66 tests en el backend y 37 en la app.
- Creé los issues del Sprint 1 (#36 a #46) y pedí a Drassxv ampliar el capítulo de Odoo (#48).
- Actualicé el estado del proyecto en el README (PR #33).

### Problemas y soluciones

- **Algunos errores del cliente devolvían 500** en el PR #32, por ejemplo con un id que no era
  un número.
  - Solución: indiqué en la revisión cada caso y el código que debía devolver (400, 404 o 405).
- **MySQL rechazaba la conexión** con «Access denied».
  - Causa: el archivo `.env` todavía tenía la contraseña de ejemplo.
  - Solución: se puso la contraseña correcta y el servicio conectó.
- **Los tests usan H2, no MySQL**, así que no aseguraban que funcionara con la base de datos real.
  - Solución: se hizo una prueba aparte con MySQL.
- **Si Compras no responde, se bloquea el resto de Inventario** en el PR #49.
  - Solución: propuse el arreglo en la revisión y Oli358 lo aplicó. Al repetir la prueba, el resto
    del servicio ya respondía con normalidad.
- **Una entrada de stock muy grande dejaba el stock en negativo** en el PR #58, porque el número
  se salía del rango de un `int`.
  - Solución: lo indiqué en la revisión. Pacitochocolatero usó `Math.addExact`, que ahora
    devuelve un 409, y añadió un test.
- **La colección Postman tenía valores de ejemplo** del contrato (#62), así que muchas
  peticiones devolvían 404.
  - Solución: pedí en la revisión que usara los ids de los datos semilla. Lo corrigió y la
    colección pasó entera.

### Evidencias

- PRs #33, #34, #35, #47, #50, #55, #56, #57 y #61.
- Revisiones de los PRs #22, #27, #29, #30, #31, #32, #49, #51, #58, #59, #60 y #62.

---

## Semana 4 · Cierre de la entrega (18 dic – 22 dic 2026)

### Qué he hecho

**Coordinación del paquete D**

- Vi que el PR #63 de Oli358 repetía las estadísticas y el cuadro de mando, que Drassxv ya
  tenía hechos en sus ramas desde el 16 de diciembre.
- Propuse que Drassxv abriera sus PR y que Oli358 dejara en el #63 solo los ajustes que no eran
  estadísticas (HTTP en Android, CORS del portal y `SERVER_PORT`). Se hizo así: las
  estadísticas y el cuadro de mando entraron con los PR #65 y #66 de Drassxv.

**Revisión de los manuales (#64)**

- Comprobé con el código los datos de los dos manuales: validaciones, errores 409,
  idempotencia, variables de entorno y valoración de los datos semilla.
- Pedí cambios porque describían el cuadro de mando del #63, que aún no estaba fusionado, y
  una release del APK que todavía no existía. Oli358 los adaptó al cuadro de mando de Drassxv.

**Cierre de la entrega**

- Oli358 publicó la release `v0.1` con el APK y se actualizó `main` (#68).
- Comprobé el estado final de `develop`: 73 tests del backend y 40 de la app, todos en verde,
  y `flutter analyze` sin avisos.
- Preparé la demostración del módulo funcionando sin otros grupos, usando Postman en lugar de
  Ventas y Compras, y repasé el código del paquete A para la defensa.

### Problemas y soluciones

- **Dos compañeros hicieron la misma parte.** El paquete D estaba duplicado entre el #63 y las
  ramas de Drassxv.
  - Solución: lo hablé en el PR antes de revisar el código y se quedó el trabajo del
    responsable del paquete. Así cada uno tiene en su historial lo que hizo.
- **Los manuales describían código que aún no estaba en `develop`.**
  - Solución: pedí fusionarlos después de las estadísticas y actualizar las capturas.

### Evidencias

- Comentario de coordinación en el PR #63.
- Revisión del PR #64.
- Release [`v0.1`](https://github.com/maanu-7/erp-inventario/releases/tag/v0.1).
