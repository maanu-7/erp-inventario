class ProveedorProducto {
  final int proveedorId;
  final String? cif;
  final String razonSocial;
  final String proveedorNombre;
  final int productoId;
  final String? referenciaProveedor;
  final double precioCompra;
  final int plazoEntregaDias;
  final bool preferente;

  const ProveedorProducto({
    required this.proveedorId,
    this.cif,
    required this.razonSocial,
    required this.proveedorNombre,
    required this.productoId,
    this.referenciaProveedor,
    required this.precioCompra,
    required this.plazoEntregaDias,
    required this.preferente,
  });

  factory ProveedorProducto.fromJson(Map<String, dynamic> json) {
    return ProveedorProducto(
      proveedorId: (json['proveedorId'] as num).toInt(),
      cif: json['cif'] as String?,
      razonSocial: json['razonSocial'] as String,
      proveedorNombre: json['proveedorNombre'] as String,
      productoId: (json['productoId'] as num).toInt(),
      referenciaProveedor: json['referenciaProveedor'] as String?,
      precioCompra: (json['precioCompra'] as num).toDouble(),
      plazoEntregaDias: (json['plazoEntregaDias'] as num).toInt(),
      preferente: json['preferente'] as bool,
    );
  }
}
