import 'package:material_ui/material_ui.dart';

class RoomKpiStrip extends StatelessWidget {
  final Color cardBg;
  final bool isDark;

  const RoomKpiStrip({super.key, required this.cardBg, required this.isDark});

  @override
  Widget build(BuildContext context) {
    const kpis = [
      ('Total Rooms', '120', '', Icons.hotel_rounded, Color(0xFF2563EB)),
      ('Available', '38', '31.67%', Icons.check_circle_rounded, Color(0xFF16A34A)),
      ('Occupied', '68', '56.67%', Icons.bed_rounded, Color(0xFFDC2626)),
      ('Reserved', '9', '7.50%', Icons.calendar_today_rounded, Color(0xFF7C3AED)),
      ('Maintenance', '5', '4.17%', Icons.build_rounded, Color(0xFFD97706)),
      ('Dirty', '4', '3.33%', Icons.cleaning_services_rounded, Color(0xFF9333EA)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = ((constraints.maxWidth - 60) / 6).clamp(160.0, 260.0);
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: kpis.map((k) {
            return SizedBox(
              width: w,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: k.$5.withValues(alpha: isDark ? 0.3 : 0.18)),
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
                      radius: 19,
                      backgroundColor: k.$5.withValues(alpha: 0.12),
                      child: Icon(k.$4, color: k.$5, size: 19),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(k.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                          Text(k.$2, style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                          if (k.$3.isNotEmpty) Text(k.$3, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: k.$5)),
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
