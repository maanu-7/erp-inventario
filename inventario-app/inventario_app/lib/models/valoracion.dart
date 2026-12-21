class Valoracion {
  final DateTime generadoEn;
  final double valorTotal;
  final int unidadesTotales;
  final List<ValoracionCategoria> porCategoria;

  const Valoracion({
    required this.generadoEn,
    required this.valorTotal,
    required this.unidadesTotales,
    required this.porCategoria,
  });

  factory Valoracion.fromJson(Map<String, dynamic> json) {
    return Valoracion(
      generadoEn: DateTime.parse(json['generadoEn'] as String),
      valorTotal: (json['valorTotal'] as num).toDouble(),
      unidadesTotales: (json['unidadesTotales'] as num).toInt(),
      porCategoria: (json['porCategoria'] as List<dynamic>)
          .map((item) =>
              ValoracionCategoria.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ValoracionCategoria {
  final int categoriaId;
  final String categoriaNombre;
  final int unidades;
  final double valor;

  const ValoracionCategoria({
    required this.categoriaId,
    required this.categoriaNombre,
    required this.unidades,
    required this.valor,
  });

  factory ValoracionCategoria.fromJson(Map<String, dynamic> json) {
    return ValoracionCategoria(
      categoriaId: (json['categoriaId'] as num).toInt(),
      categoriaNombre: json['categoriaNombre'] as String,
      unidades: (json['unidades'] as num).toInt(),
      valor: (json['valor'] as num).toDouble(),
    );
  }
}
