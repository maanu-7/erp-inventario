package com.meseta.inventario.controller;

import com.meseta.inventario.dto.MovimientoRequest;
import com.meseta.inventario.dto.MovimientoResponse;
import com.meseta.inventario.entity.TipoMovimiento;
import com.meseta.inventario.service.MovimientoStockService;
import com.meseta.inventario.service.MovimientoStockService.ResultadoRegistro;
import jakarta.validation.Valid;
import java.time.LocalDate;
import java.util.List;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/movimientos")
public class MovimientoStockController {

    private final MovimientoStockService movimientoService;

    public MovimientoStockController(MovimientoStockService movimientoService) {
        this.movimientoService = movimientoService;
    }

    @GetMapping
    public List<MovimientoResponse> listar(
            @RequestParam(required = false) Long productoId,
            @RequestParam(required = false) TipoMovimiento tipo,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate desde,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate hasta,
            @RequestParam(required = false) String referenciaExterna,
            @RequestParam(required = false) String referenciaLinea) {
        return movimientoService.listar(productoId, tipo, desde, hasta, referenciaExterna, referenciaLinea);
    }

    @GetMapping("/{id}")
    public MovimientoResponse obtenerPorId(@PathVariable Long id) {
        return movimientoService.obtenerPorId(id);
    }

    @PostMapping
    public ResponseEntity<MovimientoResponse> registrar(@Valid @RequestBody MovimientoRequest request) {
        ResultadoRegistro resultado = movimientoService.registrar(request);
        HttpStatus status = resultado.creado() ? HttpStatus.CREATED : HttpStatus.OK;
        return ResponseEntity.status(status).body(resultado.movimiento());
    }
}