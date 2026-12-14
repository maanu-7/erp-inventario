package com.meseta.inventario.service;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import com.meseta.inventario.client.ComprasClient;
import com.meseta.inventario.dto.ProductoResponse;
import com.meseta.inventario.dto.ProveedorProductoResponse;
import com.meseta.inventario.dto.ValoracionResponse;
import com.meseta.inventario.entity.Categoria;
import com.meseta.inventario.entity.Producto;
import com.meseta.inventario.exception.ResourceNotFoundException;
import com.meseta.inventario.exception.ServiceUnavailableException;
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
import org.mockito.junit.jupiter.MockitoSettings;
import org.mockito.quality.Strictness;

@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
class ProductoInformesServiceTest {

    @Mock
    private ProductoRepository productos;

    @Mock
    private CategoriaRepository categorias;

    @Mock
    private ComprasClient compras;

    @InjectMocks
    private ProductoService servicio;

    @Test
    void listaProductosBajoMinimo() {
        Producto producto = producto(2L, "MON-024", "Monitor 24\"", 2L, "Periféricos",
                "95.00", "149.90", 1, 5, true);
        when(productos.findBajoMinimo()).thenReturn(List.of(producto));

        List<ProductoResponse> respuesta = servicio.listarBajoMinimo();

        assertEquals(1, respuesta.size());
        assertEquals("MON-024", respuesta.getFirst().sku());
        assertEquals("Periféricos", respuesta.getFirst().categoriaNombre());
        assertTrue(respuesta.getFirst().bajoMinimo());
    }

    @Test
    void calculaValoracionTotalYPorCategoria() {
        Producto portatil = producto(1L, "PORT-001", "Portátil 15\"", 1L, "Informática",
                "550.00", "799.00", 12, 5, true);
        Producto monitor = producto(2L, "MON-024", "Monitor 24\"", 1L, "Informática",
                "95.00", "149.90", 6, 5, true);
        Producto folios = producto(5L, "PAP-A4", "Folios A4 500 h.", 3L, "Papelería",
                "2.80", "4.95", 200, 50, true);
        when(productos.findActivosConCategoria()).thenReturn(List.of(portatil, monitor, folios));

        ValoracionResponse respuesta = servicio.obtenerValoracion();

        assertEquals(new BigDecimal("7730.00"), respuesta.valorTotal());
        assertEquals(218, respuesta.unidadesTotales());
        assertEquals(2, respuesta.porCategoria().size());

        ValoracionResponse.ValoracionCategoria informatica = respuesta.porCategoria().getFirst();
        assertEquals(1L, informatica.categoriaId());
        assertEquals(18, informatica.unidades());
        assertEquals(new BigDecimal("7170.00"), informatica.valor());

        ValoracionResponse.ValoracionCategoria papeleria = respuesta.porCategoria().get(1);
        assertEquals(3L, papeleria.categoriaId());
        assertEquals(200, papeleria.unidades());
        assertEquals(new BigDecimal("560.00"), papeleria.valor());
    }

    @Test
    void devuelveProveedoresDelProducto() {
        when(productos.findById(2L)).thenReturn(Optional.of(mock(Producto.class)));
        ProveedorProductoResponse proveedor = new ProveedorProductoResponse(
                1L, "B12345678", "Distrinfo Castilla", "Distrinfo Castilla",
                2L, "MON-024-DI", new BigDecimal("92.50"), 3, true);
        when(compras.obtenerProveedores(2L)).thenReturn(List.of(proveedor));

        List<ProveedorProductoResponse> respuesta = servicio.listarProveedores(2L);

        assertEquals(1, respuesta.size());
        assertEquals("Distrinfo Castilla", respuesta.getFirst().proveedorNombre());
        assertEquals(new BigDecimal("92.50"), respuesta.getFirst().precioCompra());
    }

    @Test
    void fallaSiElProductoNoExiste() {
        when(productos.findById(99L)).thenReturn(Optional.empty());

        assertThrows(ResourceNotFoundException.class, () -> servicio.listarProveedores(99L));
    }

    @Test
    void fallaSiComprasNoResponde() {
        when(productos.findById(2L)).thenReturn(Optional.of(mock(Producto.class)));
        when(compras.obtenerProveedores(2L))
                .thenThrow(new ServiceUnavailableException("Compras no responde."));

        assertThrows(ServiceUnavailableException.class, () -> servicio.listarProveedores(2L));
    }

    @Test
    void devuelveListaVaciaSiNoHayProveedores() {
        when(productos.findById(2L)).thenReturn(Optional.of(mock(Producto.class)));
        when(compras.obtenerProveedores(2L)).thenReturn(List.of());

        assertTrue(servicio.listarProveedores(2L).isEmpty());
    }

    @Test
    void valoracionSinProductosEsCero() {
        when(productos.findActivosConCategoria()).thenReturn(List.of());

        ValoracionResponse respuesta = servicio.obtenerValoracion();

        assertEquals(new BigDecimal("0.00"), respuesta.valorTotal());
        assertEquals(0, respuesta.unidadesTotales());
        assertTrue(respuesta.porCategoria().isEmpty());
    }

    private static Producto producto(
            Long id,
            String sku,
            String nombre,
            Long categoriaId,
            String categoriaNombre,
            String precioCoste,
            String precioVenta,
            int stockActual,
            int stockMinimo,
            boolean activo) {
        Producto producto = mock(Producto.class);
        Categoria categoria = mock(Categoria.class);
        when(categoria.getId()).thenReturn(categoriaId);
        when(categoria.getNombre()).thenReturn(categoriaNombre);
        when(producto.getId()).thenReturn(id);
        when(producto.getSku()).thenReturn(sku);
        when(producto.getNombre()).thenReturn(nombre);
        when(producto.getDescripcion()).thenReturn("Descripción de " + nombre);
        when(producto.getCategoria()).thenReturn(categoria);
        when(producto.getPrecioCoste()).thenReturn(new BigDecimal(precioCoste));
        when(producto.getPrecioVenta()).thenReturn(new BigDecimal(precioVenta));
        when(producto.getIva()).thenReturn(21);
        when(producto.getStockActual()).thenReturn(stockActual);
        when(producto.getStockMinimo()).thenReturn(stockMinimo);
        when(producto.getUbicacion()).thenReturn("A-01");
        when(producto.isActivo()).thenReturn(activo);
        when(producto.estaBajoMinimo()).thenReturn(activo && stockActual < stockMinimo);
        return producto;
    }
}
