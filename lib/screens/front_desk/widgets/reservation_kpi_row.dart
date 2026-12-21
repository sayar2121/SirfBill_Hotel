import 'package:material_ui/material_ui.dart';

class ReservationKpiRow extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;
  final bool isDark;

  const ReservationKpiRow({
    super.key,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    const kpis = [
      (
        'Total Bookings',
        '248',
        '+12%',
        Icons.calendar_today_rounded,
        Color(0xFF2563EB),
        true
      ),
      (
        'Confirmed',
        '210',
        '+8%',
        Icons.check_circle_rounded,
        Color(0xFF16A34A),
        true
      ),
      (
        'Pending',
        '18',
        '+5%',
        Icons.access_time_filled_rounded,
        Color(0xFF7C3AED),
        true
      ),
      (
        'Cancelled',
        '20',
        '-2%',
        Icons.cancel_rounded,
        Color(0xFFEA580C),
        false
      ),
      (
        "Today's Check-ins",
        '32',
        '+6%',
        Icons.groups_rounded,
        Color(0xFF16A34A),
        true
      ),
      (
        "Today's Check-outs",
        '28',
        '+4%',
        Icons.groups_outlined,
        Color(0xFF1E3A8A),
        true
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth =
            ((constraints.maxWidth - (12 * 5)) / 6).clamp(165.0, 260.0);
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: kpis.map((k) {
            return SizedBox(
              width: itemWidth,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: k.$5.withValues(alpha: isDark ? 0.3 : 0.18)),
                  gradient: isDark
                      ? null
                      : LinearGradient(
                          colors: [Colors.white, k.$5.withValues(alpha: 0.07)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: k.$5.withValues(alpha: 0.08),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: k.$5.withValues(alpha: 0.12),
                      child: Icon(k.$4, color: k.$5, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            k.$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFF64748B)),
                          ),
                          Text(
                            k.$2,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            '↗ ${k.$3}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: k.$6
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

}
