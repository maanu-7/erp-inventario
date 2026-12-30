# Plan de pruebas · Inventario · Paquete A (categorías y productos)

Autor: @maanu-7 · Módulo: Inventario (G2) · Paquete: A · Frontal: Flutter

Este plan cubre los ejercicios 1, 2 y 3 del cuaderno *Pruebas e informes automatizados*.
Los identificadores de prueba (`U-…`, `C-…`, `API-…`, `E2E-…`, `JM-…`) se usan
como **prefijo del nombre** de cada prueba en el código, para que la matriz de
trazabilidad se pueda comprobar buscando el identificador.

---

## 0. Datos de Meseta en los que se basa este plan

Distribuciones Meseta tiene unos **35 empleados** (guía de SGE, apartado 2).
La guía no da el reparto por departamento; este plan usa este supuesto, que se
mantiene igual en todo el documento:

| Departamento | Personas | Uso de mi paquete |
|---|---|---|
| Comercial | 10 | Indirecto: al crear un pedido, Ventas llama a `GET /api/productos/{id}` por cada línea (I2) |
| Almacén | 8 | Directo, con tablets Android: buscar productos en el listado y consultar su ficha |
| Compras | 3 | Directo: dar de alta y modificar productos y categorías |
| Administración | 6 | Consulta ocasional |
| Dirección y RRHH | 8 | Prácticamente no lo usan |

- **Catálogo:** se estima en **2.000 productos** activos. Una distribuidora regional
  de informática y oficina trabaja con unos 30 proveedores y unas 60 referencias
  de media por proveedor (≈ 1.800), redondeado a 2.000 para dejar margen.
- **Hora punta:** de 9:00 a 11:00. Por la mañana el almacén prepara los pedidos
  y los comerciales registran los de clientes que llamaron a primera hora.
  En esa franja se estiman **20 usuarios a la vez** sobre mi API
  (8 de almacén + 10 comerciales a través de Ventas + 2 de compras).
  Fuera de la hora punta, unos **5 usuarios a la vez**.
- **Altas de productos:** pocas, unas 10 al día, siempre hechas por Compras.

---

## 1. Alcance y riesgos

### 1.1 Qué se prueba

| Parte | Qué incluye |
|---|---|
| API de categorías | `GET/POST /api/categorias`, `GET/PUT/DELETE /api/categorias/{id}` |
| API de productos | `GET /api/productos` (búsqueda `q`, `categoriaId`, `activo`), `GET /api/productos/{id}`, `GET /api/productos/sku/{sku}`, `POST /api/productos`, `PUT/DELETE /api/productos/{id}` |
| App Flutter | Pantalla de lista de productos (búsqueda y filtro) y formulario de alta y modificación |
| Lógica de la app | `validarPrecio` (validación) y `precioConIva` (cálculo, nuevo), y las validaciones de texto y de stock mínimo del formulario, en `lib/modelo/` |

### 1.2 Qué no se prueba y por qué

| Parte | Motivo |
|---|---|
| Movimientos de stock (paquete B) | Es el paquete de otro compañero; él lo prueba en su plan. |
| Bajo mínimo, valoración y proveedores I8 (paquete C) | Ídem. |
| Estadísticas, CORS y Docker (paquete D) | Ídem. Docker solo se usa como entorno para arrancar el servicio. |
| MySQL, Spring Boot y Flutter en sí | Son herramientas de terceros ya probadas; se prueba mi código, no el suyo. |
| Rendimiento de los demás módulos (Ventas, Compras) | Se miden en sus repositorios. Lo que sí afecta a mi umbral es su **timeout de 3 s** al llamarme. |

### 1.3 Riesgos, ordenados de mayor a menor impacto

