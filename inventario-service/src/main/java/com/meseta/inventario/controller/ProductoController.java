package com.meseta.inventario.controller;

import com.meseta.inventario.dto.ProductoRequest;
import com.meseta.inventario.dto.ProductoResponse;
import com.meseta.inventario.dto.ProveedorProductoResponse;
import com.meseta.inventario.service.ProductoService;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/productos")
@Tag(name = "Productos")
public class ProductoController {

    private final ProductoService servicio;

    public ProductoController(ProductoService servicio) {
        this.servicio = servicio;
    }

    @GetMapping
    public List<ProductoResponse> listar(
            @RequestParam(required = false) String q,
            @RequestParam(required = false) Long categoriaId,
            @RequestParam(required = false) Boolean activo) {
        return servicio.listar(q, categoriaId, activo);
    }

    /** Productos activos con stock por debajo del mínimo (I4). */
    @GetMapping("/bajo-minimo")
    public List<ProductoResponse> listarBajoMinimo() {
        return servicio.listarBajoMinimo();
    }

    /** Integración I2: Ventas consulta aquí el precio, el IVA y el stock. */
    @GetMapping("/{id}")
    public ProductoResponse obtener(@PathVariable Long id) {
        return servicio.obtener(id);
    }

    @GetMapping("/sku/{sku}")
    public ProductoResponse obtenerPorSku(@PathVariable String sku) {
        return servicio.obtenerPorSku(sku);
    }

    /** Proveedores del producto consultando Compras (I8). */
    @GetMapping("/{id}/proveedores")
    public List<ProveedorProductoResponse> listarProveedores(@PathVariable Long id) {
        return servicio.listarProveedores(id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ProductoResponse crear(@Valid @RequestBody ProductoRequest datos) {
        return servicio.crear(datos);
    }

    @PutMapping("/{id}")
    public ProductoResponse modificar(@PathVariable Long id, @Valid @RequestBody ProductoRequest datos) {
        return servicio.modificar(id, datos);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void darDeBaja(@PathVariable Long id) {
        servicio.darDeBaja(id);
    }
}
