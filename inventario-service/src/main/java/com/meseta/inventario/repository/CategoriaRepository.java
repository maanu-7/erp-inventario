package com.meseta.inventario.repository;

import com.meseta.inventario.dto.CategoriaResponse;
import com.meseta.inventario.entity.Categoria;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

public interface CategoriaRepository extends JpaRepository<Categoria, Long> {

    boolean existsByNombreIgnoreCase(String nombre);

    /** Para modificar: comprueba si otra categoría distinta ya usa ese nombre. */
    boolean existsByNombreIgnoreCaseAndIdNot(String nombre, Long id);

    /** LEFT JOIN para que las categorías sin productos también salgan, con un 0. */
    @Query("""
            SELECT new com.meseta.inventario.dto.CategoriaResponse(
                c.id, c.nombre, c.descripcion, COUNT(p))
            FROM Categoria c LEFT JOIN Producto p ON p.categoria = c
            GROUP BY c.id, c.nombre, c.descripcion
            ORDER BY c.nombre
            """)
    List<CategoriaResponse> listarConNumeroDeProductos();
}