| # | Riesgo | Qué pasa si ocurre y a quién afecta |
|---|---|---|
| R1 | **Un producto se guarda con un precio o un IVA incorrectos** (precio 0, tres decimales, IVA 7…) **o con un SKU repetido**. | Ventas copia el precio y el IVA del producto en cada línea del pedido (I2). Un precio o un IVA erróneos acaban en **facturas mal emitidas a clientes**, que Administración tiene que anular y rehacer. Con un SKU repetido, el almacén puede servir un producto distinto del pedido. |
| R2 | **`GET /api/productos/{id}` o la búsqueda tardan demasiado en hora punta.** | Ventas espera como máximo **3 s** a mi API (guía, apartado 4.1). Si tardo más, Ventas devuelve **503** y el comercial **no puede crear el pedido**. Además, el personal de almacén espera con la tablet en la mano mientras prepara pedidos. |
| R3 | **Se borra una categoría con productos, o un producto se borra físicamente.** | Los productos se quedarían sin categoría, y los movimientos y pedidos antiguos apuntarían a un producto que no existe. Se perdería la trazabilidad del almacén. Por eso las categorías con productos no se borran (409) y los productos solo se dan de baja lógica. |

---

## 2. Diseño de casos

### 2.1 Regla con cálculo · Precio con IVA (`precioConIva`)

**Regla:** el formulario muestra el precio que paga el cliente:
`precioConIva = precioVenta × (1 + iva / 100)`, redondeado a **2 decimales con
redondeo comercial** (si la tercera cifra decimal es 5 o más, se sube).

**Cómo se calcula:** para evitar los errores de los números `double` (en un
`double`, 0,605 se guarda como 0,6049999… y al redondearlo a 2 decimales puede
dar 0,60 en vez de 0,61), el precio se trabaja en **céntimos enteros**:
`centimosConIva = (centimos × (100 + iva) + 50) ~/ 100`.

**Entrada válida:** precio entre 0,01 € y 99.999.999,99 € (lo que acepta la API)
e IVA de 4, 10 o 21. Con una entrada no válida, la función lanza un
`ArgumentError` y el formulario muestra «—» en lugar del precio.

| Id | Clase o límite | Precio (€) | IVA | Resultado esperado (calculado a mano) | Tipo de prueba |
|---|---|---|---|---|---|
| U-IVA-01 | Clase válida: IVA superreducido | 100,00 | 4 | 10000 × 104 = 1.040.000; + 50 = 1.040.050; ÷ 100 → **104,00** | Unitaria |
| U-IVA-02 | Clase válida: IVA reducido | 100,00 | 10 | 10000 × 110 = 1.100.000 → **110,00** | Unitaria |
| U-IVA-03 | Clase válida: IVA general, con redondeo | 149,90 | 21 | 14990 × 121 = 1.813.790; + 50 = 1.813.840; ÷ 100 → **181,38** | Unitaria |
| U-IVA-04 | Límite del redondeo: justo por debajo de medio céntimo | 0,04 | 10 | 4 × 110 = 440; + 50 = 490; ÷ 100 → **0,04** (0,044) | Unitaria |
| U-IVA-05 | Límite del redondeo: exactamente medio céntimo | 0,05 | 10 | 5 × 110 = 550; + 50 = 600; ÷ 100 → **0,06** (0,055 sube) | Unitaria |
| U-IVA-06 | Límite del redondeo: justo por encima de medio céntimo | 0,06 | 10 | 6 × 110 = 660; + 50 = 710; ÷ 100 → **0,07** (0,066) | Unitaria |
| U-IVA-07 | Medio céntimo con IVA 21 (falla con `double`) | 0,50 | 21 | 50 × 121 = 6.050; + 50 = 6.100; ÷ 100 → **0,61** (0,605 sube) | Unitaria |
| U-IVA-08 | Límite inferior del precio | 0,01 | 21 | 1 × 121 = 121; + 50 = 171; ÷ 100 → **0,01** (0,0121) | Unitaria |
| U-IVA-09 | Límite superior del precio | 99.999.999,99 | 21 | 9.999.999.999 × 121 = 1.209.999.999.879; + 50; ÷ 100 → **120.999.999,99** | Unitaria |
| U-IVA-10 | Límite inferior: vecino no válido | 0,00 | 21 | `ArgumentError` | Unitaria |
| U-IVA-11 | Clase no válida: precio negativo | −1,00 | 21 | `ArgumentError` | Unitaria |
| U-IVA-12 | Límite superior: vecino no válido | 100.000.000,00 | 21 | `ArgumentError` | Unitaria |
| U-IVA-13 | Clase no válida: IVA 0 | 100,00 | 0 | `ArgumentError` | Unitaria |
| U-IVA-14 | Clase no válida: IVA entre tipos permitidos | 100,00 | 7 | `ArgumentError` | Unitaria |
| U-IVA-15 | Clase no válida: IVA por encima del máximo | 100,00 | 22 | `ArgumentError` | Unitaria |
| C-IVA-01 | El formulario muestra el precio con IVA al escribir | 149,90 | 21 | El texto «Precio con IVA: 181,38 €» aparece en pantalla | Componente |

