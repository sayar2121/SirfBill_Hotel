import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/hotel_dashboard_provider.dart';
import '../../../providers/hotel_inventory_provider.dart';
import '../../../providers/hotel_purchase_provider.dart';
import '../../../providers/staff_hr_provider.dart';
import '../../../widgets/extra_fines_dashboard_section.dart';
import '../../banquet/widgets/banquet_dashboard_kpi_section.dart';

class HotelDashboardOverview extends ConsumerStatefulWidget {
  const HotelDashboardOverview({super.key});

  @override
  ConsumerState<HotelDashboardOverview> createState() => _HotelDashboardOverviewState();
}

class _HotelDashboardOverviewState extends ConsumerState<HotelDashboardOverview> {
  String _fmt(num v) => '₹${v.toStringAsFixed(0)}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(hotelDashboardProvider.notifier).loadOverview();
        ref.read(staffHrProvider.notifier).ensureLoaded();
        ref.read(hotelInventoryProvider.notifier).ensureLoaded();
        ref.read(hotelPurchaseProvider.notifier).ensureLoaded();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashState = ref.watch(hotelDashboardProvider);
    final d = dashState.data;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (dashState.isLoading) const LinearProgressIndicator(minHeight: 2),
          Row(
            children: [
              Expanded(child: _sectionTitle('Room Status Overview', isDark)),
              OutlinedButton.icon(
                onPressed: dashState.isLoading
                    ? null
                    : () => ref.read(hotelDashboardProvider.notifier).loadOverview(),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Refresh'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildKpiWrap([
            _KpiData('Total Rooms', '${d.totalRooms}', Icons.hotel_rounded, const Color(0xFF1E3A8A)),
            _KpiData('Available', '${d.availableRooms}', Icons.check_circle_outline, const Color(0xFF16A34A)),
            _KpiData('Occupied', '${d.occupiedRooms}', Icons.person_pin_circle_outlined, const Color(0xFF2563EB)),
            _KpiData('Reserved', '${d.reservedRooms}', Icons.bookmark_added_outlined, const Color(0xFF7C3AED)),
            _KpiData('Dirty', '${d.dirtyRooms}', Icons.cleaning_services_outlined, const Color(0xFFD97706)),
            _KpiData('Maintenance', '${d.maintenanceRooms}', Icons.build_circle_outlined, const Color(0xFFDC2626)),
          ], isDark),
          const SizedBox(height: 24),
          _sectionTitle("Today's Front Office Movement", isDark),
          const SizedBox(height: 12),
          _buildKpiWrap([
            _KpiData("Today's Check-ins", '${d.todaysCheckins}', Icons.login_rounded, const Color(0xFF0F766E)),
            _KpiData("Today's Check-outs", '${d.todaysCheckouts}', Icons.logout_rounded, const Color(0xFFEA580C)),
            _KpiData('Expected Arrivals', '${d.expectedArrivals}', Icons.flight_land_rounded, const Color(0xFF0284C7)),
            _KpiData('Expected Departures', '${d.expectedDepartures}', Icons.flight_takeoff_rounded, const Color(0xFF9333EA)),
          ], isDark),
          const SizedBox(height: 24),
          const BanquetDashboardKpiSection(),
          const SizedBox(height: 24),
          const ExtraFinesDashboardSection(),
          const SizedBox(height: 24),
          Builder(builder: (_) {
            final hr = ref.watch(staffHrProvider);
            final hkStaff = hr.staff.where((s) => s.department.toLowerCase().contains('housekeeping')).length;
            final today = DateTime.now().toIso8601String().split('T').first;
            final present = hr.attendance.where((a) => a.date == today && a.status.toLowerCase() == 'present').length;
            final pendingLeaves = hr.leaves.where((l) => l.status == 'Pending').length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle('Staff & HR Overview', isDark),
                const SizedBox(height: 12),
                _buildKpiWrap([
                  _KpiData('Total Staff', '${hr.staff.length}', Icons.badge_outlined, const Color(0xFF1D4ED8)),
                  _KpiData('Housekeeping Team', '$hkStaff', Icons.cleaning_services_outlined, const Color(0xFF0F766E)),
                  _KpiData('Present Today', '$present', Icons.how_to_reg_outlined, const Color(0xFF16A34A)),
                  _KpiData('Pending Leaves', '$pendingLeaves', Icons.event_busy_outlined, const Color(0xFFD97706)),
                ], isDark),
              ],
            );
          }),
          const SizedBox(height: 24),
          Builder(builder: (_) {
            final inv = ref.watch(hotelInventoryProvider);
            final pur = ref.watch(hotelPurchaseProvider);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle('Inventory & Purchase Overview', isDark),
                const SizedBox(height: 12),
                _buildKpiWrap([
                  _KpiData('Inventory Items', '${inv.stats.totalItems}', Icons.inventory_2_outlined, const Color(0xFF1D4ED8)),
                  _KpiData('Low Stock Alerts', '${inv.stats.lowStockAlerts}', Icons.warning_amber_rounded, const Color(0xFFD97706)),
                  _KpiData('Stock Valuation', _fmt(inv.stats.totalValuation), Icons.account_balance_wallet_outlined, const Color(0xFF7C3AED)),
                  _KpiData('Stock Transfers', '${inv.transfers.length}', Icons.swap_horiz_rounded, const Color(0xFF0284C7)),
                  _KpiData('Purchase Orders', '${pur.orders.length}', Icons.shopping_cart_outlined, const Color(0xFF0F766E)),
                  _KpiData('Vendor Payables', _fmt(pur.analytics.totalPayables), Icons.receipt_long_outlined, const Color(0xFFDC2626)),
                ], isDark),
              ],
            );
          }),
          const SizedBox(height: 24),
          _sectionTitle('Revenue, Collection & Performance', isDark),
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
          ], isDark),
          const SizedBox(height: 28),
          _sectionTitle('Analytics & Trends', isDark),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 900) {
                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildDailyRevenueChart(isDark)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildOccupancyTrendChart(isDark)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildBookingSourcesChart(isDark)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildRoomTypePerformanceCard(isDark)),
                      ],
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  _buildDailyRevenueChart(isDark),
                  const SizedBox(height: 16),
                  _buildOccupancyTrendChart(isDark),
                  const SizedBox(height: 16),
                  _buildBookingSourcesChart(isDark),
                  const SizedBox(height: 16),
                  _buildRoomTypePerformanceCard(isDark),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : const Color(0xFF1E293B),
      ),
    );
  }

  Widget _buildKpiWrap(List<_KpiData> items, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final valueColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final labelColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: items.map((item) {
        return SizedBox(
          width: 210,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                CircleAvatar(radius: 20, backgroundColor: item.color.withValues(alpha: isDark ? 0.2 : 0.12), child: Icon(item.icon, color: item.color, size: 20)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: valueColor)),
                      Text(item.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: labelColor)),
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

  Widget _buildDailyRevenueChart(bool isDark) {
    final gridColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final axisColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    return _chartCard(
      isDark: isDark,
      title: 'Daily Revenue (Last 7 Days)',
      subtitle: 'Rooms + Restaurant + Banquet (₹ in thousands)',
      height: 240,
      child: BarChart(
        BarChartData(
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(color: gridColor, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                getTitlesWidget: (val, meta) => Text(
                  meta.formattedValue,
                  style: TextStyle(fontSize: 10, color: axisColor),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (val, _) {
                  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  final idx = val.toInt();
                  if (idx < 0 || idx >= days.length) return const SizedBox.shrink();
                  return Text(days[idx], style: TextStyle(fontSize: 11, color: axisColor));
                },
              ),
            ),
          ),
          barGroups: [
            _barGroup(0, 145, isDark),
            _barGroup(1, 162, isDark),
            _barGroup(2, 138, isDark),
            _barGroup(3, 190, isDark),
            _barGroup(4, 240, isDark),
            _barGroup(5, 285, isDark),
            _barGroup(6, 276, isDark),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _barGroup(int x, double y, bool isDark) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: isDark ? const Color(0xFF3B82F6) : const Color(0xFF1E3A8A),
          width: 18,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ],
    );
  }

  Widget _buildOccupancyTrendChart(bool isDark) {
    final gridColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final axisColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    return _chartCard(
      isDark: isDark,
      title: 'Occupancy Trend (%)',
      subtitle: '7-day occupancy percentage',
      height: 240,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: 100,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(color: gridColor, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (val, meta) => Text(
                  meta.formattedValue,
                  style: TextStyle(fontSize: 10, color: axisColor),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (val, _) {
                  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  final idx = val.toInt();
                  if (idx < 0 || idx >= days.length) return const SizedBox.shrink();
                  return Text(days[idx], style: TextStyle(fontSize: 11, color: axisColor));
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              color: const Color(0xFF14B8A6),
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(show: true, color: const Color(0xFF14B8A6).withValues(alpha: 0.14)),
              spots: const [FlSpot(0, 62), FlSpot(1, 68), FlSpot(2, 65), FlSpot(3, 74), FlSpot(4, 84), FlSpot(5, 92), FlSpot(6, 78)],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingSourcesChart(bool isDark) {
    return _chartCard(
      isDark: isDark,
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

  Widget _buildRoomTypePerformanceCard(bool isDark) {
    const categories = [
      ('Standard', '₹1,500', 0.85, Color(0xFF1E3A8A)),
      ('Deluxe', '₹2,500', 0.78, Color(0xFF0F766E)),
      ('Super Deluxe', '₹3,500', 0.70, Color(0xFF2563EB)),
      ('Premium', '₹4,500', 0.62, Color(0xFFD97706)),
      ('Suite', '₹7,000', 0.50, Color(0xFF7C3AED)),
    ];

    final trackBg = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final labelColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final metricColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

    return _chartCard(
      isDark: isDark,
      title: 'Room Type Performance',
      subtitle: 'Occupancy & base tariff by category',
      height: 220,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: categories.map((cat) {
          return Row(
            children: [
              SizedBox(width: 96, child: Text(cat.$1, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: labelColor))),
              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: cat.$3, minHeight: 10, backgroundColor: trackBg, color: cat.$4))),
              const SizedBox(width: 12),
              Text('${(cat.$3 * 100).round()}% • ${cat.$2}', style: TextStyle(fontSize: 12, color: metricColor)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _chartCard({required bool isDark, required String title, required String subtitle, required double height, required Widget child}) {
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subtitleColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: titleColor)),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(fontSize: 12, color: subtitleColor)),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
          ),
        ),
      ],
    );
  }
}
