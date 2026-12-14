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
   55 tests en verde (19 propios de C).
2. Arrancar MySQL y el backend.
3. Abrir Bruno y lanzar:
   - `GET /api/inventario/valoracion` → 8.850,00 € y 301 unidades con los datos semilla.
   - `GET /api/productos/2/proveedores` → proveedores de MON-024 si G4 está levantado; si no, 503 controlado.
   - `GET /api/productos/999999/proveedores` → 404.
4. Para ver bajo mínimo, dejar MON-024 con stock 1:
   ```sql
   UPDATE producto SET stock_actual = 1 WHERE sku = 'MON-024';
   ```
   y lanzar `GET /api/productos/bajo-minimo`.
5. Mostrar la pantalla Flutter de alertas, la tarjeta de valoración y el detalle con proveedores:
   ```powershell
   cd inventario-app\inventario_app
   flutter run -t lib/main_c.dart
   ```

### 9:00 – 10:00 · Limitaciones y cierre

- El backend de C está en el **PR #49** y las pantallas en el **PR #51**; falta que los revise un compañero y se fusionen.
- Las entidades `Categoria` y `Producto` son las del paquete A; las temporales de C se eliminaron.
- El `GlobalExceptionHandler` y la configuración son los de #14; C no los duplica.
- Pendiente probar I8 contra el servicio real de G4 y la prueba visual con backend arrancado.
- Decisión de diseño: valoración a precio de coste, no FIFO/PMP, por el alcance de la práctica.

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
Ya está integrado en local sobre `develop` + #35: se usan las entidades y el CRUD de A, la configuración de #14 y el esqueleto Flutter de #13. Falta abrir el PR, probar I8 contra G4 y conectar las pantallas a la navegación común del paquete D (#42).

**¿Cómo lo ampliarías a varios almacenes?**
Añadiría una entidad `Almacen` y un stock por producto/almacén; el bajo mínimo y la valoración se calcularían por almacén. Queda fuera del alcance de la práctica.
