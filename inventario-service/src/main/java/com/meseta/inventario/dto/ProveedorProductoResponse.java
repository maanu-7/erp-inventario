package com.meseta.inventario.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import java.math.BigDecimal;

/** Proveedor de un producto tal como lo devuelve el servicio de Compras (I8). */
@JsonIgnoreProperties(ignoreUnknown = true)
public record ProveedorProductoResponse(
        Long proveedorId,
        String cif,
        String razonSocial,
        String proveedorNombre,
        Long productoId,
        String referenciaProveedor,
        BigDecimal precioCompra,
        Integer plazoEntregaDias,
        boolean preferente) {
}
