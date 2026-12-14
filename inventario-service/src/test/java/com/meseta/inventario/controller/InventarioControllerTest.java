package com.meseta.inventario.controller;

import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.meseta.inventario.dto.ValoracionResponse;
import com.meseta.inventario.service.ProductoService;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

@WebMvcTest(InventarioController.class)
class InventarioControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private ProductoService productoService;

    @Test
    void valoracionDevuelve200() throws Exception {
        when(productoService.obtenerValoracion()).thenReturn(new ValoracionResponse(
                LocalDateTime.of(2026, 12, 11, 10, 0),
                new BigDecimal("8850.00"),
                301,
                List.of(new ValoracionResponse.ValoracionCategoria(
                        1L, "Informática", 12, new BigDecimal("6600.00")))));

        mockMvc.perform(get("/api/inventario/valoracion"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.valorTotal").value(8850.00))
                .andExpect(jsonPath("$.unidadesTotales").value(301))
                .andExpect(jsonPath("$.porCategoria[0].categoriaNombre").value("Informática"));
    }
}
