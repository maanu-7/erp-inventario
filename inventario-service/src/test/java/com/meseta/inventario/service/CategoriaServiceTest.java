package com.meseta.inventario.service;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.meseta.inventario.dto.CategoriaRequest;
import com.meseta.inventario.entity.Categoria;
import com.meseta.inventario.exception.ConflictException;
import com.meseta.inventario.repository.CategoriaRepository;
import com.meseta.inventario.repository.ProductoRepository;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.dao.DataIntegrityViolationException;

@ExtendWith(MockitoExtension.class)
class CategoriaServiceTest {

    @Mock
    private CategoriaRepository categorias;

    @Mock
    private ProductoRepository productos;

    @InjectMocks
    private CategoriaService servicio;

    @Test
    void noCreaUnaCategoriaConNombreRepetido() {
        when(categorias.existsByNombreIgnoreCase("Papelería")).thenReturn(true);

        assertThatThrownBy(() -> servicio.crear(new CategoriaRequest(" Papelería ", null)))
                .isInstanceOf(ConflictException.class)
                .hasMessage("Ya existe una categoría con el nombre Papelería");
        verify(categorias, never()).saveAndFlush(any());
    }

    @Test
    void siOtraAltaSimultaneaUsaElMismoNombreResponde409() {
        when(categorias.existsByNombreIgnoreCase("Cables")).thenReturn(false);
        when(categorias.saveAndFlush(any())).thenThrow(new DataIntegrityViolationException("nombre"));

        assertThatThrownBy(() -> servicio.crear(new CategoriaRequest("Cables", null)))
                .isInstanceOf(ConflictException.class)
                .hasMessage("Ya existe una categoría con el nombre Cables");
    }

    @Test
    void noBorraUnaCategoriaConProductos() {
        when(categorias.findById(2L)).thenReturn(Optional.of(new Categoria("Periféricos", null)));
        when(productos.countByCategoriaId(2L)).thenReturn(3L);

        assertThatThrownBy(() -> servicio.borrar(2L))
                .isInstanceOf(ConflictException.class)
                .hasMessage("No se puede borrar la categoría Periféricos: tiene 3 producto(s)");
        verify(categorias, never()).delete(any());
    }

    @Test
    void borraUnaCategoriaSinProductos() {
        Categoria vacia = new Categoria("Vacía", null);
        when(categorias.findById(4L)).thenReturn(Optional.of(vacia));
        when(productos.countByCategoriaId(4L)).thenReturn(0L);

        servicio.borrar(4L);

        verify(categorias).delete(vacia);
    }
}
