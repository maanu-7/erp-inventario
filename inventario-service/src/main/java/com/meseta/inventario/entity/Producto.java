package com.meseta.inventario.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import java.math.BigDecimal;

/**
 * Producto del catálogo. Se crea activo y con stock 0: el stock solo cambia
 * registrando movimientos, nunca al crear o modificar el producto.
 */
@Entity
@Table(name = "producto")
public class Producto {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 30)
    private String sku;

    @Column(nullable = false, length = 120)
    private String nombre;

    @Column(length = 500)
    private String descripcion;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "categoria_id", nullable = false)
    private Categoria categoria;

    @Column(nullable = false, precision = 10, scale = 2)
    private BigDecimal precioCoste;

    @Column(nullable = false, precision = 10, scale = 2)
    private BigDecimal precioVenta;

    /** Porcentaje de IVA: 4, 10 o 21. */
    @Column(nullable = false)
    private int iva;

    @Column(nullable = false)
    private int stockActual;

    @Column(nullable = false)
    private int stockMinimo;

    @Column(length = 30)
    private String ubicacion;

    /** La baja es lógica: se pone a false y el producto se conserva. */
    @Column(nullable = false)
    private boolean activo = true;

    /** Constructor vacío que necesita JPA. */
    protected Producto() {
    }

    public Producto(String sku, String nombre, Categoria categoria, BigDecimal precioCoste,
            BigDecimal precioVenta, int iva, int stockMinimo) {
        this.sku = sku;
        this.nombre = nombre;
        this.categoria = categoria;
        this.precioCoste = precioCoste;
        this.precioVenta = precioVenta;
        this.iva = iva;
        this.stockMinimo = stockMinimo;
    }

    /** Un producto está bajo mínimo si tiene menos stock que el mínimo (si son iguales, no). */
    public boolean estaBajoMinimo() {
        return stockActual < stockMinimo;
    }

    public Long getId() {
        return id;
    }

    public String getSku() {
        return sku;
    }

    public void setSku(String sku) {
        this.sku = sku;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        this.descripcion = descripcion;
    }

    public Categoria getCategoria() {
        return categoria;
    }

    public void setCategoria(Categoria categoria) {
        this.categoria = categoria;
    }

    public BigDecimal getPrecioCoste() {
        return precioCoste;
    }

    public void setPrecioCoste(BigDecimal precioCoste) {
        this.precioCoste = precioCoste;
    }

    public BigDecimal getPrecioVenta() {
        return precioVenta;
    }

    public void setPrecioVenta(BigDecimal precioVenta) {
        this.precioVenta = precioVenta;
    }

    public int getIva() {
        return iva;
    }

    public void setIva(int iva) {
        this.iva = iva;
    }

    public int getStockActual() {
        return stockActual;
    }

    /** Uso exclusivo del registro de movimientos (paquete B). */
    public void setStockActual(int stockActual) {
        this.stockActual = stockActual;
    }

    public int getStockMinimo() {
        return stockMinimo;
    }

    public void setStockMinimo(int stockMinimo) {
        this.stockMinimo = stockMinimo;
    }

    public String getUbicacion() {
        return ubicacion;
    }

    public void setUbicacion(String ubicacion) {
        this.ubicacion = ubicacion;
    }

    public boolean isActivo() {
        return activo;
    }

    public void setActivo(boolean activo) {
        this.activo = activo;
    }
}
