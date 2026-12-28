/// Reglas de precios del producto (paquete A).
///
/// Son funciones puras: reciben datos y devuelven un resultado, sin widgets,
/// sin red y sin estado. Por eso se prueban en milisegundos
/// (test/modelo/precios_test.dart).
///
/// Los importes se manejan en **céntimos enteros** (`int`) y no en `double`:
/// un `double` guarda 0,605 como 0,60499999… y al redondear podría dar 0,60.
library;

/// Tipos de IVA que acepta la API (4 %, 10 % y 21 %).
const tiposIvaValidos = <int>[4, 10, 21];

/// Precio máximo que acepta la API: 8 cifras enteras y 2 decimales.
const precioMaximoCentimos = 9999999999; // 99.999.999,99 €

const mensajeObligatorio = 'Campo obligatorio.';
const mensajeFormatoPrecio =
    'Número con 2 decimales como máximo, por ejemplo 149,90.';
const mensajeMayorQueCero = 'Debe ser mayor que 0.';

/// De 1 a 8 cifras enteras y, opcionalmente, coma o punto y 1 o 2 decimales.
final _formatoPrecio = RegExp(r'^\d{1,8}([.,]\d{1,2})?$');

/// Valida un precio escrito en el formulario.
///
/// Devuelve `null` si es válido o el mensaje de error que se muestra bajo el
/// campo. Acepta coma o punto como separador decimal e ignora los espacios
/// del principio y del final.
String? validarPrecio(String? valor) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return mensajeObligatorio;
  if (!_formatoPrecio.hasMatch(texto)) return mensajeFormatoPrecio;
  if (leerPrecioEnCentimos(texto) <= 0) return mensajeMayorQueCero;
  return null;
}

/// Convierte un precio ya validado («149,90», «149.9», «149») en céntimos
/// (14990), sin pasar por `double`.
///
/// Lanza [FormatException] si el texto no tiene el formato de un precio.
int leerPrecioEnCentimos(String texto) {
  final limpio = texto.trim();
  if (!_formatoPrecio.hasMatch(limpio)) {
    throw FormatException('No es un precio válido', texto);
  }
  final partes = limpio.replaceAll(',', '.').split('.');
  final euros = int.parse(partes[0]);
  final centimos = partes.length == 2 ? int.parse(partes[1].padRight(2, '0')) : 0;
  return euros * 100 + centimos;
}

/// Precio que paga el cliente: `precio × (1 + iva / 100)`, redondeado a
/// céntimos con redondeo comercial (medio céntimo o más, se sube).
///
/// Recibe y devuelve céntimos. Lanza [ArgumentError] si el precio no está
/// entre 0,01 € y 99.999.999,99 € o si el IVA no es 4, 10 o 21.
int precioConIva(int precioCentimos, int iva) {
  if (precioCentimos < 1 || precioCentimos > precioMaximoCentimos) {
    throw ArgumentError.value(
      precioCentimos,
      'precioCentimos',
      'debe estar entre 1 y $precioMaximoCentimos céntimos',
    );
  }
  if (!tiposIvaValidos.contains(iva)) {
    throw ArgumentError.value(iva, 'iva', 'debe ser 4, 10 o 21');
  }
  // Sumar 50 antes de dividir entre 100 es el redondeo comercial en enteros.
  return (precioCentimos * (100 + iva) + 50) ~/ 100;
}

/// Escribe céntimos como euros en formato español: 12099999999 → «120.999.999,99 €».
String formatearEuros(int centimos) {
  final euros = (centimos ~/ 100).toString();
  final decimales = (centimos % 100).toString().padLeft(2, '0');
  final conPuntos = StringBuffer();
  for (var i = 0; i < euros.length; i++) {
    if (i > 0 && (euros.length - i) % 3 == 0) conPuntos.write('.');
    conPuntos.write(euros[i]);
  }
  return '$conPuntos,$decimales €';
}

/// Texto que muestra el formulario bajo el precio de venta.
///
/// Si el precio todavía no es válido, muestra «—» en lugar de un importe.
String textoPrecioConIva(String precioVenta, int iva) {
  if (validarPrecio(precioVenta) != null || !tiposIvaValidos.contains(iva)) {
    return 'Precio con IVA: —';
  }
  final total = precioConIva(leerPrecioEnCentimos(precioVenta), iva);
  return 'Precio con IVA: ${formatearEuros(total)}';
}
