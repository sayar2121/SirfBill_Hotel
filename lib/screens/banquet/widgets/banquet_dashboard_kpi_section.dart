import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/banquet_provider.dart';

class BanquetDashboardKpiSection extends ConsumerStatefulWidget {
  const BanquetDashboardKpiSection({super.key});

  @override
  ConsumerState<BanquetDashboardKpiSection> createState() => _BanquetDashboardKpiSectionState();
}

class _BanquetDashboardKpiSectionState extends ConsumerState<BanquetDashboardKpiSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(banquetProvider.notifier).ensureLoaded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bState = ref.watch(banquetProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final valueColor = isDark ? Colors.white : const Color(0xFF0F172A);

    final availableHalls = bState.halls.where((h) => h.status.toLowerCase() == 'available').length;
    final bookedHalls = bState.halls.where((h) => ['booked', 'quoted'].contains(h.status.toLowerCase())).length;
    final totalCap = bState.halls.fold<int>(0, (s, h) => s + h.capacity);

    final items = [
      ('Banquet Halls', '${bState.stats.totalHalls}', '$totalCap Cap.', Icons.villa_rounded, const Color(0xFF7C3AED)),
      ('Halls Available', '$availableHalls', 'Ready', Icons.check_circle_outline, const Color(0xFF16A34A)),
      ('Booked / Quoted', '$bookedHalls', 'Halls', Icons.event_busy_rounded, const Color(0xFFDC2626)),
      ('Upcoming Events', '${bState.stats.upcomingEvents}', 'Scheduled', Icons.celebration_rounded, const Color(0xFF1D4ED8)),
      ('Banquet Advance', '₹${bState.stats.advanceCollected.toStringAsFixed(0)}', 'Collected', Icons.savings_outlined, const Color(0xFF0F766E)),
      ('Banquet Pending', '₹${bState.stats.pendingSettlement.toStringAsFixed(0)}', 'Settlement', Icons.receipt_long_outlined, const Color(0xFFD97706)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Banquet & Hall Overview',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
              ),
            ),
            if (bState.loading)
              const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
            else
              InkWell(
                onTap: () => ref.read(banquetProvider.notifier).loadAll(),
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.refresh_rounded, size: 17, color: Color(0xFF64748B)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final cols = maxW >= 1100 ? 6 : (maxW >= 720 ? 3 : 2);
            final cardW = (maxW - 12 * (cols - 1)) / cols;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: items.map((item) {
                return Container(
                  width: cardW,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                  child: Row(
                    children: [
                      CircleAvatar(radius: 17, backgroundColor: item.$5.withValues(alpha: 0.14), child: Icon(item.$4, color: item.$5, size: 17)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: valueColor)),
                            Text(item.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
