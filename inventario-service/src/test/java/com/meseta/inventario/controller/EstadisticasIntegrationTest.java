package com.meseta.inventario.controller;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDate;
import java.time.LocalDateTime;

@SpringBootTest(properties = { "spring.datasource.url=jdbc:h2:mem:estadisticas;MODE=MySQL;DATABASE_TO_LOWER=TRUE",
		"spring.sql.init.mode=always", "spring.jpa.defer-datasource-initialization=true" })
@AutoConfigureMockMvc
@Transactional
class EstadisticasIntegrationTest {

	@Autowired
	private MockMvc api;

	@Autowired
	private JdbcTemplate jdbc;

	@Test
	void devuelveEstadisticasIniciales() throws Exception {
		api.perform(get("/api/estadisticas")).andExpect(status().isOk())
				.andExpect(jsonPath("$.modulo").value("inventario")).andExpect(jsonPath("$.generadoEn").isNotEmpty())
				.andExpect(jsonPath("$.kpis", hasSize(3))).andExpect(jsonPath("$.kpis[0].valor").value(6))
				.andExpect(jsonPath("$.kpis[1].valor").value(0)).andExpect(jsonPath("$.kpis[2].valor").value(8850.0))
				.andExpect(jsonPath("$.series").isArray());
	}

	@Test
	void detectaProductosBajoMinimo() throws Exception {
		jdbc.update("UPDATE producto SET stock_actual = 2 WHERE sku = 'PORT-001'");

		api.perform(get("/api/estadisticas")).andExpect(status().isOk())
				.andExpect(jsonPath("$.kpis[1].valor").value(1));
	}

	@Test
	void excluyeProductosInactivos() throws Exception {
		jdbc.update("UPDATE producto SET activo = false WHERE sku = 'PORT-001'");

		api.perform(get("/api/estadisticas")).andExpect(status().isOk()).andExpect(jsonPath("$.kpis[0].valor").value(5))
				.andExpect(jsonPath("$.kpis[2].valor").value(2250.0));
	}

	@Test
	void devuelveCerosSinProductosActivos() throws Exception {
		jdbc.update("UPDATE producto SET activo = false");

		api.perform(get("/api/estadisticas")).andExpect(status().isOk()).andExpect(jsonPath("$.kpis[0].valor").value(0))
				.andExpect(jsonPath("$.kpis[1].valor").value(0)).andExpect(jsonPath("$.kpis[2].valor").value(0.0));
	}

	@Test
	void devuelveSerieDeTreintaDias() throws Exception {

		LocalDate hoy = LocalDate.now();

		api.perform(get("/api/estadisticas")).andExpect(status().isOk()).andExpect(jsonPath("$.series", hasSize(1)))
				.andExpect(jsonPath("$.series[0].nombre").value("movimientosPorDia"))
				.andExpect(jsonPath("$.series[0].puntos", hasSize(30)))
				.andExpect(jsonPath("$.series[0].puntos[0].etiqueta").value(hoy.minusDays(29).toString()))
				.andExpect(jsonPath("$.series[0].puntos[29].etiqueta").value(hoy.toString()));
	}

	@Test
	void devuelveCeroCuandoNoHayMovimientos() throws Exception {

		api.perform(get("/api/estadisticas")).andExpect(status().isOk())
				.andExpect(jsonPath("$.series[0].puntos[0].valor").value(0))
				.andExpect(jsonPath("$.series[0].puntos[15].valor").value(0))
				.andExpect(jsonPath("$.series[0].puntos[29].valor").value(0));
	}

	@Test
	void agrupaMovimientosPorDiaYExcluyeLosAntiguos() throws Exception {

		LocalDate hoy = LocalDate.now();

		insertarMovimiento(hoy.atTime(10, 0));
		insertarMovimiento(hoy.atTime(12, 0));
		insertarMovimiento(hoy.minusDays(1).atTime(9, 0));
		insertarMovimiento(hoy.minusDays(29).atStartOfDay());
		insertarMovimiento(hoy.minusDays(30).atTime(23, 59));

		api.perform(get("/api/estadisticas")).andExpect(status().isOk())
				.andExpect(jsonPath("$.series[0].puntos", hasSize(30)))
				.andExpect(jsonPath("$.series[0].puntos[0].valor").value(1))
				.andExpect(jsonPath("$.series[0].puntos[27].valor").value(0))
				.andExpect(jsonPath("$.series[0].puntos[28].valor").value(1))
				.andExpect(jsonPath("$.series[0].puntos[29].valor").value(2));
	}

	private void insertarMovimiento(LocalDateTime fecha) {

		jdbc.update("""
				INSERT INTO movimiento_stock
				(producto_id, tipo, origen, cantidad, fecha, stock_resultante)
				VALUES (?, ?, ?, ?, ?, ?)
				""", 1L, "ENTRADA", "MANUAL", 5, fecha, 17);
	}
}