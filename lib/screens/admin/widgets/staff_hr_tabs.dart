import 'package:material_ui/material_ui.dart';
import '../../../notifiers/staff_hr_notifier.dart';
import '../services/staff_hr_service.dart';

class StaffShiftsTab extends StatelessWidget {
  final StaffHrState state;
  final String propertyId;
  final VoidCallback onRefresh;
  final Color cardBg;
  final Color borderColor;

  const StaffShiftsTab({
    super.key,
    required this.state,
    required this.propertyId,
    required this.onRefresh,
    required this.cardBg,
    required this.borderColor,
  });

  Future<void> _addShift(BuildContext context) async {
    if (state.staff.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Register a staff member first.')));
      return;
    }
    var staffId = state.staff.first.id;
    var shiftName = 'Morning';
    final dateCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Schedule Staff Shift'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: staffId,
                decoration: const InputDecoration(labelText: 'Staff Member', border: OutlineInputBorder()),
                items: state.staff.map((s) => DropdownMenuItem(value: s.id, child: Text('${s.fullName} (${s.department})'))).toList(),
                onChanged: (v) { if (v != null) setS(() => staffId = v); },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: shiftName,
                decoration: const InputDecoration(labelText: 'Shift', border: OutlineInputBorder()),
                items: const ['Morning', 'Evening', 'Night'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) { if (v != null) setS(() => shiftName = v); },
              ),
              const SizedBox(height: 10),
              TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD)', border: OutlineInputBorder())),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Schedule')),
          ],
        ),
      ),
    );
    if (ok == true) {
      try {
        await StaffHrService.createShift({
          'property_id': propertyId,
          'staff_id': staffId,
          'shift_name': shiftName,
          'shift_date': dateCtrl.text.trim(),
        });
        onRefresh();
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(StaffHrService.extractErrorMessage(e))));
        }
      }
    }
    dateCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: Text('Shift Scheduling', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800))),
              ElevatedButton.icon(
                onPressed: () => _addShift(context),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Schedule Shift'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (state.shifts.isEmpty)
            const Padding(padding: EdgeInsets.all(20), child: Center(child: Text('No shifts scheduled yet.')))
          else
            ...state.shifts.map((sh) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.schedule_rounded, color: Color(0xFF1D4ED8)),
                  title: Text('${sh.staffName} • ${sh.shiftName} (${sh.startTime}–${sh.endTime})', style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${sh.department} • ${sh.shiftDate}'),
                  trailing: Chip(label: Text(sh.status, style: const TextStyle(fontSize: 11))),
                )),
        ],
      ),
    );
  }
}

class StaffAttendanceLeaveTab extends StatelessWidget {
  final StaffHrState state;
  final String propertyId;
  final VoidCallback onRefresh;
  final Color cardBg;
  final Color borderColor;

  const StaffAttendanceLeaveTab({
    super.key,
    required this.state,
    required this.propertyId,
    required this.onRefresh,
    required this.cardBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Daily Attendance', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (state.staff.isEmpty)
                const Text('No staff registered yet.')
              else
                ...state.staff.map((s) {
                  final today = DateTime.now().toIso8601String().split('T').first;
                  final att = state.attendance.where((a) => a.staffId == s.id && a.date == today).firstOrNull;
                  return ListTile(
                    dense: true,
                    title: Text('${s.fullName} (${s.department})', style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(att != null ? 'Today: ${att.status}' : 'Not marked today'),
                    trailing: Wrap(
                      spacing: 6,
                      children: ['Present', 'HalfDay', 'Late', 'Absent'].map((st) {
                        return OutlinedButton(
                          onPressed: () async {
                            try {
                              await StaffHrService.markAttendance({'property_id': propertyId, 'staff_id': s.id, 'date': today, 'status': st});
                              onRefresh();
                            } catch (e) {
                              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(StaffHrService.extractErrorMessage(e))));
                            }
                          },
                          child: Text(st, style: const TextStyle(fontSize: 11)),
                        );
                      }).toList(),
                    ),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Leave Management', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (state.leaves.isEmpty)
                const Text('No leave requests.')
              else
                ...state.leaves.map((l) => ListTile(
                      dense: true,
                      title: Text('${l.staffName} • ${l.leaveType}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${l.startDate} → ${l.endDate} • ${l.reason}'),
                      trailing: l.status == 'Pending'
                          ? Wrap(
                              spacing: 6,
                              children: [
                                ElevatedButton(
                                  onPressed: () async { await StaffHrService.updateLeaveStatus(l.id, 'Approved'); onRefresh(); },
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                                  child: const Text('Approve', style: TextStyle(fontSize: 11)),
                                ),
                                OutlinedButton(
                                  onPressed: () async { await StaffHrService.updateLeaveStatus(l.id, 'Rejected'); onRefresh(); },
                                  child: const Text('Reject', style: TextStyle(fontSize: 11)),
                                ),
                              ],
                            )
                          : Chip(label: Text(l.status, style: const TextStyle(fontSize: 11))),
                    )),
            ],
          ),
        ),
      ],
    );
  }
}