El texto que se enseña en pantalla (`formatearEuros` y `textoPrecioConIva`) tiene
sus propias pruebas:

| Id | Clase o límite | Entrada | Resultado esperado | Tipo de prueba |
|---|---|---|---|---|
| U-EUR-01 | Menos de 1 €: ceros a la izquierda | 6 céntimos | «0,06 €» | Unitaria |
| U-EUR-02 | Separador de miles en el importe máximo | 12.099.999.999 céntimos | «120.999.999,99 €» | Unitaria |
| U-EUR-03 | Texto con precio válido | `149,90` e IVA 21 | «Precio con IVA: 181,38 €» | Unitaria |
| U-EUR-04 | Texto con precio no válido | `1,999` e IVA 21 | «Precio con IVA: —» | Unitaria |

### 2.2 Regla con validación · Precio de coste y de venta (`validarPrecio`)

**Regla** (la misma en la app y en la API):

- es **obligatorio**;
- tiene **de 1 a 8 cifras enteras** y **0, 1 o 2 decimales**;
- en la app se acepta **coma o punto** como separador decimal, y se ignoran
  los espacios del principio y del final;
- tiene que ser **mayor que 0**.

Mensajes de la app: «Campo obligatorio.», «Número con 2 decimales como máximo,
por ejemplo 149,90.» y «Debe ser mayor que 0.». La API responde **400** con el
nombre del campo en `message` (por ejemplo `precioVenta: …`).

| Id | Clase o límite | Entrada | Resultado esperado | Tipo de prueba |
|---|---|---|---|---|
| U-PRE-01 | Clase válida: entero | `149` | Válido | Unitaria |
| U-PRE-02 | Clase válida: punto y 2 decimales | `149.90` | Válido | Unitaria |
| U-PRE-03 | Clase válida: coma y 2 decimales | `149,90` | Válido | Unitaria |
| U-PRE-04 | Clase válida: 1 decimal | `149,9` | Válido | Unitaria |
| U-PRE-05 | Clase válida: espacios alrededor | ` 12,50 ` | Válido | Unitaria |
| U-PRE-06 | Límite inferior del valor (válido) | `0,01` | Válido | Unitaria · API (API-PRE-01) |
| U-PRE-07 | Límite inferior del valor: vecino no válido | `0,00` | «Debe ser mayor que 0.» | Unitaria |
| U-PRE-08 | Clase no válida: cero | `0` | «Debe ser mayor que 0.» | Unitaria · API (API-PRE-02) |
| U-PRE-09 | Límite de decimales (válido) | `1,99` | Válido | Unitaria |
| U-PRE-10 | Límite de decimales: vecino no válido | `1,999` | «Número con 2 decimales…» | Unitaria · API (API-PRE-03) |
| U-PRE-11 | Límite de cifras enteras (válido) | `99999999,99` | Válido | Unitaria |
| U-PRE-12 | Límite de cifras enteras: vecino no válido | `100000000` | «Número con 2 decimales…» | Unitaria · API (API-PRE-04) |
| U-PRE-13 | Clase no válida: vacío | `` | «Campo obligatorio.» | Unitaria · Componente (C-FRM-01) |
| U-PRE-14 | Clase no válida: solo espacios | `   ` | «Campo obligatorio.» | Unitaria |
| U-PRE-15 | Clase no válida: negativo | `-5` | «Número con 2 decimales…» | Unitaria |
| U-PRE-16 | Clase no válida: letras | `12a` | «Número con 2 decimales…» | Unitaria |
| U-PRE-17 | Clase no válida: separador de miles | `1.000,50` | «Número con 2 decimales…» | Unitaria |
| U-PRE-18 | Clase no válida: separador sin decimales | `12,` | «Número con 2 decimales…» | Unitaria |
| U-PRE-19 | Clase no válida: sin valor | `null` | «Campo obligatorio.» | Unitaria |
| U-PRE-20 | Paso a céntimos (`leerPrecioEnCentimos`) | `149,90` · `149.9` · ` 8,5 ` · `149` | 14990 · 14990 · 850 · 14900 | Unitaria |
| U-PRE-21 | Paso a céntimos de un texto que no es un precio | `12a` | `FormatException` | Unitaria |

