package com.meseta.inventario.service;

import com.meseta.inventario.client.ComprasClient;
import com.meseta.inventario.dto.ProductoRequest;
import com.meseta.inventario.dto.ProductoResponse;
import com.meseta.inventario.dto.ProveedorProductoResponse;
import com.meseta.inventario.dto.ValoracionResponse;
import com.meseta.inventario.dto.ValoracionResponse.ValoracionCategoria;
import com.meseta.inventario.entity.Categoria;
import com.meseta.inventario.entity.Producto;
import com.meseta.inventario.exception.ConflictException;
import com.meseta.inventario.exception.ResourceNotFoundException;
import com.meseta.inventario.repository.CategoriaRepository;
import com.meseta.inventario.repository.ProductoRepository;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional
public class ProductoService {

    private final ProductoRepository productos;
    private final CategoriaRepository categorias;
    private final ComprasClient compras;

    public ProductoService(ProductoRepository productos, CategoriaRepository categorias,
            ComprasClient compras) {
        this.productos = productos;
        this.categorias = categorias;
        this.compras = compras;
    }

    // ---------- Catálogo (paquete A) ----------

    @Transactional(readOnly = true)
    public List<ProductoResponse> listar(String q, Long categoriaId, Boolean activo) {
        String texto = (q == null || q.isBlank()) ? null : q.trim();
        return productos.buscar(texto, categoriaId, activo).stream()
                .map(ProductoResponse::desde)
                .toList();
    }

    @Transactional(readOnly = true)
    public ProductoResponse obtener(Long id) {
        return ProductoResponse.desde(buscar(id));
    }

    @Transactional(readOnly = true)
    public ProductoResponse obtenerPorSku(String sku) {
        return productos.findBySkuIgnoreCase(sku)
                .map(ProductoResponse::desde)
                .orElseThrow(() -> new ResourceNotFoundException("Producto no encontrado con SKU: " + sku));
    }

    /** El producto se crea activo y con stock 0. */
    public ProductoResponse crear(ProductoRequest datos) {
        String sku = datos.sku().trim();
        if (productos.existsBySkuIgnoreCase(sku)) {
            throw skuRepetido(sku);
        }
        Producto producto = new Producto(sku, datos.nombre().trim(), buscarCategoria(datos.categoriaId()),
                datos.precioCoste(), datos.precioVenta(), datos.iva(), datos.stockMinimo());
        producto.setDescripcion(datos.descripcion());
        producto.setUbicacion(datos.ubicacion());
        return ProductoResponse.desde(guardar(producto));
    }

    /** Cambia los datos del producto, pero no su stock ni si está activo. */
    public ProductoResponse modificar(Long id, ProductoRequest datos) {
        Producto producto = buscar(id);
        String sku = datos.sku().trim();
        if (productos.existsBySkuIgnoreCaseAndIdNot(sku, id)) {
            throw skuRepetido(sku);
        }
        producto.setCategoria(buscarCategoria(datos.categoriaId()));
        producto.setSku(sku);
        producto.setNombre(datos.nombre().trim());
        producto.setDescripcion(datos.descripcion());
        producto.setPrecioCoste(datos.precioCoste());
        producto.setPrecioVenta(datos.precioVenta());
        producto.setIva(datos.iva());
        producto.setStockMinimo(datos.stockMinimo());
        producto.setUbicacion(datos.ubicacion());
        return ProductoResponse.desde(guardar(producto));
    }

    /** Baja lógica: el producto y sus movimientos se conservan. */
    public void darDeBaja(Long id) {
        buscar(id).setActivo(false);
    }

    // ---------- Alertas, valoración y proveedores (paquete C) ----------

    /** Productos activos con stock por debajo del mínimo (I4). */
    @Transactional(readOnly = true)
    public List<ProductoResponse> listarBajoMinimo() {
        return productos.findBajoMinimo().stream()
                .map(ProductoResponse::desde)
                .toList();
    }

    /** Valor = stockActual × precioCoste de los productos activos, total y por categoría. */
    @Transactional(readOnly = true)
    public ValoracionResponse obtenerValoracion() {
        Map<Long, AcumuladoCategoria> acumulados = new LinkedHashMap<>();
        BigDecimal total = BigDecimal.ZERO;
        int unidadesTotales = 0;

        for (Producto producto : productos.findActivosConCategoria()) {
            BigDecimal valor = producto.getPrecioCoste()
                    .multiply(BigDecimal.valueOf(producto.getStockActual()))
                    .setScale(2, RoundingMode.HALF_UP);

            total = total.add(valor);
            unidadesTotales += producto.getStockActual();

            Categoria categoria = producto.getCategoria();
            AcumuladoCategoria acumulado = acumulados.computeIfAbsent(
                    categoria.getId(),
                    id -> new AcumuladoCategoria(id, categoria.getNombre()));
            acumulado.unidades += producto.getStockActual();
            acumulado.valor = acumulado.valor.add(valor);
        }

        List<ValoracionCategoria> porCategoria = acumulados.values().stream()
                .map(acumulado -> new ValoracionCategoria(
                        acumulado.categoriaId,
                        acumulado.categoriaNombre,
                        acumulado.unidades,
                        acumulado.valor.setScale(2, RoundingMode.HALF_UP)))
                .toList();

        return new ValoracionResponse(
                LocalDateTime.now(),
                total.setScale(2, RoundingMode.HALF_UP),
                unidadesTotales,
                porCategoria);
    }

    /** Proveedores del producto consultando Compras (I8); 404 si el producto no existe. */
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    public List<ProveedorProductoResponse> listarProveedores(Long productoId) {
        buscar(productoId);
        return compras.obtenerProveedores(productoId);
    }

    /**
     * Guarda en el momento para detectar el SKU repetido por otra petición simultánea:
     * las dos pasan la comprobación previa y la clave única de la base de datos rechaza la segunda.
     */
    private Producto guardar(Producto producto) {
        String sku = producto.getSku();
        try {
            return productos.saveAndFlush(producto);
        } catch (DataIntegrityViolationException e) {
            throw skuRepetido(sku);
        }
    }

    private Producto buscar(Long id) {
        return productos.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Producto no encontrado con ID: " + id));
    }

    private Categoria buscarCategoria(Long id) {
        return categorias.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Categoría no encontrada con ID: " + id));
    }

    private ConflictException skuRepetido(String sku) {
        return new ConflictException("Ya existe un producto con el SKU " + sku);
    }

    private static final class AcumuladoCategoria {
        private final Long categoriaId;
        private final String categoriaNombre;
        private int unidades;
        private BigDecimal valor = BigDecimal.ZERO;

        private AcumuladoCategoria(Long categoriaId, String categoriaNombre) {
            this.categoriaId = categoriaId;
            this.categoriaNombre = categoriaNombre;
        }
    }
}
