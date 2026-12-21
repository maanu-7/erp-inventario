package com.meseta.inventario.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public record EstadisticasResponse(
        String modulo,
        LocalDateTime generadoEn,
        List<Kpi> kpis,
        List<Serie> series
) {

    public record Kpi(
            String clave,
            String etiqueta,
            BigDecimal valor,
            String unidad
    ) {}

    public record Serie(
            String nombre,
            String etiqueta,
            List<Punto> puntos
    ) {}

    public record Punto(
            String etiqueta,
            long valor
    ) {}
}