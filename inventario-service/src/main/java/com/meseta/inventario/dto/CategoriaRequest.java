package com.meseta.inventario.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Datos que envía el cliente para crear o modificar una categoría. */
public record CategoriaRequest(
        @NotBlank @Size(max = 80) String nombre,
        @Size(max = 255) String descripcion
) {
}
