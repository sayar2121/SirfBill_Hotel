import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../providers/hotel_property_context_provider.dart';
import '../screens/front_desk/widgets/reservation_detail_panel.dart';
import '../screens/housekeeping/models/housekeeping_models.dart';
import '../screens/housekeeping/services/housekeeping_service.dart';
import 'app_skeletons.dart';

/// Shared KPI & guest/reception-wise list for Damage, Missing Item & Extra Fine charges across Admin, Front Desk, and Housekeeping.
class ExtraFinesDashboardSection extends ConsumerStatefulWidget {
  const ExtraFinesDashboardSection({super.key});

  @override
  ConsumerState<ExtraFinesDashboardSection> createState() => _ExtraFinesDashboardSectionState();
}

class _ExtraFinesDashboardSectionState extends ConsumerState<ExtraFinesDashboardSection> {
  List<DamageReportRecord> _reports = const [];
  bool _loading = true;
  bool _groupByGuest = true;
  String _paymentFilter = 'All'; // All | Due | Resolved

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

    if (_loading) return const AppKpiStripSkeleton(count: 4);

    final dueList = _reports.where((r) => !r.isPaymentResolved).toList();
    final resolvedList = _reports.where((r) => r.isPaymentResolved).toList();
    final dueAmt = dueList.fold<double>(0, (s, r) => s + (r.balanceDue > 0 ? r.balanceDue : r.estimatedCost));
    final resolvedAmt = resolvedList.fold<double>(0, (s, r) => s + r.estimatedCost);
    final totalAmt = _reports.fold<double>(0, (s, r) => s + r.estimatedCost);

    final filtered = _reports.where((r) {
      if (_paymentFilter == 'Due') return !r.isPaymentResolved;
      if (_paymentFilter == 'Resolved') return r.isPaymentResolved;
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Extra Fines, Damage & Missing Charges', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textPrimary)),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('Guest / Reception Wise', style: TextStyle(fontSize: 11)),
                  selected: _groupByGuest,
                  onSelected: (_) => setState(() => _groupByGuest = true),
                ),
                ChoiceChip(
                  label: const Text('All Cases', style: TextStyle(fontSize: 11)),
                  selected: !_groupByGuest,
                  onSelected: (_) => setState(() => _groupByGuest = false),
                ),
                IconButton(
                  tooltip: 'Refresh Fines',
                  onPressed: () { setState(() => _loading = true); _load(); },
                  icon: const Icon(Icons.refresh_rounded, size: 17),
                ),
              ],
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
                _kpiCard(w, cardBg, border, 'Payment Still Due', '${dueList.length}', '₹${dueAmt.toStringAsFixed(0)} due', Icons.pending_actions_rounded, const Color(0xFFDC2626), textPrimary, textSecondary),
                _kpiCard(w, cardBg, border, 'Payment Resolved', '${resolvedList.length}', '₹${resolvedAmt.toStringAsFixed(0)} settled', Icons.verified_outlined, const Color(0xFF16A34A), textPrimary, textSecondary),
                _kpiCard(w, cardBg, border, 'Linked Guests', '${_reports.map((r) => r.reservationId ?? r.guestName).where((x) => x.isNotEmpty).toSet().length}', 'Reception / Guest records', Icons.person_outline_rounded, const Color(0xFF0284C7), textPrimary, textSecondary),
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
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _groupByGuest ? 'Guest / Reception-Wise Fines (${filtered.length})' : 'Damage & Extra Fine Records (${filtered.length})',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: textPrimary),
                    ),
                    Wrap(
                      spacing: 6,
                      children: ['All', 'Due', 'Resolved'].map((f) {
                        final sel = _paymentFilter == f;
                        return ChoiceChip(
                          label: Text(f == 'Due' ? 'Payment Due' : f, style: TextStyle(fontSize: 11, color: sel ? Colors.white : null)),
                          selected: sel,
                          selectedColor: const Color(0xFF0F172A),
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) => setState(() => _paymentFilter = f),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (filtered.isEmpty)
                  Text('No records match the selected payment filter.', style: TextStyle(fontSize: 12, color: textSecondary))
                else if (_groupByGuest)
                  ..._buildGuestGroupedRows(filtered, textPrimary, textSecondary)
                else
                  ...filtered.take(8).map((r) => _buildFlatRow(r, textPrimary, textSecondary)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _buildGuestGroupedRows(List<DamageReportRecord> list, Color tp, Color ts) {
    final grouped = <String, List<DamageReportRecord>>{};
    for (final r in list) {
      final key = (r.reservationId ?? '').isNotEmpty
          ? r.reservationId!
          : (r.guestName.isNotEmpty ? r.guestName : 'room_${r.roomNumber}');
      grouped.putIfAbsent(key, () => []).add(r);
    }
    return grouped.entries.take(6).map((entry) {
      final items = entry.value;
      final first = items.first;
      final totalFine = items.fold<double>(0, (s, i) => s + i.estimatedCost);
      final anyDue = items.any((i) => !i.isPaymentResolved);
      final payColor = anyDue ? const Color(0xFFDC2626) : const Color(0xFF16A34A);
      final guestLabel = first.guestName.isNotEmpty ? first.guestName : 'Unlinked / Turnover';
      final recLabel = first.bookingCode.isNotEmpty ? '${first.bookingCode} • Room ${first.roomNumber}' : 'Room ${first.roomNumber}';
      final canOpen = (first.reservationId ?? '').isNotEmpty;

      return InkWell(
        onTap: canOpen ? () => showReservationDetailPanel(context: context, reservationId: first.reservationId!, onMutated: _load) : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: payColor.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(10), border: Border.all(color: payColor.withValues(alpha: 0.22))),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$guestLabel ($recLabel)', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: tp)),
                    const SizedBox(height: 2),
                    Text(
                      items.map((i) => '${i.description} (₹${i.estimatedCost.toStringAsFixed(0)})').join(' • '),
                      style: TextStyle(fontSize: 11.5, color: ts),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('₹${totalFine.toStringAsFixed(0)}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: payColor)),
                  const SizedBox(height: 3),
                  _payBadge(anyDue ? 'Payment Due' : 'Resolved', payColor),
                ],
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildFlatRow(DamageReportRecord r, Color tp, Color ts) {
    final payColor = r.isPaymentResolved ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
    final who = [if (r.guestName.isNotEmpty) r.guestName, if (r.bookingCode.isNotEmpty) r.bookingCode].join(' • ');
    final canOpen = (r.reservationId ?? '').isNotEmpty;
    return InkWell(
      onTap: canOpen ? () => showReservationDetailPanel(context: context, reservationId: r.reservationId!, onMutated: _load) : null,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: payColor, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Room ${r.roomNumber}${who.isNotEmpty ? ' ($who)' : ''} • ${r.description}',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: tp),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text('₹${r.estimatedCost.toStringAsFixed(0)}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: payColor)),
            const SizedBox(width: 8),
            _payBadge(r.isPaymentResolved ? 'Resolved' : 'Payment Due', payColor),
          ],
        ),
      ),
    );
  }

  Widget _payBadge(String label, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
        child: Text(label, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: c)),
      );

  Widget _kpiCard(double width, Color cardBg, Color border, String label, String value, String sub, IconData icon, Color color, Color tp, Color ts) {
    return Container(
      width: width,
      height: 92,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, size: 19, color: color)),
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
