package com.meseta.inventario.controller;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

/**
 * Prueba los endpoints del paquete C de principio a fin con los datos semilla.
 * La valoración esperada está calculada en docs/openapi.yaml (8850,00 € y 301 unidades).
 */
@SpringBootTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:informes;MODE=MySQL;DATABASE_TO_LOWER=TRUE",
        "spring.sql.init.mode=always",
        "spring.jpa.defer-datasource-initialization=true"
})
@AutoConfigureMockMvc
@Transactional
class InformesApiTest {

    private static final String PRODUCTO_SIN_STOCK = """
            {"sku": "MON-099", "nombre": "Monitor 27", "categoriaId": 2, "precioCoste": 120.5,
             "precioVenta": 199.9, "iva": 21, "stockMinimo": 4, "ubicacion": "A-04"}
            """;

    @Autowired
    private MockMvc api;

    @Test
    void valoraElInventarioDeLosDatosSemilla() throws Exception {
        api.perform(get("/api/inventario/valoracion"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.valorTotal").value(8850.00))
                .andExpect(jsonPath("$.unidadesTotales").value(301))
                .andExpect(jsonPath("$.porCategoria[*].categoriaNombre",
                        contains("Informática", "Periféricos", "Papelería")))
                .andExpect(jsonPath("$.porCategoria[*].unidades", contains(12, 81, 208)))
                .andExpect(jsonPath("$.porCategoria[*].valor", contains(6600.00, 1330.00, 920.00)));
    }

    @Test
    void losDatosSemillaNoTienenNadaBajoMinimo() throws Exception {
        api.perform(get("/api/productos/bajo-minimo"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(0)));
    }

    @Test
    void unProductoNuevoSinStockApareceBajoMinimo() throws Exception {
        api.perform(post("/api/productos").contentType(MediaType.APPLICATION_JSON)
                        .content(PRODUCTO_SIN_STOCK))
                .andExpect(status().isCreated());

        api.perform(get("/api/productos/bajo-minimo"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].sku", contains("MON-099")))
                .andExpect(jsonPath("$[0].stockActual").value(0))
                .andExpect(jsonPath("$[0].stockMinimo").value(4));
    }

    @Test
    void unProductoDadoDeBajaNoApareceBajoMinimo() throws Exception {
        String respuesta = api.perform(post("/api/productos").contentType(MediaType.APPLICATION_JSON)
                        .content(PRODUCTO_SIN_STOCK))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        String url = "/api/productos/" + JsonPath.read(respuesta, "$.id");

        api.perform(delete(url)).andExpect(status().isNoContent());

        api.perform(get("/api/productos/bajo-minimo"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(0)));
    }
}
