import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/staff_hr_provider.dart';
import '../../admin/widgets/employee_card.dart';
import '../../admin/widgets/staff_detail_panel.dart';
import '../../admin/widgets/staff_registration_dialog.dart';

class HousekeepingStaffDirectoryTab extends ConsumerStatefulWidget {
  final Color cardBg;
  final Color borderColor;
  final bool isDark;

  const HousekeepingStaffDirectoryTab({
    super.key,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
  });

  @override
  ConsumerState<HousekeepingStaffDirectoryTab> createState() => _HousekeepingStaffDirectoryTabState();
}

class _HousekeepingStaffDirectoryTabState extends ConsumerState<HousekeepingStaffDirectoryTab> {
  String _deptFilter = 'Housekeeping';
  String _desigFilter = 'All';
  String _statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final hrState = ref.watch(staffHrProvider);
    final desigs = <String>{'All', ...hrState.staff.map((s) => s.designation).where((d) => d.isNotEmpty)}.toList();
    if (!desigs.contains(_desigFilter)) _desigFilter = 'All';

    final staff = hrState.staff.where((s) {
      if (_deptFilter != 'All' && s.department.toLowerCase() != _deptFilter.toLowerCase()) return false;
      if (_desigFilter != 'All' && s.designation.toLowerCase() != _desigFilter.toLowerCase()) return false;
      if (_statusFilter != 'All' && s.workStatus.toLowerCase() != _statusFilter.toLowerCase()) return false;
      return true;
    }).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: widget.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: widget.borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Staff Directory & Live Status', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              DropdownButton<String>(
                value: _deptFilter,
                items: const ['All', 'Housekeeping', 'Front Desk', 'Maintenance']
                    .map((d) => DropdownMenuItem(value: d, child: Text('Dept: $d')))
                    .toList(),
                onChanged: (v) { if (v != null) setState(() => _deptFilter = v); },
              ),
              DropdownButton<String>(
                value: _desigFilter,
                items: desigs.map((d) => DropdownMenuItem(value: d, child: Text('Role: $d'))).toList(),
                onChanged: (v) { if (v != null) setState(() => _desigFilter = v); },
              ),
              DropdownButton<String>(
                value: _statusFilter,
                items: const ['All', 'Free', 'Assigned', 'Working', 'OnLeave']
                    .map((s) => DropdownMenuItem(value: s, child: Text('Status: $s')))
                    .toList(),
                onChanged: (v) { if (v != null) setState(() => _statusFilter = v); },
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (staff.isEmpty)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No staff members match these filters.')))
          else
            LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                final cols = w >= 1080 ? 3 : (w >= 680 ? 2 : 1);
                final cardW = (w - 14 * (cols - 1)) / cols;
                return Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: staff
                      .map((s) => SizedBox(
                            width: cardW,
                            child: EmployeeCard(
                              staff: s,
                              hrState: hrState,
                              cardBg: widget.cardBg,
                              borderColor: widget.borderColor,
                              isDark: widget.isDark,
                              onTap: () {
                                final propCtx = ref.read(hotelPropertyContextProvider);
                                showStaffDetailPanel(
                                  context: context,
                                  staff: s,
                                  propertyId: propCtx.propertyId,
                                  canManage: true,
                                  onEdit: () => showDialog<bool>(
                                    context: context,
                                    builder: (_) => StaffRegistrationDialog(
                                      propertyId: propCtx.propertyId,
                                      buildings: propCtx.buildings,
                                      existing: s,
                                      onSaved: () => ref.read(staffHrProvider.notifier).loadAll(),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ))
                      .toList(),
                );
              },
            ),
        ],
      ),
    );
  }
}
