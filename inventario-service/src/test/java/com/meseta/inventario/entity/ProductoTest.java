package com.meseta.inventario.entity;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

class ProductoTest {

    private Producto nuevoMonitor() {
        return new Producto("MON-024", "Monitor 24\"", new Categoria("Periféricos", null),
                new BigDecimal("95.00"), new BigDecimal("149.90"), 21, 5);
    }

    @Test
    void unProductoNuevoEstaActivoYSinStock() {
        Producto producto = nuevoMonitor();

        assertThat(producto.isActivo()).isTrue();
        assertThat(producto.getStockActual()).isZero();
    }

    @ParameterizedTest(name = "stock {0} con mínimo 5 -> bajo mínimo: {1}")
    @CsvSource({"4, true", "5, false", "6, false"})
    void estaBajoMinimoSoloSiElStockEsMenorQueElMinimo(int stock, boolean esperado) {
        Producto producto = nuevoMonitor();
        producto.setStockActual(stock);

        assertThat(producto.estaBajoMinimo()).isEqualTo(esperado);
    }
}
