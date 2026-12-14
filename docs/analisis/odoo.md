# Análisis de Odoo Inventario


## 1. Qué es Odoo

Odoo es un ERP modular. En esta prueba con Odoo 17 en Docker y datos de demostración se siguió un producto desde el catálogo hasta la validación de una recepción para comprobar cuándo cambia el stock real.

## 2. El módulo de stock y almacenes

### Resumen de inventario

El panel separa las recepciones de mercancía de las órdenes de entrega. Antes de validar la recepción WH/IN/00004 había tres recepciones pendientes. Tras validarla, quedaron dos, ambas retrasadas. De las cinco órdenes de entrega pendientes, cuatro llevaban retraso.

![Resumen con dos recepciones y cinco entregas pendientes](capturas/01-resumen.png)

*Figura 1. Resumen de inventario tras validar la recepción WH/IN/00004. Captura propia.*

### Catálogo de productos

La vista de tarjetas reúne 24 productos. Permite consultar la referencia, el precio y el stock real sin abrir cada ficha. Por ejemplo, el armario con puertas (E-COM11) figura con 33 unidades y un precio de 140 €, mientras que el cajón negro (FURN_8900) aparece sin existencias.

![Catálogo de Odoo con precios y existencias por producto](capturas/02-catalogo.png)

*Figura 2. Catálogo de productos en Odoo 17 con datos de demostración. Captura propia.*

### Ficha del producto

El armario con puertas (E-COM11) está configurado como producto almacenable y se puede comprar y vender. La ficha distingue el precio de venta (140 €) del coste unitario (120,50 €).

El stock real coincide con las 33 unidades del catálogo. Odoo pronostica 153 unidades, 120 más de las que hay actualmente.

![Ficha del armario con puertas con stock real y pronosticado](capturas/03-armario.png)

*Figura 3. Ficha del producto E-COM11 en Odoo 17. Captura propia.*

## 3. Valoración, reposición y trazabilidad

### Previsión de existencias

El informe del armario con puertas (E-COM11) permite identificar el origen de la diferencia. La recepción WH/IN/00004 está prevista para el 12/12/2026 y aporta 120 unidades al pronóstico. El informe no registra salidas previstas.

**33 unidades en stock + 120 pendientes de recibir − 0 salidas previstas = 153 unidades pronosticadas.**

Si hubiera que preparar hoy un pedido de 40 armarios, faltarían 7 unidades hasta que se recibiera la mercancía. La previsión permite planificar la entrega sin contar como disponibles las unidades que aún están en camino.

![Informe de previsión del armario E-COM11 con la recepción WH/IN/00004](capturas/04-prevision.png)

*Figura 4. Existencias actuales y previstas en Odoo 17. Captura propia.*

### Coste y reposición

A un coste unitario de 120,50 €, las 33 unidades iniciales equivalen a 3.976,50 €. Es una estimación a partir de la ficha, no una valoración contable extraída de Odoo.

El armario tenía cero reglas de reposición. Según la [documentación de Odoo 17](https://www.odoo.com/documentation/17.0/applications/inventory_and_mrp/inventory/management/products/reordering_rules.html), una regla permite reponer cuando la previsión cae por debajo del mínimo configurado. En esta prueba se trabajó con una recepción ya programada.

## 4. Compras, proveedores e integración

Desde el informe de previsión se abrió la recepción **WH/IN/00004**, programada para el 12/12/2026. El proveedor es Wood Corner. Tanto la demanda como la cantidad indicada son de 120 armarios con referencia E-COM11. La recepción figura en estado «Listo», pendiente de validación. Esto explica por qué esas unidades aparecen en la previsión mientras el stock real sigue siendo de 33.

![Recepción de 120 armarios de Wood Corner en estado Listo](capturas/05-recepcion.png)

*Figura 5. Recepción WH/IN/00004 antes de validarla en Odoo 17. Captura propia.*

El campo «Documento de origen» está vacío. El ejemplo permite seguir la entrada prevista hasta su recepción, pero no identificar un pedido de compra asociado.

### Resultado de la validación

Al validar WH/IN/00004, la ficha registró una entrada y ninguna salida.

| Momento | Stock real | Stock pronosticado |
|---|---:|---:|
| Antes de validar | 33 | 153 |
| Después de validar | 153 | 153 |

Las 120 unidades pasaron de pendientes a recibidas. El pronóstico se mantuvo en 153 porque ya incluía esa entrada.

![Ficha del armario con 153 unidades reales y 153 pronosticadas](capturas/06-stock.png)

*Figura 6. Existencias del producto E-COM11 tras validar la recepción. Captura propia.*

## 5. Puntos fuertes y limitaciones

Desde la previsión se pudo abrir la recepción que explicaba las 120 unidades adicionales. Esto facilita comprobar cantidades y proveedor sin buscar el documento por separado. La trazabilidad de este ejemplo termina en la recepción porque falta la referencia del pedido de compra.

## 6. Qué aporta a nuestro módulo de Inventario

Meseta contempla un almacén lógico, movimientos de entrada, salida y ajuste, y alertas de stock mínimo. Para el cuadro de mando conviene calcular las existencias a partir de movimientos confirmados. En el ejemplo, mostrar 153 unidades antes de validar habría sobrestimado el stock real en 120.

Conservar la referencia externa de cada entrada permitiría localizar el documento que explica el cambio. Una alerta de mínimo en Meseta serviría para avisar al responsable, que decidiría si tramitar la compra.

## 7. Conclusión

Para Meseta priorizaríamos registrar cada recepción una sola vez y poder consultar su origen. La previsión por fechas y la reposición automática podrían añadirse más adelante, cuando el sistema disponga de información sobre operaciones pendientes.

## Fuentes

- Prueba propia con datos de demostración en Odoo 17, producto E-COM11 y recepción WH/IN/00004, 12 de diciembre de 2026.
- [Odoo 17. Reglas de reposición](https://www.odoo.com/documentation/17.0/applications/inventory_and_mrp/inventory/management/products/reordering_rules.html)
- [Comparativa del equipo](https://github.com/maanu-7/erp-inventario/blob/develop/docs/analisis/comparativa-erp.md)
