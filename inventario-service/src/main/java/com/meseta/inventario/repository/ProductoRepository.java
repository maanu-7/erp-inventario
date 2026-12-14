package com.meseta.inventario.repository;

import com.meseta.inventario.entity.Producto;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface ProductoRepository extends JpaRepository<Producto, Long> {

    Optional<Producto> findBySkuIgnoreCase(String sku);

    boolean existsBySkuIgnoreCase(String sku);

    /** Para modificar: comprueba si otro producto distinto ya usa ese SKU. */
    boolean existsBySkuIgnoreCaseAndIdNot(String sku, Long id);

    long countByCategoriaId(Long categoriaId);

    /**
     * Listado con filtros opcionales: un filtro a null no se aplica.
     * El texto se busca en el nombre o en el SKU, sin distinguir mayúsculas.
     * JOIN FETCH trae la categoría en la misma consulta.
     */
    @Query("""
            SELECT p FROM Producto p JOIN FETCH p.categoria c
            WHERE (:q IS NULL
                   OR LOCATE(LOWER(:q), LOWER(p.nombre)) > 0
                   OR LOCATE(LOWER(:q), LOWER(p.sku)) > 0)
              AND (:categoriaId IS NULL OR c.id = :categoriaId)
              AND (:activo IS NULL OR p.activo = :activo)
            ORDER BY p.nombre
            """)
    List<Producto> buscar(@Param("q") String q,
            @Param("categoriaId") Long categoriaId,
            @Param("activo") Boolean activo);
}
