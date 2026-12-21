import 'package:material_ui/material_ui.dart';

class KPIData {
  final String title;
  final num value;
  final String trend;
  final bool isPositive;
  final IconData icon;
  final Color color;
  final String subtitle;
  final List<double> sparkline;
  final bool isPercent;
  final bool isCurrency;

  const KPIData({
    required this.title,
    required this.value,
    required this.trend,
    required this.isPositive,
    required this.icon,
    required this.color,
    required this.subtitle,
    required this.sparkline,
    this.isPercent = false,
    this.isCurrency = false,
  });
}

List<KPIData> getDefaultKPIData() {
  return [
    const KPIData(
      title: 'Total Bookings',
      value: 248,
      trend: '+12%',
      isPositive: true,
      icon: Icons.calendar_today_rounded,
      color: Color(0xFF2563EB),
      subtitle: 'vs last period',
      sparkline: [0.2, 0.4, 0.35, 0.6, 0.5, 0.7, 0.8, 1.0],
    ),
    const KPIData(
      title: 'Confirmed',
      value: 210,
      trend: '+8%',
      isPositive: true,
      icon: Icons.check_circle_rounded,
      color: Color(0xFF16A34A),
      subtitle: '84.7% of total',
      sparkline: [0.3, 0.5, 0.45, 0.65, 0.7, 0.75, 0.85, 0.9],
    ),
    const KPIData(
      title: 'Pending',
      value: 18,
      trend: '+5%',
      isPositive: true,
      icon: Icons.access_time_filled_rounded,
      color: Color(0xFF7C3AED),
      subtitle: 'Awaiting confirmation',
      sparkline: [0.6, 0.4, 0.5, 0.3, 0.4, 0.35, 0.5, 0.4],
    ),
    const KPIData(
      title: 'Cancelled',
      value: 20,
      trend: '-2%',
      isPositive: false,
      icon: Icons.cancel_rounded,
      color: Color(0xFFEA580C),
      subtitle: '8.1% cancellation rate',
      sparkline: [0.4, 0.5, 0.45, 0.3, 0.25, 0.3, 0.2, 0.15],
    ),
    const KPIData(
      title: "Today's Check-ins",
      value: 32,
      trend: '+6%',
      isPositive: true,
      icon: Icons.login_rounded,
      color: Color(0xFF16A34A),
      subtitle: 'Expected arrivals',
      sparkline: [0.2, 0.4, 0.3, 0.6, 0.5, 0.7, 0.8, 0.9],
    ),
    const KPIData(
      title: "Today's Check-outs",
      value: 28,
      trend: '+4%',
      isPositive: true,
      icon: Icons.logout_rounded,
      color: Color(0xFF1E3A8A),
      subtitle: 'Expected departures',
      sparkline: [0.3, 0.35, 0.4, 0.5, 0.45, 0.6, 0.55, 0.7],
    ),
    const KPIData(
      title: 'Occupancy Rate',
      value: 87,
      trend: '+3%',
      isPositive: true,
      icon: Icons.hotel_rounded,
      color: Color(0xFFD97706),
      subtitle: '% of rooms filled',
      isPercent: true,
      sparkline: [0.6, 0.65, 0.7, 0.75, 0.72, 0.8, 0.85, 0.87],
    ),
    const KPIData(
      title: 'ADR (Avg Daily Rate)',
      value: 5420,
      trend: '+2.5%',
      isPositive: true,
      icon: Icons.currency_rupee_rounded,
      color: Color(0xFF0F766E),
      subtitle: '₹ per occupied room',
      isCurrency: true,
      sparkline: [0.4, 0.5, 0.45, 0.55, 0.6, 0.65, 0.7, 0.75],
    ),
  ];
}