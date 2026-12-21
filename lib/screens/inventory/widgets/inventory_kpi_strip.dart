import 'package:material_ui/material_ui.dart';

class InventoryKpiStrip extends StatelessWidget {
  final Color cardBg;
  final bool isDark;

  const InventoryKpiStrip({super.key, required this.cardBg, required this.isDark});

  @override
  Widget build(BuildContext context) {
    const kpis = [
      ('Total Items', '248', Icons.inventory_2_rounded, Color(0xFF1D4ED8)),
      ('Low Stock Alerts', '12', Icons.warning_amber_rounded, Color(0xFFD97706)),
      ('Active Stores', '4', Icons.store_rounded, Color(0xFF0F766E)),
      ('Stock Valuation', '₹4,85,200', Icons.currency_rupee_rounded, Color(0xFF7C3AED)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = ((constraints.maxWidth - 36) / 4).clamp(180.0, 320.0);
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
