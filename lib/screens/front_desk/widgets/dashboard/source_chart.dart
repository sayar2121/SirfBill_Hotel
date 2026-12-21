import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dashboard_card.dart';

class SourceData {
  final String name;
  final int bookings;
  final double percentage;
  final Color color;

  const SourceData(this.name, this.bookings, this.percentage, this.color);
}

List<SourceData> getDefaultSourceData() {
  return [
    const SourceData('Direct / Walk-in', 94, 0.38, Color(0xFF1D4ED8)),
    const SourceData('Booking.com', 59, 0.24, Color(0xFF16A34A)),
    const SourceData('MakeMyTrip', 45, 0.18, Color(0xFFD97706)),
    const SourceData('Website', 30, 0.12, Color(0xFF7C3AED)),
    const SourceData('Corporate / Agent', 20, 0.08, Color(0xFF0F766E)),
  ];
}

class _BadgeLabel extends StatelessWidget {
  final String label;
  final Color color;

  const _BadgeLabel({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }
}

class SourceChart extends StatelessWidget {
  final List<SourceData> sources;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;

  const SourceChart({
    super.key,
    required this.sources,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      title: 'Booking Sources',
      subtitle: 'Channel distribution',
      icon: Icons.source_rounded,
      iconColor: const Color(0xFF7C3AED),
      cardBg: cardBg,
      borderColor: borderColor,
      isDark: isDark,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 60,
                sections: sources.asMap().entries.map((entry) {
                  final s = entry.value;
                  return PieChartSectionData(
                    color: s.color,
                    value: s.percentage * 100,
                    title: '',
                    radius: 70,
                    titleStyle: const TextStyle(fontSize: 0),
                    badgeWidget: _BadgeLabel(
                      label: '${s.percentage * 100}%',
                      color: s.color,
                    ),
                    badgePositionPercentageOffset: 1.15,
                  );
                }).toList(),
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {},
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...sources.map((s) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: s.color, shape: BoxShape.circle)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(s.name, style: TextStyle(fontSize: 12, color: textPrimary, fontWeight: FontWeight.w500))),
                    Text('${s.bookings}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: s.color)),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}