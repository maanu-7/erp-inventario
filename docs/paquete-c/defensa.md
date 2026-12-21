# Defensa individual · Paquete C

**Oli358 · Grupo 2 · Inventario**
**Duración:** 10 minutos.

## Guion

### 0:00 – 0:45 · Presentación

- Soy Oli358.
- Mi paquete es el **C**: bajo mínimo, valoración del inventario e integración I8 con Compras.
- Mi rol adicional es **Datos e Integración con Compras**.

### 0:45 – 3:00 · Backend de C

Endpoints que he implementado:

1. `GET /api/productos/bajo-minimo`
   - Devuelve los productos activos con `stockActual < stockMinimo`.
   - Consulta JPQL con `join fetch` de la categoría y orden por stock.
2. `GET /api/inventario/valoracion`
   - Recorre los productos activos.
   - Calcula `stockActual × precioCoste` con `BigDecimal` y redondeo `HALF_UP` a 2 decimales.
   - Agrupa por categoría y devuelve total, unidades y valor por categoría.
3. `GET /api/productos/{id}/proveedores`
   - Comprueba que el producto existe; si no, 404.
   - Llama a Compras mediante `ComprasClient`.
   - Si Compras no responde en 3 s, devuelve 503.

### 3:00 – 5:00 · ComprasClient y errores

- `ComprasClient` usa `RestClient` con timeout de conexión y lectura de 3 s.
- La URL sale de `COMPRAS_SERVICE_URL`; por defecto `http://localhost:8084`.
- Si Compras devuelve 4xx/5xx o hay timeout/conexión rechazada, se lanza `ServiceUnavailableException`.
- `@RestControllerAdvice` la convierte en **503** con el formato común:
  `timestamp`, `status`, `error`, `message`, `path`.
- Si el producto no existe en Inventario, `ResourceNotFoundException` → **404**.
- **Importante:** I8 devuelve 200 con array vacío si Compras no tiene proveedores; no es un 404.

### 5:00 – 7:00 · Flutter

- `AlertasStockScreen`:
  - Carga los productos bajo mínimo con `AlertasProvider`.
  - Muestra estados de carga, error, vacío y lista.
  - Incluye una tarjeta de valoración del inventario.
  - Pull-to-refresh y botón de actualizar.
  - Al pulsar un producto abre el detalle.
- `ProductoDetalleScreen`:
  - Muestra datos del producto: SKU, categoría, stock, precio, IVA y ubicación.
  - Carga los proveedores con `FutureBuilder`.
  - Muestra CIF, precio de compra, plazo y marca de preferente.
  - Si Compras falla, muestra el mensaje del 503 y un botón de reintento.

### 7:00 – 9:00 · Demo

1. Ejecutar los tests del backend:
   ```powershell
   cd inventario-service
   .\mvnw.cmd test
   ```
   **73 tests en verde** en total (19 propios de C).
2. Arrancar el backend (MySQL con `docker compose up -d` o H2/local con `.\mvnw.cmd spring-boot:run`).
3. Abrir la app web en `http://localhost:8092` (o instalar el APK de la release `v0.1` en el emulador con `http://10.0.2.2:8082/api`):
   - **Alertas:** tarjeta de valoración del inventario y productos bajo mínimo.
   - Pulsar **Monitor 24"** (MON-024, stock 4 y mínimo 5) para abrir el detalle:
     - Datos del producto, proveedores (I8) o mensaje controlado de 503 si Compras no está levantado, con botón de reintento.
4. Con el backend arrancado, lanzar en Bruno (`docs/bruno/inventario-c/`) o en Swagger (`http://localhost:8082/swagger-ui.html`):
   - `GET /api/inventario/valoracion` → 8.850,00 € y 301 unidades con los datos semilla.
   - `GET /api/productos/bajo-minimo` → productos activos por debajo del mínimo.
   - `GET /api/productos/2/proveedores` → proveedores de MON-024 si G4 está levantado; si no, 503 controlado.
   - `GET /api/productos/999999/proveedores` → 404.
   - `POST /api/movimientos` con una SALIDA que deje MON-024 por debajo del mínimo y repetir `bajo-minimo`.
