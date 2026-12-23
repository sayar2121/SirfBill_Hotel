import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/staff_hr_provider.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../models/staff_hr_models.dart';
import '../services/staff_hr_service.dart';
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
    showResponsiveDetailPanel(
      context: context,
      child: Builder(builder: (ctx) => Material(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(s.fullName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                    IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close_rounded)),
                  ],
                ),
                Text('${s.designation} • ${s.department}', style: const TextStyle(color: Color(0xFF64748B))),
                const Divider(height: 22),
                Text('Employee Code: ${s.employeeCode.isNotEmpty ? s.employeeCode : '—'}'),
                Text('Phone: ${s.phone}'),
                if (s.email.isNotEmpty) Text('Email: ${s.email}'),
                Text('Base Salary: ₹${s.baseSalary.toStringAsFixed(0)}'),
                Text('Status: ${s.isActive ? "Active" : "Inactive"}'),
                const SizedBox(height: 12),
                const Text('Permissions', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: s.permissions.isEmpty
                      ? const [Text('Default role permissions')]
                      : s.permissions.map((p) => Chip(label: Text(p.replaceAll('_', ' '), style: const TextStyle(fontSize: 11)))).toList(),
                ),
                const Spacer(),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () { Navigator.pop(ctx); _openRegisterDialog(existing: s); },
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit Profile'),
                    ),
                    const SizedBox(width: 10),
                    TextButton.icon(
                      onPressed: () async {
                        await StaffHrService.deleteStaff(s.id);
                        if (ctx.mounted) Navigator.pop(ctx);
                        ref.read(staffHrProvider.notifier).loadAll();
                      },
                      style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: const Text('Remove'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      )),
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
    final today = DateTime.now().toIso8601String().split('T').first;
    final presentToday = sState.attendance.where((a) => a.date == today && a.status.toLowerCase() == 'present').length;
    final pendingLeaves = sState.leaves.where((l) => l.status == 'Pending').length;

    final filtered = sState.staff.where((s) {
      if (_deptFilter != 'All' && s.department.toLowerCase() != _deptFilter.toLowerCase()) return false;
      if (_search.trim().isNotEmpty) {
        final q = _search.trim().toLowerCase();
        return s.fullName.toLowerCase().contains(q) || s.phone.toLowerCase().contains(q) || s.designation.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Staff & HR Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  Text('Employee profiles, shifts, attendance, leaves, payroll, advances & logs', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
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
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _kpi('Total Staff', '${sState.staff.length}', Icons.badge_rounded, const Color(0xFF1D4ED8), cardBg, borderColor),
              _kpi('Housekeeping', '$hkCount', Icons.cleaning_services_rounded, const Color(0xFF0F766E), cardBg, borderColor),
              _kpi('Present Today', '$presentToday', Icons.how_to_reg_rounded, const Color(0xFF16A34A), cardBg, borderColor),
              _kpi('Pending Leaves', '$pendingLeaves', Icons.event_busy_rounded, const Color(0xFFD97706), cardBg, borderColor),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['Employees', 'Shifts', 'Attendance & Leave', 'Payroll & Advances', 'Performance & Logs']
                .asMap()
                .entries
                .map((e) => ChoiceChip(
                      label: Text(e.value, style: TextStyle(fontSize: 12, color: _tab == e.key ? Colors.white : null)),
                      selected: _tab == e.key,
                      selectedColor: const Color(0xFF0F172A),
                      onSelected: (_) => setState(() => _tab = e.key),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          if (_tab == 0) ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: InputDecoration(
                      hintText: 'Search staff by name, phone, designation...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 18),
                      filled: true,
                      fillColor: cardBg,
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: _deptFilter,
                  items: const ['All', 'Housekeeping', 'Front Desk', 'Accounts', 'Inventory', 'Banquet', 'Maintenance']
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) { if (v != null) setState(() => _deptFilter = v); },
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (sState.loading)
              const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
            else if (filtered.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                child: const Center(child: Text('No staff members registered yet. Click "Register Staff" to add employees.')),
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: filtered.map((s) {
                  return InkWell(
                    onTap: () => _openStaffPanel(s),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 270,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(s.fullName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
                              Chip(
                                label: Text(s.department, style: const TextStyle(fontSize: 10.5)),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          Text('${s.designation} • ${s.phone}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                          const SizedBox(height: 6),
                          Text('Salary: ₹${s.baseSalary.toStringAsFixed(0)}/mo', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8))),
                        ],
                      ),
                    ),
                  );
                }).toList(),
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

  Widget _kpi(String label, String value, IconData icon, Color color, Color cardBg, Color borderColor) {
    return Container(
      width: 210,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Row(
        children: [
          CircleAvatar(radius: 18, backgroundColor: color.withValues(alpha: 0.14), child: Icon(icon, color: color, size: 18)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            ],
          ),
        ],
      ),
    );
  }
}
