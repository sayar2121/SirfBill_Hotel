import 'package:material_ui/material_ui.dart';
import '../../../notifiers/staff_hr_notifier.dart';
import '../../banquet/models/banquet_models.dart';
import 'staff_selector_widget.dart';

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
  final initialDept = depts.contains('Maintenance') ? 'Maintenance' : 'All';
  String? selectedStaffId = staff
      .where((s) => initialDept == 'All' || s.department.toLowerCase() == initialDept.toLowerCase())
      .firstOrNull
      ?.id;

  final areaCtrl = TextEditingController(text: 'Floor 1 Corridor');
  final issueCtrl = TextEditingController();
  final costCtrl = TextEditingController(text: '0');

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        return AlertDialog(
          title: const Text('New Maintenance Ticket'),
          content: SizedBox(
            width: 580,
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
                  TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Est. Cost (₹)', border: OutlineInputBorder(), isDense: true)),
                  const Divider(height: 18),
                  const Text('Assign Staff', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  StaffSelectorWidget(
                    staffList: staff,
                    departments: hrState.propertyDepartments,
                    initialDepartment: initialDept,
                    selectedStaffId: selectedStaffId,
                    allowUnassigned: true,
                    listHeight: 165,
                    onSelectStaff: (s) => setS(() => selectedStaffId = s?.id),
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
