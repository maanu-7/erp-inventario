package com.meseta.inventario.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

/** Valoración del inventario a precio de coste, en total y por categoría. */
public record ValoracionResponse(
        LocalDateTime generadoEn,
        BigDecimal valorTotal,
        int unidadesTotales,
        List<ValoracionCategoria> porCategoria) {

    public record ValoracionCategoria(
            Long categoriaId,
            String categoriaNombre,
            int unidades,
            BigDecimal valor) {
    }
}
