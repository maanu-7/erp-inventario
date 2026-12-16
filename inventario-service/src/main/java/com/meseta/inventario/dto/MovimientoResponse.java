package com.meseta.inventario.dto;

import com.meseta.inventario.entity.MovimientoStock;
import com.meseta.inventario.entity.OrigenMovimiento;
import com.meseta.inventario.entity.TipoMovimiento;
import java.time.LocalDateTime;

public record MovimientoResponse(
        Long id,
        Long productoId,
        String productoSku,
        String productoNombre,
        TipoMovimiento tipo,
        OrigenMovimiento origen,
        int cantidad,
        LocalDateTime fecha,
        String motivo,
        String referenciaExterna,
        String referenciaLinea,
        int stockResultante
) {
    public static MovimientoResponse from(MovimientoStock movimiento) {
        return new MovimientoResponse(
                movimiento.getId(),
                movimiento.getProducto().getId(),
                movimiento.getProducto().getSku(),
                movimiento.getProducto().getNombre(),
                movimiento.getTipo(),
                movimiento.getOrigen(),
                movimiento.getCantidad(),
                movimiento.getFecha(),
                movimiento.getMotivo(),
                movimiento.getReferenciaExterna(),
                movimiento.getReferenciaLinea(),
                movimiento.getStockResultante()
        );
    }
}