Pruebas de API de esta regla (con el resto de campos válidos, `POST /api/productos`):

| Id | Envío | Esperado |
|---|---|---|
| API-PRE-01 | `precioVenta: 0.01` | 201 y `precioVenta` = 0.01 en la respuesta |
| API-PRE-02 | `precioVenta: 0` | 400 y `message` contiene `precioVenta` |
| API-PRE-03 | `precioVenta: 1.999` | 400 y `message` contiene `precioVenta` |
| API-PRE-04 | `precioCoste: 100000000` | 400 y `message` contiene `precioCoste` |

### 2.3 Pruebas de componente del formulario (API simulada con `MockClient`)

| Id | Caso | Esperado |
|---|---|---|
| C-FRM-01 | Pulsar «Guardar» con el precio de venta vacío | Se ve «Campo obligatorio.» bajo el campo |
| C-FRM-02 | Pulsar «Guardar» con un precio de `1,999` | Se ve el error de formato y el `MockClient` ha recibido **0 peticiones** |
| C-FRM-03 | Datos válidos, pero la API simulada responde 400 con `message` | Se muestra ese `message` en un aviso (SnackBar) y la pantalla no se cierra |

### 2.4 Otras validaciones del formulario

Al separar la lógica de la pantalla (ejercicio 2), estas validaciones también
han pasado a `lib/modelo/` y tienen sus pruebas:

| Id | Clase o límite | Entrada | Resultado esperado | Tipo de prueba |
|---|---|---|---|---|
| U-TXT-01 | Obligatorio: vacío, solo espacios o sin valor | `` · `   ` · `null` | «Campo obligatorio.» | Unitaria |
| U-TXT-02 | SKU: límite de longitud (válido) | 30 caracteres | Válido | Unitaria |
| U-TXT-03 | SKU: vecino no válido | 31 caracteres | «Máximo 30 caracteres.» | Unitaria |
| U-TXT-04 | Los espacios de los extremos no cuentan | 30 caracteres con espacios alrededor | Válido | Unitaria |
| U-TXT-05 | Descripción opcional: vacía, límite y vecino | vacía · 500 · 501 caracteres | Válido · Válido · «Máximo 500 caracteres.» | Unitaria |
| U-STK-01 | Stock mínimo: límite inferior (válido) | `0` | Válido | Unitaria |
| U-STK-02 | Stock mínimo: vecino no válido | `-1` | «Número entero de 0 en adelante.» | Unitaria |
| U-STK-03 | Clases no válidas: decimales, letras, vacío o sin valor | `2,5` · `cinco` · `` · `null` | «Número entero de 0 en adelante.» | Unitaria |
| U-STK-04 | Clase válida: entero positivo con espacios | ` 5 ` | Válido | Unitaria |

---

## 3. Ciclo de vida: CRUD completo con sus errores

Mi paquete **no tiene estados** (los productos solo pasan de activos a dados de
baja, sin más transiciones). Según la rúbrica, el ciclo de vida se sustituye por
el **CRUD completo con sus errores**. Datos semilla usados: categoría 1
«Informática» (tiene productos) y producto 2 `MON-024`.

### 3.1 Categorías

