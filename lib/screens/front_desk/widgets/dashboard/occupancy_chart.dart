import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dashboard_card.dart';

class OccupancyChart extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;

  const OccupancyChart({
    super.key,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      title: 'Occupancy Trend',
      subtitle: 'Last 30 days occupancy %',
      icon: Icons.show_chart_rounded,
      iconColor: const Color(0xFF1D4ED8),
      cardBg: cardBg,
      borderColor: borderColor,
      isDark: isDark,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      child: SizedBox(
        height: 280,
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 20,
              getDrawingHorizontalLine: (value) => FlLine(
                color: borderColor,
                strokeWidth: 1,
                dashArray: [4, 4],
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  interval: 4,
                  getTitlesWidget: (value, meta) {
                    const days = ['1', '5', '9', '13', '17', '21', '25', '29'];
                    if (value.toInt() >= 0 && value.toInt() < days.length) {
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(days[value.toInt()], style: TextStyle(fontSize: 10, color: textSecondary)),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 20,
                  reservedSize: 40,
                  getTitlesWidget: (value, meta) {
                    return SideTitleWidget(
                      meta: meta,
                      child: Text('${value.toInt()}%', style: TextStyle(fontSize: 10, color: textSecondary)),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            minX: 0,
            maxX: 7,
            minY: 40,
            maxY: 100,
            lineBarsData: [
              LineChartBarData(
                spots: const [
                  FlSpot(0, 65),
                  FlSpot(1, 72),
                  FlSpot(2, 68),
                  FlSpot(3, 78),
                  FlSpot(4, 82),
                  FlSpot(5, 85),
                  FlSpot(6, 87),
                  FlSpot(7, 87),
                ],
                isCurved: true,
                gradient: const LinearGradient(colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)]),
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                    radius: 4,
                    color: Colors.white,
                    strokeWidth: 3,
                    strokeColor: const Color(0xFF1D4ED8),
                  ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF1D4ED8).withValues(alpha: 0.3),
                      const Color(0xFF1D4ED8).withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              LineChartBarData(
                spots: const [
                  FlSpot(0, 55),
                  FlSpot(1, 60),
                  FlSpot(2, 58),
                  FlSpot(3, 65),
                  FlSpot(4, 70),
                  FlSpot(5, 72),
                  FlSpot(6, 75),
                  FlSpot(7, 78),
                ],
                isCurved: true,
                color: const Color(0xFF16A34A).withValues(alpha: 0.6),
                barWidth: 2,
                isStrokeCapRound: true,
                dashArray: [6, 4],
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF16A34A).withValues(alpha: 0.1),
                      const Color(0xFF16A34A).withValues(alpha: 0.02),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
            lineTouchData: LineTouchData(
              getTouchedSpotIndicator: (barData, spotIndexes) {
                return spotIndexes.map((index) {
                  return TouchedSpotIndicatorData(
                    const FlLine(color: Colors.white, strokeWidth: 2),
                    FlDotData(
                      getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                        radius: 6,
                        color: Colors.white,
                        strokeWidth: 2,
                        strokeColor: barData.color ?? Colors.blue,
                      ),
                    ),
                  );
                }).toList();
              },
              handleBuiltInTouches: true,
              touchTooltipData: LineTouchTooltipData(
                getTooltipItems: (touchedSpots) {
                  return touchedSpots.map((spot) {
                    return LineTooltipItem(
                      '${spot.y.toInt()}%',
                      TextStyle(
                        color: spot.bar.gradient?.colors.first ?? spot.bar.color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    );
                  }).toList();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}