package com.meseta.inventario.service;

import com.meseta.inventario.dto.CategoriaRequest;
import com.meseta.inventario.dto.CategoriaResponse;
import com.meseta.inventario.entity.Categoria;
import com.meseta.inventario.exception.ConflictException;
import com.meseta.inventario.exception.ResourceNotFoundException;
import com.meseta.inventario.repository.CategoriaRepository;
import com.meseta.inventario.repository.ProductoRepository;
import java.util.List;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional
public class CategoriaService {

    private final CategoriaRepository categorias;
    private final ProductoRepository productos;

    public CategoriaService(CategoriaRepository categorias, ProductoRepository productos) {
        this.categorias = categorias;
        this.productos = productos;
    }

    @Transactional(readOnly = true)
    public List<CategoriaResponse> listar() {
        return categorias.listarConNumeroDeProductos();
    }

    @Transactional(readOnly = true)
    public CategoriaResponse obtener(Long id) {
        return aRespuesta(buscar(id));
    }

    public CategoriaResponse crear(CategoriaRequest datos) {
        String nombre = datos.nombre().trim();
        if (categorias.existsByNombreIgnoreCase(nombre)) {
            throw nombreRepetido(nombre);
        }
        return aRespuesta(guardar(new Categoria(nombre, datos.descripcion())));
    }

    public CategoriaResponse modificar(Long id, CategoriaRequest datos) {
        Categoria categoria = buscar(id);
        String nombre = datos.nombre().trim();
        if (categorias.existsByNombreIgnoreCaseAndIdNot(nombre, id)) {
            throw nombreRepetido(nombre);
        }
        categoria.setNombre(nombre);
        categoria.setDescripcion(datos.descripcion());
        return aRespuesta(guardar(categoria));
    }

    public void borrar(Long id) {
        Categoria categoria = buscar(id);
        long numProductos = productos.countByCategoriaId(id);
        if (numProductos > 0) {
            throw new ConflictException("No se puede borrar la categoría %s: tiene %d producto(s)"
                    .formatted(categoria.getNombre(), numProductos));
        }
        categorias.delete(categoria);
    }

    /**
     * Guarda en el momento para detectar el nombre repetido por otra petición simultánea:
     * las dos pasan la comprobación previa y la clave única de la base de datos rechaza la segunda.
     */
    private Categoria guardar(Categoria categoria) {
        String nombre = categoria.getNombre();
        try {
            return categorias.saveAndFlush(categoria);
        } catch (DataIntegrityViolationException e) {
            throw nombreRepetido(nombre);
        }
    }

    private Categoria buscar(Long id) {
        return categorias.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Categoría no encontrada con ID: " + id));
    }

    private CategoriaResponse aRespuesta(Categoria categoria) {
        return new CategoriaResponse(categoria.getId(), categoria.getNombre(),
                categoria.getDescripcion(), productos.countByCategoriaId(categoria.getId()));
    }

    private ConflictException nombreRepetido(String nombre) {
        return new ConflictException("Ya existe una categoría con el nombre " + nombre);
    }
}
