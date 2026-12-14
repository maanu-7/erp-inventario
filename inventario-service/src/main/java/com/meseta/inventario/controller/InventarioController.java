package com.meseta.inventario.controller;

import com.meseta.inventario.dto.ValoracionResponse;
import com.meseta.inventario.service.ProductoService;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/inventario")
@Tag(name = "Informes")
public class InventarioController {

    private final ProductoService servicio;

    public InventarioController(ProductoService servicio) {
        this.servicio = servicio;
    }

    @GetMapping("/valoracion")
    public ValoracionResponse obtenerValoracion() {
        return servicio.obtenerValoracion();
    }
}
