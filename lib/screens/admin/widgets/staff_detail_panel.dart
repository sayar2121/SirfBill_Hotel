import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/staff_hr_provider.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../models/staff_hr_models.dart';
import '../services/staff_hr_service.dart';

Future<void> showStaffDetailPanel({
  required BuildContext context,
  required StaffMember staff,
  required String propertyId,
  VoidCallback? onEdit,
  bool canManage = true,
}) {
  return showResponsiveDetailPanel(
    context: context,
    child: _StaffDetailPanelBody(
      staff: staff,
      propertyId: propertyId,
      onEdit: onEdit,
      canManage: canManage,
    ),
  );
}

class _StaffDetailPanelBody extends ConsumerStatefulWidget {
  final StaffMember staff;
  final String propertyId;
  final VoidCallback? onEdit;
  final bool canManage;

  const _StaffDetailPanelBody({
    required this.staff,
    required this.propertyId,
    this.onEdit,
    required this.canManage,
  });

  @override
  ConsumerState<_StaffDetailPanelBody> createState() => _StaffDetailPanelBodyState();
}

class _StaffDetailPanelBodyState extends ConsumerState<_StaffDetailPanelBody> {
  int _tab = 0; // 0: Profile, 1: Shifts, 2: Attendance & Leave, 3: Payroll & Adv, 4: Performance & Logs
  bool _busy = false;
  double _rating = 5.0;
  late final TextEditingController _perfNotesCtrl;

  @override
  void initState() {
    super.initState();
    _rating = widget.staff.rating.clamp(1.0, 5.0);
    _perfNotesCtrl = TextEditingController(text: widget.staff.performanceNotes);
  }

