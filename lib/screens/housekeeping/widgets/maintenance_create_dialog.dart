import 'package:material_ui/material_ui.dart';
import '../../../notifiers/staff_hr_notifier.dart';
import '../../admin/models/staff_hr_models.dart';

/// Dialog for raising a new maintenance ticket with department & role-filtered staff selection.
Future<Map<String, dynamic>?> showMaintenanceCreateDialog({
  required BuildContext context,
  required String propertyId,
  required List<Map<String, dynamic>> rooms,
  required StaffHrState hrState,
}) async {
  final staff = hrState.staff;
  String? selectedRoomId = rooms.isNotEmpty ? (rooms.first['id']?.toString()) : null;
  bool isCommonArea = rooms.isEmpty;
  String category = 'Electrical';
  String priority = 'Medium';
  bool blockRoom = rooms.isNotEmpty && (rooms.first['status']?.toString().toLowerCase() != 'occupied');

  final depts = <String>{'All', ...hrState.propertyDepartments}.toList();
  String deptFilter = depts.contains('Maintenance') ? 'Maintenance' : 'All';
  String roleFilter = 'All';

  List<StaffMember> filteredStaff(String dept, String role) => staff.where((s) {
        if (dept != 'All' && s.department.toLowerCase() != dept.toLowerCase()) return false;
        if (role != 'All' && s.designation.toLowerCase() != role.toLowerCase()) return false;
        return true;
      }).toList();

  final initialFiltered = filteredStaff(deptFilter, roleFilter);
  String? selectedStaffId = initialFiltered.isNotEmpty ? initialFiltered.first.id : null;

  final areaCtrl = TextEditingController(text: 'Floor 1 Corridor');
  final issueCtrl = TextEditingController();
  final costCtrl = TextEditingController(text: '0');

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final roles = <String>{'All', ...hrState.designationsForDepartment(deptFilter)}.toList();
        if (!roles.contains(roleFilter)) roleFilter = 'All';
        final staffOptions = filteredStaff(deptFilter, roleFilter);
        if (selectedStaffId != null && !staffOptions.any((s) => s.id == selectedStaffId)) {
          selectedStaffId = staffOptions.isNotEmpty ? staffOptions.first.id : null;
        }

        return AlertDialog(
          title: const Text('New Maintenance Ticket'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Common Area (not a specific room)', style: TextStyle(fontSize: 13)),
                    value: isCommonArea,
                    onChanged: (v) => setS(() {
                      isCommonArea = v;
                      if (v) blockRoom = false;
                    }),
                  ),
                  if (!isCommonArea && rooms.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: selectedRoomId,
                      decoration: const InputDecoration(labelText: 'Room *', border: OutlineInputBorder(), isDense: true),
                      items: rooms.map((r) => DropdownMenuItem(value: r['id']?.toString(), child: Text('Room ${r['room_number']} (${r['status']})'))).toList(),
                      onChanged: (v) => setS(() {
                        selectedRoomId = v;
                        final st = rooms.where((r) => r['id']?.toString() == v).firstOrNull?['status']?.toString().toLowerCase() ?? '';
                        if (st == 'occupied') blockRoom = false;
                      }),
                    )
                  else
                    TextField(controller: areaCtrl, decoration: const InputDecoration(labelText: 'Area / Location *', border: OutlineInputBorder(), isDense: true)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: category,
                          decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder(), isDense: true),
                          items: const ['Electrical', 'Plumbing', 'HVAC / AC', 'Carpentry', 'General'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                          onChanged: (v) { if (v != null) setS(() => category = v); },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: priority,
                          decoration: const InputDecoration(labelText: 'Priority', border: OutlineInputBorder(), isDense: true),
                          items: const ['Low', 'Medium', 'High', 'Critical'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                          onChanged: (v) { if (v != null) setS(() => priority = v); },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: issueCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Issue Description *', border: OutlineInputBorder(), isDense: true)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: deptFilter,
                          decoration: const InputDecoration(labelText: 'Department', border: OutlineInputBorder(), isDense: true),
                          items: depts.map((d) => DropdownMenuItem(value: d, child: Text(d, overflow: TextOverflow.ellipsis))).toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            setS(() {
                              deptFilter = v;
                              roleFilter = 'All';
                              final next = filteredStaff(deptFilter, roleFilter);
                              selectedStaffId = next.isNotEmpty ? next.first.id : null;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: roleFilter,
                          decoration: const InputDecoration(labelText: 'Role / Designation', border: OutlineInputBorder(), isDense: true),
                          items: roles.map((r) => DropdownMenuItem(value: r, child: Text(r, overflow: TextOverflow.ellipsis))).toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            setS(() {
                              roleFilter = v;
                              final next = filteredStaff(deptFilter, roleFilter);
                              selectedStaffId = next.isNotEmpty ? next.first.id : null;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String?>(
                          isExpanded: true,
                          initialValue: selectedStaffId,
                          decoration: const InputDecoration(labelText: 'Assign Staff', border: OutlineInputBorder(), isDense: true),
                          items: [
                            const DropdownMenuItem<String?>(value: null, child: Text('Unassigned', overflow: TextOverflow.ellipsis)),
                            ...staffOptions.map((s) => DropdownMenuItem<String?>(
                                  value: s.id,
                                  child: Text(
                                    '${s.fullName}${s.designation.isNotEmpty ? ' (${s.designation})' : ''} • ${s.workStatus}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                )),
                          ],
                          onChanged: (v) => setS(() => selectedStaffId = v),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Est. Cost (₹)', border: OutlineInputBorder(), isDense: true))),
                    ],
                  ),
                  if (!isCommonArea)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Block Room (Mark Maintenance / Out-of-Order)', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                      value: blockRoom,
                      onChanged: (v) => setS(() => blockRoom = v),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create Ticket')),
          ],
        );
      },
    ),
  );

  Map<String, dynamic>? payload;
  if (ok == true && issueCtrl.text.trim().isNotEmpty) {
    final rm = !isCommonArea ? rooms.where((r) => r['id']?.toString() == selectedRoomId).firstOrNull : null;
    final assignedMember = selectedStaffId != null ? staff.where((s) => s.id == selectedStaffId).firstOrNull : null;
    payload = {
      'property_id': propertyId,
      if (!isCommonArea && selectedRoomId != null) 'room_id': selectedRoomId,
      if (rm != null) 'room_number': rm['room_number']?.toString(),
      if (isCommonArea) 'area_label': areaCtrl.text.trim(),
      'category': category,
      'issue': issueCtrl.text.trim(),
      'priority': priority,
      'assigned_to': assignedMember?.fullName ?? 'Unassigned',
      if (assignedMember != null) 'assigned_staff_id': assignedMember.id,
      'block_room': !isCommonArea && blockRoom,
      'estimated_cost': double.tryParse(costCtrl.text.trim()) ?? 0,
    };
  }

  areaCtrl.dispose();
  issueCtrl.dispose();
  costCtrl.dispose();
  return payload;
}