| Id | Operación | Caso | Esperado |
|---|---|---|---|
| API-CAT-01 | `GET /api/categorias` | Listar | 200 y las 3 categorías semilla con `numProductos` |
| API-CAT-02 | `POST /api/categorias` | Nombre nuevo | 201 y la categoría creada con `id` |
| API-CAT-03 | `POST /api/categorias` | Nombre vacío | 400 y `message` contiene `nombre` |
| API-CAT-04 | `POST /api/categorias` | Nombre de 81 caracteres (límite 80) | 400 |
| API-CAT-05 | `POST /api/categorias` | Nombre repetido con otras mayúsculas (`periféricos`) | 409 «Ya existe una categoría con el nombre…» |
| API-CAT-06 | `GET /api/categorias/999999` | No existe | 404 «Categoría no encontrada con ID: 999999» |
| API-CAT-07 | `PUT /api/categorias/{id}` | Cambiar descripción | 200 y datos nuevos |
| API-CAT-08 | `PUT /api/categorias/{id}` | Ponerle el nombre de otra categoría | 409 |
| API-CAT-09 | `DELETE /api/categorias/{id}` | Categoría sin productos | 204; después, `GET` → 404 |
| API-CAT-10 | `DELETE /api/categorias/1` | Categoría con productos | 409 «No se puede borrar la categoría Informática: tiene N producto(s)» |
| API-CAT-11 | `DELETE /api/categorias/999999` | No existe | 404 |

### 3.2 Productos

| Id | Operación | Caso | Esperado |
|---|---|---|---|
| API-PRO-01 | `POST /api/productos` | Datos válidos | 201, `stockActual` = 0, `activo` = true, `bajoMinimo` según `stockMinimo` |
| API-PRO-02 | `POST /api/productos` | SKU repetido con otras mayúsculas (`mon-024`) | 409 «Ya existe un producto con el SKU mon-024» |
| API-PRO-03 | `POST /api/productos` | `categoriaId` que no existe | 404 «Categoría no encontrada…» |
| API-PRO-04 | `POST /api/productos` | Sin `categoriaId` | 400 |
| API-PRO-05 | `POST /api/productos` | `iva: 7` | 400 y `message` contiene `iva` |
| API-PRO-06 | `GET /api/productos/2` | Existe | 200 y `sku` = `MON-024` |
| API-PRO-07 | `GET /api/productos/999999` | No existe | 404 «Producto no encontrado con ID: 999999» |
| API-PRO-08 | `GET /api/productos/sku/mon-024` | Busca sin distinguir mayúsculas | 200 y `id` = 2 |
| API-PRO-09 | `GET /api/productos?q=monitor` | Búsqueda por nombre | 200 y todos los resultados contienen «monitor» en el nombre o el SKU |
| API-PRO-10 | `PUT /api/productos/{id}` | Cambiar precio | 200 y precio nuevo; `stockActual` no cambia |
| API-PRO-11 | `PUT /api/productos/{id}` | Ponerle el SKU de otro producto | 409 |
| API-PRO-12 | `PUT /api/productos/999999` | No existe | 404 |
| API-PRO-13 | `DELETE /api/productos/{id}` | Baja lógica | 204; después, `GET` → 200 con `activo` = false |
| API-PRO-14 | `DELETE /api/productos/999999` | No existe | 404 |

### 3.3 Peticiones simultáneas

| Id | Caso | Esperado |
|---|---|---|
| API-CON-01 | 6 altas de producto a la vez con el mismo SKU | Una 201 y cinco 409; solo existe un producto |
| API-CON-02 | 6 altas de categoría a la vez con el mismo nombre | Una 201 y cinco 409; solo existe una categoría |

API-CON-02 encontró un defecto: cuando dos altas pasaban a la vez la
comprobación de duplicados, la clave única de MySQL rechazaba la segunda y la API
respondía **500** en lugar de **409**. Se corrigió en `CategoriaService` y
`ProductoService`, que tenía el mismo problema.

---

## 4. Umbrales de aceptación

Los mismos valores están en [`rendimiento/paquete-a/umbrales.json`](../../rendimiento/paquete-a/umbrales.json).

