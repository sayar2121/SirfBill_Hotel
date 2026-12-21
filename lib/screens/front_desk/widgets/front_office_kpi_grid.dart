import 'package:material_ui/material_ui.dart';

class FrontOfficeKpiGrid extends StatelessWidget {
  final Color cardBg;
  final bool isDark;

  const FrontOfficeKpiGrid({super.key, required this.cardBg, required this.isDark});

  static const _kpis = [
    ('Total Rooms', '120', Icons.hotel_rounded, Color(0xFF1D4ED8), 'Ground to 4th Floor • 4 Room Categories (Standard, Deluxe, Suite, Premium)'),
    ('Available Rooms', '24', Icons.check_circle_rounded, Color(0xFF16A34A), 'Ready for immediate walk-in or confirmed check-in'),
    ('Occupied Rooms', '84', Icons.bed_rounded, Color(0xFF2563EB), 'Currently checked-in guests across all floors'),
    ('Reserved Rooms', '9', Icons.bookmark_rounded, Color(0xFF7C3AED), 'Confirmed reservations held for upcoming arrivals'),
    ('Dirty Rooms', '8', Icons.cleaning_services_rounded, Color(0xFF9333EA), 'Pending housekeeping cleaning & supervisor inspection'),
    ('Maintenance Rooms', '3', Icons.build_rounded, Color(0xFFD97706), 'Blocked for AC, plumbing & electrical maintenance'),
    ("Today's Check-Ins", '18', Icons.login_rounded, Color(0xFF16A34A), '14 Confirmed + 4 Walk-in check-ins completed today'),
    ("Today's Check-Outs", '15', Icons.logout_rounded, Color(0xFFEA580C), '15 folios settled & rooms sent to Housekeeping'),
    ('Expected Arrivals', '12', Icons.flight_land_rounded, Color(0xFF7C3AED), '12 confirmed guests scheduled to arrive today'),
    ('Expected Departures', '10', Icons.flight_takeoff_rounded, Color(0xFFDC2626), '10 rooms scheduled for check-out by 11:00 AM'),
    ('Total Room Revenue', '₹3,42,000', Icons.king_bed_rounded, Color(0xFF1D4ED8), 'Room tariff & extra bed charges for current cycle'),
    ('Restaurant Revenue', '₹48,500', Icons.restaurant_rounded, Color(0xFF16A34A), 'Room service & dining charges posted to guest folios'),
    ('Banquet Revenue', '₹1,60,000', Icons.celebration_rounded, Color(0xFF7C3AED), 'Hall rent, catering, decoration & event services'),
    ('Total Collection', '₹4,85,200', Icons.account_balance_wallet_rounded, Color(0xFF0F766E), 'Cash ₹1,12,000 • UPI/Card ₹3,73,200'),
    ('Outstanding Payments', '₹65,300', Icons.pending_actions_rounded, Color(0xFFDC2626), 'Pending folio balances & corporate receivables'),
    ('Occupancy %', '70.0%', Icons.pie_chart_rounded, Color(0xFF2563EB), '84 occupied out of 120 total rooms'),
    ('ADR', '₹4,071', Icons.trending_up_rounded, Color(0xFF0F766E), 'Average Daily Rate = Room Revenue / Occupied Rooms'),
    ('RevPAR', '₹2,850', Icons.analytics_rounded, Color(0xFF7C3AED), 'Revenue Per Available Room = Room Revenue / Total Rooms'),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 1100 ? 6 : (constraints.maxWidth >= 700 ? 3 : 2);
        final w = ((constraints.maxWidth - (cols - 1) * 12) / cols).clamp(140.0, 260.0);
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _kpis.map((k) {
            return SizedBox(
              width: w,
              child: InkWell(
                onTap: () => _showKpiDetails(context, k),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: k.$4.withValues(alpha: isDark ? 0.3 : 0.18)),
                    gradient: isDark
                        ? null
                        : LinearGradient(
                            colors: [Colors.white, k.$4.withValues(alpha: 0.07)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    boxShadow: isDark
                        ? null
                        : [BoxShadow(color: k.$4.withValues(alpha: 0.08), blurRadius: 14, offset: const Offset(0, 4))],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 17,
                        backgroundColor: k.$4.withValues(alpha: 0.12),
                        child: Icon(k.$3, color: k.$4, size: 17),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(k.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                            Text(k.$2, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  void _showKpiDetails(BuildContext context, (String, String, IconData, Color, String) k) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            CircleAvatar(radius: 18, backgroundColor: k.$4.withValues(alpha: 0.12), child: Icon(k.$3, color: k.$4, size: 18)),
            const SizedBox(width: 10),
            Expanded(child: Text(k.$1, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700))),
          ],
        ),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(k.$2, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: k.$4)),
              const SizedBox(height: 10),
              Text(k.$5, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
            ],
          ),
        ),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }
}
