# Colección Bruno · Paquete C

Peticiones de la API de Inventario para el paquete C.

## Cómo usarla

1. Abrir Bruno.
2. **Open Collection** y seleccionar esta carpeta (`docs/bruno/inventario-c`).
3. Elegir el entorno **Local**.
4. Arrancar el backend en `http://localhost:8082`.
5. Ejecutar las peticiones.

## Variables

| Variable | Valor por defecto |
|---|---|
| `baseUrl` | `http://localhost:8082/api` |
| `productoId` | `2` (MON-024) |

## Peticiones

- **Bajo mínimo:** `GET /productos/bajo-minimo`.
- **Valoración:** `GET /inventario/valoracion`.
- **Proveedores:** `GET /productos/{{productoId}}/proveedores`.
- **Proveedores no encontrado:** `GET /productos/999999/proveedores` → 404.
- **Salida idempotente (I2):** `POST /movimientos` para la prueba conjunta con G3. Ejecutar dos veces: 201 y después 200 sin descontar stock otra vez.

## Nota sobre Postman

La guía de la práctica pide una colección Postman. El grupo usa Bruno; esta colección se puede exportar o convertir si el profesor exige el formato Postman para la entrega.
