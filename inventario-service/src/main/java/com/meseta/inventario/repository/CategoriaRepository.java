package com.meseta.inventario.repository;

import com.meseta.inventario.entity.Categoria;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CategoriaRepository extends JpaRepository<Categoria, Long> {

    boolean existsByNombreIgnoreCase(String nombre);

    /** Para modificar: comprueba si otra categoría distinta ya usa ese nombre. */
    boolean existsByNombreIgnoreCaseAndIdNot(String nombre, Long id);
}