  @override
  void dispose() {
    _perfNotesCtrl.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() fn, {String? msg}) async {
    setState(() => _busy = true);
    try {
      await fn();
      await ref.read(staffHrProvider.notifier).loadAll();
      if (mounted && msg != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(StaffHrService.extractErrorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addShift() async {
    var shiftName = 'Morning';
    final dateCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text('Assign Shift — ${widget.staff.fullName}'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              initialValue: shiftName,
              decoration: const InputDecoration(labelText: 'Shift', border: OutlineInputBorder()),
              items: const ['Morning', 'Evening', 'Night'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) { if (v != null) setS(() => shiftName = v); },
            ),
            const SizedBox(height: 10),
            TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD)', border: OutlineInputBorder())),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Assign')),
          ],
        ),
      ),
    );
    if (ok == true) {
      await _run(() => StaffHrService.createShift({
            'property_id': widget.propertyId,
            'staff_id': widget.staff.id,
            'shift_name': shiftName,
            'shift_date': dateCtrl.text.trim(),
          }), msg: 'Shift scheduled');
    }
    dateCtrl.dispose();
  }

  Future<void> _applyLeave() async {
    var leaveType = 'Casual';
    final startCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
    final endCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text('Apply Leave — ${widget.staff.fullName}'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              initialValue: leaveType,
              decoration: const InputDecoration(labelText: 'Leave Type', border: OutlineInputBorder()),
              items: const ['Casual', 'Sick', 'Earned', 'Unpaid'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) { if (v != null) setS(() => leaveType = v); },
            ),
            const SizedBox(height: 8),
            TextField(controller: startCtrl, decoration: const InputDecoration(labelText: 'Start Date (YYYY-MM-DD)', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: endCtrl, decoration: const InputDecoration(labelText: 'End Date (YYYY-MM-DD)', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'Reason', border: OutlineInputBorder())),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit')),
          ],
        ),
      ),
    );
    if (ok == true) {
      await _run(() => StaffHrService.applyLeave({
            'property_id': widget.propertyId,
            'staff_id': widget.staff.id,
            'leave_type': leaveType,
            'start_date': startCtrl.text.trim(),
            'end_date': endCtrl.text.trim(),
            'reason': reasonCtrl.text.trim(),
          }), msg: 'Leave submitted');
    }
    startCtrl.dispose();
    endCtrl.dispose();
    reasonCtrl.dispose();
  }

  Future<void> _requestAdvance() async {
    final amtCtrl = TextEditingController(text: '2000');
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Salary Advance — ${widget.staff.fullName}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (₹)', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'Reason', border: OutlineInputBorder())),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Request')),
        ],
      ),
    );
    if (ok == true) {
      await _run(() => StaffHrService.createAdvance({
            'property_id': widget.propertyId,
            'staff_id': widget.staff.id,
            'amount': double.tryParse(amtCtrl.text.trim()) ?? 0,
            'reason': reasonCtrl.text.trim(),
          }), msg: 'Advance requested');
    }
    amtCtrl.dispose();
    reasonCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hr = ref.watch(staffHrProvider);
    final s = hr.staff.where((e) => e.id == widget.staff.id).firstOrNull ?? widget.staff;
    final photoUrl = s.fullPhotoUrl;
    final shifts = hr.shifts.where((x) => x.staffId == s.id).toList();
    final attList = hr.attendance.where((x) => x.staffId == s.id).toList();
    final leaves = hr.leaves.where((x) => x.staffId == s.id).toList();
    final payrolls = hr.payroll.where((x) => x.staffId == s.id).toList();
    final advances = hr.advances.where((x) => x.staffId == s.id).toList();
    final perf = hr.performance.where((x) => x.staffId == s.id).firstOrNull;
    final logs = hr.logs.where((x) => x.staffName.toLowerCase().contains(s.fullName.toLowerCase())).toList();
    final today = DateTime.now().toIso8601String().split('T').first;

    return Material(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
              child: Row(
                children: [
                  CircleAvatar(radius: 26, backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null, child: photoUrl.isEmpty ? const Icon(Icons.person_rounded) : null),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.fullName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                      Text('${s.designation} • ${s.department} • ${s.workStatus}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    ]),
                  ),
                  if (widget.canManage && widget.onEdit != null)
                    IconButton(tooltip: 'Edit Profile', onPressed: () { Navigator.pop(context); widget.onEdit!(); }, icon: const Icon(Icons.edit_outlined)),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
                ],
              ),
            ),
            if (_busy) const LinearProgressIndicator(minHeight: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: ['Profile & Role', 'Shifts', 'Attendance & Leave', 'Payroll', 'Performance']
                    .asMap()
                    .entries
                    .map((e) => ChoiceChip(
                          label: Text(e.value, style: TextStyle(fontSize: 11.5, color: _tab == e.key ? Colors.white : null)),
                          selected: _tab == e.key,
                          selectedColor: const Color(0xFF0F172A),
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) => setState(() => _tab = e.key),
                        ))
                    .toList(),
              ),
            ),
            const Divider(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_tab == 0) ...[
                      _kv('Employee Code', s.employeeCode.isNotEmpty ? s.employeeCode : '—'),
                      _kv('Work Status', '${s.workStatus}${(s.currentAssignmentLabel ?? '').isNotEmpty ? ' (${s.currentAssignmentLabel})' : ''}'),
                      _kv('Employment Type', s.employmentType),
                      if ((s.joinedDate ?? '').isNotEmpty) _kv('Joining Date', s.joinedDate!.split('T').first),
                      _kv('Phone', s.phone),
                      if (s.email.isNotEmpty) _kv('Email', s.email),
                      if (s.emergencyContact.isNotEmpty) _kv('Emergency Contact', s.emergencyContact),
                      if (s.idProofNumber.isNotEmpty) _kv('ID Proof', '${s.idProofType} (${s.idProofNumber})'),
                      _kv('Base Salary', '₹${s.baseSalary.toStringAsFixed(0)}'),
                      const SizedBox(height: 10),
                      const Text('Role Permissions', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: s.permissions.isEmpty
                            ? const [Text('Default role permissions')]
                            : s.permissions.map((p) => Chip(label: Text(p.replaceAll('_', ' '), style: const TextStyle(fontSize: 11)))).toList(),
                      ),
                    ] else if (_tab == 1) ...[
                      Row(children: [
                        const Expanded(child: Text('Scheduled Shifts', style: TextStyle(fontWeight: FontWeight.w800))),
                        if (widget.canManage) ElevatedButton.icon(onPressed: _addShift, icon: const Icon(Icons.add_rounded, size: 15), label: const Text('Assign Shift')),
                      ]),
                      const SizedBox(height: 8),
                      if (shifts.isEmpty) const Text('No shifts scheduled.') else ...shifts.map((sh) => ListTile(dense: true, contentPadding: EdgeInsets.zero, title: Text('${sh.shiftName} (${sh.startTime}–${sh.endTime})'), subtitle: Text(sh.shiftDate), trailing: Chip(label: Text(sh.status, style: const TextStyle(fontSize: 11))))),
                    ] else if (_tab == 2) ...[
                      const Text('Mark Today Attendance', style: TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: ['Present', 'HalfDay', 'Late', 'Absent'].map((st) => OutlinedButton(
                              onPressed: widget.canManage ? () => _run(() => StaffHrService.markAttendance({'property_id': widget.propertyId, 'staff_id': s.id, 'date': today, 'status': st}), msg: 'Marked $st') : null,
                              child: Text(st, style: const TextStyle(fontSize: 11.5)),
                            )).toList(),
                      ),
                      const SizedBox(height: 12),
                      ...attList.take(5).map((a) => ListTile(dense: true, contentPadding: EdgeInsets.zero, title: Text(a.date), trailing: Chip(label: Text(a.status, style: const TextStyle(fontSize: 11))))),
                      const Divider(height: 20),
                      Row(children: [
                        const Expanded(child: Text('Leave Requests', style: TextStyle(fontWeight: FontWeight.w800))),
                        if (widget.canManage) OutlinedButton.icon(onPressed: _applyLeave, icon: const Icon(Icons.add_rounded, size: 15), label: const Text('Apply Leave')),
                      ]),
                      if (leaves.isEmpty) const Text('No leave requests.') else ...leaves.map((l) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text('${l.leaveType} (${l.startDate} → ${l.endDate})'),
                            subtitle: Text(l.reason),
                            trailing: l.status == 'Pending' && widget.canManage
                                ? Wrap(spacing: 4, children: [
                                    TextButton(onPressed: () => _run(() => StaffHrService.updateLeaveStatus(l.id, 'Approved')), child: const Text('Approve', style: TextStyle(fontSize: 11))),
                                    TextButton(onPressed: () => _run(() => StaffHrService.updateLeaveStatus(l.id, 'Rejected')), child: const Text('Reject', style: TextStyle(fontSize: 11, color: Color(0xFFDC2626)))),
                                  ])
                                : Chip(label: Text(l.status, style: const TextStyle(fontSize: 11))),
                          )),
                    ] else if (_tab == 3) ...[
                      const Text('Payroll Records', style: TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      if (payrolls.isEmpty) const Text('No payroll rows yet.') else ...payrolls.map((p) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text('${p.month} • Net ₹${p.netPayable.toStringAsFixed(0)}'),
                            subtitle: Text('Base: ₹${p.baseSalary.toStringAsFixed(0)} • Adv Ded: ₹${p.advanceDeducted.toStringAsFixed(0)}'),
                            trailing: p.status != 'Paid' && widget.canManage
                                ? ElevatedButton(onPressed: () => _run(() => StaffHrService.markPayrollPaid(p.id), msg: 'Marked Paid'), child: const Text('Pay', style: TextStyle(fontSize: 11)))
                                : Chip(label: Text(p.status, style: const TextStyle(fontSize: 11))),
                          )),
                      const Divider(height: 20),
                      Row(children: [
                        const Expanded(child: Text('Salary Advances', style: TextStyle(fontWeight: FontWeight.w800))),
                        if (widget.canManage) OutlinedButton.icon(onPressed: _requestAdvance, icon: const Icon(Icons.add_rounded, size: 15), label: const Text('Request Advance')),
                      ]),
                      if (advances.isEmpty) const Text('No salary advances.') else ...advances.map((a) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text('₹${a.amount.toStringAsFixed(0)} • ${a.reason}'),
                            trailing: a.status == 'Pending' && widget.canManage
                                ? TextButton(onPressed: () => _run(() => StaffHrService.updateAdvanceStatus(a.id, 'Approved')), child: const Text('Approve', style: TextStyle(fontSize: 11)))
                                : Chip(label: Text(a.status, style: const TextStyle(fontSize: 11))),
                          )),
                    ] else ...[
                      _kv('Tasks Completed', '${perf?.tasksCompleted ?? 0}'),
                      _kv('Attendance Rate', '${(perf?.inspectionPassRate ?? 100).toStringAsFixed(0)}%'),
                      const Divider(height: 18),
                      const Text('Performance Rating', style: TextStyle(fontWeight: FontWeight.w800)),
                      Row(
                        children: List.generate(5, (i) => IconButton(
                              onPressed: widget.canManage ? () => setState(() => _rating = (i + 1).toDouble()) : null,
                              icon: Icon(i < _rating ? Icons.star_rounded : Icons.star_border_rounded, color: const Color(0xFFF59E0B), size: 28),
                            )),
                      ),
                      TextField(controller: _perfNotesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Supervisor Review / Notes', border: OutlineInputBorder(), isDense: true)),
                      const SizedBox(height: 8),
                      if (widget.canManage)
                        ElevatedButton.icon(
                          onPressed: () => _run(() => StaffHrService.updateStaff(s.id, {'rating': _rating, 'performance_notes': _perfNotesCtrl.text.trim()}), msg: 'Performance rating saved'),
                          icon: const Icon(Icons.save_outlined, size: 16),
                          label: const Text('Save Rating'),
                        ),
                      const Divider(height: 20),
                      const Text('Recent Activity Logs', style: TextStyle(fontWeight: FontWeight.w800)),
                      if (logs.isEmpty) const Text('No activity logs yet.') else ...logs.take(5).map((l) => ListTile(dense: true, contentPadding: EdgeInsets.zero, title: Text(l.action, style: const TextStyle(fontSize: 12)), subtitle: Text('${l.module} • ${l.timestamp}', style: const TextStyle(fontSize: 10.5)))),
                    ],
                  ],
                ),
              ),
            ),
            if (widget.canManage)
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () async {
                        await _run(() => StaffHrService.deleteStaff(s.id), msg: 'Staff removed');
                        if (context.mounted) Navigator.pop(context);
                      },
                      style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: const Text('Remove Staff'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(k, style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B))), Text(v, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700))],
        ),
      );
}
