package com.meseta.inventario.service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.meseta.inventario.dto.EstadisticasResponse;
import com.meseta.inventario.dto.EstadisticasResponse.Kpi;
import com.meseta.inventario.dto.EstadisticasResponse.Punto;
import com.meseta.inventario.dto.EstadisticasResponse.Serie;
import com.meseta.inventario.entity.Producto;
import com.meseta.inventario.repository.MovimientoStockRepository;
import com.meseta.inventario.repository.ProductoRepository;

@Service
public class EstadisticasService {

	private final ProductoRepository productoRepository;
	private final MovimientoStockRepository movimientoRepository;

	public EstadisticasService(ProductoRepository productoRepository, MovimientoStockRepository movimientoRepository) {

		this.productoRepository = productoRepository;
		this.movimientoRepository = movimientoRepository;
	}

	@Transactional(readOnly = true)
	public EstadisticasResponse obtenerEstadisticas() {

		List<Producto> productos = productoRepository.findActivosConCategoria();

		int numProductos = productos.size();
		int productosBajoMinimo = 0;
		BigDecimal valorStock = BigDecimal.ZERO;

		for (Producto producto : productos) {

			if (producto.estaBajoMinimo()) {
				productosBajoMinimo++;
			}

			BigDecimal valorProducto = producto.getPrecioCoste()
					.multiply(BigDecimal.valueOf(producto.getStockActual()));

			valorStock = valorStock.add(valorProducto);
		}

		List<Kpi> kpis = List.of(new Kpi("numProductos", "Productos activos", BigDecimal.valueOf(numProductos), ""),

				new Kpi("productosBajoMinimo", "Productos bajo mínimo", BigDecimal.valueOf(productosBajoMinimo), ""),

				new Kpi("valorStock", "Valor del stock", valorStock, "€"));

		LocalDateTime generadoEn = LocalDateTime.now();

		return new EstadisticasResponse("inventario", generadoEn, kpis,
				List.of(obtenerMovimientosPorDia(generadoEn.toLocalDate())));
	}

	private Serie obtenerMovimientosPorDia(LocalDate hoy) {

		LocalDate inicio = hoy.minusDays(29);

		var resultados = movimientoRepository.contarMovimientosPorDia(inicio.atStartOfDay(),
				hoy.plusDays(1).atStartOfDay());

		Map<LocalDate, Long> movimientos = new HashMap<>();

		for (var resultado : resultados) {

			LocalDate fecha = LocalDate.of(resultado.getAnio(), resultado.getMes(), resultado.getDia());

			movimientos.put(fecha, resultado.getTotal());
		}

		List<Punto> puntos = new ArrayList<>();

		for (int i = 0; i < 30; i++) {

			LocalDate fecha = inicio.plusDays(i);

			long total = movimientos.getOrDefault(fecha, 0L);

			puntos.add(new Punto(fecha.toString(), total));
		}

		return new Serie("movimientosPorDia", "Movimientos por día", puntos);
	}
}