class StaffPayrollTab extends StatelessWidget {
  final StaffHrState state;
  final VoidCallback onRefresh;
  final Color cardBg;
  final Color borderColor;

  const StaffPayrollTab({
    super.key,
    required this.state,
    required this.onRefresh,
    required this.cardBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Payroll', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (state.payroll.isEmpty)
                const Text('No payroll records generated yet.')
              else
                ...state.payroll.map((p) => ListTile(
                      dense: true,
                      title: Text('${p.staffName} • ${p.month}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('Base: ₹${p.baseSalary.toStringAsFixed(0)} • Advance Deducted: ₹${p.advanceDeducted.toStringAsFixed(0)} • Net: ₹${p.netPayable.toStringAsFixed(0)}'),
                      trailing: p.status != 'Paid'
                          ? ElevatedButton(onPressed: () async { await StaffHrService.markPayrollPaid(p.id); onRefresh(); }, child: const Text('Mark Paid'))
                          : const Chip(label: Text('Paid', style: TextStyle(fontSize: 11, color: Color(0xFF16A34A)))),
                    )),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Salary Advances', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (state.advances.isEmpty)
                const Text('No salary advance requests.')
              else
                ...state.advances.map((a) => ListTile(
                      dense: true,
                      title: Text('${a.staffName} • ₹${a.amount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(a.reason),
                      trailing: a.status == 'Pending'
                          ? ElevatedButton(onPressed: () async { await StaffHrService.updateAdvanceStatus(a.id, 'Approved'); onRefresh(); }, child: const Text('Approve'))
                          : Chip(label: Text(a.status, style: const TextStyle(fontSize: 11))),
                    )),
            ],
          ),
        ),
      ],
    );
  }
}

class StaffPerformanceLogsTab extends StatelessWidget {
  final StaffHrState state;
  final Color cardBg;
  final Color borderColor;

  const StaffPerformanceLogsTab({
    super.key,
    required this.state,
    required this.cardBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Staff Performance', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (state.performance.isEmpty)
                const Text('No performance metrics yet.')
              else
                ...state.performance.map((p) => ListTile(
                      dense: true,
                      title: Text('${p.staffName} (${p.department})', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('Tasks Completed: ${p.tasksCompleted} • Attendance Rate: ${p.inspectionPassRate.toStringAsFixed(0)}%'),
                      trailing: Chip(label: Text('★ ${p.rating.toStringAsFixed(1)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                    )),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Employee Activity Logs', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (state.logs.isEmpty)
                const Text('No activity logs recorded yet.')
              else
                ...state.logs.map((l) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.history_rounded, size: 18),
                      title: Text('${l.staffName}: ${l.action}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                      subtitle: Text('${l.module} • ${l.timestamp}', style: const TextStyle(fontSize: 11)),
                    )),
            ],
          ),
        ),
      ],
    );
  }
}
