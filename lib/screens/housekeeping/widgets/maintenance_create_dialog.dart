import 'package:material_ui/material_ui.dart';
import '../../../notifiers/staff_hr_notifier.dart';
import '../../admin/models/staff_hr_models.dart';
import '../../banquet/models/banquet_models.dart';

class MaintenanceCreateResult {
  final Map<String, dynamic> payload;
  final String? blockHallId;
  final String? assignedStaffId;
  final String assignmentType;
  final String assignmentLabel;

  const MaintenanceCreateResult({
    required this.payload,
    this.blockHallId,
    this.assignedStaffId,
    required this.assignmentType,
    required this.assignmentLabel,
  });
}

/// Dialog for raising a maintenance ticket for a Room, Hall/Banquet, or Common Area with Dept & Role-filtered staff.
Future<MaintenanceCreateResult?> showMaintenanceCreateDialog({
  required BuildContext context,
  required String propertyId,
  required List<Map<String, dynamic>> rooms,
  required List<BanquetHall> halls,
  required StaffHrState hrState,
}) async {
  final staff = hrState.staff;
  String targetType = rooms.isNotEmpty ? 'Room' : (halls.isNotEmpty ? 'Hall / Banquet' : 'Common Area');
  String? selectedRoomId = rooms.isNotEmpty ? (rooms.first['id']?.toString()) : null;
  String? selectedHallId = halls.isNotEmpty ? halls.first.id : null;
  String category = 'Electrical';
  String priority = 'Medium';
  bool blockTarget = rooms.isNotEmpty && (rooms.first['status']?.toString().toLowerCase() != 'occupied');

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
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: ['Room', 'Hall / Banquet', 'Common Area'].map((t) {
                      final disabled = (t == 'Room' && rooms.isEmpty) || (t == 'Hall / Banquet' && halls.isEmpty);
                      final sel = targetType == t;
                      return ChoiceChip(
                        label: Text(t, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? Colors.white : null)),
                        selected: sel,
                        selectedColor: const Color(0xFF1D4ED8),
                        onSelected: disabled
                            ? null
                            : (_) => setS(() {
                                  targetType = t;
                                  if (t == 'Common Area') blockTarget = false;
                                }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  if (targetType == 'Room' && rooms.isNotEmpty)
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: selectedRoomId,
                      decoration: const InputDecoration(labelText: 'Room *', border: OutlineInputBorder(), isDense: true),
                      items: rooms
                          .map((r) => DropdownMenuItem(value: r['id']?.toString(), child: Text('Room ${r['room_number']} (${r['status']})', overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) => setS(() {
                        selectedRoomId = v;
                        final st = rooms.where((r) => r['id']?.toString() == v).firstOrNull?['status']?.toString().toLowerCase() ?? '';
                        if (st == 'occupied') blockTarget = false;
                      }),
                    )
                  else if (targetType == 'Hall / Banquet' && halls.isNotEmpty)
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: selectedHallId,
                      decoration: const InputDecoration(labelText: 'Hall / Banquet *', border: OutlineInputBorder(), isDense: true),
                      items: halls
                          .map((h) => DropdownMenuItem(value: h.id, child: Text('${h.name} (${h.hallType}) • ${h.status}', overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) => setS(() => selectedHallId = v),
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
                  if (targetType != 'Common Area')
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        targetType == 'Room' ? 'Block Room (Mark Maintenance / Out-of-Order)' : 'Block Hall (Mark Maintenance)',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                      value: blockTarget,
                      onChanged: (v) => setS(() => blockTarget = v),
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

  MaintenanceCreateResult? result;
  if (ok == true && issueCtrl.text.trim().isNotEmpty) {
    final rm = targetType == 'Room' ? rooms.where((r) => r['id']?.toString() == selectedRoomId).firstOrNull : null;
    final hall = targetType == 'Hall / Banquet' ? halls.where((h) => h.id == selectedHallId).firstOrNull : null;
    final assignedMember = selectedStaffId != null ? staff.where((s) => s.id == selectedStaffId).firstOrNull : null;

    final String assignType = targetType == 'Room' ? 'Room' : (targetType == 'Hall / Banquet' ? 'Hall' : 'CommonArea');
    final String assignLabel = targetType == 'Room'
        ? 'Maintenance: Room ${rm?['room_number'] ?? ''}'
        : (targetType == 'Hall / Banquet' ? 'Maintenance: ${hall?.name ?? 'Hall'}' : 'Maintenance: ${areaCtrl.text.trim()}');

    result = MaintenanceCreateResult(
      payload: {
        'property_id': propertyId,
        if (targetType == 'Room' && selectedRoomId != null) 'room_id': selectedRoomId,
        if (rm != null) 'room_number': rm['room_number']?.toString(),
        if (targetType == 'Hall / Banquet' && hall != null) 'area_label': '${hall.name} (${hall.hallType})',
        if (targetType == 'Common Area') 'area_label': areaCtrl.text.trim(),
        'category': category,
        'issue': issueCtrl.text.trim(),
        'priority': priority,
        'assigned_to': assignedMember?.fullName ?? 'Unassigned',
        if (assignedMember != null) 'assigned_staff_id': assignedMember.id,
        'block_room': targetType == 'Room' && blockTarget,
        'estimated_cost': double.tryParse(costCtrl.text.trim()) ?? 0,
      },
      blockHallId: (targetType == 'Hall / Banquet' && blockTarget) ? hall?.id : null,
      assignedStaffId: assignedMember?.id,
      assignmentType: assignType,
      assignmentLabel: assignLabel,
    );
  }

  areaCtrl.dispose();
  issueCtrl.dispose();
  costCtrl.dispose();
  return result;
}