| Prueba | Umbral | Justificación con datos de mi paquete |
|---|---|---|
| `GET /api/productos/{id}` · p95 | **≤ 300 ms** (carga normal y hora punta) | Es la petición que hace Ventas por **cada línea** de un pedido (I2), una detrás de otra, con un **timeout de 3 s** por llamada. Un pedido típico de Meseta tiene hasta 10 líneas: 10 × 300 ms = 3 s de espera total para el comercial, que es lo máximo razonable para guardar un pedido. Además deja 10 veces de margen frente al timeout, para que nunca salte el 503. |
| `GET /api/productos?q=` (búsqueda) · p95 | **≤ 800 ms** | La usa el personal de almacén desde la tablet mientras prepara pedidos. Devuelve una lista (hasta 2.000 productos sin filtro), por eso se le permite más que a la consulta de un solo producto. Por encima de 1 s el operario percibe que la app «se queda pensando» y vuelve a pulsar. |
| `POST /api/productos` · p95 | **≤ 1.000 ms** | Solo la usa Compras, unas 10 veces al día y sin prisa. Tiene que comprobar que el SKU no existe y guardar en MySQL, así que es lógico que sea **menos estricto que los GET** (no al revés). Por encima de 1 s el usuario duda de si se ha guardado y pulsa «Guardar» otra vez. |
| Porcentaje de errores (carga normal y hora punta) | **≤ 0,1 %** | Si `GET /api/productos/{id}` falla, Ventas no puede crear el pedido. Con un 0,1 % (1 de cada 1.000 peticiones) y pedidos de unas 5 líneas, aproximadamente 1 de cada 200 pedidos tendría que repetirse, lo que es aceptable porque Ventas muestra un mensaje claro y el comercial reintenta. Un 0,5 % ya serían 1 de cada 40 pedidos: demasiados en hora punta. |
| Rendimiento mínimo en hora punta | **≥ 10 peticiones/s** | 20 usuarios a la vez, con una petición cada 5 s de media cada uno = 4 peticiones/s. Se exige 2,5 veces esa cifra para que un pico (varios pedidos grandes a la vez) no colapse el servicio. |
| Prueba de estrés | Sin umbral propio: se suben usuarios hasta incumplir uno de los anteriores | Sirve para saber cuánto margen hay sobre los 20 usuarios de la hora punta. |
| Flutter · listado de productos en modo *profile* | **Tiempo medio de fotograma ≤ 16 ms** y **ningún fotograma > 50 ms** | Las tablets del almacén funcionan a 60 Hz: para que el desplazamiento por el listado sea fluido, cada fotograma tiene que dibujarse en 16 ms o menos. Un fotograma de más de 50 ms se nota como un salto mientras el operario busca un producto. Se mide con el catálogo de 2.000 productos. |
| Lighthouse sobre Swagger UI · accesibilidad | **≥ 85** | Swagger UI no es una pantalla de usuario final: la usan los grupos de Ventas y Compras y el profesor para probar mi API. Es una herramienta de terceros que no puedo modificar, así que no se exige la nota máxima, pero sí que se pueda usar con teclado y lector de pantalla. |
| Lighthouse sobre Swagger UI · buenas prácticas | **≥ 90** | Lo que mide (errores de consola, bibliotecas inseguras, HTTPS) depende sobre todo de mi configuración de springdoc, que sí controlo. |
| ZAP · alertas de nivel alto | **0** (todas FAIL) | Mi API no tiene autenticación por diseño de la práctica (guía, apartado 3.1): un fallo grave en ella es accesible para cualquiera de la red interna. |
| ZAP · alertas de nivel medio | WARN, salvo las justificadas como IGNORE en `zap-reglas.tsv` | Se revisan una a una; ninguna media se ignora sin un motivo concreto del proyecto. |
| Cobertura de líneas de `lib/modelo/` (ejercicio 2) | **≥ 90 %** | Son funciones puras y pequeñas (`validarPrecio`, `precioConIva`) que se pueden probar sin pantalla ni servidor. Un fallo en ellas da precios mal calculados (riesgo R1), así que deben estar cubiertas casi al completo. |

### 4.1 Cobertura de la lógica

- **Por qué 90 % y no menos:** en `lib/modelo/` está el cálculo del precio con
  IVA y la validación de los precios que Ventas copia en sus pedidos. Son unas
  40 líneas: con un 90 % solo podrían quedar sin probar unas 4, menos que el
  cuerpo de cualquiera de las dos reglas principales.
- **Por qué no se exige el 100 %:** para que añadir una línea defensiva que no
  se puede provocar desde el formulario no ponga en rojo la ejecución.
- **Por qué solo `lib/modelo/`:** las pantallas y los servicios se comprueban
  con pruebas de componente y, en el ejercicio 3, de API y E2E.
