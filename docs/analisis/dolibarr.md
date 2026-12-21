# Análisis de Dolibarr

## 1. Qué es Dolibarr

Dolibarr es un **ERP-CRM de código abierto** pensado para pequeñas y medianas empresas. Se distribuye bajo licencia **GPLv3** y se organiza en módulos que se activan según las necesidades: productos, stock, compras, ventas, facturación, contabilidad, CRM, proyectos, fabricación, RRHH, etc.

Está desarrollado principalmente en **PHP** y utiliza **MySQL/MariaDB** como base de datos. Es una aplicación web que puede ejecutarse en Windows, Linux, macOS, Docker o en la nube. Existe una edición Community gratuita y una edición Enterprise con servicios adicionales; el soporte profesional se contrata aparte.

Su filosofía es parecida a la de nuestro proyecto: **modular, sencillo de desplegar y ampliable**. Por eso es un buen referente para comparar con el módulo de Inventario del ERP «Meseta».

## 2. El módulo de stock y almacenes

Dolibarr incluye un módulo específico de **Stock y almacenes** con estas capacidades:

- **Almacenes y emplazamientos:** permite crear varios almacenes y organizar los productos por ubicaciones.
- **Stock por producto, almacén, fecha y lote/serie:** se puede consultar la cantidad disponible y el detalle de cada movimiento.
- **Movimientos manuales y automáticos:** los movimientos se registran a mano o se generan al validar pedidos, albaranes, facturas o envíos.
- **Stock real y stock virtual:** el stock virtual tiene en cuenta los pedidos de clientes y proveedores pendientes, no solo las existencias físicas.
- **Transferencias, inventarios y correcciones masivas:** se pueden hacer transferencias entre almacenes, inventarios físicos y ajustes de stock.
- **Reposición:** se define una cantidad deseada por producto y la herramienta de reposición puede generar pedidos a proveedores.
- **Lotes y números de serie:** si el producto lo requiere, se puede gestionar por lote o serie, con fechas de caducidad y trazabilidad.
- **Valoración del stock:** permite valoración estándar o por **precio medio ponderado (PMP)**.

Además, el módulo se integra con Compras, Ventas, Fabricación/MRP y Contabilidad, de forma que un movimiento de stock puede tener repercusión en otras áreas.

## 3. Valoración, reposición y trazabilidad

Tres aspectos destacan para nuestro módulo:

1. **Valoración:** Dolibarr puede valorar el stock a precio estándar o a precio medio ponderado. Nuestro módulo usa un criterio más simple: el `precioCoste` de cada producto.
2. **Reposición:** Dolibarr utiliza una cantidad deseada y un asistente de reposición. Nuestro contrato usa `stockMinimo` y deja que Compras calcule la cantidad sugerida con la fórmula `2 × stockMinimo − stockActual`.
3. **Trazabilidad:** Dolibarr guarda el historial de movimientos y permite seguirlos por producto, almacén, fecha y lote/serie. Nuestro módulo también guarda un historial inmutable de movimientos, con `referenciaExterna` para saber qué pedido los originó, pero no llega a lotes ni números de serie.

## 4. Compras, proveedores e integración

Dolibarr integra el catálogo de productos con los proveedores y las compras. Un producto puede tener varios proveedores, precios y plazos de entrega; la reposición puede generar pedidos de compra.

En nuestro ERP, esa responsabilidad está separada:

- **Compras (G4)** es el dueño del catálogo de proveedores y de los precios de compra.
- **Inventario (G2)** consulta ese catálogo mediante la integración **I8** (`GET /api/catalogo?productoId=`).
- **Compras** consulta los productos bajo mínimo mediante **I4** y registra las entradas en Inventario.

Es una diferencia de arquitectura: Dolibarr es un ERP monolítico modular; nuestro sistema es un conjunto de microservicios donde cada módulo es dueño de sus datos.

## 5. Puntos fuertes y limitaciones

**Puntos fuertes:**

- Código abierto y coste bajo.
- Muy modular: se activa solo lo que se necesita.
- Despliegue sencillo, también con Docker.
- Traducción al español y comunidad activa.
- Cubre stock, compras, ventas, contabilidad y CRM en un mismo sistema.
- API REST para integraciones.

**Limitaciones:**

- La interfaz y la experiencia de usuario son menos modernas que las de Odoo o SAP.
- La personalización avanzada requiere conocer PHP y el modelo de datos.
- Algunas funciones avanzadas dependen de módulos externos o de la edición Enterprise.
- En entornos con muchos usuarios y operaciones puede requerir ajustes de rendimiento.
- El soporte oficial es de pago.

## 6. Qué aporta a nuestro módulo de Inventario

Dolibarr nos sirve como referencia para varias decisiones:

- **Catálogo y categorías:** la estructura producto-categoría es similar a la nuestra.
- **Movimientos:** confirma la necesidad de registrar entradas, salidas y ajustes con trazabilidad.
- **Mínimo y reposición:** valida nuestra idea de `stockMinimo` y de que Compras genere la propuesta de reposición.
- **Valoración:** justifica que el inventario se valore a precio de coste.
- **Proveedores:** refuerza la integración I8 con el módulo de Compras.

Lo que **no** hemos incluido en esta práctica, por alcance y tiempo:

- Varios almacenes y ubicaciones jerárquicas.
- Lotes y números de serie.
- Reservas de stock.
- MRP y fabricación.
- Contabilidad y facturación integradas.
- Valoración por PMP o FIFO.

Nuestro objetivo no es replicar Dolibarr, sino construir el flujo esencial de almacén de Distribuciones Meseta dentro de un ERP de microservicios.

## 7. Conclusión

Dolibarr es el ERP de código abierto que más se parece a nuestro planteamiento: modular, económico y con un módulo de stock completo. Sin embargo, es un producto maduro y mucho más amplio que nuestro módulo.

Para el ERP «Meseta», Dolibarr demuestra que el flujo que estamos construyendo —catálogo, movimientos, mínimo, valoración y compras— es el núcleo de cualquier gestión de almacén. Nuestro módulo lo simplifica y lo adapta a una arquitectura de microservicios con frontend Flutter, dejando fuera las funciones que no son necesarias para esta práctica.

## Fuentes

- Dolibarr · Stock and Warehouse Management: <https://dolibarr.org/presentation-stock-management.php>
- Dolibarr Wiki · Module Stocks: <https://wiki.dolibarr.org/index.php/Module_Stocks_En>
- Dolibarr · Web oficial: <https://www.dolibarr.org/>

Consultadas en diciembre de 2026.
