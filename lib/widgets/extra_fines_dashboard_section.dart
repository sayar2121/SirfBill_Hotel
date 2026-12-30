import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../providers/hotel_property_context_provider.dart';
import '../screens/housekeeping/models/housekeeping_models.dart';
import '../screens/housekeeping/services/housekeeping_service.dart';
import 'app_skeletons.dart';

/// Shared KPI & recent list section for Damage, Missing Item & Extra Fine charges across Admin, Front Desk, and Housekeeping.
class ExtraFinesDashboardSection extends ConsumerStatefulWidget {
  const ExtraFinesDashboardSection({super.key});

  @override
  ConsumerState<ExtraFinesDashboardSection> createState() => _ExtraFinesDashboardSectionState();
}

class _ExtraFinesDashboardSectionState extends ConsumerState<ExtraFinesDashboardSection> {
  List<DamageReportRecord> _reports = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    try {
      final ctx = await ref.read(hotelPropertyContextProvider.notifier).ensureLoaded();
      if (ctx.propertyId.isEmpty) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final list = await HousekeepingService.fetchDamageReports(ctx.propertyId);
      if (!mounted) return;
      setState(() {
        _reports = list;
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
    final border = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    if (_loading) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [AppKpiStripSkeleton(count: 4)],
      );
    }

    final pending = _reports.where((r) => r.status != 'ChargedToGuest' && r.status != 'Resolved').toList();
    final charged = _reports.where((r) => r.status == 'ChargedToGuest').toList();
    final resolved = _reports.where((r) => r.status == 'Resolved').toList();

    final pendingAmt = pending.fold<double>(0, (s, r) => s + r.estimatedCost);
    final chargedAmt = charged.fold<double>(0, (s, r) => s + r.estimatedCost);
    final totalAmt = _reports.fold<double>(0, (s, r) => s + r.estimatedCost);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Extra Fines, Damage & Missing Charges',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textPrimary),
              ),
            ),
            IconButton(
              tooltip: 'Refresh Fines',
              onPressed: () {
                setState(() => _loading = true);
                _load();
              },
              icon: const Icon(Icons.refresh_rounded, size: 17),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (_, c) {
            final cols = c.maxWidth >= 900 ? 4 : (c.maxWidth >= 520 ? 2 : 1);
            final w = (c.maxWidth - (cols - 1) * 12) / cols;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _kpiCard(w, cardBg, border, 'Total Fine Cases', '${_reports.length}', '₹${totalAmt.toStringAsFixed(0)} total', Icons.gavel_rounded, const Color(0xFF1E3A8A), textPrimary, textSecondary),
                _kpiCard(w, cardBg, border, 'Pending / Open', '${pending.length}', '₹${pendingAmt.toStringAsFixed(0)} unbilled', Icons.pending_actions_rounded, const Color(0xFFD97706), textPrimary, textSecondary),
                _kpiCard(w, cardBg, border, 'Charged to Guest', '${charged.length}', '₹${chargedAmt.toStringAsFixed(0)} posted', Icons.receipt_long_rounded, const Color(0xFFDC2626), textPrimary, textSecondary),
                _kpiCard(w, cardBg, border, 'Resolved / Settled', '${resolved.length}', 'Closed cases', Icons.verified_outlined, const Color(0xFF16A34A), textPrimary, textSecondary),
              ],
            );
          },
        ),
        if (_reports.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recent Damage & Extra Fine Records (${_reports.length})', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: textPrimary)),
                const SizedBox(height: 8),
                ..._reports.take(4).map((r) {
                  final stColor = switch (r.status) {
                    'ChargedToGuest' => const Color(0xFFDC2626),
                    'Resolved' => const Color(0xFF16A34A),
                    _ => const Color(0xFFD97706),
                  };
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: stColor, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Room ${r.roomNumber} • ${r.description} (${r.severity})',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: textPrimary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('₹${r.estimatedCost.toStringAsFixed(0)}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: stColor)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(color: stColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                          child: Text(r.status, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: stColor)),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _kpiCard(
    double width,
    Color cardBg,
    Color border,
    String label,
    String value,
    String sub,
    IconData icon,
    Color color,
    Color tp,
    Color ts,
  ) {
    return Container(
      width: width,
      height: 92,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 19, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: ts), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: tp)),
                Text(sub, style: TextStyle(fontSize: 10.5, color: color, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
