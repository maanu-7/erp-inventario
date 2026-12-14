package com.meseta.inventario.controller;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.containsInAnyOrder;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.json.JsonCompareMode;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

/**
 * Prueba los endpoints de categorías y productos de principio a fin con los datos
 * semilla. @Transactional deshace los cambios de cada test.
 */
@SpringBootTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:catalogo;MODE=MySQL;DATABASE_TO_LOWER=TRUE",
        "spring.sql.init.mode=always",
        "spring.jpa.defer-datasource-initialization=true"
})
@AutoConfigureMockMvc
@Transactional
class CatalogoApiTest {

    private static final String MONITOR_27 = """
            {"sku": "MON-027", "nombre": "Monitor 27", "categoriaId": 2, "precioCoste": 120.5,
             "precioVenta": 199.9, "iva": 21, "stockMinimo": 4, "ubicacion": "A-04"}
            """;

    @Autowired
    private MockMvc api;

    // ---------- Categorías ----------

    @Test
    void listaLasCategoriasConSuNumeroDeProductos() throws Exception {
        api.perform(post("/api/categorias").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"nombre\": \"Audio\"}"))
                .andExpect(status().isCreated());

        api.perform(get("/api/categorias"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].nombre", contains("Audio", "Informática", "Papelería", "Periféricos")))
                .andExpect(jsonPath("$[*].numProductos", contains(0, 1, 2, 3)));
    }

    @Test
    void creaModificaYBorraUnaCategoria() throws Exception {
        String respuesta = api.perform(post("/api/categorias").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"nombre\": \"Audio\", \"descripcion\": \"Cascos\"}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.numProductos").value(0))
                .andReturn().getResponse().getContentAsString();
        String url = "/api/categorias/" + JsonPath.read(respuesta, "$.id");

        api.perform(put(url).contentType(MediaType.APPLICATION_JSON).content("{\"nombre\": \"Sonido\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.nombre").value("Sonido"));
        api.perform(delete(url)).andExpect(status().isNoContent()).andExpect(content().string(""));
        api.perform(get(url)).andExpect(status().isNotFound());
    }

    @Test
    void rechazaCategoriasNoValidasRepetidasOConProductos() throws Exception {
        api.perform(post("/api/categorias").contentType(MediaType.APPLICATION_JSON).content("{\"nombre\": \" \"}"))
                .andExpect(status().isBadRequest());
        api.perform(post("/api/categorias").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"nombre\": \"papelería\"}"))
                .andExpect(status().isConflict());
        api.perform(put("/api/categorias/1").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"nombre\": \"Papelería\"}"))
                .andExpect(status().isConflict());
        api.perform(delete("/api/categorias/2"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("No se puede borrar la categoría Periféricos: tiene 3 producto(s)"));
        api.perform(delete("/api/categorias/99")).andExpect(status().isNotFound());
    }

    // ---------- Productos ----------

    @Test
    void devuelveElProductoConLosCamposDelContrato() throws Exception {
        String esperado = """
                {"id": 2, "sku": "MON-024", "nombre": "Monitor 24\\"", "descripcion": "Monitor 24 pulgadas Full HD",
                 "categoriaId": 2, "categoriaNombre": "Periféricos", "precioCoste": 95.00, "precioVenta": 149.90,
                 "iva": 21, "stockActual": 6, "stockMinimo": 5, "ubicacion": "A-03", "activo": true,
                 "bajoMinimo": false}
                """;

        api.perform(get("/api/productos/2"))
                .andExpect(status().isOk())
                .andExpect(content().json(esperado, JsonCompareMode.STRICT))
                .andExpect(content().string(containsString("\"precioVenta\":149.90")));
        api.perform(get("/api/productos/sku/mon-024"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(2));
    }

    @Test
    void filtraElListadoDeProductos() throws Exception {
        api.perform(delete("/api/productos/4")).andExpect(status().isNoContent());

        api.perform(get("/api/productos")).andExpect(jsonPath("$", hasSize(6)));
        api.perform(get("/api/productos?q=monitor")).andExpect(jsonPath("$[*].sku", contains("MON-024")));
        api.perform(get("/api/productos?categoriaId=2&activo=true"))
                .andExpect(jsonPath("$[*].sku", containsInAnyOrder("MON-024", "TEC-010")));
    }

    @Test
    void creaUnProductoSinStock() throws Exception {
        api.perform(post("/api/productos").contentType(MediaType.APPLICATION_JSON).content(MONITOR_27))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").isNumber())
                .andExpect(jsonPath("$.stockActual").value(0))
                .andExpect(jsonPath("$.activo").value(true))
                .andExpect(jsonPath("$.bajoMinimo").value(true))
                .andExpect(content().string(containsString("\"precioCoste\":120.50")));
    }

    @Test
    void modificarIgnoraElStockQueEnvieElCliente() throws Exception {
        api.perform(put("/api/productos/2").contentType(MediaType.APPLICATION_JSON)
                        .content(MONITOR_27.replace("\"iva\": 21", "\"iva\": 10, \"stockActual\": 999")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.iva").value(10))
                .andExpect(jsonPath("$.stockActual").value(6));
    }

    @Test
    void laBajaEsLogica() throws Exception {
        api.perform(delete("/api/productos/2")).andExpect(status().isNoContent());

        api.perform(get("/api/productos/2"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.activo").value(false));
    }

    @ParameterizedTest(name = "{0} -> {1}: 400 en {2}")
    @CsvSource(quoteCharacter = '\'', value = {
            "'\"iva\": 21', '\"iva\": 18', 'iva: el IVA debe ser 4, 10 o 21'",
            "'\"iva\": 21', '\"iva\": null', iva",
            "'\"precioCoste\": 120.5', '\"precioCoste\": 0', precioCoste",
            "'\"precioVenta\": 199.9', '\"precioVenta\": -1', precioVenta",
            "'\"precioVenta\": 199.9', '\"precioVenta\": 1.999', precioVenta",
            "'\"stockMinimo\": 4', '\"stockMinimo\": -1', stockMinimo",
            "'\"MON-027\"', '\"\"', sku"
    })
    void rechazaProductosNoValidos(String original, String cambio, String mensaje) throws Exception {
        api.perform(post("/api/productos").contentType(MediaType.APPLICATION_JSON)
                        .content(MONITOR_27.replace(original, cambio)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message", containsString(mensaje)));
    }

    @Test
    void rechazaSkuRepetidoYCategoriaOProductoInexistentes() throws Exception {
        api.perform(post("/api/productos").contentType(MediaType.APPLICATION_JSON)
                        .content(MONITOR_27.replace("MON-027", "MON-024")))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Ya existe un producto con el SKU MON-024"));
        api.perform(put("/api/productos/1").contentType(MediaType.APPLICATION_JSON)
                        .content(MONITOR_27.replace("MON-027", "MON-024")))
                .andExpect(status().isConflict());
        api.perform(post("/api/productos").contentType(MediaType.APPLICATION_JSON)
                        .content(MONITOR_27.replace("\"categoriaId\": 2", "\"categoriaId\": 99")))
                .andExpect(status().isNotFound());
        api.perform(get("/api/productos/99")).andExpect(status().isNotFound());
        api.perform(get("/api/productos/sku/NADA")).andExpect(status().isNotFound());
        api.perform(delete("/api/productos/99")).andExpect(status().isNotFound());
    }
}
