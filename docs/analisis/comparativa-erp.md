# Comparativa de ERPs

Este documento compara **Odoo**, **SAP Business One** y **Dolibarr** con nuestro módulo de **Inventario** del ERP «Meseta».

Los criterios se han elegido pensando en una distribuidora de material informático y de oficina como Distribuciones Meseta: catálogo, stock, compras, valoración, trazabilidad, despliegue y coste.

## 1. Comparativa general

| Criterio | Odoo | SAP Business One | Dolibarr | Inventario (G2) |
|---|---|---|---|---|
| Tipo | ERP modular open source + Enterprise | ERP propietario para pymes | ERP-CRM modular open source | Módulo académico de un ERP |
| Licencia y coste | Community gratuita; Enterprise de pago | Licencia, implantación y soporte de pago | GPLv3 gratuita; soporte de pago | Desarrollo propio |
| Tecnología | Python + PostgreSQL | SAP HANA o SQL Server | PHP + MySQL/MariaDB | Java 21 + Spring Boot + MySQL |
| Despliegue | Nube, on-premise, Docker | Nube u on-premise | Nube, on-premise, Docker | Docker Compose (previsto) |
| API e integraciones | API externa y módulos de integración | Service Layer (OData/REST) y DI API | API REST | REST + OpenAPI |
| Orientación | Pymes y medianas, muy integrado | Pymes y filiales, robusto | Pymes, sencillo y modular | Almacén de Meseta |
| Curva de aprendizaje | Media-alta | Alta | Media | Baja-media |
| Madurez | Alta | Muy alta | Alta | Académica |

## 2. Comparativa de inventario

| Criterio | Odoo | SAP Business One | Dolibarr | Inventario (G2) |
|---|---|---|---|---|
| Catálogo y categorías | Sí | Sí | Sí | Sí |
| Varios almacenes | Sí | Sí | Sí | No |
| Ubicaciones o bins | Sí | Sí | Sí (emplazamientos) | Solo campo `ubicacion` |
| Lotes y números de serie | Sí | Sí | Sí | No |
| Movimientos | Recepciones, entregas, ajustes, transferencias | Entradas, salidas, transferencias, conteos | Manuales o automáticos, transferencias, inventario | ENTRADA, SALIDA y AJUSTE |
| Alertas de mínimo | Reglas de reposición mín./máx. | MRP y alertas | Cantidad deseada y alertas | `stockActual < stockMinimo` |
| Reposición | Automática según reglas | MRP | Asistente de reposición | Compras calcula `2 × mínimo − stock` |
| Valoración | FIFO, coste medio o estándar | Media, FIFO, estándar o por lote | Estándar o precio medio ponderado | Precio de coste |
| Trazabilidad | Auditoría, lotes y series | Lotes, series y auditoría | Movimientos, lotes y series | Movimientos inmutables + referencia externa |
| Reservas de stock | Sí | Sí | Parcial / stock virtual | No |
| Compras y proveedores | Integrado | Integrado | Integrado | Consulta a Compras (I8) |
| Facturación y contabilidad | Integradas | Integradas | Integradas | No; es otro módulo |
| App móvil | Web y móvil | Web y móvil | Web y móvil | Flutter (Android y web) |

## 3. Nuestro módulo frente a los ERP comerciales

Nuestro módulo **no pretende sustituir** a Odoo, SAP Business One ni Dolibarr. Es un módulo docente dentro de un ERP de microservicios, con un alcance más pequeño y centrado en el almacén de Meseta.

### Lo que sí cubrimos

- Catálogo de productos y categorías.
- Movimientos de entrada, salida y ajuste.
- Control de stock mínimo y alertas.
- Valoración del inventario a precio de coste.
- Historial de movimientos con referencia externa.
- Consulta de proveedores y precios de compra a través de Compras (I8).
- API REST documentada con OpenAPI.
- Frontend Flutter para Android y web.

### Lo que dejamos fuera

| Función | Por qué no está |
|---|---|
| Varios almacenes | El caso de Meseta se cubre con un almacén lógico y un campo de ubicación. |
| Lotes y números de serie | No son necesarios para el escenario de la práctica. |
| Reservas de stock | El stock se descuenta al servir el pedido; si falla, se devuelve 409. |
| MRP y fabricación | Meseta distribuye, no fabrica. |
| Contabilidad y facturación | Pertenecen al módulo de Ventas y al ERP global, no a Inventario. |
| Valoración FIFO o PMP | Se simplifica a precio de coste para el alcance docente. |
| Códigos de barras | No forman parte del escenario mínimo. |

### Decisiones de diseño que sí tomamos

- **Mínimo + propuesta de reposición:** seguimos la idea de Dolibarr y Odoo, pero la cantidad la calcula Compras.
- **Movimientos inmutables:** los errores se corrigen con otro movimiento (un AJUSTE si falta stock o una SALIDA manual si sobra), no borrando el original. Es la misma idea de trazabilidad que ofrecen los tres ERP.
- **Valoración a coste:** suficiente para el cuadro de mando y para comparar con los datos semilla.
- **Integración con Compras:** cada módulo es dueño de sus datos; Inventario no guarda proveedores, solo los consulta por API.

## 4. Conclusiones

1. **Odoo** tiene un módulo de inventario muy completo y el más moderno de los tres: múltiples almacenes, ubicaciones, lotes, reservas, reglas de reposición, valoración FIFO/AVCO y una interfaz muy cuidada. A cambio, configurar todas sus funciones exige más tiempo que en Dolibarr.
2. **SAP Business One** es la opción más robusta y corporativa: muy completo en inventario, compras, MRP y finanzas, con fuerte soporte y ecosistema de partners. Su coste y complejidad son los más altos.
3. **Dolibarr** es el más cercano a nuestra filosofía: open source, modular, económico y con un módulo de stock suficiente para una pyme. Su interfaz y personalización son más limitadas que las de Odoo.
4. **Nuestro módulo** cubre el flujo esencial de almacén de Meseta con una arquitectura de microservicios y un frontend Flutter. Es más simple que los tres ERP, pero también más ligero, comprensible y adaptado al alcance de la práctica.

La comparación confirma que el núcleo de un módulo de inventario —productos, movimientos, mínimo, valoración y compras— es común a todos los ERP. Las diferencias están en la profundidad: almacenes múltiples, lotes, reservas, MRP y contabilidad. Para el ERP «Meseta», esas funciones quedan fuera del alcance y se reparten entre otros módulos.

## Fuentes

- Odoo · Inventory features: <https://www.odoo.com/app/inventory-features>
- Odoo · Documentación de inventario: <https://www.odoo.com/documentation/20.0/applications/inventory_and_mrp/inventory.html>
- SAP · SAP Business One: <https://www.sap.com/products/erp/business-one.html>
- SAP Learning · Managing warehouses in SAP Business One: <https://learning.sap.com/courses/managing-logistics-in-sap-business-one/managing-warehouses-in-sap-business-one>
- Dolibarr · Stock and Warehouse Management: <https://dolibarr.org/presentation-stock-management.php>
- Dolibarr Wiki · Module Stocks: <https://wiki.dolibarr.org/index.php/Module_Stocks_En>

Consultadas en diciembre de 2026.
