package com.meseta.inventario.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.meseta.inventario.dto.ProductoRequest;
import com.meseta.inventario.dto.ProductoResponse;
import com.meseta.inventario.entity.Categoria;
import com.meseta.inventario.entity.Producto;
import com.meseta.inventario.exception.ConflictException;
import com.meseta.inventario.exception.ResourceNotFoundException;
import com.meseta.inventario.repository.CategoriaRepository;
import com.meseta.inventario.repository.ProductoRepository;
import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.dao.DataIntegrityViolationException;

@ExtendWith(MockitoExtension.class)
class ProductoServiceTest {

    @Mock
    private ProductoRepository productos;

    @Mock
    private CategoriaRepository categorias;

    @InjectMocks
    private ProductoService servicio;

    private final Categoria perifericos = new Categoria("Periféricos", null);

    private ProductoRequest datos(String sku) {
        return new ProductoRequest(sku, "Monitor 27\"", null, 2L,
                new BigDecimal("120"), new BigDecimal("199.9"), 21, 4, "A-04");
    }

    private Producto monitorConStock(int stock) {
        Producto producto = new Producto("MON-024", "Monitor 24\"", perifericos,
                new BigDecimal("95.00"), new BigDecimal("149.90"), 21, 5);
        producto.setStockActual(stock);
        return producto;
    }

    @Test
    void creaElProductoActivoYConStockCero() {
        when(categorias.findById(2L)).thenReturn(Optional.of(perifericos));
        when(productos.saveAndFlush(any())).thenAnswer(llamada -> llamada.getArgument(0));

        ProductoResponse creado = servicio.crear(datos(" MON-027 "));

        assertThat(creado.sku()).isEqualTo("MON-027");
        assertThat(creado.stockActual()).isZero();
        assertThat(creado.activo()).isTrue();
        assertThat(creado.precioCoste()).isEqualTo(new BigDecimal("120.00"));
    }

    @Test
    void noCreaUnProductoConSkuRepetido() {
        when(productos.existsBySkuIgnoreCase("MON-024")).thenReturn(true);

        assertThatThrownBy(() -> servicio.crear(datos("MON-024")))
                .isInstanceOf(ConflictException.class)
                .hasMessage("Ya existe un producto con el SKU MON-024");
        verify(productos, never()).saveAndFlush(any());
    }

    @Test
    void siOtraAltaSimultaneaUsaElMismoSkuResponde409() {
        when(categorias.findById(2L)).thenReturn(Optional.of(perifericos));
        when(productos.existsBySkuIgnoreCase("MON-027")).thenReturn(false);
        when(productos.saveAndFlush(any())).thenThrow(new DataIntegrityViolationException("sku"));

        assertThatThrownBy(() -> servicio.crear(datos("MON-027")))
                .isInstanceOf(ConflictException.class)
                .hasMessage("Ya existe un producto con el SKU MON-027");
    }

    @Test
    void noCreaUnProductoSiLaCategoriaNoExiste() {
        when(categorias.findById(2L)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> servicio.crear(datos("MON-027")))
                .isInstanceOf(ResourceNotFoundException.class)
                .hasMessage("Categoría no encontrada con ID: 2");
        verify(productos, never()).saveAndFlush(any());
    }

    @Test
    void modificarNoCambiaElStock() {
        when(productos.findById(2L)).thenReturn(Optional.of(monitorConStock(6)));
        when(categorias.findById(2L)).thenReturn(Optional.of(perifericos));
        when(productos.saveAndFlush(any())).thenAnswer(llamada -> llamada.getArgument(0));

        ProductoResponse modificado = servicio.modificar(2L, datos("MON-027"));

        assertThat(modificado.sku()).isEqualTo("MON-027");
        assertThat(modificado.stockActual()).isEqualTo(6);
    }

    @Test
    void darDeBajaDesactivaElProductoSinBorrarlo() {
        Producto monitor = monitorConStock(6);
        when(productos.findById(2L)).thenReturn(Optional.of(monitor));

        servicio.darDeBaja(2L);

        assertThat(monitor.isActivo()).isFalse();
        verify(productos, never()).delete(any());
    }

    @Test
    void unaBusquedaEnBlancoNoFiltra() {
        when(productos.buscar(null, null, true)).thenReturn(List.of(monitorConStock(6)));

        assertThat(servicio.listar("  ", null, true)).hasSize(1);
    }
}
