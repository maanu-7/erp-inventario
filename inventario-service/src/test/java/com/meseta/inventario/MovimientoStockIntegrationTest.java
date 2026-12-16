package com.meseta.inventario;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.meseta.inventario.dto.MovimientoRequest;
import com.meseta.inventario.entity.Categoria;
import com.meseta.inventario.entity.MovimientoStock;
import com.meseta.inventario.entity.OrigenMovimiento;
import com.meseta.inventario.entity.Producto;
import com.meseta.inventario.entity.TipoMovimiento;
import com.meseta.inventario.exception.StockInsuficienteException;
import com.meseta.inventario.repository.CategoriaRepository;
import com.meseta.inventario.repository.MovimientoStockRepository;
import com.meseta.inventario.repository.ProductoRepository;
import com.meseta.inventario.service.MovimientoStockService;
import com.meseta.inventario.service.MovimientoStockService.ResultadoRegistro;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
class MovimientoStockIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private CategoriaRepository categoriaRepository;

    @Autowired
    private ProductoRepository productoRepository;

    @Autowired
    private MovimientoStockRepository movimientoRepository;

    @Autowired
    private MovimientoStockService movimientoService;

    private Categoria categoriaTest;
    private Producto productoActivo;
    private Producto productoInactivo;

    @BeforeEach
    void prepararDatos() {
        String sufijo = UUID.randomUUID().toString().substring(0, 8);
        categoriaTest = categoriaRepository.save(
                new Categoria("CatTest-" + sufijo, "Categoría temporal para tests de movimientos"));

        Producto activo = new Producto(
                "TST-ACT-" + sufijo,
                "Monitor Test",
                categoriaTest,
                new BigDecimal("95.00"),
                new BigDecimal("149.90"),
                21,
                5);
        activo.setStockActual(6);
        productoActivo = productoRepository.save(activo);

        Producto inactivo = new Producto(
                "TST-INA-" + sufijo,
                "Monitor Inactivo",
                categoriaTest,
                new BigDecimal("95.00"),
                new BigDecimal("149.90"),
                21,
                5);
        inactivo.setStockActual(10);
        inactivo.setActivo(false);
        productoInactivo = productoRepository.save(inactivo);
    }

    @AfterEach
    void limpiarDatos() {
        if (productoActivo != null) {
            movimientoRepository.deleteByProductoId(productoActivo.getId());
            productoRepository.deleteById(productoActivo.getId());
        }
        if (productoInactivo != null) {
            movimientoRepository.deleteByProductoId(productoInactivo.getId());
            productoRepository.deleteById(productoInactivo.getId());
        }
        if (categoriaTest != null) {
            categoriaRepository.deleteById(categoriaTest.getId());
        }
    }

    @Test
    void entradaYAjusteSumanStockYDevuelven201() throws Exception {
        MovimientoRequest entrada = new MovimientoRequest(
                productoActivo.getId(),
                TipoMovimiento.ENTRADA,
                OrigenMovimiento.COMPRA,
                4,
                "Recepción de compra",
                "PC-TEST-001",
                "PC-TEST-001-1");

        mockMvc.perform(post("/api/movimientos")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(entrada)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.productoId").value(productoActivo.getId()))
                .andExpect(jsonPath("$.productoSku").value(productoActivo.getSku()))
                .andExpect(jsonPath("$.tipo").value("ENTRADA"))
                .andExpect(jsonPath("$.stockResultante").value(10));

        MovimientoRequest ajuste = new MovimientoRequest(
                productoActivo.getId(),
                TipoMovimiento.AJUSTE,
                OrigenMovimiento.MANUAL,
                3,
                "Recuento de almacén",
                null,
                null);

        mockMvc.perform(post("/api/movimientos")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(ajuste)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.stockResultante").value(13));

        assertThat(productoRepository.findById(productoActivo.getId()).orElseThrow().getStockActual())
                .isEqualTo(13);
    }

    @Test
    void salidaRestaStockYDevuelve201() throws Exception {
        MovimientoRequest salida = new MovimientoRequest(
                productoActivo.getId(),
                TipoMovimiento.SALIDA,
                OrigenMovimiento.VENTA,
                5,
                "Pedido servido",
                "PV-TEST-001",
                "PV-TEST-001-1");

        mockMvc.perform(post("/api/movimientos")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(salida)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.stockResultante").value(1));

        assertThat(productoRepository.findById(productoActivo.getId()).orElseThrow().getStockActual())
                .isEqualTo(1);
    }

    @Test
    void salidaSinStockSuficienteDevuelve409YNoModificaStock() throws Exception {
        MovimientoRequest salida = new MovimientoRequest(
                productoActivo.getId(),
                TipoMovimiento.SALIDA,
                OrigenMovimiento.VENTA,
                10,
                "Demasiada cantidad",
                "PV-TEST-002",
                "PV-TEST-002-1");

        String mensajeEsperado = String.format(
                "Stock insuficiente para %s: disponible 6, solicitado 10", productoActivo.getSku());

        mockMvc.perform(post("/api/movimientos")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(salida)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.status").value(409))
                .andExpect(jsonPath("$.message").value(mensajeEsperado));

        assertThat(productoRepository.findById(productoActivo.getId()).orElseThrow().getStockActual())
                .isEqualTo(6);
    }

    @Test
    void movimientoEnProductoInactivoDevuelve409ConMensajeDelContrato() throws Exception {
        MovimientoRequest entrada = new MovimientoRequest(
                productoInactivo.getId(),
                TipoMovimiento.ENTRADA,
                OrigenMovimiento.MANUAL,
                2,
                "Intento sobre inactivo",
                null,
                null);

        String mensajeEsperado = String.format(
                "El producto %s está inactivo y no admite movimientos", productoInactivo.getSku());

        mockMvc.perform(post("/api/movimientos")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(entrada)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.status").value(409))
                .andExpect(jsonPath("$.message").value(mensajeEsperado));
    }

    @Test
    void reintentoConMismaReferenciaYLineaDevuelve200AntesDeValidarStock() throws Exception {
        MovimientoRequest salidaTotal = new MovimientoRequest(
                productoActivo.getId(),
                TipoMovimiento.SALIDA,
                OrigenMovimiento.VENTA,
                6,
                "Deja el stock a cero",
                "PV-RETRY-001",
                "PV-RETRY-001-1");

        String respuestaInicial = mockMvc.perform(post("/api/movimientos")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(salidaTotal)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.stockResultante").value(0))
                .andReturn()
                .getResponse()
                .getContentAsString();

        Long idCreado = objectMapper.readTree(respuestaInicial).get("id").asLong();

        mockMvc.perform(post("/api/movimientos")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(salidaTotal)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(idCreado))
                .andExpect(jsonPath("$.stockResultante").value(0));

        assertThat(productoRepository.findById(productoActivo.getId()).orElseThrow().getStockActual())
                .isZero();
        assertThat(movimientoRepository.buscar(
                productoActivo.getId(), null, null, null, "PV-RETRY-001", "PV-RETRY-001-1"))
                .hasSize(1);
    }

    @Test
    void dosSalidasConcurrentesNoDejanElStockEnNegativo() throws Exception {
        // Stock inicial = 6; lanzamos dos salidas simultáneas de 5 unidades.
        ExecutorService executor = Executors.newFixedThreadPool(2);
        CountDownLatch listos = new CountDownLatch(2);
        CountDownLatch disparo = new CountDownLatch(1);

        try {
            List<Future<Object>> resultados = new ArrayList<>();
            for (int i = 1; i <= 2; i++) {
                final String linea = "PV-CONC-1-" + i;
                resultados.add(executor.submit(() -> {
                    listos.countDown();
                    disparo.await();
                    try {
                        return movimientoService.registrar(new MovimientoRequest(
                                productoActivo.getId(),
                                TipoMovimiento.SALIDA,
                                OrigenMovimiento.VENTA,
                                5,
                                "Salida concurrente " + linea,
                                "PV-CONC-1",
                                linea));
                    } catch (StockInsuficienteException ex) {
                        return ex;
                    }
                }));
            }

            listos.await();
            disparo.countDown();

            int exitos = 0;
            int conflictosStock = 0;
            for (Future<Object> future : resultados) {
                Object res = future.get();
                if (res instanceof ResultadoRegistro) {
                    exitos++;
                } else if (res instanceof StockInsuficienteException) {
                    conflictosStock++;
                }
            }

            assertThat(exitos).isEqualTo(1);
            assertThat(conflictosStock).isEqualTo(1);
            assertThat(productoRepository.findById(productoActivo.getId()).orElseThrow().getStockActual())
                    .isEqualTo(1);
        } finally {
            executor.shutdownNow();
        }
    }

    @Test
    void listarConFiltrosYDetallePorId() throws Exception {
        MovimientoStock antiguo = new MovimientoStock(
                productoActivo,
                TipoMovimiento.ENTRADA,
                OrigenMovimiento.COMPRA,
                4,
                "Movimiento antiguo",
                "PC-FILTRO-1",
                "PC-FILTRO-1-1",
                10);
        antiguo.setFecha(LocalDateTime.of(2026, 11, 5, 10, 0, 0));
        antiguo = movimientoRepository.save(antiguo);

        MovimientoStock reciente = new MovimientoStock(
                productoActivo,
                TipoMovimiento.SALIDA,
                OrigenMovimiento.VENTA,
                2,
                "Movimiento reciente",
                "PV-FILTRO-2",
                "PV-FILTRO-2-1",
                8);
        reciente.setFecha(LocalDateTime.of(2026, 11, 20, 15, 30, 0));
        reciente = movimientoRepository.save(reciente);

        mockMvc.perform(get("/api/movimientos")
                        .param("productoId", productoActivo.getId().toString()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2))
                .andExpect(jsonPath("$[0].id").value(reciente.getId()))
                .andExpect(jsonPath("$[1].id").value(antiguo.getId()));

        mockMvc.perform(get("/api/movimientos")
                        .param("productoId", productoActivo.getId().toString())
                        .param("tipo", "ENTRADA")
                        .param("desde", "2026-11-01")
                        .param("hasta", "2026-11-10")
                        .param("referenciaExterna", "PC-FILTRO-1")
                        .param("referenciaLinea", "PC-FILTRO-1-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].id").value(antiguo.getId()));

        mockMvc.perform(get("/api/movimientos/{id}", reciente.getId()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(reciente.getId()))
                .andExpect(jsonPath("$.referenciaExterna").value("PV-FILTRO-2"));

        mockMvc.perform(get("/api/movimientos/{id}", 999999L))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.status").value(404));
    }
    @Test
    void entradaQueDesbordaStockDevuelve409YNoModificaStock() throws Exception {
        MovimientoRequest entradaGigante = new MovimientoRequest(
                productoActivo.getId(),
                TipoMovimiento.ENTRADA,
                OrigenMovimiento.MANUAL,
                2147483647,
                "Entrada que supera el límite máximo de stock",
                null,
                null);

        mockMvc.perform(post("/api/movimientos")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(entradaGigante)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.status").value(409))
                .andExpect(jsonPath("$.message").isNotEmpty());

        assertThat(productoRepository.findById(productoActivo.getId()).orElseThrow().getStockActual())
                .isEqualTo(6);
        assertThat(movimientoRepository.buscar(productoActivo.getId(), null, null, null, null, null))
                .isEmpty();
    }
}