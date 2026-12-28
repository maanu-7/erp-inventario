/// Validaciones de los campos de texto y del stock mínimo del formulario de
/// producto (paquete A). Son las mismas reglas que comprueba la API.
///
/// Funciones puras: devuelven `null` si el valor es válido o el mensaje de
/// error que se muestra bajo el campo.
library;

import 'precios.dart' show mensajeObligatorio;

const mensajeStockMinimo = 'Número entero de 0 en adelante.';

String mensajeMaximo(int maximo) => 'Máximo $maximo caracteres.';

/// Campo obligatorio con longitud máxima (SKU 30, nombre 120).
String? validarTextoObligatorio(String? valor, int maximo) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return mensajeObligatorio;
  if (texto.length > maximo) return mensajeMaximo(maximo);
  return null;
}

/// Campo opcional con longitud máxima (descripción 500, ubicación 30).
String? validarTextoOpcional(String? valor, int maximo) {
  final texto = valor?.trim() ?? '';
  return texto.length > maximo ? mensajeMaximo(maximo) : null;
}

/// Stock mínimo: número entero de 0 en adelante.
String? validarStockMinimo(String? valor) {
  final numero = int.tryParse(valor?.trim() ?? '');
  if (numero == null || numero < 0) return mensajeStockMinimo;
  return null;
}