- **Líneas sin cubrir:** ninguna al cerrar el ejercicio 2. Si aparece alguna,
  sale en rojo en `informes/flutter/cobertura/index.html` y se explica aquí.

El porcentaje exacto lo calcula `dart run tool/pruebas.dart` (desde
`inventario-app/inventario_app/`), que termina con código 1 si no llega al umbral
o si falla alguna prueba.

---

## 5. Matriz de trazabilidad

Cada requisito de mi paquete con las pruebas que lo cubren. Las pruebas se
programan en los ejercicios 2 (`U-`, `C-`) y 3 (`API-`, `E2E-`), y su nombre en
el código empieza por este identificador.

| Requisito | Descripción | Pruebas | Estado |
|---|---|---|---|
| REQ-A01 | El precio con IVA se calcula con redondeo comercial a 2 decimales | U-IVA-01 a U-IVA-09, U-EUR-01 a U-EUR-04, C-IVA-01 | Hecho |
| REQ-A02 | El cálculo del precio con IVA rechaza precios e IVA no válidos | U-IVA-10 a U-IVA-15 | Hecho |
| REQ-A03 | Los precios son obligatorios, mayores que 0 y con hasta 8 cifras enteras y 2 decimales | U-PRE-01 a U-PRE-21, API-PRE-01 a API-PRE-04 | Hecho |
| REQ-A04 | El formulario no envía nada si hay errores de validación | C-FRM-01, C-FRM-02 | Hecho |
| REQ-A05 | El formulario muestra el mensaje de la API cuando responde 400 | C-FRM-03 | Hecho |
| REQ-A06 | El IVA solo puede ser 4, 10 o 21 | API-PRO-05, U-IVA-13 a U-IVA-15 | Hecho |
| REQ-A07 | El SKU es único sin distinguir mayúsculas | API-PRO-02, API-PRO-11, API-CON-01 | Hecho |
| REQ-A08 | El producto debe tener una categoría existente | API-PRO-03, API-PRO-04 | Hecho |
| REQ-A09 | Un producto nuevo se crea activo y con stock 0 | API-PRO-01 | Hecho |
| REQ-A10 | Modificar un producto no cambia su stock | API-PRO-10 | Hecho |
| REQ-A11 | La baja de un producto es lógica | API-PRO-13, E2E-02 | Hecho |
| REQ-A12 | Consultar un producto por id o SKU; 404 si no existe | API-PRO-06 a API-PRO-08, API-PRO-12, API-PRO-14 | Hecho |
| REQ-A13 | Buscar productos por nombre o SKU | API-PRO-09, E2E-01 | Hecho |
| REQ-A14 | Nombre de categoría obligatorio, de 80 caracteres como máximo y único | API-CAT-02 a API-CAT-05, API-CAT-08, API-CON-02 | Hecho |
| REQ-A15 | No se borra una categoría con productos | API-CAT-10 | Hecho |
| REQ-A16 | CRUD de categorías con 404 si no existe | API-CAT-01, API-CAT-06, API-CAT-07, API-CAT-09, API-CAT-11 | Hecho |
| REQ-A17 | Un doble clic en «Guardar» no crea dos productos | E2E-03 | Hecho |
| REQ-A18 | Alta de producto de principio a fin desde la app | E2E-01 | Hecho |
| REQ-A19 | Tiempos y errores dentro de los umbrales del apartado 4 | JM-01 (normal), JM-02 (hora punta), JM-03 (estrés) | Pendiente (ej. 4) |
| REQ-A20 | SKU y nombre obligatorios, y textos con longitud máxima | U-TXT-01 a U-TXT-05 | Hecho |
| REQ-A21 | El stock mínimo es un número entero de 0 en adelante | U-STK-01 a U-STK-04 | Hecho |

Recorridos E2E (ejercicio 3): **E2E-01** dar de alta un producto y
encontrarlo con el buscador; **E2E-02** dar de baja un producto y comprobar que
desaparece de los activos; **E2E-03** pulsar dos veces «Guardar» y comprobar que
solo se envía un alta y se crea un producto. Esta última falla (2 altas enviadas)
si se quita del formulario la protección `_guardando`.

La columna «Estado» se actualiza al terminar cada ejercicio. La trazabilidad
estará completa cuando todos los identificadores existan en el código.
