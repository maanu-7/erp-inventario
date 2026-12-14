package com.meseta.inventario.dto;

/** Categoría tal como la devuelve la API. Cuenta también los productos dados de baja. */
public record CategoriaResponse(
        Long id,
        String nombre,
        String descripcion,
        long numProductos
) {
}
