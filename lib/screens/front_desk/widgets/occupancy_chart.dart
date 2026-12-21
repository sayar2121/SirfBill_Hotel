/// Occupancy Chart Widget
library;

import 'package:material_ui/material_ui.dart';
import '../models/room_inventory_models.dart';

class OccupancyChart extends StatelessWidget {
  final List<RoomResponse> rooms;
  final List<HotelFloorItem> floors;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const OccupancyChart({
    super.key,
    required this.rooms,
    required this.floors,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final statusCounts = <String, int>{};
    for (final r in rooms) {
      statusCounts[r.status] = (statusCounts[r.status] ?? 0) + 1;
    }

    final statusOrder = [
      'Available',
      'Occupied',
      'Dirty',
      'Cleaning',
      'Inspected',
      'OutOfOrder',
      'Maintenance',
      'Reserved',
      'Blocked'
    ];
    final displayStatuses =
        statusOrder.where((s) => (statusCounts[s] ?? 0) > 0).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Room Status Distribution',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textPrimary)),
          const SizedBox(height: 16),
          if (rooms.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text('No room data',
                    style: TextStyle(color: textSecondary)),
              ),
            )
          else
            Column(
              children: [
                // Donut chart placeholder
                SizedBox(
                  height: 160,
                  child: Center(
                    child: CustomPaint(
                      size: const Size(160, 160),
                      painter: _DonutChartPainter(
                        segments: displayStatuses.map((s) {
                          final count = statusCounts[s]!;
                          final total = rooms.length;
                          final percentage = count / total;
                          return _ChartSegment(
                            label: s,
                            value: count,
                            percentage: percentage,
                            color: _getStatusColor(s),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Legend
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: displayStatuses.map((s) {
                    final count = statusCounts[s]!;
                    final percentage =
                        ((count / rooms.length) * 100).toStringAsFixed(1);
                    return _LegendItem(
                      color: _getStatusColor(s),
                      label: '$s ($count, $percentage%)',
                      textSecondary: textSecondary,
                    );
                  }).toList(),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
      case 'clean':
        return const Color(0xFF16A34A);
      case 'occupied':
        return const Color(0xFF2563EB);
      case 'reserved':
        return const Color(0xFF7C3AED);
      case 'dirty':
        return const Color(0xFFD97706);
      case 'cleaning':
        return const Color(0xFF8B5CF6);
      case 'inspected':
        return const Color(0xFF06B6D4);
      case 'outoforder':
      case 'out_of_order':
      case 'maintenance':
        return const Color(0xFFDC2626);
      case 'blocked':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF64748B);
    }
  }
}

class _ChartSegment {
  final String label;
  final int value;
  final double percentage;
  final Color color;

  const _ChartSegment({
    required this.label,
    required this.value,
    required this.percentage,
    required this.color,
  });
}

class _DonutChartPainter extends CustomPainter {
  final List<_ChartSegment> segments;

  const _DonutChartPainter({required this.segments});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 20;
    const strokeWidth = 24.0;

    double startAngle = -3.14159 / 2; // Start from top

    for (final segment in segments) {
      final sweepAngle = 2 * 3.14159 * segment.percentage;
      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final Color textSecondary;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11, color: textSecondary)),
      ],
    );
  }
}
