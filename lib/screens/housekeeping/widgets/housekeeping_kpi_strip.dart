import 'package:material_ui/material_ui.dart';

class HousekeepingKpiStrip extends StatelessWidget {
  final int dirtyCount;
  final int inProgressCount;
  final int inspectionCount;
  final int readyCount;
  final Color cardBg;
  final bool isDark;

  const HousekeepingKpiStrip({
    super.key,
    required this.dirtyCount,
    required this.inProgressCount,
    required this.inspectionCount,
    required this.readyCount,
    required this.cardBg,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final kpis = [
      ('Dirty Rooms', '$dirtyCount', Icons.cleaning_services_rounded, const Color(0xFFDC2626)),
      ('Assigned / Cleaning', '$inProgressCount', Icons.autorenew_rounded, const Color(0xFFD97706)),
      ('Supervisor Inspection', '$inspectionCount', Icons.fact_check_rounded, const Color(0xFF7C3AED)),
      ('Clean / Available', '$readyCount', Icons.check_circle_rounded, const Color(0xFF16A34A)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 900 ? 4 : (constraints.maxWidth >= 480 ? 2 : 1);
        final w = (constraints.maxWidth - 12 * (cols - 1)) / cols;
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
                      : [
                          BoxShadow(
                            color: k.$4.withValues(alpha: 0.08),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: k.$4.withValues(alpha: 0.12),
                      child: Icon(k.$3, color: k.$4, size: 19),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(k.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                          Text(k.$2, style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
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