5. Si hay tiempo, mostrar la colección Postman (`docs/postman.json`, 24/24) o el cuadro de mando de Drassxv (#66) como parte del módulo.

### 9:00 – 10:00 · Limitaciones y cierre

- El paquete C está fusionado: backend en el **PR #49** y pantallas en el **PR #51**.
- Las estadísticas (#65) y el cuadro de mando (#66) son del paquete D (Drassxv); los ajustes de entrega (#63) y los manuales (#64) son míos.
- Las entidades `Categoria` y `Producto` son las del paquete A; las temporales de C se eliminaron. `GlobalExceptionHandler` y la configuración son los de #14; C no los duplica.
- I8 está probado con `ComprasClientTest` (servidor HTTP local simulado: 200, error y conexión rechazada) y contra el contrato de G4; el servicio real de Compras no estaba disponible en la demo local, por eso devuelve 503 controlado si no está levantado.
- Decisión de diseño: valoración a precio de coste, no FIFO/PMP, por el alcance de la práctica.
- La release `v0.1` incluye el APK final; el despliegue completo del ERP con el compose global depende del repositorio común `erp-integracion` y de los demás grupos.

## Preguntas probables

**¿Por qué la valoración usa `precioCoste` y no el precio de compra de Compras?**
Porque `precioCoste` es el coste con el que Inventario valora su stock. `precioCompra` es el precio del proveedor en Compras y puede cambiar; no es el dato contable del inventario.

**¿Qué diferencia hay entre `precioCoste` y `precioCompra`?**
`precioCoste` está en Inventario y se usa para valorar. `precioCompra` está en el catálogo de Compras y es el precio del proveedor para ese producto.

**¿Por qué no usas los movimientos para calcular la valoración?**
Porque el stock actual ya está en `Producto` y la valoración es una foto del inventario en ese momento. Los movimientos se usan para trazabilidad, no para recalcular el stock en cada consulta.

**¿Cómo se calcula el valor por categoría?**
Se agrupa por `categoriaId`, se suman las unidades y se suma `precioCoste × stockActual` de cada producto, con redondeo a 2 decimales.

**¿Qué pasa si Compras está caído?**
`ComprasClient` lanza `ServiceUnavailableException` y el `GlobalExceptionHandler` devuelve 503 con un mensaje claro. El frontal muestra el error.

**¿Qué pasa si el producto no existe?**
El servicio lanza `ResourceNotFoundException` y se devuelve 404.

**¿Por qué I8 devuelve 200 con array vacío?**
Porque el contrato de G4 devuelve una lista de proveedores; si no hay ninguno, la lista vacía es una respuesta válida. Un 404 se reserva para que el producto no exista en Inventario.

**¿Cómo se prueba el cliente de Compras?**
Con `ComprasClientTest`: un servidor HTTP local simula 200 y 500, y otro test usa una conexión rechazada. En los tres casos se comprueba la respuesta o el 503.

**¿Qué falta para integrarlo?**
El paquete C está integrado y fusionado en `develop` (PRs #49 y #51): usa las entidades y el CRUD de A, la configuración de #14 y la navegación común del paquete D. La integración con el servicio real de Compras (G4) se configura con `COMPRAS_SERVICE_URL`; cuando Compras está en `:8084` responde 200 con los proveedores y, si no está levantado, 503 controlado. Los manuales (#64) y la release `v0.1` con el APK final están entregados.

**¿Cómo lo ampliarías a varios almacenes?**
Añadiría una entidad `Almacen` y un stock por producto/almacén; el bajo mínimo y la valoración se calcularían por almacén. Queda fuera del alcance de la práctica.
