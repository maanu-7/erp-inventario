# Integración del paquete C

Checklist para integrar el paquete C cuando las dependencias estén fusionadas en `develop`.

**Estado:** integrado el **14 de diciembre de 2026** sobre `develop` + PR #35.
El paquete se ha separado en dos PRs para que se puedan revisar por separado:

- **PR #49**: backend de C (`#40`).
- **PR #51**: pantallas Flutter de C (`#41`).

Pendiente: revisión de un compañero, prueba de I8 contra el servicio real de Compras
y prueba visual contra el backend.

## Dependencias

- [x] **#22** Esqueleto del backend (Spring Boot) fusionado.
- [x] **#14** `GlobalExceptionHandler` y `application.properties` fusionados.
- [x] **#13** Esqueleto de Flutter fusionado.
- [x] Entidades `Categoria` y `Producto` del paquete A fusionadas (#34).
- [x] CRUD de categorías y productos del paquete A (PR #35).
- [ ] Entidad `MovimientoStock` del paquete B fusionada (solo para el historial y la
      idempotencia de la prueba conjunta con G3; no bloquea los endpoints de C).
- [ ] Servicio de Compras (G4) disponible para probar I8 de verdad.

## 1. Actualizar la rama

Hecho: se partió de `origin/develop` con el PR #35 ya fusionado. El backend está
en `feature/c-bajo-minimo` y las pantallas en `feature/c-app`.

## 2. Revisar las entidades temporales

Hecho:

- [x] Se usan las entidades de A: `entity/Categoria.java` y `entity/Producto.java`.
- [x] Se eliminaron las entidades temporales de C.
- [x] `ProductoResponse` usa `ProductoResponse.desde(...)` y los campos de A.
- [x] `ProductoService` conserva el CRUD de A y añade los métodos de C.
- [x] `ProductoRepository` conserva las consultas de A y añade `findBajoMinimo()` y
      `findActivosConCategoria()`.

## 3. Revisar la configuración temporal

Hecho:

- [x] `GlobalExceptionHandler` es el de #14; no se duplica.
- [x] `CorsConfig` se deja para el paquete D (#43); C no lo incluye.
- [x] `application.properties` es el de #14; C solo añade la URL de Compras
      (`compras.service.url` según `COMPRAS_SERVICE_URL`, por defecto
      `http://localhost:8084`) y `spring.jpa.open-in-view=false` para no retener
      conexiones mientras se espera a Compras.
- [x] `COMPRAS_SERVICE_URL` está documentada en `.env.example`.
- [x] El formato de error es el de #14 (`exception/ErrorResponse`).

## 4. Conservar lo propio de C

- [x] `client/ComprasClient.java`.
- [x] Métodos de C en `service/ProductoService.java`.
- [x] Endpoints de C en `controller/ProductoController.java` y
      `controller/InventarioController.java`.
- [x] `dto/ProveedorProductoResponse.java` y `dto/ValoracionResponse.java`.
- [x] Consultas de bajo mínimo y valoración en `repository/ProductoRepository.java`.
- [x] Tests de `ProductoService`, `ProductoController`, `InventarioController`,
      `ComprasClient` y `InformesApiTest`.

## 5. Integrar Flutter

Hecho en el **PR #51**:

- [x] Modelos en `inventario-app/inventario_app/lib/models/`.
- [x] Servicio HTTP y excepción en `inventario-app/inventario_app/lib/services/`.
- [x] Provider en `inventario-app/inventario_app/lib/providers/`.
- [x] Pantallas en `inventario-app/inventario_app/lib/screens/`.
- [x] Widgets en `inventario-app/inventario_app/lib/widgets/`.
- [x] `main.dart` del esqueleto intacto; entrada de desarrollo de C en
      `lib/main_c.dart` (`flutter run -t lib/main_c.dart`).
- [ ] Integrar las pantallas en la navegación y el tema comunes del paquete D (#42).
- [x] `API_BASE_URL` configurable con `--dart-define` (por defecto
      `http://localhost:8082/api`; en emulador Android, `http://10.0.2.2:8082/api`).

## 6. Ejecutar pruebas

```powershell
cd inventario-service
.\mvnw.cmd test
```

```powershell
cd inventario-app\inventario_app
flutter pub get
flutter analyze
flutter test
```

Resultado del 14/12/2026:

- [x] **55 tests Java** en verde en el PR #49 (19 propios de C y 36 del resto del módulo).
- [x] `flutter analyze` sin errores en el PR #51.
- [x] **12 tests Dart** en verde en el PR #51 (11 de C y el widget test del esqueleto).

## 7. Probar I8 contra Compras

Arrancar Compras (G4) y configurar:

```properties
COMPRAS_SERVICE_URL=http://localhost:8084
```

Comprobar:

- [ ] `GET /api/productos/2/proveedores` devuelve los proveedores.
- [ ] Si Compras no tiene proveedores, devuelve `200 []`.
- [x] Si Compras está parado, devuelve **503** con mensaje claro (cubierto con
      `ComprasClientTest` y `ProductoControllerTest`).
- [x] Si el producto no existe, devuelve **404** (cubierto con tests).

## 8. Probar el resto de C

- [x] `GET /api/productos/bajo-minimo` devuelve los productos activos bajo mínimo
      (cubierto con `InformesApiTest` y datos semilla).
- [x] `GET /api/inventario/valoracion` con los datos semilla: **8.850,00 €** y
      **301 unidades** (cubierto con `InformesApiTest`).
- [x] `GET /api/productos/999999/proveedores` devuelve 404 (cubierto con tests).
- [ ] La pantalla de alertas muestra la tarjeta de valoración y los productos
      contra un backend arrancado.
- [ ] El detalle muestra proveedores, CIF, precio, plazo y preferente contra
      Compras real.

## 9. Abrir los PRs

Backend:

- [x] Revisar `git diff`.
- [x] Commit con mensaje claro: `feat: integrar paquete C sobre el catalogo de A`.
- [x] Push de la rama `feature/c-bajo-minimo`.
- [x] Abrir PR contra `develop`: **#49** (`Closes #40`).
- [ ] Pedir revisión a un compañero (solicitada a Pacito, Drassxv y Manu).

Flutter:

- [x] Rama `feature/c-app` con las pantallas y `main_c.dart`.
- [x] Push y PR contra `develop`: **#51** (`Closes #41`).
- [ ] Pedir revisión a un compañero (solicitada a Pacito, Drassxv y Manu).
