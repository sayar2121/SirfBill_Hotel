import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../notifiers/banquet_notifier.dart';
import '../../../providers/banquet_provider.dart';
import '../../../providers/staff_hr_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../../banquet/models/banquet_models.dart';
import '../widgets/housekeeping_assign_dialog.dart';
import '../widgets/housekeeping_kpi_strip.dart';

/// Housekeeping module screen for managing Banquet Hall & Conference Room cleaning schedules.
class HotelHousekeepingBanquetScreen extends ConsumerStatefulWidget {
  const HotelHousekeepingBanquetScreen({super.key});

  @override
  ConsumerState<HotelHousekeepingBanquetScreen> createState() => _HotelHousekeepingBanquetScreenState();
}

class _HotelHousekeepingBanquetScreenState extends ConsumerState<HotelHousekeepingBanquetScreen> {
  String _filter = 'All';

  static const _workflow = ['Event End', 'Dirty', 'Assigned', 'Cleaning', 'Inspection', 'Clean', 'Available'];
  static const _filters = ['All', 'Dirty', 'Assigned', 'Cleaning', 'Inspection', 'Clean', 'Available', 'Reserved', 'Booked', 'Quoted', 'Maintenance'];
  static const _cleaningTypes = ['Post-Event Cleaning', 'Pre-Event Setup', 'Deep Cleaning'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(banquetProvider.notifier).ensureLoaded();
      ref.read(staffHrProvider.notifier).ensureLoaded();
    });
  }

  Future<void> _setHallStage(BanquetHall h, String nextStage, {String? staff, String? cleaningType}) async {
    try {
      await ref.read(banquetProvider.notifier).setHallCleaningStage(
            h.id,
            nextStage,
            staff: staff,
            cleaningType: cleaningType,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${h.name} → $nextStage')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text('Failed to update hall: $e')),
      );
    }
  }

  Future<void> _scheduleCleaning(BanquetHall h) async {
    final bState = ref.read(banquetProvider);
    final res = await showDialog<HousekeepingAssignResult>(
      context: context,
      builder: (_) => HousekeepingAssignDialog(
        titleOverride: 'Schedule & Assign — ${h.name}',
        subtitleOverride: '${h.hallType}${h.floorNumber != null ? ' • Floor ${h.floorNumber}' : ''} • Status: ${bState.effectiveHallStatus(h)}',
        cleaningTypesOverride: _cleaningTypes,
        initialDepartmentFilter: 'All',
        staffList: ref.read(staffHrProvider).staff,
        initialCleaningType: bState.hallCleaningTypes[h.id] ?? _cleaningTypes.first,
        initialStaffName: bState.hallAssignedStaff[h.id],
      ),
    );
    if (res != null) {
      await _setHallStage(h, 'Assigned', staff: res.staffName, cleaningType: res.cleaningType);
    }
  }

  Future<void> _assignInspector(BanquetHall h) async {
    final bState = ref.read(banquetProvider);
    final res = await showDialog<HousekeepingAssignResult>(
      context: context,
      builder: (_) => HousekeepingAssignDialog(
        titleOverride: 'Assign Inspector / Staff — ${h.name}',
        subtitleOverride: '${h.hallType}${h.floorNumber != null ? ' • Floor ${h.floorNumber}' : ''} • Status: ${bState.effectiveHallStatus(h)}',
        cleaningTypesOverride: const ['Supervisor Inspection', 'Quality Check', 'Final Inspection'],
        initialDepartmentFilter: 'All',
        staffList: ref.read(staffHrProvider).staff,
        initialCleaningType: 'Supervisor Inspection',
        initialStaffName: bState.hallAssignedStaff[h.id],
      ),
    );
    if (res != null) {
      await _setHallStage(h, 'Inspection', staff: res.staffName, cleaningType: res.cleaningType);
    }
  }

  void _openChecklist(BanquetHall h) {
    final checks = {
      'Stage & Floor Swept / Mopped': true,
      'Chairs & Tables Arranged': true,
      'AV, Mic & Lighting Checked': true,
      'Restrooms & Washrooms Sanitized': true,
      'Buffet & Pantry Area Cleared': false,
      'No Hall Damage Found': true,
    };
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text('Hall Checklist — ${h.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: checks.keys
                  .map((k) => CheckboxListTile(
                        value: checks[k],
                        activeColor: const Color(0xFF16A34A),
                        title: Text(k, style: const TextStyle(fontSize: 13)),
                        onChanged: (v) => setS(() => checks[k] = v ?? false),
                      ))
                  .toList(),
            ),
          ),
          actions: [ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done'))],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bState = ref.watch(banquetProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final halls = bState.halls;

    final filtered = halls.where((h) {
      if (_filter == 'All') return true;
      return bState.effectiveHallStatus(h).toLowerCase() == _filter.toLowerCase();
    }).toList();

    final dirtyCount = halls.where((h) => ['dirty', 'maintenance'].contains(bState.effectiveHallStatus(h).toLowerCase())).length;
    final inProgressCount = halls.where((h) => ['assigned', 'cleaning'].contains(bState.effectiveHallStatus(h).toLowerCase())).length;
    final inspectionCount = halls.where((h) => bState.effectiveHallStatus(h).toLowerCase() == 'inspection').length;
    final readyCount = halls.where((h) => ['available', 'clean', 'booked', 'quoted'].contains(bState.effectiveHallStatus(h).toLowerCase())).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(bState.loading),
          const SizedBox(height: 16),
          HousekeepingKpiStrip(
            dirtyCount: dirtyCount,
            inProgressCount: inProgressCount,
            inspectionCount: inspectionCount,
            readyCount: readyCount,
            cardBg: cardBg,
            isDark: isDark,
          ),
          const SizedBox(height: 14),
          _buildWorkflowBar(cardBg, borderColor),
          const SizedBox(height: 14),
          _buildScheduleTable(filtered, bState, cardBg, borderColor, isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(bool loading) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFF7C3AED).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.celebration_rounded, size: 22, color: Color(0xFF7C3AED)),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hall & Banquet Cleaning Schedule', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text('Post-event, pre-event & deep cleaning, staff assignment & supervisor inspection', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                ],
              ),
            ],
          ),
          OutlinedButton.icon(
            onPressed: loading ? null : () => ref.read(banquetProvider.notifier).loadAll(),
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkflowBar(Color cardBg, Color borderColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text('Workflow:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          ..._workflow.map((stage) {
            final c = _statusColor(stage);
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                  child: Text(stage, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c)),
                ),
                if (stage != 'Available')
                  const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.arrow_forward_rounded, size: 13, color: Color(0xFF94A3B8))),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildScheduleTable(List<BanquetHall> items, BanquetState bState, Color cardBg, Color borderColor, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _filters.map((s) {
              final sel = _filter == s;
              return ChoiceChip(
                label: Text(s, style: TextStyle(fontSize: 11.5, color: sel ? Colors.white : null)),
                selected: sel,
                selectedColor: const Color(0xFF0F172A),
                onSelected: (_) => setState(() => _filter = s),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          if (bState.loading && items.isEmpty)
            const AppTableSkeleton(rows: 5, columns: 6)
          else if (bState.error != null && items.isEmpty)
            Padding(padding: const EdgeInsets.all(16), child: Text(bState.error!, style: const TextStyle(color: Color(0xFFDC2626))))
          else if (items.isEmpty)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No halls match this filter.')))
          else
            LayoutBuilder(
              builder: (context, tableConstraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: tableConstraints.maxWidth),
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                    columns: const [
                      DataColumn(label: Text('HALL / VENUE')),
                      DataColumn(label: Text('CLEANING TYPE')),
                      DataColumn(label: Text('STAFF')),
                      DataColumn(label: Text('STATUS')),
                      DataColumn(label: Text('CHECKLIST')),
                      DataColumn(label: Text('WORKFLOW ACTION')),
                    ],
                    rows: items.map((h) {
                      final status = bState.effectiveHallStatus(h);
                      final st = status.toLowerCase();
                      final color = _statusColor(status);
                      return DataRow(cells: [
                        DataCell(Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${h.name} (${h.hallType})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                            Text(
                              '${h.buildingName.isNotEmpty ? h.buildingName : 'Property-Wide'}${h.floorNumber != null ? ' • Floor ${h.floorNumber}' : ''}${h.nextBookingDate != null ? ' • Next Event: ${h.nextBookingDate}' : ''}',
                              style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
                            ),
                          ],
                        )),
                        DataCell(Text(bState.hallCleaningTypes[h.id] ?? 'Post-Event Cleaning', style: const TextStyle(fontSize: 12))),
                        DataCell(Text(bState.hallAssignedStaff[h.id] ?? 'Unassigned', style: const TextStyle(fontSize: 12))),
                        DataCell(Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                          child: Text(status, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: color)),
                        )),
                        DataCell(OutlinedButton.icon(
                          onPressed: () => _openChecklist(h),
                          icon: const Icon(Icons.checklist_rounded, size: 14),
                          label: const Text('Checklist', style: TextStyle(fontSize: 11)),
                        )),
                        DataCell(_workflowAction(h, st)),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _workflowAction(BanquetHall h, String st) {
    if (st == 'dirty') {
      return ElevatedButton(onPressed: () => _scheduleCleaning(h), child: const Text('Assign Staff', style: TextStyle(fontSize: 11.5)));
    }
    if (st == 'assigned') {
      return ElevatedButton(onPressed: () => _setHallStage(h, 'Cleaning'), child: const Text('Start Cleaning', style: TextStyle(fontSize: 11.5)));
    }
    if (st == 'cleaning') {
      return ElevatedButton(onPressed: () => _assignInspector(h), child: const Text('Send to Inspection', style: TextStyle(fontSize: 11.5)));
    }
    if (st == 'inspection') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton(
            onPressed: () => _setHallStage(h, 'Clean'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
            child: const Text('Approve (Clean)', style: TextStyle(fontSize: 11)),
          ),
          const SizedBox(width: 6),
          OutlinedButton(onPressed: () => _setHallStage(h, 'Cleaning'), child: const Text('Reject', style: TextStyle(fontSize: 11))),
        ],
      );
    }
    if (st == 'clean') {
      return ElevatedButton(
        onPressed: () => _setHallStage(h, 'Available'),
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
        child: const Text('Mark Available', style: TextStyle(fontSize: 11.5)),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton(
          onPressed: () => _scheduleCleaning(h),
          child: const Text('Schedule Cleaning', style: TextStyle(fontSize: 11)),
        ),
        const SizedBox(width: 6),
        TextButton(
          onPressed: () => _setHallStage(h, 'Dirty'),
          child: const Text('Mark Dirty', style: TextStyle(fontSize: 11, color: Color(0xFFDC2626))),
        ),
      ],
    );
  }

  Color _statusColor(String s) => switch (s.toLowerCase()) {
        'dirty' || 'maintenance' => const Color(0xFFDC2626),
        'assigned' => const Color(0xFF2563EB),
        'cleaning' => const Color(0xFFD97706),
        'inspection' || 'booked' || 'quoted' => const Color(0xFF7C3AED),
        'clean' || 'available' => const Color(0xFF16A34A),
        _ => const Color(0xFF64748B),
      };
}
