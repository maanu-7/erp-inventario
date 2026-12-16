package com.meseta.inventario.service;

import com.meseta.inventario.dto.MovimientoRequest;
import com.meseta.inventario.dto.MovimientoResponse;
import com.meseta.inventario.entity.MovimientoStock;
import com.meseta.inventario.entity.Producto;
import com.meseta.inventario.entity.TipoMovimiento;
import com.meseta.inventario.exception.ConflictException;
import com.meseta.inventario.exception.ResourceNotFoundException;
import com.meseta.inventario.exception.StockInsuficienteException;
import com.meseta.inventario.repository.MovimientoStockRepository;
import com.meseta.inventario.repository.ProductoRepository;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class MovimientoStockService {

    private final MovimientoStockRepository movimientoRepository;
    private final ProductoRepository productoRepository;

    public MovimientoStockService(
            MovimientoStockRepository movimientoRepository,
            ProductoRepository productoRepository) {
        this.movimientoRepository = movimientoRepository;
        this.productoRepository = productoRepository;
    }

    public record ResultadoRegistro(MovimientoResponse movimiento, boolean creado) {
    }

    @Transactional
    public ResultadoRegistro registrar(MovimientoRequest request) {
        String refExterna = trimToNull(request.referenciaExterna());
        String refLinea = trimToNull(request.referenciaLinea());
        String motivo = trimToNull(request.motivo());


        Producto producto = productoRepository.findByIdForUpdate(request.productoId())
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Producto no encontrado con id: " + request.productoId()));


        if (refExterna != null && refLinea != null) {
            Optional<MovimientoStock> existente = movimientoRepository
                    .findByReferenciaExternaAndReferenciaLinea(refExterna, refLinea);
            if (existente.isPresent()) {
                MovimientoStock mov = existente.get();
                if (mov.getProducto().getId().equals(producto.getId()) && mov.getTipo() == request.tipo()) {
                    return new ResultadoRegistro(MovimientoResponse.from(mov), false);
                }
                throw new ConflictException(String.format(
                        "Ya existe un movimiento para la referencia %s / %s con otro producto o tipo",
                        refExterna, refLinea));
            }
        }


        if (!producto.isActivo()) {
            throw new ConflictException(String.format(
                    "El producto %s está inactivo y no admite movimientos", producto.getSku()));
        }


        int stockActual = producto.getStockActual();
        int nuevoStock;
        if (request.tipo() == TipoMovimiento.SALIDA) {
            if (stockActual < request.cantidad()) {
                throw new StockInsuficienteException(producto.getSku(), stockActual, request.cantidad());
            }
            nuevoStock = stockActual - request.cantidad();
        } else {
            try {
                nuevoStock = Math.addExact(stockActual, request.cantidad());
            } catch (ArithmeticException ex) {
                throw new ConflictException(String.format(
                        "El stock resultante para %s excede el límite máximo permitido",
                        producto.getSku()));
            }
        }


        producto.setStockActual(nuevoStock);
        productoRepository.save(producto);

        MovimientoStock movimiento = new MovimientoStock(
                producto,
                request.tipo(),
                request.origen(),
                request.cantidad(),
                motivo,
                refExterna,
                refLinea,
                nuevoStock
        );
        MovimientoStock guardado = movimientoRepository.save(movimiento);

        return new ResultadoRegistro(MovimientoResponse.from(guardado), true);
    }

    @Transactional(readOnly = true)
    public List<MovimientoResponse> listar(
            Long productoId,
            TipoMovimiento tipo,
            LocalDate desde,
            LocalDate hasta,
            String referenciaExterna,
            String referenciaLinea) {
        LocalDateTime desdeInicio = (desde != null) ? desde.atStartOfDay() : null;
        LocalDateTime hastaExclusivo = (hasta != null) ? hasta.plusDays(1).atStartOfDay() : null;

        return movimientoRepository.buscar(
                        productoId,
                        tipo,
                        desdeInicio,
                        hastaExclusivo,
                        trimToNull(referenciaExterna),
                        trimToNull(referenciaLinea))
                .stream()
                .map(MovimientoResponse::from)
                .toList();
    }

    @Transactional(readOnly = true)
    public MovimientoResponse obtenerPorId(Long id) {
        MovimientoStock movimiento = movimientoRepository.findByIdConProducto(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Movimiento no encontrado con id: " + id));
        return MovimientoResponse.from(movimiento);
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}