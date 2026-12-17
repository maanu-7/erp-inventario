import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MovimientosGrafica extends StatelessWidget {
  final List<({String fecha, int total})> puntos;
  const MovimientosGrafica(this.puntos, {super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final maximo = puntos.fold(0, (max, p) => p.total > max ? p.total : max);
    String fecha(int i) =>
        DateFormat('dd/MM').format(DateTime.parse(puntos[i].fecha));
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Movimientos por día',
              style: tema.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text('Últimos 30 días'),
            const SizedBox(height: 18),
            if (puntos.isEmpty)
              const Text('Todavía no hay datos de movimientos disponibles.')
            else if (maximo == 0)
              const Text('No se registraron movimientos en este periodo.')
            else ...[
              SizedBox(
                height: 180,
                child: BarChart(
                  BarChartData(
                    minY: 0,
                    maxY: maximo * 1.2,
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(drawVerticalLine: false),
                    titlesData: const FlTitlesData(show: false),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        fitInsideHorizontally: true,
                        getTooltipItem: (grupo, _, barra, _) => BarTooltipItem(
                          '${fecha(grupo.x)} · ${puntos[grupo.x].total}',
                          const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    barGroups: [
                      for (int i = 0; i < puntos.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: puntos[i].total.toDouble(),
                              width: 6,
                              color: tema.colorScheme.primary,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(fecha(0)),
                  if (puntos.length > 1) Text(fecha(puntos.length - 1)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Total de movimientos: ${puntos.fold<int>(0, (s, p) => s + p.total)}',
              ),
            ],
          ],
        ),
      ),
    );
  }
}
