import 'package:material_ui/material_ui.dart';
import '../widgets/housekeeping_kpi_strip.dart';
import '../widgets/housekeeping_operations_tabs.dart';

class HotelHousekeepingScreen extends StatefulWidget {
  const HotelHousekeepingScreen({super.key});

  @override
  State<HotelHousekeepingScreen> createState() => _HotelHousekeepingScreenState();
}

class _HotelHousekeepingScreenState extends State<HotelHousekeepingScreen> {
  int _mainTab = 0;
  String _filter = 'All';

  static const _workflow = ['Dirty', 'Assigned', 'Cleaning', 'Inspection', 'Clean', 'Available'];

  final List<_HousekeepingTask> _tasks = [
    _HousekeepingTask('104', 'Deluxe', 'Checkout Cleaning', 'Unassigned', 'Dirty', 'Minibar check pending'),
    _HousekeepingTask('105', 'Standard', 'Stayover Cleaning', 'Sunita D.', 'Assigned', 'Fresh towels requested'),
    _HousekeepingTask('202', 'Suite', 'Deep Cleaning', 'Ramesh K.', 'Cleaning', 'Carpet shampooing'),
    _HousekeepingTask('203', 'Deluxe', 'Checkout Cleaning', 'Anil M.', 'Inspection', 'Supervisor check'),
    _HousekeepingTask('301', 'Premium', 'Checkout Cleaning', 'Sunita D.', 'Clean', 'Ready for Front Office'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final filtered = _tasks.where((t) => _filter == 'All' || t.status == _filter).toList();

    final dirtyCount = _tasks.where((t) => t.status == 'Dirty').length;
    final inProgressCount = _tasks.where((t) => t.status == 'Assigned' || t.status == 'Cleaning').length;
    final inspectionCount = _tasks.where((t) => t.status == 'Inspection').length;
    final readyCount = _tasks.where((t) => t.status == 'Clean' || t.status == 'Available').length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(isDark),
          const SizedBox(height: 16),
          HousekeepingKpiStrip(
            dirtyCount: dirtyCount,
            inProgressCount: inProgressCount,
            inspectionCount: inspectionCount,
            readyCount: readyCount,
            cardBg: cardBg,
            isDark: isDark,
          ),
          const SizedBox(height: 16),
          _buildWorkflowBar(cardBg, borderColor, isDark),
          const SizedBox(height: 16),
          _buildMainTabs(cardBg, borderColor, isDark),
          const SizedBox(height: 16),
          if (_mainTab == 0)
            _buildScheduleTable(filtered, cardBg, borderColor, isDark)
          else if (_mainTab == 1)
            HousekeepingLinenMinibarTab(cardBg: cardBg, borderColor: borderColor, isDark: isDark)
          else
            HousekeepingLostAndDamageTab(cardBg: cardBg, borderColor: borderColor),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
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
                decoration: BoxDecoration(
                  color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.cleaning_services_rounded, size: 22, color: Color(0xFF1D4ED8)),
              ),
              const SizedBox(width: 12),
              const Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Housekeeping Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    Text('Daily schedule, room assignment, inspection & inventory', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  ],
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFF16A34A).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF16A34A).withValues(alpha: 0.25)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sync_rounded, size: 15, color: Color(0xFF16A34A)),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Real-time Reception Sync Active',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF16A34A)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkflowBar(Color cardBg, Color borderColor, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text('Workflow:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
          ...['Check-Out', ..._workflow].map((stage) {
            final color = _statusColor(stage);
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                  child: Text(stage, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: color)),
                ),
                if (stage != 'Available') const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.arrow_forward_rounded, size: 14, color: Color(0xFF94A3B8))),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMainTabs(Color cardBg, Color borderColor, bool isDark) {
    const tabs = ['Daily Schedule & Tasks', 'Linen & Minibar', 'Lost & Found & Damage'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Wrap(
        spacing: 4,
        children: List.generate(tabs.length, (i) {
          final sel = _mainTab == i;
          return InkWell(
            onTap: () => setState(() => _mainTab = i),
            borderRadius: BorderRadius.circular(8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: sel ? const Color(0xFF0F172A) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                tabs[i],
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: sel ? FontWeight.w600 : FontWeight.w500,
                  color: sel ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF475569)),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildScheduleTable(List<_HousekeepingTask> items, Color cardBg, Color borderColor, bool isDark) {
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
            children: ['All', ..._workflow].map((s) {
              final sel = _filter == s;
              return GestureDetector(
                onTap: () => setState(() => _filter = s),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFF0F172A) : (isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: sel ? const Color(0xFF0F172A) : borderColor),
                  ),
                  child: Text(s, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? Colors.white : null)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, tableConstraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: tableConstraints.maxWidth),
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                    headingRowHeight: 42,
                    dataRowMinHeight: 54,
                    dataRowMaxHeight: 54,
                    columns: const [
                      DataColumn(label: Text('ROOM', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('CLEANING TYPE', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('ASSIGNED STAFF', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('STATUS', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('CHECKLIST', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('WORKFLOW ACTION', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                    ],
                    rows: items.map((t) {
                      final color = _statusColor(t.status);
                      final idx = _workflow.indexOf(t.status);
                      final next = (idx >= 0 && idx < _workflow.length - 1) ? _workflow[idx + 1] : null;
                      return DataRow(cells: [
                        DataCell(Text('${t.room} (${t.roomType})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5))),
                        DataCell(Text(t.cleaningType, style: const TextStyle(fontSize: 12.5))),
                        DataCell(Text(t.staff, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500))),
                        DataCell(Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                          child: Text(t.status, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: color)),
                        )),
                        DataCell(OutlinedButton.icon(
                          onPressed: () => _openChecklist(t),
                          icon: const Icon(Icons.checklist_rounded, size: 15),
                          label: const Text('Checklist', style: TextStyle(fontSize: 11.5)),
                        )),
                        DataCell(next == null
                            ? const Text('Ready at Reception', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF16A34A)))
                            : ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    if (next == 'Assigned' && t.staff == 'Unassigned') t.staff = 'Ramesh K.';
                                    t.status = next;
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Room ${t.room} → $next (Synced to Reception)')),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0F172A),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: Text('Move to $next', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                              )),
                      ]);
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _openChecklist(_HousekeepingTask t) {
    final checks = {'Bed & Linen Changed': true, 'Bathroom Sanitized': true, 'Minibar Checked': false, 'Towels & Toiletries': true};
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Cleaning Checklist — Room ${t.room}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          content: SizedBox(
            width: 360,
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
          actions: [
            ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done')),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String s) {
    return switch (s) {
      'Check-Out' => const Color(0xFF64748B),
      'Dirty' => const Color(0xFFDC2626),
      'Assigned' => const Color(0xFF2563EB),
      'Cleaning' => const Color(0xFFD97706),
      'Inspection' => const Color(0xFF7C3AED),
      'Clean' || 'Available' => const Color(0xFF16A34A),
      _ => const Color(0xFF64748B),
    };
  }
}

class _HousekeepingTask {
  final String room, roomType, cleaningType, notes;
  String staff, status;
  _HousekeepingTask(this.room, this.roomType, this.cleaningType, this.staff, this.status, this.notes);
}
