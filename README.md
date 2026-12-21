# erp-inventario · Módulo de Inventario (Grupo 2)

Módulo de **gestión de almacén** del ERP «Meseta»: catálogo de productos, categorías,
movimientos de stock (entrada / salida / ajuste), alertas de bajo mínimo y valoración del inventario.

| Parte | Tecnología | Puerto |
|---|---|---|
| `inventario-service` (API REST) | Java 21 · Spring Boot 3 · Maven | 8082 |
| `inventario-db` | MySQL 8.4 | 3306 (interno) |
| `inventario-app` (frontal) | Flutter 3 (Android + web con Nginx) | 8092 |

## Equipo y roles

| Miembro | Paquetes | Rol |
|---|---|---|
| [@maanu-7](https://github.com/maanu-7) | A (categorías y productos) | Coordinación · Integración |
| [@Pacitochocolatero](https://github.com/Pacitochocolatero) | B (movimientos de stock) | Calidad y documentación |
| [@Oli358](https://github.com/Oli358) | C (bajo mínimo, valoración, I8) | Datos · Integración con Compras |
| [@Drassxv](https://github.com/Drassxv) | D (estadísticas, CORS, Docker) | DevOps |

## Integraciones

| Código | Dirección | Endpoint |
|---|---|---|
| I2 | Ventas → Inventario | `GET /api/productos/{id}` · `POST /api/movimientos` |
| I4 | Compras → Inventario | `GET /api/productos/bajo-minimo` · `POST /api/movimientos` |
| I8 | Inventario → Compras | `GET /api/catalogo?productoId=` |

## Estado del proyecto

_Última actualización: 21 de diciembre de 2026._

### Sprint 0 · Análisis, diseño y contrato

| Tarea | Responsable | Estado |
|---|---|---|
| Repositorio, ramas y tablero de GitHub Projects | @maanu-7 | ✅ Hecho |
| Roles comunicados al profesor | @maanu-7 | ✅ Hecho |
| Contrato OpenAPI (`docs/openapi.yaml` + versión Word) | @maanu-7 · @Pacitochocolatero · @Oli358 | ✅ Hecho (v1.0 + ajustes G3/G4) |
| Validar el contrato con G3 (Ventas) y G4 (Compras) y congelarlo | @Oli358 | ✅ Contrato v1.0 congelado (G3 y G4 confirmados). El traslado a `erp-integracion/contratos/` se hará al final, cuando el profesor cree el repositorio común (#6) |
| Datos semilla (`data.sql`) | @Oli358 | ✅ Hecho |
| UML: diagrama de clases y de casos de uso | @maanu-7 | ✅ Hecho |
| UML: diagrama de secuencia «Ventas registra una SALIDA» | @Pacitochocolatero | ✅ Hecho (PR #26 fusionado; #9 cerrado) |
| UML: diagrama de estados del stock | @Oli358 | ✅ Hecho |
| Análisis de ERPs: Dolibarr + comparativa | @Oli358 | ✅ Hecho (PR #23 fusionado; #11 cerrado) |
| Análisis de ERPs: Odoo | @Drassxv | ✅ Hecho (PR #30 fusionado; #10 cerrado) |
| Análisis de ERPs: SAP Business One | @Pacitochocolatero | ✅ Hecho (PR #28 fusionado; #16 cerrado) |
| Esqueleto del backend (Spring Boot) | @Drassxv | ✅ Hecho (PR #22 fusionado; #12 cerrado) |
| Esqueleto de la app Flutter | @Drassxv | ✅ Hecho (PR #31 fusionado; #13 cerrado) |
| `GlobalExceptionHandler` y `application.properties` | @Pacitochocolatero · @Drassxv | ✅ Hecho (PR #32 fusionado; #14 cerrado) |

Todas las tareas de esta tabla están fusionadas en `develop`. El entregable con los análisis de ERPs es [`docs/analisis.pdf`](docs/analisis.pdf).

### Sprint 1 · Núcleo del módulo

Objetivo: backend con entidades, reglas de negocio y API REST completa sobre su propia base de datos, pantallas de gestión, tests y colección Postman. Se entrega al final de la semana 3 con la etiqueta `v0.1` y una demo del módulo aislado (E2).

| Tarea | Responsable | Estado |
|---|---|---|
| A · Entidades `Categoria` y `Producto` con sus repositorios | @maanu-7 | ✅ Hecho (PR #34 fusionado) |
| A · CRUD de categorías y productos (backend) | @maanu-7 | ✅ Hecho (PR #35 fusionado; #36 cerrado) |
| A · Prueba con MySQL y cómo ejecutar el backend | @maanu-7 | ✅ Hecho (PR #50 fusionado; #45 cerrado) |
| A · App: lista y formulario de productos | @maanu-7 | ✅ Hecho (PR #56 fusionado; #37 cerrado) |
| B · Movimientos de stock (backend) | @Pacitochocolatero | ✅ Hecho (PR #58 fusionado; #38 cerrado) |
| B · App: registrar movimientos e historial | @Pacitochocolatero | ✅ Hecho (PR #59 fusionado; #39 cerrado) |
| C · Bajo mínimo, valoración y proveedores I8 (backend) | @Oli358 | ✅ Hecho (PR #49 fusionado; #40 cerrado) |
| C · App: alertas de stock y detalle de producto | @Oli358 | ✅ Hecho (PR #51 fusionado; #41 cerrado) |
| D · App: navegación, tema, cliente HTTP y ajustes | @Drassxv | ✅ Hecho (PR #53 fusionado; #42 cerrado) |
| D · CORS para Flutter Web | @Drassxv | ✅ Hecho (PR #52 fusionado; #43 cerrado) |
| Colección Postman (`docs/postman.json`) | @Pacitochocolatero | ✅ Hecho (PR #62 fusionado; #44 cerrado) |
| Ampliar el capítulo de Odoo y regenerar `analisis.pdf` | @Drassxv · @maanu-7 | ✅ Hecho (PR #54 y #55 fusionados; #48 cerrado) |
| Entrega E2: etiqueta `v0.1` y demo | @maanu-7 | ✅ Hecho (release `v0.1` con APK; #46 cerrado) |

Los cuatro paquetes están fusionados en `develop` y pasan todos los tests (73 del backend y 40 de la app).

### Sprint 2 · Integración, BI, Docker y entrega

| Tarea | Responsable | Estado |
|---|---|---|
| D · Docker: MySQL, backend y app con Docker Compose | @Drassxv | ✅ Hecho (PR #60 fusionado) |
| D · Estadísticas backend (`GET /api/estadisticas`) | @Drassxv | ✅ Hecho (PR #65 fusionado) |
| D · Cuadro de mando Flutter con `fl_chart` | @Drassxv | ✅ Hecho (PR #66 fusionado) |
| C · Integración I8 con Compras (`ComprasClient`, timeout 3 s, 503) | @Oli358 | ✅ Hecho (PR #49 fusionado) |
| Ajustes de entrega: HTTP Android, CORS del portal y `SERVER_PORT` | @Oli358 | ✅ Hecho (PR #63 fusionado) |
| Colección Postman verificada contra backend limpio (24/24) | @Oli358 · @Pacitochocolatero | ✅ Hecho (PR #62 fusionado) |
| Manuales de instalación y usuario (PDF, HTML y capturas) | @Oli358 | ✅ Hecho (PR #64) |
| Release `v0.1` con APK Android | @Oli358 · @maanu-7 | ✅ Publicada |

El seguimiento diario está en el [tablero del proyecto](https://github.com/users/maanu-7/projects/1).

## Documentación

| Documento | Ubicación |
|---|---|
| Contrato de la API | [`docs/openapi.yaml`](docs/openapi.yaml) · [versión Word](docs/Contrato_API_Inventario.docx) |
| Análisis de ERPs | [`docs/analisis.pdf`](docs/analisis.pdf) (entregable) · [`docs/analisis/README.md`](docs/analisis/README.md) · [Odoo](docs/analisis/odoo.md) · [Dolibarr](docs/analisis/dolibarr.md) · [SAP Business One](docs/analisis/sap-business-one.md) · [comparativa](docs/analisis/comparativa-erp.md) |
| Datos semilla | [`docs/datos-semilla.md`](docs/datos-semilla.md) · [`data.sql`](inventario-service/src/main/resources/data.sql) |
| Diagrama de clases | [`docs/uml/diagrama-clases.puml`](docs/uml/diagrama-clases.puml) · [imagen](docs/uml/diagrama-clases.png) |
| Diagrama de casos de uso | [`docs/uml/diagrama-casos-uso.puml`](docs/uml/diagrama-casos-uso.puml) · [imagen](docs/uml/diagrama-casos-uso.png) |
| Diagrama de estados del stock | [`docs/uml/diagrama-estados-stock.puml`](docs/uml/diagrama-estados-stock.puml) · [imagen](docs/uml/diagrama-estados-stock.png) |
| Diagrama de secuencia | [`docs/uml/diagrama-secuencia.puml`](docs/uml/diagrama-secuencia.puml) · [imagen](docs/uml/diagrama-secuencia.png) |
| Paquete C (bajo mínimo, valoración e I8) | [`docs/paquete-c/README.md`](docs/paquete-c/README.md) · [integración](docs/paquete-c/integracion.md) · [defensa](docs/paquete-c/defensa.md) · [colección Bruno](docs/bruno/inventario-c/README.md) |
| Manual de instalación | [`docs/manual-instalacion.pdf`](docs/manual-instalacion.pdf) · [fuente HTML](docs/manuales/manual-instalacion.html) |
| Manual de usuario | [`docs/manual-usuario.pdf`](docs/manual-usuario.pdf) · [fuente HTML](docs/manuales/manual-usuario.html) · [capturas](docs/manuales/capturas/) |
| Colección Postman | [`docs/postman.json`](docs/postman.json) (24 peticiones con tests automáticos) |

Los diagramas se escriben en PlantUML. Para regenerar las imágenes:

```bash
java -jar plantuml.jar -charset UTF-8 -tpng docs/uml/*.puml
```

## Estructura del repositorio

```
erp-inventario/
├── inventario-service/   # Backend Spring Boot
├── inventario-app/       # App Flutter
├── docs/
│   ├── uml/              # Diagramas (PlantUML + imagen)
│   ├── analisis/         # Análisis de ERPs y comparativa
│   ├── analisis.pdf      # Entregable con todos los análisis
│   ├── bruno/            # Colección Bruno (paquete C)
│   ├── diario/           # Diarios de trabajo individuales
│   ├── manuales/         # Fuentes HTML y capturas de los manuales
│   ├── manual-instalacion.pdf
│   ├── manual-usuario.pdf
│   ├── openapi.yaml      # Contrato de la API
│   └── postman.json      # Colección Postman
├── docker-compose.yml    # MySQL + backend + Flutter web
└── .env.example
```

## Cómo ejecutar

### Backend en local

Necesitas **JDK 21 o superior** y **MySQL 8** en el puerto 3306. Maven no hace falta: lo descarga el propio proyecto.

1. Crea la base de datos y su usuario (en MySQL Workbench, con `root`). Cambia `TU_CLAVE`:

   ```sql
   CREATE DATABASE inventario;
   CREATE USER 'inventario'@'localhost' IDENTIFIED BY 'TU_CLAVE';
   GRANT ALL PRIVILEGES ON inventario.* TO 'inventario'@'localhost';
   ```

2. Copia `.env.example` como `.env` en la raíz del repositorio y pon la misma contraseña en `DB_PASSWORD`. El `.env` no se sube a GitHub.

3. Arranca el servicio desde `inventario-service/`:

   ```powershell
   .\mvnw.cmd spring-boot:run
   ```

   En Linux o macOS: `./mvnw spring-boot:run`.

Al arrancar se crean las tablas y se cargan los [datos semilla](docs/datos-semilla.md). Si se reinicia, los datos no se duplican ni se pierden los cambios.

| Qué | Dirección |
|---|---|
| Estado del servicio | <http://localhost:8082/actuator/health> |
| Documentación de la API (Swagger) | <http://localhost:8082/swagger-ui.html> |
| Productos | <http://localhost:8082/api/productos> |

Los tests no necesitan MySQL: `.\mvnw.cmd test`.

### Variables de entorno

| Variable | Por defecto | Para qué |
|---|---|---|
| `DB_PASSWORD` | (obligatoria) | Contraseña del usuario de la base de datos |
| `DB_ROOT_PASSWORD` | (obligatoria en Docker Compose) | Contraseña inicial del administrador de MySQL |
| `API_BASE_URL` | `http://localhost:8082/api` | URL de la API que usa el navegador. Si la cambias en `.env`, reconstruye el frontal con `docker compose up -d --build inventario-app`. |
| `DB_USER` | `inventario` | Usuario de la base de datos |
| `DB_HOST` | `localhost` | Servidor de MySQL |
| `DB_PORT` | `3306` | Puerto de MySQL |
| `DB_NAME` | `inventario` | Nombre de la base de datos |
| `COMPRAS_SERVICE_URL` | `http://localhost:8084` | Servicio de Compras (G4), para la integración I8 |
| `CORS_ALLOWED_ORIGINS` | `http://localhost:8092,http://127.0.0.1:8092,http://localhost:8080` | Direcciones desde las que la app web puede llamar a la API, separadas por comas |
| `SERVER_PORT` | `8082` | Puerto del microservicio |

### App Flutter

Necesitas **Flutter 3** y el backend arrancado. Desde `inventario-app/inventario_app/`:

```powershell
flutter pub get
flutter run -d chrome --web-port=8092
```

El puerto 8092 es el que permite `CORS_ALLOWED_ORIGINS` en `.env.example`. Para Android, consulta `flutter devices` y ejecuta `flutter run -d <id>`.

La app se conecta a `http://localhost:8082/api`. En el emulador de Android hay que cambiarla a `http://10.0.2.2:8082/api` en **Ajustes**, que la guarda en el dispositivo. En un móvil físico se usa la IP LAN del PC, siempre que la API sea accesible desde su red: con el `docker-compose.yml` actual (puertos publicados en `127.0.0.1`) la demo con Compose está pensada para el propio equipo; para un móvil hay que exponer el puerto en la red (por ejemplo `"8082:8082"` en el compose) o arrancar el backend local.

Los tests no necesitan el backend: `flutter test`.

### Docker

Con Docker y Docker Compose v2 puedes ejecutar MySQL, Spring Boot y Flutter Web sin instalar Java ni Flutter en tu equipo. Ejecuta los comandos desde la raíz del repositorio.

#### Primer arranque

1. Si aún no tienes un archivo `.env`, copia `.env.example` como `.env`. En PowerShell puedes usar `Copy-Item .env.example .env`.
2. Sustituye los valores de ejemplo de `DB_PASSWORD` y `DB_ROOT_PASSWORD` por contraseñas distintas antes del primer arranque. Mantén el archivo `.env` fuera de Git.
3. Construye las imágenes, arranca los servicios y consulta su estado.

```sh
docker compose up -d --build
docker compose ps
```

En una prueba sin caché, la primera compilación descargó unos 2 GB y tardó unos 25 minutos. El tiempo depende del equipo y de la conexión.

La imagen del frontal usa Flutter 3.38.7 e incorpora `API_BASE_URL` al compilar la web. Cuando los tres servicios indiquen `healthy`, abre la [aplicación web](http://localhost:8092/). Puedes comprobar que [Spring Boot](http://localhost:8082/actuator/health) devuelve `UP` y consultar los [productos](http://localhost:8082/api/productos) y [movimientos](http://localhost:8082/api/movimientos).

Si algún servicio falla, consulta sus mensajes con `docker compose logs --tail 50`. Comprueba también que los puertos 8082 y 8092 estén libres.

#### Conexiones y datos

- Spring Boot se conecta a MySQL en `inventario-db:3306` dentro de la red de Docker. La configuración base no publica MySQL en el equipo anfitrión.
- Para la integración con Compras, configura `COMPRAS_SERVICE_URL` en `.env` con una dirección accesible desde el contenedor de Spring Boot. Si Compras se ejecuta en el equipo anfitrión con Docker Desktop, usa `http://host.docker.internal:8084`. Dentro del contenedor, `localhost` apunta al propio contenedor.
- La configuración base guarda los datos de MySQL en el volumen `inventario_data`. Para detener los servicios y conservar los datos, ejecuta `docker compose down`. Evita `docker compose down -v` si quieres conservar el volumen gestionado por Compose.
- Para volver a arrancar, usa `docker compose up -d`. Si has cambiado el código, añade `--build`.

### Release y APK

La release [`v0.1`](https://github.com/maanu-7/erp-inventario/releases/tag/v0.1) incluye el APK Android `inventario-app-v0.1.apk`, compilado desde `develop` con el cuadro de mando final y el permiso de tráfico HTTP local. Para instalarlo, descarga el APK, permite la instalación desde orígenes desconocidos y ábrelo en el emulador o móvil. La URL de la API se puede cambiar en **Ajustes**: en el emulador usa `http://10.0.2.2:8082/api`.

## Flujo de trabajo con Git

- `main`: versión estable, solo se actualiza mediante pull request.
- `develop`: integración del grupo.
- `feature/<nombre>`: una rama por tarea, que se fusiona en `develop` con pull request revisado por el compañero.
- Commits con Conventional Commits: `feat:`, `fix:`, `docs:`, `test:`, `chore:`…

## Uso de asistentes de IA

| Herramienta | Para qué |
|---|---|
| Claude | Explicación de la guía y planificación del trabajo. Apoyo en el contrato, los diagramas UML, el código y los tests del paquete A, la revisión de pull requests y la edición de `analisis.pdf`. |
| OpenCode / DeepSeek | Revisión del contrato, análisis de Dolibarr, apoyo en documentación y pruebas. |
| ChatGPT / Codex (OpenAI) | Apoyo en el análisis de Odoo, configuración del entorno de desarrollo, implementación de funcionalidades y pruebas del paquete D, resolución de errores y revisión de pull requests. |
