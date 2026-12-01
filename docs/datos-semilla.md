# Datos iniciales de Inventario

Estos son los datos que carga `inventario-service/src/main/resources/data.sql`.

La guía no da precios, así que se han inventado unos precios realistas. Quedan aquí apuntados para poder pasarlos al contrato OpenAPI.

## Categorías

| ID | Nombre | Descripción |
|---|---|---|
| 1 | Informática | Ordenadores y equipos informáticos |
| 2 | Periféricos | Monitores, teclados, ratones y accesorios |
| 3 | Papelería | Material de oficina y consumibles |

## Productos

| ID | SKU | Nombre | Categoría | Coste | Venta | IVA | Stock | Mínimo | Ubicación |
|---|---|---|---|---|---|---|---|---|---|
| 1 | PORT-001 | Portátil 15" | Informática | 620,00 € | 899,00 € | 21 % | 12 | 5 | A-01 |
| 2 | MON-024 | Monitor 24" | Periféricos | 95,00 € | 149,90 € | 21 % | 6 | 5 | A-03 |
| 3 | TEC-010 | Teclado | Periféricos | 12,50 € | 24,90 € | 21 % | 40 | 10 | A-04 |
| 4 | RAT-005 | Ratón inalámbrico | Periféricos | 8,00 € | 17,90 € | 21 % | 35 | 10 | A-05 |
| 5 | PAP-A4 | Folios A4 500 h. | Papelería | 2,10 € | 4,50 € | 21 % | 200 | 50 | B-01 |
| 6 | TON-HP | Tóner HP | Papelería | 55,00 € | 89,90 € | 21 % | 8 | 6 | B-02 |

> **MON-024** es el producto de la prueba final: tiene stock 6 y mínimo 5. Al vender 5 unidades se queda en 1 y aparece en la lista de bajo mínimo.

## Configuración necesaria

Para que `data.sql` se ejecute al arrancar el servicio, `application.properties` debe incluir:

```properties
spring.sql.init.mode=always
spring.jpa.defer-datasource-initialization=true
```

Esto se configura en el issue #14. El archivo usa `INSERT IGNORE` para no duplicar datos si el servicio se reinicia.
