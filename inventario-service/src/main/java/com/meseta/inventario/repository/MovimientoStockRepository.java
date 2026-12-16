package com.meseta.inventario.repository;

import org.springframework.transaction.annotation.Transactional;
import com.meseta.inventario.entity.MovimientoStock;
import com.meseta.inventario.entity.TipoMovimiento;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface MovimientoStockRepository extends JpaRepository<MovimientoStock, Long> {

    @Query("SELECT m FROM MovimientoStock m JOIN FETCH m.producto WHERE m.id = :id")
    Optional<MovimientoStock> findByIdConProducto(@Param("id") Long id);

    @Query("""
            SELECT m FROM MovimientoStock m JOIN FETCH m.producto
            WHERE m.referenciaExterna = :referenciaExterna
              AND m.referenciaLinea = :referenciaLinea
            """)
    Optional<MovimientoStock> findByReferenciaExternaAndReferenciaLinea(
            @Param("referenciaExterna") String referenciaExterna,
            @Param("referenciaLinea") String referenciaLinea);

    @Query("""
            SELECT m FROM MovimientoStock m JOIN FETCH m.producto p
            WHERE (:productoId IS NULL OR p.id = :productoId)
              AND (:tipo IS NULL OR m.tipo = :tipo)
              AND (:desde IS NULL OR m.fecha >= :desde)
              AND (:hastaExclusivo IS NULL OR m.fecha < :hastaExclusivo)
              AND (:referenciaExterna IS NULL OR m.referenciaExterna = :referenciaExterna)
              AND (:referenciaLinea IS NULL OR m.referenciaLinea = :referenciaLinea)
            ORDER BY m.fecha DESC, m.id DESC
            """)
    List<MovimientoStock> buscar(
            @Param("productoId") Long productoId,
            @Param("tipo") TipoMovimiento tipo,
            @Param("desde") LocalDateTime desde,
            @Param("hastaExclusivo") LocalDateTime hastaExclusivo,
            @Param("referenciaExterna") String referenciaExterna,
            @Param("referenciaLinea") String referenciaLinea);
            @Transactional
            
    void deleteByProductoId(Long productoId);
}