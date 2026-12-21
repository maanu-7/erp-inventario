package com.meseta.inventario.controller;

import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.meseta.inventario.dto.ProductoResponse;
import com.meseta.inventario.dto.ProveedorProductoResponse;
import com.meseta.inventario.exception.GlobalExceptionHandler;
import com.meseta.inventario.exception.ResourceNotFoundException;
import com.meseta.inventario.exception.ServiceUnavailableException;
import com.meseta.inventario.service.ProductoService;
import java.math.BigDecimal;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

@WebMvcTest(ProductoController.class)
@Import(GlobalExceptionHandler.class)
class ProductoControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private ProductoService productoService;

    @Test
    void bajoMinimoDevuelve200() throws Exception {
        when(productoService.listarBajoMinimo()).thenReturn(List.of(producto()));

        mockMvc.perform(get("/api/productos/bajo-minimo"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].sku").value("MON-024"))
                .andExpect(jsonPath("$[0].categoriaNombre").value("Periféricos"))
                .andExpect(jsonPath("$[0].bajoMinimo").value(true));
    }

    @Test
    void proveedoresDevuelve200() throws Exception {
        when(productoService.listarProveedores(2L)).thenReturn(List.of(proveedor()));

        mockMvc.perform(get("/api/productos/2/proveedores"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].proveedorNombre").value("Distrinfo Castilla"))
                .andExpect(jsonPath("$[0].precioCompra").value(92.50))
                .andExpect(jsonPath("$[0].preferente").value(true));
    }

    @Test
    void proveedoresDevuelve404SiElProductoNoExiste() throws Exception {
        when(productoService.listarProveedores(99L))
                .thenThrow(new ResourceNotFoundException("Producto no encontrado con ID: 99"));

        mockMvc.perform(get("/api/productos/99/proveedores"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.status").value(404))
                .andExpect(jsonPath("$.message").value("Producto no encontrado con ID: 99"))
                .andExpect(jsonPath("$.path").value("/api/productos/99/proveedores"));
    }

    @Test
    void proveedoresDevuelve503SiComprasNoResponde() throws Exception {
        when(productoService.listarProveedores(2L))
                .thenThrow(new ServiceUnavailableException("Compras no responde."));

        mockMvc.perform(get("/api/productos/2/proveedores"))
                .andExpect(status().isServiceUnavailable())
                .andExpect(jsonPath("$.status").value(503))
                .andExpect(jsonPath("$.message").value("Compras no responde."));
    }

    private static ProductoResponse producto() {
        return new ProductoResponse(
                2L,
                "MON-024",
                "Monitor 24\"",
                "Monitor 24 pulgadas Full HD",
                2L,
                "Periféricos",
                new BigDecimal("95.00"),
                new BigDecimal("149.90"),
                21,
                1,
                5,
                "A-03",
                true,
                true);
    }

    private static ProveedorProductoResponse proveedor() {
        return new ProveedorProductoResponse(
                1L,
                "B12345678",
                "Distrinfo Castilla",
                "Distrinfo Castilla",
                2L,
                "MON-024-DI",
                new BigDecimal("92.50"),
                3,
                true);
    }
}
