import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/staff_hr_provider.dart';
import '../models/staff_hr_models.dart';
import '../widgets/employee_card.dart';
import '../widgets/staff_detail_panel.dart';
import '../widgets/staff_hr_tabs.dart';
import '../widgets/staff_registration_dialog.dart';

class AdminStaffHrScreen extends ConsumerStatefulWidget {
  const AdminStaffHrScreen({super.key});

  @override
  ConsumerState<AdminStaffHrScreen> createState() => _AdminStaffHrScreenState();
}

class _AdminStaffHrScreenState extends ConsumerState<AdminStaffHrScreen> {
  int _tab = 0;
  String _deptFilter = 'All';
  String _desigFilter = 'All';
  String _genderFilter = 'All';
  String _search = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(staffHrProvider.notifier).ensureLoaded();
    });
  }

  void _openRegisterDialog({StaffMember? existing}) {
    final propCtx = ref.read(hotelPropertyContextProvider);
    showDialog<bool>(
      context: context,
      builder: (_) => StaffRegistrationDialog(
        propertyId: propCtx.propertyId,
        buildings: propCtx.buildings,
        existing: existing,
        onSaved: () => ref.read(staffHrProvider.notifier).loadAll(),
      ),
    );
  }

  void _openStaffPanel(StaffMember s) {
    final propId = ref.read(hotelPropertyContextProvider).propertyId;
    showStaffDetailPanel(
      context: context,
      staff: s,
      propertyId: propId,
      onEdit: () => _openRegisterDialog(existing: s),
      canManage: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sState = ref.watch(staffHrProvider);
    final propCtx = ref.watch(hotelPropertyContextProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

    final hkCount = sState.staff.where((s) => s.department.toLowerCase().contains('housekeeping')).length;
    final freeCount = sState.staff.where((s) => s.workStatus.toLowerCase() == 'free').length;
    final pendingLeaves = sState.leaves.where((l) => l.status == 'Pending').length;
    final deptDesigs = _deptFilter == 'All'
        ? staffDesignationsByDept.values.expand((e) => e).toList()
        : (staffDesignationsByDept[_deptFilter] ?? const <String>[]);
    final designations = <String>{'All', ...deptDesigs}.toList();
    if (!designations.contains(_desigFilter)) _desigFilter = 'All';

    final filtered = sState.staff.where((s) {
      if (_deptFilter != 'All' && s.department.toLowerCase() != _deptFilter.toLowerCase()) return false;
      if (_desigFilter != 'All' && s.designation.toLowerCase() != _desigFilter.toLowerCase()) return false;
      if (_genderFilter != 'All' && s.gender.toLowerCase() != _genderFilter.toLowerCase()) return false;
      if (_search.trim().isNotEmpty) {
        final q = _search.trim().toLowerCase();
        return s.fullName.toLowerCase().contains(q) || s.phone.toLowerCase().contains(q) || s.designation.toLowerCase().contains(q) || s.employeeCode.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 14 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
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
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: const Color(0xFF1E3A8A).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.badge_rounded, size: 22, color: Color(0xFF1E3A8A)),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Staff & HR Management', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textPrimary)),
                        Text('Employee profiles, live assignments, shifts, attendance, payroll & logs', style: TextStyle(fontSize: 12.5, color: textSecondary)),
                      ],
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: sState.loading ? null : () => ref.read(staffHrProvider.notifier).loadAll(),
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('Refresh'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _openRegisterDialog(),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                      label: const Text('Register Staff'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 900 ? 4 : 2;
              final w = (c.maxWidth - 12 * (cols - 1)) / cols;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _kpi('Total Staff', '${sState.staff.length}', Icons.badge_rounded, const Color(0xFF1D4ED8), cardBg, borderColor, w),
                  _kpi('Housekeeping', '$hkCount', Icons.cleaning_services_rounded, const Color(0xFF0F766E), cardBg, borderColor, w),
                  _kpi('Free / Available', '$freeCount', Icons.check_circle_outline_rounded, const Color(0xFF16A34A), cardBg, borderColor, w),
                  _kpi('Pending Leaves', '$pendingLeaves', Icons.event_busy_rounded, const Color(0xFFD97706), cardBg, borderColor, w),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['Employees', 'Shifts', 'Attendance & Leave', 'Payroll & Advances', 'Performance & Logs']
                .asMap()
                .entries
                .map((e) {
                  final sel = _tab == e.key;
                  return ChoiceChip(
                    label: Text(e.value),
                    selected: sel,
                    selectedColor: const Color(0xFF1E3A8A).withValues(alpha: 0.16),
                    labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? const Color(0xFF1E3A8A) : textSecondary),
                    backgroundColor: cardBg,
                    side: BorderSide(color: sel ? const Color(0xFF1E3A8A) : borderColor),
                    onSelected: (_) => setState(() => _tab = e.key),
                  );
                })
                .toList(),
          ),
          const SizedBox(height: 16),
          if (_tab == 0) ...[
            LayoutBuilder(
              builder: (context, c) {
                final searchField = TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Search name, code, phone, designation...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    filled: true,
                    fillColor: cardBg,
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                  ),
                );
                final deptDropdown = DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _deptFilter,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: cardBg,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                  ),
                  items: const ['All', 'Housekeeping', 'Front Desk', 'Accounts', 'Inventory', 'Banquet', 'Maintenance']
                      .map((d) => DropdownMenuItem(value: d, child: Text('Dept: $d', overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) { if (v != null) setState(() { _deptFilter = v; _desigFilter = 'All'; }); },
                );
                final roleDropdown = DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _desigFilter,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: cardBg,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                  ),
                  items: designations.map((d) => DropdownMenuItem(value: d, child: Text('Role: $d', overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (v) { if (v != null) setState(() => _desigFilter = v); },
                );
                final genderDropdown = DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _genderFilter,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: cardBg,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                  ),
                  items: const ['All', 'Male', 'Female', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text('Gender: $g', overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (v) { if (v != null) setState(() => _genderFilter = v); },
                );
                if (c.maxWidth >= 820) {
                  return Row(
                    children: [
                      Expanded(flex: 3, child: searchField),
                      const SizedBox(width: 10),
                      Expanded(flex: 1, child: deptDropdown),
                      const SizedBox(width: 10),
                      Expanded(flex: 1, child: roleDropdown),
                      const SizedBox(width: 10),
                      Expanded(flex: 1, child: genderDropdown),
                    ],
                  );
                }
                return Column(
                  children: [
                    searchField,
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: deptDropdown),
                        const SizedBox(width: 8),
                        Expanded(child: roleDropdown),
                        const SizedBox(width: 8),
                        Expanded(child: genderDropdown),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),
            if (sState.loading)
              const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
            else if (filtered.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                child: const Center(child: Text('No staff members match the selected filters.')),
              )
            else
              LayoutBuilder(
                builder: (context, c) {
                  final w = c.maxWidth;
                  final cols = w >= 1080 ? 3 : (w >= 680 ? 2 : 1);
                  final cardW = (w - 14 * (cols - 1)) / cols;
                  return Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: filtered.map((s) => SizedBox(
                          width: cardW,
                          child: EmployeeCard(
                            staff: s,
                            hrState: sState,
                            cardBg: cardBg,
                            borderColor: borderColor,
                            isDark: isDark,
                            onTap: () => _openStaffPanel(s),
                          ),
                        )).toList(),
                  );
                },
              ),
          ] else if (_tab == 1)
            StaffShiftsTab(state: sState, propertyId: propCtx.propertyId, onRefresh: () => ref.read(staffHrProvider.notifier).loadAll(), cardBg: cardBg, borderColor: borderColor)
          else if (_tab == 2)
            StaffAttendanceLeaveTab(state: sState, propertyId: propCtx.propertyId, onRefresh: () => ref.read(staffHrProvider.notifier).loadAll(), cardBg: cardBg, borderColor: borderColor)
          else if (_tab == 3)
            StaffPayrollTab(state: sState, onRefresh: () => ref.read(staffHrProvider.notifier).loadAll(), cardBg: cardBg, borderColor: borderColor)
          else
            StaffPerformanceLogsTab(state: sState, cardBg: cardBg, borderColor: borderColor),
        ],
      ),
    );
  }

  Widget _kpi(String label, String value, IconData icon, Color color, Color cardBg, Color borderColor, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Row(
        children: [
          CircleAvatar(radius: 18, backgroundColor: color.withValues(alpha: 0.14), child: Icon(icon, color: color, size: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
