import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/estadisticas.dart';
import '../services/api_client.dart';
import '../services/api_exception.dart';
import '../services/estadisticas_service.dart';
import '../widgets/estado_error.dart';
import '../widgets/movimientos_grafica.dart';

class CuadroMandoScreen extends StatefulWidget {
  const CuadroMandoScreen({super.key});
  @override
  State<CuadroMandoScreen> createState() => _CuadroMandoScreenState();
}

class _CuadroMandoScreenState extends State<CuadroMandoScreen> {
  late final servicio = EstadisticasService(context.read<ApiClient>());
  late Future<Estadisticas> consulta = servicio.obtener();

  void actualizar() => setState(() {
    consulta = servicio.obtener();
  });

  @override
  Widget build(BuildContext context) => FutureBuilder<Estadisticas>(
    future: consulta,
    builder: (context, resultado) {
      final esperando = resultado.connectionState != ConnectionState.done;
      final error = resultado.error;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Cuadro de mando'),
          actions: [
            IconButton(
              tooltip: 'Actualizar',
              onPressed: esperando ? null : actualizar,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: SafeArea(
          child: esperando
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: error != null
                          ? EstadoError(
                              mensaje:
                                  error is ApiException &&
                                      error.statusCode == 404
                                  ? 'Este servidor aún no ofrece estadísticas. Comprueba la URL en Ajustes o la versión del backend.'
                                  : error.toString(),
                              onReintentar: actualizar,
                            )
                          : _Resumen(resultado.requireData),
                    ),
                  ),
                ),
        ),
      );
    },
  );
}

class _Resumen extends StatelessWidget {
  final Estadisticas datos;
  const _Resumen(this.datos);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final euros = NumberFormat.currency(
      locale: 'es_ES',
      symbol: '€',
      decimalDigits: 2,
    );
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF084D45),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Valor del stock',
                    style: TextStyle(color: Colors.white, fontSize: 17),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      euros.format(datos.valorStock),
                      style: tema.textTheme.headlineLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Actualizado el ${DateFormat('dd/MM/yyyy · HH:mm').format(datos.generadoEn.toLocal())}',
                    style: const TextStyle(color: Color(0xFFA7EBD6)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, c) {
              final ancho =
                  c.maxWidth >= 290 &&
                      MediaQuery.textScalerOf(context).scale(16) <= 20
                  ? (c.maxWidth - 14) / 2
                  : c.maxWidth;
              Widget tarjeta(
                String titulo,
                int valor,
                IconData icono,
                Color color,
              ) => SizedBox(
                width: ancho,
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icono, color: color),
                        const SizedBox(height: 8),
                        Text(
                          '$valor',
                          style: tema.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(titulo),
                      ],
                    ),
                  ),
                ),
              );
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  tarjeta(
                    'Productos activos',
                    datos.productos,
                    Icons.inventory_2_outlined,
                    tema.colorScheme.primary,
                  ),
                  tarjeta(
                    'Bajo mínimo',
                    datos.bajoMinimo,
                    Icons.notifications_none_rounded,
                    datos.bajoMinimo > 0
                        ? const Color(0xFFA14D04)
                        : tema.colorScheme.primary,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          MovimientosGrafica(datos.movimientos),
        ],
      ),
    );
  }
}
