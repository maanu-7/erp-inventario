package com.meseta.inventario.controller;

import com.meseta.inventario.dto.EstadisticasResponse;
import com.meseta.inventario.service.EstadisticasService;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/estadisticas")
public class EstadisticasController {

    private final EstadisticasService estadisticasService;

    public EstadisticasController(EstadisticasService estadisticasService) {
        this.estadisticasService = estadisticasService;
    }

    @GetMapping
    public EstadisticasResponse obtenerEstadisticas() {
        return estadisticasService.obtenerEstadisticas();
    }
}