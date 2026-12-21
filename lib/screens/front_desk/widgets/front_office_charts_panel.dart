import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class FrontOfficeChartsPanel extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;
  final bool isDark;

  const FrontOfficeChartsPanel({
    super.key,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCol = constraints.maxWidth >= 760;
        final w = twoCol ? (constraints.maxWidth - 14) / 2 : constraints.maxWidth;
        final pieW = constraints.maxWidth >= 1080
            ? (constraints.maxWidth - 28) / 3
            : (twoCol ? (constraints.maxWidth - 14) / 2 : constraints.maxWidth);

        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            _barCard(
              context,
              width: w,
              title: 'Daily Revenue',
              subtitle: 'Last 7 days (₹ Lakhs)',
              color: const Color(0xFF1D4ED8),
              data: const [('Mon', 0.55, '₹1.8L'), ('Tue', 0.64, '₹2.1L'), ('Wed', 0.50, '₹1.6L'), ('Thu', 0.72, '₹2.4L'), ('Fri', 0.86, '₹2.9L'), ('Sat', 1.0, '₹3.4L'), ('Sun', 0.78, '₹2.6L')],
            ),
            _barCard(
              context,
              width: w,
              title: 'Monthly Revenue',
              subtitle: 'Jul – Dec 2026 (₹ Lakhs)',
              color: const Color(0xFF16A34A),
              data: const [('Jul', 0.65, '₹42L'), ('Aug', 0.72, '₹46L'), ('Sep', 0.60, '₹38L'), ('Oct', 0.82, '₹52L'), ('Nov', 0.90, '₹58L'), ('Dec', 1.0, '₹64L')],
            ),
            _lineCard(
              context,
              width: constraints.maxWidth,
              title: 'Occupancy Trends',
              subtitle: 'Weekly occupancy % trajectory',
              color: const Color(0xFF7C3AED),
              data: const [('Mon', 0.62, '62%'), ('Tue', 0.68, '68%'), ('Wed', 0.64, '64%'), ('Thu', 0.75, '75%'), ('Fri', 0.88, '88%'), ('Sat', 0.95, '95%'), ('Sun', 0.70, '70%')],
            ),
            _pieCard(
              context,
              width: pieW,
              title: 'Booking Sources',
              slices: const [
                ('Direct / Walk-in', 0.38, Color(0xFF1D4ED8)),
                ('Booking.com', 0.24, Color(0xFF16A34A)),
                ('MakeMyTrip', 0.18, Color(0xFFD97706)),
                ('Agoda', 0.12, Color(0xFF7C3AED)),
                ('Corporate', 0.08, Color(0xFF0F766E)),
              ],
            ),
            _pieCard(
              context,
              width: pieW,
              title: 'Room Type Performance',
              slices: const [
                ('Deluxe', 0.36, Color(0xFF1D4ED8)),
                ('Standard', 0.32, Color(0xFF16A34A)),
                ('Premium', 0.18, Color(0xFFD97706)),
                ('Suite', 0.14, Color(0xFF7C3AED)),
              ],
            ),
            _pieCard(
              context,
              width: pieW,
              title: 'Restaurant Sales',
              slices: const [
                ('Dinner', 0.38, Color(0xFFDC2626)),
                ('Breakfast', 0.29, Color(0xFFD97706)),
                ('Lunch', 0.22, Color(0xFF16A34A)),
                ('Beverages', 0.11, Color(0xFF1D4ED8)),
              ],
            ),
            _pieCard(
              context,
              width: pieW,
              title: 'Payment Methods',
              slices: const [
                ('UPI / QR', 0.46, Color(0xFF16A34A)),
                ('Card', 0.32, Color(0xFF1D4ED8)),
                ('Cash', 0.14, Color(0xFFD97706)),
                ('Corporate', 0.08, Color(0xFF7C3AED)),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _barCard(BuildContext context, {required double width, required String title, required String subtitle, required Color color, required List<(String, double, String)> data}) {
    return SizedBox(
      width: width,
      child: _cardShell(
        context,
        title: title,
        subtitle: subtitle,
        icon: Icons.bar_chart_rounded,
        color: color,
        details: data.map((e) => '${e.$1}: ${e.$3}').join('\n'),
        child: SizedBox(
          height: 150,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: data.map((d) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(d.$3, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
                      const SizedBox(height: 4),
                      Container(
                        height: 95 * d.$2,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(d.$1, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _lineCard(BuildContext context, {required double width, required String title, required String subtitle, required Color color, required List<(String, double, String)> data}) {
    return SizedBox(
      width: width,
      child: _cardShell(
        context,
        title: title,
        subtitle: subtitle,
        icon: Icons.show_chart_rounded,
        color: color,
        details: data.map((e) => '${e.$1}: ${e.$3}').join('  •  '),
        child: Column(
          children: [
            SizedBox(
              height: 120,
              width: double.infinity,
              child: CustomPaint(painter: _LineChartPainter(data.map((e) => e.$2).toList(), color)),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: data.map((d) => Text('${d.$1}\n${d.$3}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)))).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pieCard(BuildContext context, {required double width, required String title, required List<(String, double, Color)> slices}) {
    return SizedBox(
      width: width,
      child: _cardShell(
        context,
        title: title,
        subtitle: 'Share breakdown',
        icon: Icons.pie_chart_rounded,
        color: slices.first.$3,
        details: slices.map((s) => '${s.$1}: ${(s.$2 * 100).round()}%').join('\n'),
        child: Row(
          children: [
            SizedBox(width: 104, height: 104, child: CustomPaint(painter: _PieChartPainter(slices))),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: slices.map((s) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      children: [
                        Container(width: 9, height: 9, decoration: BoxDecoration(color: s.$3, shape: BoxShape.circle)),
                        const SizedBox(width: 6),
                        Expanded(child: Text(s.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5))),
                        Text('${(s.$2 * 100).round()}%', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardShell(BuildContext context, {required String title, required String subtitle, required IconData icon, required Color color, required String details, required Widget child}) {
    return InkWell(
      onTap: () => showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          content: Text(details, style: const TextStyle(fontSize: 13)),
          actions: [ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
        ),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, size: 16, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final Color color;
  _LineChartPainter(this.values, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final linePaint = Paint()..color = color..strokeWidth = 2.8..style = PaintingStyle.stroke;
    final dotPaint = Paint()..color = color..style = PaintingStyle.fill;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final y = size.height - (values[i] * (size.height - 16)) - 8;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(Offset(x, y), 4, dotPaint);
    }
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter old) => false;
}

class _PieChartPainter extends CustomPainter {
  final List<(String, double, Color)> slices;
  _PieChartPainter(this.slices);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    double start = -math.pi / 2;
    for (final s in slices) {
      final sweep = s.$2 * 2 * math.pi;
      canvas.drawArc(rect, start, sweep, true, Paint()..color = s.$3);
      start += sweep;
    }
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), size.width * 0.24, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter old) => false;
}
