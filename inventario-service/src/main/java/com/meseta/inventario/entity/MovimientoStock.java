package com.meseta.inventario.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;

@Entity
@Table(
        name = "movimiento_stock",
        uniqueConstraints = @UniqueConstraint(
                name = "uk_movimiento_referencia",
                columnNames = {"referencia_externa", "referencia_linea"}
        )
)
public class MovimientoStock {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "producto_id", nullable = false)
    private Producto producto;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private TipoMovimiento tipo;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private OrigenMovimiento origen;

    @Column(nullable = false)
    private int cantidad;

    @Column(nullable = false)
    private LocalDateTime fecha;

    @Column(length = 255)
    private String motivo;

    @Column(name = "referencia_externa", length = 30)
    private String referenciaExterna;

    @Column(name = "referencia_linea", length = 30)
    private String referenciaLinea;

    @Column(name = "stock_resultante", nullable = false)
    private int stockResultante;


    protected MovimientoStock() {
    }

    public MovimientoStock(
            Producto producto,
            TipoMovimiento tipo,
            OrigenMovimiento origen,
            int cantidad,
            String motivo,
            String referenciaExterna,
            String referenciaLinea,
            int stockResultante) {
        this.producto = producto;
        this.tipo = tipo;
        this.origen = origen;
        this.cantidad = cantidad;
        this.fecha = LocalDateTime.now().truncatedTo(ChronoUnit.SECONDS);
        this.motivo = motivo;
        this.referenciaExterna = referenciaExterna;
        this.referenciaLinea = referenciaLinea;
        this.stockResultante = stockResultante;
    }

    public Long getId() {
        return id;
    }

    public Producto getProducto() {
        return producto;
    }

    public TipoMovimiento getTipo() {
        return tipo;
    }

    public OrigenMovimiento getOrigen() {
        return origen;
    }

    public int getCantidad() {
        return cantidad;
    }

    public LocalDateTime getFecha() {
        return fecha;
    }

    public void setFecha(LocalDateTime fecha) {
        this.fecha = fecha;
    }

    public String getMotivo() {
        return motivo;
    }

    public String getReferenciaExterna() {
        return referenciaExterna;
    }

    public String getReferenciaLinea() {
        return referenciaLinea;
    }

    public int getStockResultante() {
        return stockResultante;
    }
}