import 'package:material_ui/material_ui.dart';
import '../widgets/dashboard/index.dart';
import '../widgets/reservation_calendar_widget.dart';

class HotelReservationDashboardScreen extends StatefulWidget {
  const HotelReservationDashboardScreen({super.key});

  @override
  State<HotelReservationDashboardScreen> createState() => _HotelReservationDashboardScreenState();
}

class _HotelReservationDashboardScreenState extends State<HotelReservationDashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _counterController;

  int _selectedPeriodIndex = 0;
  final List<String> _periods = ['Today', 'This Week', 'This Month', 'Last 30 Days'];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _slideController = AnimationController(duration: const Duration(milliseconds: 500), vsync: this);
    _counterController = AnimationController(duration: const Duration(milliseconds: 1200), vsync: this);
    _fadeController.forward();
    _slideController.forward();
    _counterController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _counterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? Colors.white70 : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: bgColor,
      body: FadeTransition(
        opacity: _fadeController,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.05),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DashboardHeader(
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  isDark: isDark,
                ),
                const SizedBox(height: 20),
                PeriodSelector(
                  selectedIndex: _selectedPeriodIndex,
                  periods: _periods,
                  onChanged: (index) => setState(() => _selectedPeriodIndex = index),
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  cardBg: cardBg,
                  borderColor: borderColor,
                ),
                const SizedBox(height: 20),
                KPIGrid(
                  kpis: getDefaultKPIData(),
                  cardBg: cardBg,
                  borderColor: borderColor,
                  isDark: isDark,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  counterController: _counterController,
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 7,
                      child: OccupancyChart(
                        cardBg: cardBg,
                        borderColor: borderColor,
                        isDark: isDark,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 5,
                      child: SourceChart(
                        sources: getDefaultSourceData(),
                        cardBg: cardBg,
                        borderColor: borderColor,
                        isDark: isDark,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: RevenueSummary(
                        items: getDefaultRevenueItems(),
                        cardBg: cardBg,
                        borderColor: borderColor,
                        isDark: isDark,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 7,
                      child: UpcomingArrivals(
                        arrivals: getDefaultArrivals(),
                        cardBg: cardBg,
                        borderColor: borderColor,
                        isDark: isDark,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                DashboardCard(
                  title: 'Reservation Calendar',
                  subtitle: 'Room availability grid',
                  icon: Icons.calendar_view_month_rounded,
                  iconColor: const Color(0xFF7C3AED),
                  cardBg: cardBg,
                  borderColor: borderColor,
                  isDark: isDark,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  child: const ReservationCalendarWidget(),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}