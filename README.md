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

_Última actualización: 11 de diciembre de 2026._

### Sprint 0 · Análisis, diseño y contrato

| Tarea | Responsable | Estado |
|---|---|---|
| Repositorio, ramas y tablero de GitHub Projects | @maanu-7 | ✅ Hecho |
| Roles comunicados al profesor | @maanu-7 | ✅ Hecho |
| Contrato OpenAPI (`docs/openapi.yaml` + versión Word) | @maanu-7 · @Pacitochocolatero · @Oli358 | ✅ Hecho (v1.0 + ajustes G3/G4) |
| Validar el contrato con G3 (Ventas) y G4 (Compras) y congelarlo | @Oli358 | 🔄 G3 aprobado; falta confirmación de G4, subirlo a `erp-integracion/contratos/` y congelarlo (#6) |
| Datos semilla (`data.sql`) | @Oli358 | ✅ Hecho |
| UML: diagrama de clases y de casos de uso | @maanu-7 | ✅ Hecho |
| UML: diagrama de secuencia «Ventas registra una SALIDA» | @Pacitochocolatero | 🔄 PR #26 abierto, con cambios solicitados (idempotencia y mensaje de inactivo) |
| UML: diagrama de estados del stock | @Oli358 | ✅ Hecho |
| Análisis de ERPs: Dolibarr + comparativa | @Oli358 | ✅ Hecho (PR #23 fusionado; #11 cerrado) |
| Análisis de ERPs: Odoo | @Drassxv | ⏳ Pendiente (#10) |
| Análisis de ERPs: SAP Business One | @Pacitochocolatero | ⏳ Pendiente (#16) |
| Esqueleto del backend (Spring Boot) | @Drassxv | 🔄 PR #22 abierto, con cambios solicitados (test/config) |
| Esqueleto de la app Flutter | @Drassxv | ⏳ Pendiente (#13) |
| `GlobalExceptionHandler` y `application.properties` | @Pacitochocolatero · @Drassxv | ⏳ Pendiente (#14) |

**PRs abiertos:** #22 (esqueleto del backend) y #26 (diagrama de secuencia), ambos con cambios solicitados.

El seguimiento diario está en el [tablero del proyecto](https://github.com/users/maanu-7/projects/1).

## Documentación

| Documento | Ubicación |
|---|---|
| Contrato de la API | [`docs/openapi.yaml`](docs/openapi.yaml) · [versión Word](docs/Contrato_API_Inventario.docx) |
| Análisis de ERPs | [`docs/analisis/README.md`](docs/analisis/README.md) · [Dolibarr](docs/analisis/dolibarr.md) · [comparativa](docs/analisis/comparativa-erp.md) |
| Datos semilla | [`docs/datos-semilla.md`](docs/datos-semilla.md) · [`data.sql`](inventario-service/src/main/resources/data.sql) |
| Diagrama de clases | [`docs/uml/diagrama-clases.puml`](docs/uml/diagrama-clases.puml) · [imagen](docs/uml/diagrama-clases.png) |
| Diagrama de casos de uso | [`docs/uml/diagrama-casos-uso.puml`](docs/uml/diagrama-casos-uso.puml) · [imagen](docs/uml/diagrama-casos-uso.png) |
| Diagrama de estados del stock | [`docs/uml/diagrama-estados-stock.puml`](docs/uml/diagrama-estados-stock.puml) · [imagen](docs/uml/diagrama-estados-stock.png) |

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
│   ├── bruno/            # Colección Bruno (paquete C, pendiente de integrar)
│   ├── openapi.yaml      # Contrato de la API
│   └── postman.json      # Pendiente si el profesor exige Postman
├── docker-compose.yml    # (Sprint 2)
└── .env.example
```

## Cómo ejecutar

_Se completará en el Sprint 1 (local) y Sprint 2 (Docker)._

## Flujo de trabajo con Git

- `main`: versión estable, solo se actualiza mediante pull request.
- `develop`: integración del grupo.
- `feature/<nombre>`: una rama por tarea, que se fusiona en `develop` con pull request revisado por el compañero.
- Commits con Conventional Commits: `feat:`, `fix:`, `docs:`, `test:`, `chore:`…

## Uso de asistentes de IA

| Herramienta | Para qué |
|---|---|
| Claude | Explicación de la guía, planificación del trabajo y estructura inicial del repositorio. |
| OpenCode / DeepSeek | Revisión del contrato, análisis de Dolibarr, apoyo en documentación y pruebas. |
