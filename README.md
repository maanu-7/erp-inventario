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

_Última actualización: 14 de diciembre de 2026._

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
| Paquete C (bajo mínimo, valoración e I8) | [`docs/paquete-c/README.md`](docs/paquete-c/README.md) · [integración](docs/paquete-c/integracion.md) · [colección Bruno](docs/bruno/inventario-c/README.md) |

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
│   ├── openapi.yaml      # Contrato de la API
│   └── postman.json      # Pendiente si el profesor exige Postman
├── docker-compose.yml    # (Sprint 2)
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
| `DB_USER` | `inventario` | Usuario de la base de datos |
| `DB_HOST` | `localhost` | Servidor de MySQL |
| `DB_PORT` | `3306` | Puerto de MySQL |
| `DB_NAME` | `inventario` | Nombre de la base de datos |

### Docker

_Se completará en el Sprint 2._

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
