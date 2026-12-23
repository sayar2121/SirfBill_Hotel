import 'package:material_ui/material_ui.dart';
import '../../../notifiers/staff_hr_notifier.dart';
import '../models/staff_hr_models.dart';

class EmployeeCard extends StatelessWidget {
  final StaffMember staff;
  final StaffHrState hrState;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;
  final VoidCallback onTap;

  const EmployeeCard({
    super.key,
    required this.staff,
    required this.hrState,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
    required this.onTap,
  });

  Color _workStatusColor(String s) => switch (s.toLowerCase()) {
        'free' || 'available' => const Color(0xFF16A34A),
        'assigned' => const Color(0xFF2563EB),
        'working' || 'busy' => const Color(0xFFD97706),
        'onleave' || 'on leave' => const Color(0xFF7C3AED),
        _ => const Color(0xFF64748B),
      };

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().toIso8601String().split('T').first;
    final shift = hrState.shifts.where((sh) => sh.staffId == staff.id).firstOrNull;
    final att = hrState.attendance.where((a) => a.staffId == staff.id && a.date == today).firstOrNull;
    final pay = hrState.payroll.where((p) => p.staffId == staff.id).firstOrNull;
    final perf = hrState.performance.where((p) => p.staffId == staff.id).firstOrNull;

    final stColor = _workStatusColor(staff.workStatus);
    final photoUrl = staff.fullPhotoUrl;
    final initials = staff.fullName.trim().split(' ').where((p) => p.isNotEmpty).take(2).map((p) => p[0].toUpperCase()).join();
    final hasAssignment = (staff.currentAssignmentLabel ?? '').trim().isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF1E3A8A).withValues(alpha: isDark ? 0.28 : 0.08),
                      stColor.withValues(alpha: isDark ? 0.18 : 0.06),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: const Color(0xFF1E3A8A).withValues(alpha: 0.15),
                          backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                          child: photoUrl.isEmpty
                              ? Text(initials.isEmpty ? 'S' : initials, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF1E3A8A)))
                              : null,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 13,
                            height: 13,
                            decoration: BoxDecoration(
                              color: stColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: cardBg, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(staff.fullName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                          Text('${staff.designation} • ${staff.department}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                          if (staff.employeeCode.isNotEmpty)
                            Text('${staff.employeeCode} • ${staff.gender} • ${staff.employmentType}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(color: stColor, borderRadius: BorderRadius.circular(10)),
                      child: Text(staff.workStatus, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: (hasAssignment ? const Color(0xFF2563EB) : const Color(0xFF16A34A)).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            hasAssignment ? Icons.room_service_outlined : Icons.check_circle_outline_rounded,
                            size: 14,
                            color: hasAssignment ? const Color(0xFF2563EB) : const Color(0xFF16A34A),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              hasAssignment
                                  ? 'Assigned: ${staff.currentAssignmentLabel}${staff.currentAssignmentType != null ? ' (${staff.currentAssignmentType})' : ''}'
                                  : 'Free — Ready for Room / Hall Assignment',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: hasAssignment ? const Color(0xFF1D4ED8) : const Color(0xFF15803D),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _miniTile('Shift', shift != null ? '${shift.shiftName} (${shift.startTime})' : 'Not Scheduled', Icons.schedule_rounded, const Color(0xFF1D4ED8))),
                        const SizedBox(width: 8),
                        Expanded(child: _miniTile('Attendance', att?.status ?? 'Not Marked', Icons.how_to_reg_rounded, const Color(0xFF16A34A))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _miniTile('Payroll', '₹${(pay?.netPayable ?? staff.baseSalary).toStringAsFixed(0)} (${pay?.status ?? 'Base'})', Icons.payments_outlined, const Color(0xFF7C3AED))),
                        const SizedBox(width: 8),
                        Expanded(child: _miniTile('Performance', perf != null ? '${perf.tasksCompleted} tasks • ${perf.inspectionPassRate.toStringAsFixed(0)}%' : '0 tasks', Icons.star_outline_rounded, const Color(0xFFD97706))),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniTile(String label, String val, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
                Text(val, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
