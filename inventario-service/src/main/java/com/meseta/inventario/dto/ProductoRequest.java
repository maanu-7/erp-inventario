package com.meseta.inventario.dto;

import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;

/**
 * Datos que envía el cliente para crear o modificar un producto.
 * No incluye el stock actual: solo cambia con movimientos.
 */
public record ProductoRequest(
        @NotBlank @Size(max = 30) String sku,
        @NotBlank @Size(max = 120) String nombre,
        @Size(max = 500) String descripcion,
        @NotNull Long categoriaId,
        @NotNull @Positive @Digits(integer = 8, fraction = 2) BigDecimal precioCoste,
        @NotNull @Positive @Digits(integer = 8, fraction = 2) BigDecimal precioVenta,
        @NotNull @IvaValido Integer iva,
        @NotNull @PositiveOrZero Integer stockMinimo,
        @Size(max = 30) String ubicacion
) {
}
