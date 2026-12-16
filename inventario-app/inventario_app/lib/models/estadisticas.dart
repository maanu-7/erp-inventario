class Estadisticas {
  final DateTime generadoEn;
  final int productos;
  final int bajoMinimo;
  final num valorStock;
  final List<({String fecha, int total})> movimientos;

  const Estadisticas._(
    this.generadoEn,
    this.productos,
    this.bajoMinimo,
    this.valorStock,
    this.movimientos,
  );

  factory Estadisticas.fromJson(Object? json) {
    const error = FormatException('Datos de inventario incompletos');
    if (json case {
      'modulo': 'inventario',
      'generadoEn': String fecha,
      'kpis': List kpis,
      'series': List series,
    }) {
      final valores = <String, num>{};
      for (final kpi in kpis) {
        if (kpi case {'clave': String clave, 'valor': num valor}) {
          valores[clave] = valor;
        }
      }
      final puntos = <({String fecha, int total})>[];
      for (final serie in series) {
        if (serie is! Map || serie['nombre'] != 'movimientosPorDia') continue;
        final datos = serie['puntos'];
        if (datos is! List) throw error;
        for (final punto in datos) {
          if (punto case {'etiqueta': String dia, 'valor': int total}) {
            if (DateTime.tryParse(dia) == null || total < 0) throw error;
            puntos.add((fecha: dia, total: total));
          } else {
            throw error;
          }
        }
      }
      puntos.sort((a, b) => a.fecha.compareTo(b.fecha));
      int cantidad(String clave) {
        final n = valores[clave];
        if (n == null || n < 0 || n != n.toInt()) throw error;
        return n.toInt();
      }

      return Estadisticas._(
        DateTime.parse(fecha),
        cantidad('numProductos'),
        cantidad('productosBajoMinimo'),
        valores['valorStock'] ?? (throw error),
        puntos,
      );
    }
    throw error;
  }
}
