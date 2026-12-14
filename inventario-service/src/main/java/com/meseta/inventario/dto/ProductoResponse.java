package com.meseta.inventario.dto;

import com.meseta.inventario.entity.Producto;
import java.math.BigDecimal;
import java.math.RoundingMode;

/** Producto tal como lo devuelve la API (lo consumen Ventas y Compras). */
public record ProductoResponse(
        Long id,
        String sku,
        String nombre,
        String descripcion,
        Long categoriaId,
        String categoriaNombre,
        BigDecimal precioCoste,
        BigDecimal precioVenta,
        int iva,
        int stockActual,
        int stockMinimo,
        String ubicacion,
        boolean activo,
        boolean bajoMinimo
) {

    public static ProductoResponse desde(Producto producto) {
        return new ProductoResponse(
                producto.getId(),
                producto.getSku(),
                producto.getNombre(),
                producto.getDescripcion(),
                producto.getCategoria().getId(),
                producto.getCategoria().getNombre(),
                producto.getPrecioCoste().setScale(2, RoundingMode.HALF_UP),
                producto.getPrecioVenta().setScale(2, RoundingMode.HALF_UP),
                producto.getIva(),
                producto.getStockActual(),
                producto.getStockMinimo(),
                producto.getUbicacion(),
                producto.isActivo(),
                producto.estaBajoMinimo());
    }
}
