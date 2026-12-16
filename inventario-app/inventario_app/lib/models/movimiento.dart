enum TipoMovimiento {
  entrada('ENTRADA', 'Entrada'),
  salida('SALIDA', 'Salida'),
  ajuste('AJUSTE', 'Ajuste');

  final String apiValue;
  final String etiqueta;

  const TipoMovimiento(this.apiValue, this.etiqueta);

  static TipoMovimiento fromApi(String valor) {
    return TipoMovimiento.values.firstWhere(
      (tipo) => tipo.apiValue == valor,
      orElse: () => throw FormatException('Tipo de movimiento desconocido: $valor'),
    );
  }
}

enum OrigenMovimiento {
  manual('MANUAL', 'Manual'),
  compra('COMPRA', 'Compra'),
  venta('VENTA', 'Venta');

  final String apiValue;
  final String etiqueta;

  const OrigenMovimiento(this.apiValue, this.etiqueta);

  static OrigenMovimiento fromApi(String valor) {
    return OrigenMovimiento.values.firstWhere(
      (origen) => origen.apiValue == valor,
      orElse: () => throw FormatException('Origen de movimiento desconocido: $valor'),
    );
  }
}

class MovimientoRequest {
  final int productoId;
  final TipoMovimiento tipo;
  final OrigenMovimiento origen;
  final int cantidad;
  final String? motivo;
  final String? referenciaExterna;
  final String? referenciaLinea;

  const MovimientoRequest({
    required this.productoId,
    required this.tipo,
    required this.origen,
    required this.cantidad,
    this.motivo,
    this.referenciaExterna,
    this.referenciaLinea,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'productoId': productoId,
      'tipo': tipo.apiValue,
      'origen': origen.apiValue,
      'cantidad': cantidad,
    };
    final motivoLimpio = motivo?.trim();
    if (motivoLimpio != null && motivoLimpio.isNotEmpty) {
      json['motivo'] = motivoLimpio;
    }
    final refExternaLimpia = referenciaExterna?.trim();
    if (refExternaLimpia != null && refExternaLimpia.isNotEmpty) {
      json['referenciaExterna'] = refExternaLimpia;
    }
    final refLineaLimpia = referenciaLinea?.trim();
    if (refLineaLimpia != null && refLineaLimpia.isNotEmpty) {
      json['referenciaLinea'] = refLineaLimpia;
    }
    return json;
  }
}

class Movimiento {
  final int id;
  final int productoId;
  final String productoSku;
  final String productoNombre;
  final TipoMovimiento tipo;
  final OrigenMovimiento origen;
  final int cantidad;
  final DateTime fecha;
  final String? motivo;
  final String? referenciaExterna;
  final String? referenciaLinea;
  final int stockResultante;

  const Movimiento({
    required this.id,
    required this.productoId,
    required this.productoSku,
    required this.productoNombre,
    required this.tipo,
    required this.origen,
    required this.cantidad,
    required this.fecha,
    this.motivo,
    this.referenciaExterna,
    this.referenciaLinea,
    required this.stockResultante,
  });

  factory Movimiento.fromJson(Map<String, dynamic> json) {
    return Movimiento(
      id: (json['id'] as num).toInt(),
      productoId: (json['productoId'] as num).toInt(),
      productoSku: json['productoSku'] as String,
      productoNombre: json['productoNombre'] as String,
      tipo: TipoMovimiento.fromApi(json['tipo'] as String),
      origen: OrigenMovimiento.fromApi(json['origen'] as String),
      cantidad: (json['cantidad'] as num).toInt(),
      fecha: DateTime.parse(json['fecha'] as String),
      motivo: json['motivo'] as String?,
      referenciaExterna: json['referenciaExterna'] as String?,
      referenciaLinea: json['referenciaLinea'] as String?,
      stockResultante: (json['stockResultante'] as num).toInt(),
    );
  }
}