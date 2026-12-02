-- Datos iniciales del módulo de Inventario (Grupo 2).
-- Se pueden ejecutar varias veces: INSERT IGNORE evita duplicados al reiniciar.
-- Los precios están acordados en el contrato (docs/openapi.yaml) y documentados en docs/datos-semilla.md.
--
-- Esquema esperado (el que genera JPA por defecto):
--   categoria(id, nombre, descripcion)
--   producto(id, sku, nombre, descripcion, categoria_id, precio_coste,
--            precio_venta, iva, stock_actual, stock_minimo, ubicacion, activo)

INSERT IGNORE INTO categoria (id, nombre, descripcion) VALUES
(1, 'Informática', 'Ordenadores y equipos informáticos'),
(2, 'Periféricos', 'Monitores, teclados, ratones y accesorios'),
(3, 'Papelería', 'Material de oficina y consumibles');

INSERT IGNORE INTO producto
(id, sku, nombre, descripcion, categoria_id, precio_coste, precio_venta, iva, stock_actual, stock_minimo, ubicacion, activo)
VALUES
(1, 'PORT-001', 'Portátil 15"', 'Portátil 15 pulgadas con 16 GB de RAM y 512 GB SSD', 1, 550.00, 799.00, 21, 12, 5, 'A-01', TRUE),
(2, 'MON-024', 'Monitor 24"', 'Monitor 24 pulgadas Full HD', 2, 95.00, 149.90, 21, 6, 5, 'A-03', TRUE),
(3, 'TEC-010', 'Teclado', 'Teclado USB de membrana', 2, 12.00, 24.90, 21, 40, 10, 'B-01', TRUE),
(4, 'RAT-005', 'Ratón inalámbrico', 'Ratón inalámbrico con receptor USB', 2, 8.00, 15.90, 21, 35, 10, 'B-02', TRUE),
(5, 'PAP-A4', 'Folios A4 500 h.', 'Paquete de 500 hojas A4 de 80 g/m²', 3, 2.80, 4.95, 21, 200, 50, 'C-01', TRUE),
(6, 'TON-HP', 'Tóner HP', 'Tóner compatible HP 26A', 3, 45.00, 79.90, 21, 8, 6, 'C-02', TRUE);
