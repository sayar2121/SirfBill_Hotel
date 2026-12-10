import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/hotel_dashboard_provider.dart';

class HotelDashboardOverview extends ConsumerWidget {
  const HotelDashboardOverview({super.key});

  String _fmt(num v) => '₹${v.toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashState = ref.watch(hotelDashboardProvider);
    final d = dashState.data;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (dashState.isLoading) const LinearProgressIndicator(minHeight: 2),
          _sectionTitle('Room Status Overview'),
          const SizedBox(height: 12),
          _buildKpiWrap([
            _KpiData('Total Rooms', '${d.totalRooms}', Icons.hotel_rounded, const Color(0xFF1E3A8A)),
            _KpiData('Available', '${d.availableRooms}', Icons.check_circle_outline, const Color(0xFF16A34A)),
            _KpiData('Occupied', '${d.occupiedRooms}', Icons.person_pin_circle_outlined, const Color(0xFF2563EB)),
            _KpiData('Reserved', '${d.reservedRooms}', Icons.bookmark_added_outlined, const Color(0xFF7C3AED)),
            _KpiData('Dirty', '${d.dirtyRooms}', Icons.cleaning_services_outlined, const Color(0xFFD97706)),
            _KpiData('Maintenance', '${d.maintenanceRooms}', Icons.build_circle_outlined, const Color(0xFFDC2626)),
          ]),
          const SizedBox(height: 24),
          _sectionTitle("Today's Front Office Movement"),
          const SizedBox(height: 12),
          _buildKpiWrap([
            _KpiData("Today's Check-ins", '${d.todaysCheckins}', Icons.login_rounded, const Color(0xFF0F766E)),
            _KpiData("Today's Check-outs", '${d.todaysCheckouts}', Icons.logout_rounded, const Color(0xFFEA580C)),
            _KpiData('Expected Arrivals', '${d.expectedArrivals}', Icons.flight_land_rounded, const Color(0xFF0284C7)),
            _KpiData('Expected Departures', '${d.expectedDepartures}', Icons.flight_takeoff_rounded, const Color(0xFF9333EA)),
          ]),
          const SizedBox(height: 24),
          _sectionTitle('Revenue, Collection & Performance'),
          const SizedBox(height: 12),
          _buildKpiWrap([
            _KpiData('Room Revenue', _fmt(d.roomRevenue), Icons.king_bed_outlined, const Color(0xFF1E3A8A)),
            _KpiData('Restaurant Revenue', _fmt(d.restaurantRevenue), Icons.restaurant_outlined, const Color(0xFFDC2626)),
            _KpiData('Banquet Revenue', _fmt(d.banquetRevenue), Icons.celebration_outlined, const Color(0xFF7C3AED)),
            _KpiData('Total Collection', _fmt(d.totalCollection), Icons.payments_outlined, const Color(0xFF16A34A)),
            _KpiData('Outstanding', _fmt(d.outstandingPayments), Icons.pending_actions_outlined, const Color(0xFFD97706)),
            _KpiData('Occupancy %', '${d.occupancyPercentage.toStringAsFixed(1)}%', Icons.pie_chart_outline, const Color(0xFF0F766E)),
            _KpiData('ADR', _fmt(d.adr), Icons.trending_up_rounded, const Color(0xFF2563EB)),
            _KpiData('RevPAR', _fmt(d.revpar), Icons.analytics_outlined, const Color(0xFF4F46E5)),
          ]),
          const SizedBox(height: 28),
          _sectionTitle('Analytics & Trends'),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 900) {
                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildDailyRevenueChart()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildOccupancyTrendChart()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildBookingSourcesChart()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildRoomTypePerformanceCard()),
                      ],
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  _buildDailyRevenueChart(),
                  const SizedBox(height: 16),
                  _buildOccupancyTrendChart(),
                  const SizedBox(height: 16),
                  _buildBookingSourcesChart(),
                  const SizedBox(height: 16),
                  _buildRoomTypePerformanceCard(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)));
  }

  Widget _buildKpiWrap(List<_KpiData> items) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: items.map((item) {
        return SizedBox(
          width: 210,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
            child: Row(
              children: [
                CircleAvatar(radius: 20, backgroundColor: item.color.withValues(alpha: 0.12), child: Icon(item.icon, color: item.color, size: 20)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      Text(item.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDailyRevenueChart() {
    return _chartCard(
      title: 'Daily Revenue (Last 7 Days)',
      subtitle: 'Rooms + Restaurant + Banquet (₹ in thousands)',
      height: 240,
      child: BarChart(
        BarChartData(
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (val, _) {
                  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  final idx = val.toInt();
                  if (idx < 0 || idx >= days.length) return const SizedBox.shrink();
                  return Text(days[idx], style: const TextStyle(fontSize: 11));
                },
              ),
            ),
          ),
          barGroups: [
            _barGroup(0, 145),
            _barGroup(1, 162),
            _barGroup(2, 138),
            _barGroup(3, 190),
            _barGroup(4, 240),
            _barGroup(5, 285),
            _barGroup(6, 276),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _barGroup(int x, double y) {
    return BarChartGroupData(x: x, barRods: [BarChartRodData(toY: y, color: const Color(0xFF1E3A8A), width: 18, borderRadius: const BorderRadius.vertical(top: Radius.circular(6)))]);
  }

  Widget _buildOccupancyTrendChart() {
    return _chartCard(
      title: 'Occupancy Trend (%)',
      subtitle: '7-day occupancy percentage',
      height: 240,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: 100,
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (val, _) {
                  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  final idx = val.toInt();
                  if (idx < 0 || idx >= days.length) return const SizedBox.shrink();
                  return Text(days[idx], style: const TextStyle(fontSize: 11));
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              color: const Color(0xFF0F766E),
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(show: true, color: const Color(0xFF0F766E).withValues(alpha: 0.12)),
              spots: const [FlSpot(0, 62), FlSpot(1, 68), FlSpot(2, 65), FlSpot(3, 74), FlSpot(4, 84), FlSpot(5, 92), FlSpot(6, 78)],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingSourcesChart() {
    return _chartCard(
      title: 'Booking Sources & Payment Mix',
      subtitle: 'Direct, Walk-in, OTA & Corporate share',
      height: 220,
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 36,
                sections: [
                  PieChartSectionData(value: 38, title: '38%', color: const Color(0xFF1E3A8A), radius: 48, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  PieChartSectionData(value: 28, title: '28%', color: const Color(0xFF0F766E), radius: 48, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  PieChartSectionData(value: 20, title: '20%', color: const Color(0xFFD97706), radius: 48, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  PieChartSectionData(value: 14, title: '14%', color: const Color(0xFF7C3AED), radius: 48, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LegendItem('OTA (Booking / MMT)', Color(0xFF1E3A8A)),
              SizedBox(height: 8),
              _LegendItem('Direct Website', Color(0xFF0F766E)),
              SizedBox(height: 8),
              _LegendItem('Walk-in', Color(0xFFD97706)),
              SizedBox(height: 8),
              _LegendItem('Corporate', Color(0xFF7C3AED)),
            ],
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  Widget _buildRoomTypePerformanceCard() {
    const categories = [
      ('Standard', '₹1,500', 0.85, Color(0xFF1E3A8A)),
      ('Deluxe', '₹2,500', 0.78, Color(0xFF0F766E)),
      ('Super Deluxe', '₹3,500', 0.70, Color(0xFF2563EB)),
      ('Premium', '₹4,500', 0.62, Color(0xFFD97706)),
      ('Suite', '₹7,000', 0.50, Color(0xFF7C3AED)),
    ];

    return _chartCard(
      title: 'Room Type Performance',
      subtitle: 'Occupancy & base tariff by category',
      height: 220,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: categories.map((cat) {
          return Row(
            children: [
              SizedBox(width: 96, child: Text(cat.$1, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500))),
              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: cat.$3, minHeight: 10, backgroundColor: const Color(0xFFE2E8F0), color: cat.$4))),
              const SizedBox(width: 12),
              Text('${(cat.$3 * 100).round()}% • ${cat.$2}', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _chartCard({required String title, required String subtitle, required double height, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          const SizedBox(height: 16),
          SizedBox(height: height, child: child),
        ],
      ),
    );
  }
}

class _KpiData {
  final String label, value;
  final IconData icon;
  final Color color;
  const _KpiData(this.label, this.value, this.icon, this.color);
}

class _LegendItem extends StatelessWidget {
  final String label;
  final Color color;
  const _LegendItem(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF334155))),
      ],
    );
  }
}
