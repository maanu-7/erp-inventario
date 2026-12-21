package com.meseta.inventario.client;

import com.meseta.inventario.dto.ProveedorProductoResponse;
import com.meseta.inventario.exception.ServiceUnavailableException;
import java.net.http.HttpClient;
import java.time.Duration;
import java.util.List;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestClientResponseException;

/**
 * Cliente REST hacia Compras para la integración I8.
 *
 * <p>Devuelve los proveedores de un producto llamando a
 * {@code GET {COMPRAS_SERVICE_URL}/api/catalogo?productoId=}. Si Compras no
 * responde en 3 segundos o devuelve un error, se traduce a un 503.
 */
@Component
public class ComprasClient {

    private static final Duration TIMEOUT = Duration.ofSeconds(3);

    private final RestClient compras;

    public ComprasClient(
            RestClient.Builder builder,
            @Value("${compras.service.url:http://localhost:8084}") String comprasUrl) {
        var http = HttpClient.newBuilder().connectTimeout(TIMEOUT).build();
        var peticiones = new JdkClientHttpRequestFactory(http);
        peticiones.setReadTimeout(TIMEOUT);
        this.compras = builder.clone().requestFactory(peticiones).baseUrl(comprasUrl).build();
    }

    public List<ProveedorProductoResponse> obtenerProveedores(Long productoId) {
        try {
            List<ProveedorProductoResponse> proveedores = compras.get()
                    .uri(uri -> uri.path("/api/catalogo")
                            .queryParam("productoId", productoId)
                            .build())
                    .retrieve()
                    .body(new ParameterizedTypeReference<List<ProveedorProductoResponse>>() {
                    });
            return proveedores == null ? List.of() : proveedores;
        } catch (RestClientResponseException error) {
            throw new ServiceUnavailableException(
                    "Compras no pudo devolver los proveedores del producto " + productoId + ".");
        } catch (RestClientException error) {
            throw new ServiceUnavailableException(
                    "No se pudo conectar con Compras para el producto " + productoId + ".");
        }
    }
}
