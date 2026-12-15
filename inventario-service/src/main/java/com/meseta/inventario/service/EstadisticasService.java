package com.meseta.inventario.service;

import com.meseta.inventario.dto.EstadisticasResponse;
import com.meseta.inventario.dto.EstadisticasResponse.Kpi;
import com.meseta.inventario.entity.Producto;
import com.meseta.inventario.repository.ProductoRepository;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class EstadisticasService {

    private final ProductoRepository productoRepository;

    public EstadisticasService(ProductoRepository productoRepository) {
        this.productoRepository = productoRepository;
    }

    @Transactional(readOnly = true)
    public EstadisticasResponse obtenerEstadisticas() {

        List<Producto> productos =
                productoRepository.findActivosConCategoria();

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

        List<Kpi> kpis = List.of(
                new Kpi("numProductos", "Productos activos",
                        BigDecimal.valueOf(numProductos), ""),

                new Kpi("productosBajoMinimo", "Productos bajo mínimo",
                        BigDecimal.valueOf(productosBajoMinimo), ""),

                new Kpi("valorStock", "Valor del stock",
                        valorStock, "€")
        );

        return new EstadisticasResponse(
                "inventario",
                LocalDateTime.now(),
                kpis,
                List.of()
        );
    }
}