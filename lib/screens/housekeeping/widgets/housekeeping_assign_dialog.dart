import 'package:material_ui/material_ui.dart';
import '../../admin/models/staff_hr_models.dart';
import '../models/housekeeping_models.dart';
import 'staff_selector_widget.dart';

class HousekeepingAssignResult {
  final String cleaningType;
  final String staffName;
  final String? staffId;
  final String priority;
  final String notes;

  const HousekeepingAssignResult({
    required this.cleaningType,
    required this.staffName,
    this.staffId,
    this.priority = 'Normal',
    this.notes = '',
  });
}

class HousekeepingAssignDialog extends StatefulWidget {
  final HousekeepingRoomRow? room;
  final String? titleOverride;
  final String? subtitleOverride;
  final List<String>? cleaningTypesOverride;
  final String initialDepartmentFilter;
  final List<StaffMember> staffList;
  final String initialCleaningType;
  final String? initialStaffName;

  const HousekeepingAssignDialog({
    super.key,
    this.room,
    this.titleOverride,
    this.subtitleOverride,
    this.cleaningTypesOverride,
    this.initialDepartmentFilter = 'Housekeeping',
    required this.staffList,
    this.initialCleaningType = 'Checkout Cleaning',
    this.initialStaffName,
  });

  @override
  State<HousekeepingAssignDialog> createState() => _HousekeepingAssignDialogState();
}

class _HousekeepingAssignDialogState extends State<HousekeepingAssignDialog> {
  static const _defaultCleaningTypes = ['Checkout Cleaning', 'Stayover Cleaning', 'Deep Cleaning'];
  static const _priorities = ['Normal', 'High', 'Urgent'];

  List<String> get _cleaningTypes => widget.cleaningTypesOverride ?? _defaultCleaningTypes;
  late String _cleaningType;
  String _priority = 'Normal';
  String? _selectedStaffId;
  final _notesCtrl = TextEditingController();
  final _customStaffCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cleaningType = _cleaningTypes.contains(widget.initialCleaningType) ? widget.initialCleaningType : _cleaningTypes.first;
    _customStaffCtrl.text = widget.initialStaffName ?? '';
    _selectedStaffId = widget.staffList
        .where((s) => widget.initialDepartmentFilter == 'All' || s.department.toLowerCase() == widget.initialDepartmentFilter.toLowerCase())
        .firstOrNull
        ?.id;
    if (widget.room?.isReserved == true) _priority = 'High';
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _customStaffCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 660, maxHeight: 740),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.cleaning_services_rounded, size: 20, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.titleOverride ?? 'Schedule & Assign — Room ${widget.room?.roomNumber ?? ''}', style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
                        Text(widget.subtitleOverride ?? '${widget.room?.categoryName ?? ''} • Status: ${widget.room?.status ?? ''}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
                ],
              ),
              if (widget.room?.isReserved == true)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFFF3E8FF), borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    'Priority Room: Reserved for Check-In${widget.room?.nextReservationDate != null ? ' on ${widget.room!.nextReservationDate}' : ''}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF7C3AED)),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _cleaningType,
                      decoration: const InputDecoration(labelText: 'Cleaning Type', border: OutlineInputBorder(), isDense: true),
                      items: _cleaningTypes.map((t) => DropdownMenuItem(value: t, child: Text(t, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _cleaningType = v); },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _priority,
                      decoration: const InputDecoration(labelText: 'Priority', border: OutlineInputBorder(), isDense: true),
                      items: _priorities.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _priority = v); },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _notesCtrl,
                decoration: const InputDecoration(labelText: 'Supervisor Instructions / Notes (optional)', hintText: 'e.g. Deep sanitize bathroom, restock minibar', border: OutlineInputBorder(), isDense: true),
              ),
              const Divider(height: 20),
              const Text('Filter & Select Staff Member', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  child: StaffSelectorWidget(
                    staffList: widget.staffList,
                    initialDepartment: widget.initialDepartmentFilter,
                    selectedStaffId: _selectedStaffId,
                    listHeight: 220,
                    onSelectStaff: (s) => setState(() {
                      _selectedStaffId = s?.id;
                      if (s != null) _customStaffCtrl.text = s.fullName;
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      final picked = widget.staffList.where((s) => s.id == _selectedStaffId).firstOrNull;
                      final name = picked?.fullName ?? (_customStaffCtrl.text.trim().isEmpty ? 'Housekeeping Staff' : _customStaffCtrl.text.trim());
                      Navigator.pop(
                        context,
                        HousekeepingAssignResult(
                          cleaningType: _cleaningType,
                          staffName: name,
                          staffId: picked?.id,
                          priority: _priority,
                          notes: _notesCtrl.text.trim(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
                    icon: const Icon(Icons.assignment_turned_in_outlined, size: 16),
                    label: Text(widget.titleOverride != null && widget.titleOverride!.toLowerCase().contains('inspector') ? 'Send to Inspection' : 'Assign'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
