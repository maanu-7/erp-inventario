package com.meseta.inventario.client;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import com.meseta.inventario.dto.ProveedorProductoResponse;
import com.meseta.inventario.exception.ServiceUnavailableException;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.util.List;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.web.client.RestClient;

class ComprasClientTest {

    private HttpServer servidor;

    @AfterEach
    void pararServidor() {
        if (servidor != null) {
            servidor.stop(0);
        }
    }

    @Test
    void obtieneLosProveedoresDelProducto() throws IOException {
        servidor = HttpServer.create(new InetSocketAddress(0), 0);
        servidor.createContext("/api/catalogo", intercambio -> {
            byte[] cuerpo = """
                    [
                      {
                        "proveedorId": 1,
                        "cif": "B12345678",
                        "razonSocial": "Distrinfo Castilla",
                        "proveedorNombre": "Distrinfo Castilla",
                        "productoId": 2,
                        "referenciaProveedor": "MON-024-DI",
                        "precioCompra": 92.50,
                        "plazoEntregaDias": 3,
                        "preferente": true
                      }
                    ]
                    """.getBytes(StandardCharsets.UTF_8);
            intercambio.getResponseHeaders().add("Content-Type", "application/json");
            intercambio.sendResponseHeaders(200, cuerpo.length);
            intercambio.getResponseBody().write(cuerpo);
            intercambio.close();
        });
        servidor.start();

        ComprasClient cliente = new ComprasClient(
                RestClient.builder(),
                "http://localhost:" + servidor.getAddress().getPort());

        List<ProveedorProductoResponse> proveedores = cliente.obtenerProveedores(2L);

        assertEquals(1, proveedores.size());
        assertEquals("Distrinfo Castilla", proveedores.getFirst().proveedorNombre());
        assertEquals("B12345678", proveedores.getFirst().cif());
    }

    @Test
    void traduceUnErrorDeComprasA503() throws IOException {
        servidor = HttpServer.create(new InetSocketAddress(0), 0);
        servidor.createContext("/api/catalogo", intercambio -> {
            byte[] cuerpo = "{\"message\":\"error interno\"}".getBytes(StandardCharsets.UTF_8);
            intercambio.getResponseHeaders().add("Content-Type", "application/json");
            intercambio.sendResponseHeaders(500, cuerpo.length);
            intercambio.getResponseBody().write(cuerpo);
            intercambio.close();
        });
        servidor.start();

        ComprasClient cliente = new ComprasClient(
                RestClient.builder(),
                "http://localhost:" + servidor.getAddress().getPort());

        assertThrows(ServiceUnavailableException.class,
                () -> cliente.obtenerProveedores(2L));
    }

    @Test
    void traduceUnaConexionRechazadaA503() {
        ComprasClient cliente = new ComprasClient(RestClient.builder(), "http://localhost:1");

        assertThrows(ServiceUnavailableException.class,
                () -> cliente.obtenerProveedores(2L));
    }
}
