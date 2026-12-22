import 'package:material_ui/material_ui.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/banquet_models.dart';
import '../services/banquet_service.dart';

class BanquetDashboardKpiSection extends StatefulWidget {
  const BanquetDashboardKpiSection({super.key});

  @override
  State<BanquetDashboardKpiSection> createState() => _BanquetDashboardKpiSectionState();
}

class _BanquetDashboardKpiSectionState extends State<BanquetDashboardKpiSection> {
  bool _loading = true;
  BanquetStats _stats = const BanquetStats();
  List<BanquetHall> _halls = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final propId = await HotelBuildingService.resolveDefaultPropertyId();
      final full = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propId);
      final resolvedId = full?.propertyId ?? propId;
      if (resolvedId.isEmpty) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final results = await Future.wait([
        BanquetService.fetchStats(propertyId: resolvedId),
        BanquetService.fetchHalls(propertyId: resolvedId),
      ]);
      if (!mounted) return;
      setState(() {
        _stats = results[0] as BanquetStats;
        _halls = results[1] as List<BanquetHall>;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final valueColor = isDark ? Colors.white : const Color(0xFF0F172A);

    final availableHalls = _halls.where((h) => h.status.toLowerCase() == 'available').length;
    final bookedHalls = _halls.where((h) => ['booked', 'quoted'].contains(h.status.toLowerCase())).length;
    final totalCap = _halls.fold<int>(0, (s, h) => s + h.capacity);

    final items = [
      ('Banquet Halls', '${_stats.totalHalls}', '$totalCap Cap.', Icons.villa_rounded, const Color(0xFF7C3AED)),
      ('Halls Available', '$availableHalls', 'Ready', Icons.check_circle_outline, const Color(0xFF16A34A)),
      ('Booked / Quoted', '$bookedHalls', 'Halls', Icons.event_busy_rounded, const Color(0xFFDC2626)),
      ('Upcoming Events', '${_stats.upcomingEvents}', 'Scheduled', Icons.celebration_rounded, const Color(0xFF1D4ED8)),
      ('Banquet Advance', '₹${_stats.advanceCollected.toStringAsFixed(0)}', 'Collected', Icons.savings_outlined, const Color(0xFF0F766E)),
      ('Banquet Pending', '₹${_stats.pendingSettlement.toStringAsFixed(0)}', 'Settlement', Icons.receipt_long_outlined, const Color(0xFFD97706)),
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
            if (_loading)
              const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
            else
              InkWell(
                onTap: () {
                  setState(() => _loading = true);
                  _load();
                },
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
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: borderColor),
                  ),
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
