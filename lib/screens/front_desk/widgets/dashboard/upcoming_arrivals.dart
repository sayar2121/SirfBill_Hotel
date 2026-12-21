import 'package:material_ui/material_ui.dart';
import 'dashboard_card.dart';

class ArrivalData {
  final String name;
  final String room;
  final String type;
  final String time;
  final String status;
  final String source;
  final Color statusColor;
  final bool isVip;

  const ArrivalData(this.name, this.room, this.type, this.time, this.status, this.source, this.statusColor, this.isVip);
}

List<ArrivalData> getDefaultArrivals() {
  return [
    const ArrivalData('Rahul Mehta', '101', 'Standard', '02:00 PM', 'Confirmed', 'Walk-in', Color(0xFF16A34A), false),
    const ArrivalData('Priya Sharma', '201', 'Suite', '03:30 PM', 'Confirmed', 'Booking.com', Color(0xFF16A34A), true),
    const ArrivalData('Amit Patel', '104', 'Deluxe', '04:00 PM', 'Pending', 'MakeMyTrip', Color(0xFFD97706), false),
    const ArrivalData('Sneha Roy', '105', 'Suite', '11:00 AM', 'Confirmed', 'Corporate', Color(0xFF16A34A), true),
    const ArrivalData('Vikram Singh', '103', 'Deluxe', '01:00 PM', 'Confirmed', 'Website', Color(0xFF16A34A), false),
    const ArrivalData('Ananya Das', '106', 'Deluxe', '05:00 PM', 'Confirmed', 'Direct', Color(0xFF16A34A), false),
  ];
}

class UpcomingArrivals extends StatelessWidget {
  final List<ArrivalData> arrivals;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;

  const UpcomingArrivals({
    super.key,
    required this.arrivals,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      title: "Today's Arrivals",
      subtitle: '${arrivals.length} check-ins expected',
      icon: Icons.flight_land_rounded,
      iconColor: const Color(0xFF1D4ED8),
      cardBg: cardBg,
      borderColor: borderColor,
      isDark: isDark,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      child: Column(
        children: arrivals.asMap().entries.map((entry) {
          final i = entry.key;
          final a = entry.value;
          final initials = a.name.trim().split(' ').where((p) => p.isNotEmpty).take(2).map((p) => p[0].toUpperCase()).join();
          final avatarColor = a.isVip ? const Color(0xFF7C3AED) : const Color(0xFF1D4ED8);
          return Container(
            margin: EdgeInsets.only(bottom: i == arrivals.length - 1 ? 0 : 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: a.isVip ? avatarColor.withValues(alpha: 0.3) : borderColor),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: avatarColor.withValues(alpha: 0.12),
                  child: Text(initials, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: avatarColor)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(a.name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: textPrimary)),
                          if (a.isVip) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: const Color(0xFF7C3AED).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                              child: const Text('VIP', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: Color(0xFF7C3AED))),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('Room ${a.room} (${a.type})  •  ${a.source}', style: TextStyle(fontSize: 11.5, color: textSecondary)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: a.statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 6, height: 6, decoration: BoxDecoration(color: a.statusColor, shape: BoxShape.circle)),
                          const SizedBox(width: 5),
                          Text(a.status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: a.statusColor)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.schedule_rounded, size: 12, color: textSecondary),
                        const SizedBox(width: 4),
                        Text(a.time, style: TextStyle(fontSize: 11, color: textSecondary, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}