# Paquete C · Bajo mínimo, valoración e I8

Documentación del paquete C del módulo de Inventario (Grupo 2).

## Qué incluye

- `GET /api/productos/bajo-minimo`
- `GET /api/inventario/valoracion`
- `GET /api/productos/{id}/proveedores` (integración I8 con Compras)
- `ComprasClient` con timeout de 3 s y traducción a 503
- Pantallas Flutter de alertas, tarjeta de valoración y detalle de proveedores
- 19 tests de servicio, controlador, cliente de Compras y API con datos semilla
- Colección Bruno con las peticiones de C

## Endpoints

### `GET /api/productos/bajo-minimo`

Devuelve los productos activos con `stockActual < stockMinimo`.

```bash
curl http://localhost:8082/api/productos/bajo-minimo
```

Respuesta:

```json
[
  {
    "id": 2,
    "sku": "MON-024",
    "nombre": "Monitor 24\"",
    "categoriaId": 2,
    "categoriaNombre": "Periféricos",
    "precioCoste": 95.00,
    "precioVenta": 149.90,
    "iva": 21,
    "stockActual": 1,
    "stockMinimo": 5,
    "ubicacion": "A-03",
    "activo": true,
    "bajoMinimo": true
  }
]
```

### `GET /api/inventario/valoracion`

Valora el stock a precio de coste, en total y por categoría.

```bash
curl http://localhost:8082/api/inventario/valoracion
```

Con los datos semilla devuelve:

```json
{
  "generadoEn": "2026-12-10T13:00:00",
  "valorTotal": 8850.00,
  "unidadesTotales": 301,
  "porCategoria": [
    { "categoriaId": 1, "categoriaNombre": "Informática", "unidades": 12, "valor": 6600.00 },
    { "categoriaId": 2, "categoriaNombre": "Periféricos", "unidades": 81, "valor": 1330.00 },
    { "categoriaId": 3, "categoriaNombre": "Papelería", "unidades": 208, "valor": 920.00 }
  ]
}
```

### `GET /api/productos/{id}/proveedores`

Consulta a Compras mediante `GET /api/catalogo?productoId={id}`.

```bash
curl http://localhost:8082/api/productos/2/proveedores
```

- **200** con la lista de proveedores; puede ser una lista vacía.
- **404** si el producto no existe en Inventario.
- **503** si Compras no responde en 3 s.

Respuesta de ejemplo:

```json
[
  {
    "proveedorId": 1,
    "cif": "B12345678",
    "razonSocial": "Distrinfo Castilla",
    "proveedorNombre": "Distrinfo Castilla",
    "productoId": 2,
    "referenciaProveedor": "MON-024-DI",
    "precioCompra": 92.50,
    "plazoEntregaDias": 3,
    "preferente": true
  }
]
```

## Configuración

Variables de entorno principales:

| Variable | Uso |
|---|---|
| `SERVER_PORT` | Puerto del servicio; por defecto 8082 |
| `DB_HOST` | Host de MySQL; por defecto `localhost` |
| `DB_PORT` | Puerto de MySQL; por defecto `3306` |
| `DB_NAME` | Nombre de la base de datos; por defecto `inventario` |
| `DB_USER` | Usuario de MySQL; por defecto `inventario` |
| `DB_PASSWORD` | Contraseña de MySQL |
| `COMPRAS_SERVICE_URL` | URL base de Compras; por defecto `http://localhost:8084` |

Estas variables se pueden definir en el `.env` de la raíz o de `inventario-service`
(ver `.env.example`).

El CORS lo configura el paquete D (#43); C no añade configuración propia.

## Cómo ejecutar

### Tests del backend

```powershell
cd inventario-service
.\mvnw.cmd test
```

Se ejecutan con H2 y no necesitan MySQL.

### Backend con MySQL

1. Crear la base de datos `inventario` y el usuario `erp`.
2. Arrancar:

```powershell
cd inventario-service
.\mvnw.cmd spring-boot:run
```

El `data.sql` carga las 3 categorías y los 6 productos.

### Flutter

```powershell
cd inventario-app\inventario_app
flutter pub get
flutter analyze
flutter test
```

Para probar solo las pantallas de C (sin esperar a la navegación del paquete D):

```powershell
flutter run -t lib/main_c.dart
```

La app completa del esqueleto se sigue arrancando con `flutter run` (`lib/main.dart`).

## Estructura del backend

```
inventario-service/src/main/java/com/meseta/inventario/
├── client/ComprasClient.java              # propio de C
├── controller/ProductoController.java     # CRUD de A + bajo mínimo y proveedores de C
├── controller/InventarioController.java   # valoración, propio de C
├── dto/ProductoResponse.java              # de A
├── dto/ProveedorProductoResponse.java     # propio de C
├── dto/ValoracionResponse.java            # propio de C
├── entity/Categoria.java                  # de A
├── entity/Producto.java                   # de A
├── exception/GlobalExceptionHandler.java  # de #14
├── repository/ProductoRepository.java     # consultas de A + C
└── service/ProductoService.java           # CRUD de A + métodos de C
```

## Flutter

```
inventario-app/inventario_app/lib/
├── main.dart                    # esqueleto de #13, sin tocar
├── main_c.dart                  # entrada de desarrollo del paquete C
├── models/producto.dart
├── models/proveedor_producto.dart
├── models/valoracion.dart
├── providers/alertas_provider.dart
├── screens/alertas_stock_screen.dart
├── screens/producto_detalle_screen.dart
├── services/api_exception.dart
├── services/inventario_service.dart
├── widgets/estado_error.dart
├── widgets/producto_card.dart
└── widgets/valoracion_card.dart
```

La navegación y el tema comunes llegarán con el paquete D (#42); hasta entonces
las pantallas de C se prueban con `main_c.dart`.

## Bruno

La colección está en `docs/bruno/inventario-c`.

Incluye:

- Bajo mínimo
- Valoración
- Proveedores
- Proveedores 404
- Salida idempotente (prueba conjunta con G3)

El grupo usa Bruno. Si para la entrega hiciera falta una colección Postman, se puede exportar o convertir desde estas peticiones.

## Estado

- Backend de C: integrado sobre `develop` + #35; **55 tests Java en verde**
  (19 propios de C) en el **PR #49**.
- Flutter de C: alertas, valoración y proveedores dentro de
  `inventario-app/inventario_app/` en el **PR #51**; `flutter analyze` sin errores
  y **12 tests Dart**.
- Integrado:
  - Entidades y CRUD del paquete A (#34 y #35).
  - `GlobalExceptionHandler` y configuración de #14.
  - Esqueleto Flutter de #13 en su ruta definitiva.
- Pendiente:
  - Abrir el PR de C y que lo revise un compañero.
  - Integrar las pantallas en la navegación común del paquete D (#42).
  - Probar I8 contra el servicio real de G4.
  - Prueba visual de las pantallas con backend arrancado.

## Documentación relacionada

- [Diario de trabajo](../diario/oli358.md)
- [Guion de defensa](defensa.md)
- [Checklist de integración](integracion.md)
