package com.meseta.inventario.repository;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.meseta.inventario.entity.Categoria;
import com.meseta.inventario.entity.Producto;
import java.math.BigDecimal;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.orm.jpa.DataJpaTest;
import org.springframework.dao.DataIntegrityViolationException;

/**
 * Carga el data.sql real sobre las tablas que genera Hibernate. Si alguien cambia
 * una columna de las entidades y deja de coincidir con data.sql, estos tests fallan.
 */
@DataJpaTest(properties = {
        "spring.test.database.replace=none",
        "spring.datasource.url=jdbc:h2:mem:semilla;MODE=MySQL;DATABASE_TO_LOWER=TRUE",
        "spring.sql.init.mode=always",
        "spring.jpa.defer-datasource-initialization=true"
})
class DatosSemillaTest {

    @Autowired
    private CategoriaRepository categorias;

    @Autowired
    private ProductoRepository productos;

    private List<String> skus(String q, Long categoriaId, Boolean activo) {
        return productos.buscar(q, categoriaId, activo).stream().map(Producto::getSku).toList();
    }

    @Test
    void cargaLosDatosSemillaConLaValoracionDelContrato() {
        List<Producto> todos = productos.findAll();
        BigDecimal valoracion = todos.stream()
                .map(p -> p.getPrecioCoste().multiply(BigDecimal.valueOf(p.getStockActual())))
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        assertThat(categorias.count()).isEqualTo(3);
        assertThat(todos).hasSize(6).allMatch(Producto::isActivo);
        assertThat(todos.stream().mapToInt(Producto::getStockActual).sum()).isEqualTo(301);
        assertThat(valoracion).isEqualByComparingTo("8850.00");
    }

    @Test
    void buscaPorNombreOSkuSinDistinguirMayusculas() {
        assertThat(skus("MONITOR", null, null)).containsExactly("MON-024");
        assertThat(skus("tec-", null, null)).containsExactly("TEC-010");
        assertThat(skus("no existe", null, null)).isEmpty();
    }

    @Test
    void filtraPorCategoriaYPorActivo() {
        Producto raton = productos.findBySkuIgnoreCase("rat-005").orElseThrow();
        raton.setActivo(false);
        productos.flush();

        assertThat(skus(null, null, null)).hasSize(6);
        assertThat(skus(null, 2L, null)).containsExactlyInAnyOrder("MON-024", "TEC-010", "RAT-005");
        assertThat(skus(null, 2L, true)).containsExactlyInAnyOrder("MON-024", "TEC-010");
        assertThat(skus(null, null, false)).containsExactly("RAT-005");
    }

    @Test
    void detectaNombresYSkusRepetidos() {
        assertThat(categorias.existsByNombreIgnoreCase("informática")).isTrue();
        assertThat(categorias.existsByNombreIgnoreCaseAndIdNot("Informática", 1L)).isFalse();
        assertThat(categorias.existsByNombreIgnoreCaseAndIdNot("Informática", 2L)).isTrue();

        assertThat(productos.existsBySkuIgnoreCase("mon-024")).isTrue();
        assertThat(productos.existsBySkuIgnoreCaseAndIdNot("MON-024", 2L)).isFalse();
        assertThat(productos.existsBySkuIgnoreCaseAndIdNot("MON-024", 1L)).isTrue();
    }

    @Test
    void cuentaLosProductosDeUnaCategoria() {
        assertThat(productos.countByCategoriaId(2L)).isEqualTo(3);
    }

    @Test
    void laBaseDeDatosRechazaUnSkuRepetido() {
        Categoria categoria = categorias.findById(2L).orElseThrow();
        Producto repetido = new Producto("MON-024", "Otro monitor", categoria,
                new BigDecimal("1.00"), new BigDecimal("2.00"), 21, 0);

        assertThatThrownBy(() -> productos.saveAndFlush(repetido))
                .isInstanceOf(DataIntegrityViolationException.class);
    }
}
