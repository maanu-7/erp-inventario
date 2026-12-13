package com.meseta.inventario.exception;

public class StockInsuficienteException extends RuntimeException {

    public StockInsuficienteException(String sku, int disponible, int solicitado) {
        super(String.format("Stock insuficiente para %s: disponible %d, solicitado %d", sku, disponible, solicitado));
    }

    public StockInsuficienteException(String message) {
        super(message);
    }
}