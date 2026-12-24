import 'package:material_ui/material_ui.dart';
import '../../admin/models/staff_hr_models.dart';
import '../models/housekeeping_models.dart';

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
  late String _deptFilter;
  String _desigFilter = 'All';
  String _statusFilter = 'All';
  String _search = '';
  String? _selectedStaffId;
  final _notesCtrl = TextEditingController();
  final _customStaffCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _deptFilter = widget.initialDepartmentFilter;
    _cleaningType = _cleaningTypes.contains(widget.initialCleaningType) ? widget.initialCleaningType : _cleaningTypes.first;
    _customStaffCtrl.text = widget.initialStaffName ?? '';
    if (widget.room?.isReserved == true) _priority = 'High';
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _customStaffCtrl.dispose();
    super.dispose();
  }

  Color _statusColor(String s) => switch (s.toLowerCase()) {
        'free' || 'available' => const Color(0xFF16A34A),
        'assigned' => const Color(0xFF2563EB),
        'working' || 'busy' => const Color(0xFFD97706),
        'onleave' => const Color(0xFF7C3AED),
        _ => const Color(0xFF64748B),
      };

  @override
  Widget build(BuildContext context) {
    final desigs = <String>{'All', ...widget.staffList.map((s) => s.designation).where((d) => d.isNotEmpty)}.toList();
    if (!desigs.contains(_desigFilter)) _desigFilter = 'All';

    final filtered = widget.staffList.where((s) {
      if (_deptFilter != 'All' && s.department.toLowerCase() != _deptFilter.toLowerCase()) return false;
      if (_desigFilter != 'All' && s.designation.toLowerCase() != _desigFilter.toLowerCase()) return false;
      if (_statusFilter != 'All' && s.workStatus.toLowerCase() != _statusFilter.toLowerCase()) return false;
      if (_search.trim().isNotEmpty) {
        final q = _search.trim().toLowerCase();
        return s.fullName.toLowerCase().contains(q) || s.employeeCode.toLowerCase().contains(q) || s.phone.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 720),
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
              TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: const InputDecoration(hintText: 'Search staff by name, code or phone...', prefixIcon: Icon(Icons.search_rounded, size: 18), border: OutlineInputBorder(), isDense: true),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _deptFilter,
                      decoration: const InputDecoration(labelText: 'Department', border: OutlineInputBorder(), isDense: true),
                      items: const ['All', 'Housekeeping', 'Front Desk', 'Maintenance'].map((d) => DropdownMenuItem(value: d, child: Text(d, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _deptFilter = v); },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _desigFilter,
                      decoration: const InputDecoration(labelText: 'Designation', border: OutlineInputBorder(), isDense: true),
                      items: desigs.map((d) => DropdownMenuItem(value: d, child: Text(d, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _desigFilter = v); },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _statusFilter,
                      decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder(), isDense: true),
                      items: const ['All', 'Free', 'Assigned', 'Working', 'OnLeave'].map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _statusFilter = v); },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: filtered.isEmpty
                    ? TextField(
                        controller: _customStaffCtrl,
                        decoration: const InputDecoration(labelText: 'No matching staff — Enter staff name manually', border: OutlineInputBorder(), isDense: true),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 6),
                        itemBuilder: (_, i) {
                          final s = filtered[i];
                          final sel = _selectedStaffId == s.id || (_selectedStaffId == null && i == 0);
                          final stColor = _statusColor(s.workStatus);
                          final photo = s.fullPhotoUrl;
                          return InkWell(
                            onTap: () => setState(() {
                              _selectedStaffId = s.id;
                              _customStaffCtrl.text = s.fullName;
                            }),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: sel ? const Color(0xFF1D4ED8).withValues(alpha: 0.08) : null,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: sel ? const Color(0xFF1D4ED8) : const Color(0xFFE2E8F0), width: sel ? 1.6 : 1),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(radius: 18, backgroundImage: photo.isNotEmpty ? NetworkImage(photo) : null, child: photo.isEmpty ? Text(s.fullName.isNotEmpty ? s.fullName[0].toUpperCase() : 'S') : null),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${s.fullName}${s.employeeCode.isNotEmpty ? ' (${s.employeeCode})' : ''}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                        Text('${s.designation} • ${s.department} • ${s.gender}${(s.currentAssignmentLabel ?? '').isNotEmpty ? ' • Currently: ${s.currentAssignmentLabel}' : ''}',
                                            maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(color: stColor.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)),
                                    child: Text(s.workStatus, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: stColor)),
                                  ),
                                  if (sel) ...[
                                    const SizedBox(width: 6),
                                    const Icon(Icons.check_circle_rounded, color: Color(0xFF1D4ED8), size: 18),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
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
                      final picked = filtered.where((s) => s.id == _selectedStaffId).firstOrNull ?? (filtered.isNotEmpty ? filtered.first : null);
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
                    label: const Text('Assign Room'),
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
