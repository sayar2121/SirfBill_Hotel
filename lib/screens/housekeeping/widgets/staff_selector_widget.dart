import 'package:material_ui/material_ui.dart';
import '../../admin/models/staff_hr_models.dart';

/// Reusable searchable, filterable staff selector with dropdown + detailed staff cards showing live work status.
class StaffSelectorWidget extends StatefulWidget {
  final List<StaffMember> staffList;
  final List<String> departments;
  final String initialDepartment;
  final String? selectedStaffId;
  final ValueChanged<StaffMember?> onSelectStaff;
  final double listHeight;
  final bool allowUnassigned;

  const StaffSelectorWidget({
    super.key,
    required this.staffList,
    this.departments = const [],
    this.initialDepartment = 'All',
    this.selectedStaffId,
    required this.onSelectStaff,
    this.listHeight = 190,
    this.allowUnassigned = false,
  });

  @override
  State<StaffSelectorWidget> createState() => _StaffSelectorWidgetState();
}

class _StaffSelectorWidgetState extends State<StaffSelectorWidget> {
  late String _deptFilter;
  String _desigFilter = 'All';
  String _statusFilter = 'All';
  String _search = '';

  @override
  void initState() {
    super.initState();
    _deptFilter = widget.initialDepartment;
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
    final depts = <String>{
      'All',
      ...widget.departments,
      ...widget.staffList.map((s) => s.department).where((d) => d.isNotEmpty),
    }.toList();
    if (!depts.contains(_deptFilter)) _deptFilter = 'All';

    final desigs = <String>{
      'All',
      ...widget.staffList
          .where((s) => _deptFilter == 'All' || s.department.toLowerCase() == _deptFilter.toLowerCase())
          .map((s) => s.designation)
          .where((d) => d.isNotEmpty),
    }.toList();
    if (!desigs.contains(_desigFilter)) _desigFilter = 'All';

    final filtered = widget.staffList.where((s) {
      if (_deptFilter != 'All' && s.department.toLowerCase() != _deptFilter.toLowerCase()) return false;
      if (_desigFilter != 'All' && s.designation.toLowerCase() != _desigFilter.toLowerCase()) return false;
      if (_statusFilter != 'All' && s.workStatus.toLowerCase() != _statusFilter.toLowerCase()) return false;
      if (_search.trim().isNotEmpty) {
        final q = _search.trim().toLowerCase();
        return s.fullName.toLowerCase().contains(q) ||
            s.employeeCode.toLowerCase().contains(q) ||
            s.phone.toLowerCase().contains(q) ||
            s.designation.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final validDropdownId = widget.selectedStaffId != null && filtered.any((s) => s.id == widget.selectedStaffId)
        ? widget.selectedStaffId
        : (widget.allowUnassigned ? null : (filtered.isNotEmpty ? filtered.first.id : null));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          onChanged: (v) => setState(() => _search = v),
          decoration: const InputDecoration(
            hintText: 'Search staff by name, code, phone, or role...',
            prefixIcon: Icon(Icons.search_rounded, size: 18),
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _deptFilter,
                decoration: const InputDecoration(labelText: 'Department', border: OutlineInputBorder(), isDense: true),
                items: depts.map((d) => DropdownMenuItem(value: d, child: Text(d, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (v) {
                  if (v != null) setState(() { _deptFilter = v; _desigFilter = 'All'; });
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _desigFilter,
                decoration: const InputDecoration(labelText: 'Role / Designation', border: OutlineInputBorder(), isDense: true),
                items: desigs.map((d) => DropdownMenuItem(value: d, child: Text(d, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _desigFilter = v);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _statusFilter,
                decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder(), isDense: true),
                items: const ['All', 'Free', 'Assigned', 'Working', 'OnLeave', 'OffDuty']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _statusFilter = v);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String?>(
          isExpanded: true,
          initialValue: validDropdownId,
          decoration: const InputDecoration(labelText: 'Select Staff', border: OutlineInputBorder(), isDense: true),
          items: [
            if (widget.allowUnassigned) const DropdownMenuItem<String?>(value: null, child: Text('Unassigned', overflow: TextOverflow.ellipsis)),
            ...filtered.map((s) => DropdownMenuItem<String?>(
                  value: s.id,
                  child: Text(
                    '${s.fullName}${s.designation.isNotEmpty ? ' (${s.designation})' : ''} • ${s.workStatus}',
                    overflow: TextOverflow.ellipsis,
                  ),
                )),
          ],
          onChanged: (id) {
            final match = id == null ? null : filtered.where((s) => s.id == id).firstOrNull;
            widget.onSelectStaff(match);
          },
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: widget.listHeight,
          child: filtered.isEmpty
              ? const Center(child: Text('No staff match the current search/filters.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))))
              : ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (_, i) {
                    final s = filtered[i];
                    final sel = validDropdownId == s.id;
                    final stColor = _statusColor(s.workStatus);
                    final photo = s.fullPhotoUrl;
                    return InkWell(
                      onTap: () => widget.onSelectStaff(s),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: sel ? const Color(0xFF1D4ED8).withValues(alpha: 0.08) : null,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: sel ? const Color(0xFF1D4ED8) : const Color(0xFFE2E8F0), width: sel ? 1.6 : 1),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 17,
                              backgroundImage: photo.isNotEmpty ? NetworkImage(photo) : null,
                              child: photo.isEmpty ? Text(s.fullName.isNotEmpty ? s.fullName[0].toUpperCase() : 'S') : null,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${s.fullName}${s.employeeCode.isNotEmpty ? ' (${s.employeeCode})' : ''}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                                  Text(
                                    '${s.designation.isNotEmpty ? s.designation : 'Staff'} • ${s.department} • ${s.gender}${(s.currentAssignmentLabel ?? '').isNotEmpty ? ' • ${s.currentAssignmentLabel}' : ''}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: stColor.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)),
                              child: Text(s.workStatus, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: stColor)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
