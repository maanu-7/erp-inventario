package com.meseta.inventario.dto;

import com.meseta.inventario.entity.OrigenMovimiento;
import com.meseta.inventario.entity.TipoMovimiento;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record MovimientoRequest(
        @NotNull(message = "El producto es obligatorio")
        Long productoId,

        @NotNull(message = "El tipo de movimiento es obligatorio")
        TipoMovimiento tipo,

        @NotNull(message = "El origen del movimiento es obligatorio")
        OrigenMovimiento origen,

        @NotNull(message = "La cantidad es obligatoria")
        @Min(value = 1, message = "La cantidad debe ser mayor que 0")
        Integer cantidad,

        @Size(max = 255, message = "El motivo no puede superar los 255 caracteres")
        String motivo,

        @Size(max = 30, message = "La referencia externa no puede superar los 30 caracteres")
        String referenciaExterna,

        @Size(max = 30, message = "La referencia de línea no puede superar los 30 caracteres")
        String referenciaLinea
) {
}