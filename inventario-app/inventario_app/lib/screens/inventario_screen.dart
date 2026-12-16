import 'package:flutter/material.dart';

import 'movimientos_screen.dart';
import 'ajustes_screen.dart';
import 'alertas_stock_screen.dart';
import 'cuadro_mando_screen.dart';
import 'productos_screen.dart';

class InventarioScreen extends StatelessWidget {
  const InventarioScreen({super.key, required this.url, required this.onSave});
  final String url;
  final Future<void> Function(String) onSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void open(Widget screen) => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    final sections = [
      _Section(
        title: 'Alertas',
        subtitle: 'Stock bajo mínimo y valoración',
        icon: Icons.notifications_none_rounded,
        color: const Color(0xFFA14D04),
        onTap: () => open(const AlertasStockScreen()),
      ),
      _Section(
        title: 'Ajustes',
        subtitle: 'Conexión con el servidor',
        icon: Icons.tune_rounded,
        color: theme.colorScheme.primary,
        onTap: () => open(AjustesScreen(url: url, onSave: onSave)),
      ),
      _Section(
        title: 'Cuadro de mando',
        subtitle: 'Indicadores y movimientos',
        icon: Icons.bar_chart_rounded,
        color: theme.colorScheme.primary,
        onTap: () => open(const CuadroMandoScreen()),
      ),
      _Section(
        title: 'Productos',
        subtitle: 'Catálogo, altas y bajas',
        icon: Icons.inventory_2_outlined,
        color: const Color(0xFF2F5D8A),
        onTap: () => open(const ProductosScreen()),
      ),
      _Section(
        title: 'Movimientos',
        subtitle: 'Entradas, salidas y ajustes',
        icon: Icons.swap_horiz_rounded,
        color: const Color(0xFF1565C0),
        onTap: () => open(const MovimientosScreen()),
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.terrain_rounded,
                        size: 36,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Meseta',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: CustomPaint(
                      painter: const _Landscape(),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 38,
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ALMACÉN',
                              style: TextStyle(
                                color: Color(0xFFA7EBD6),
                                letterSpacing: 2,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Inventario',
                              style: TextStyle(
                                fontSize: 34,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Secciones',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final twoColumns =
                          width >= 700 &&
                          MediaQuery.textScalerOf(context).scale(16) <= 20;
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          for (final section in sections)
                            SizedBox(
                              width: twoColumns ? (width - 14) / 2 : width,
                              child: section,
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.color = const Color(0xFF566763),
    this.onTap,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: color.withValues(alpha: .1),
              foregroundColor: color,
              child: Icon(icon),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    onTap == null ? '$subtitle · Próximamente' : subtitle,
                    style: const TextStyle(color: Color(0xFF536763)),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right_rounded)
            else
              const Icon(Icons.schedule, size: 19, color: Color(0xFF657D77)),
          ],
        ),
      ),
    ),
  );
}

class _Landscape extends CustomPainter {
  const _Landscape();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF084D45),
    );
    final span = (w * .57).clamp(0.0, 480.0);
    canvas.save();
    canvas.translate(w - span, 0);
    canvas.drawCircle(
      Offset(span * .76, h * .37),
      span < 230 ? 19 : 29,
      Paint()..color = const Color(0xFFFFCF84),
    );
    canvas.scale(span, h);
    final ridge = Path()
      ..moveTo(0, 1)
      ..lineTo(.45, .56)
      ..lineTo(.63, .56)
      ..lineTo(.81, .8)
      ..lineTo(1, .52)
      ..lineTo(1, 1)
      ..close();
    canvas.drawPath(ridge, Paint()..color = const Color(0xFF187364));
    final hill = Path()
      ..moveTo(.21, 1)
      ..quadraticBezierTo(.65, .94, 1, .43)
      ..lineTo(1, 1)
      ..close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFF37967B));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Landscape oldDelegate) => false;
}
