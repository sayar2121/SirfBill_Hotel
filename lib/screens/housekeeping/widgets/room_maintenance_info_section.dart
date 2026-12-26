import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/staff_hr_provider.dart';
import '../../admin/models/staff_hr_models.dart';
import '../models/maintenance_models.dart';
import '../services/housekeeping_service.dart';
import '../services/maintenance_service.dart';

/// Displays active maintenance tickets, housekeeping tasks, and assigned staff details inside Room & Hall detail panels.
class RoomMaintenanceInfoSection extends StatefulWidget {
  final String? roomId;
  final String? roomNumber;
  final String? roomStatus;
  final String? hallName;
  final String propertyId;

  const RoomMaintenanceInfoSection({
    super.key,
    this.roomId,
    this.roomNumber,
    this.roomStatus,
    this.hallName,
    required this.propertyId,
  });

  @override
  State<RoomMaintenanceInfoSection> createState() => _RoomMaintenanceInfoSectionState();
}

class _RoomMaintenanceInfoSectionState extends State<RoomMaintenanceInfoSection> {
  List<MaintenanceTicket> _tickets = const [];
  List<Map<String, dynamic>> _hkTasks = const [];
  List<StaffMember> _staffList = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var propId = widget.propertyId;
    ProviderContainer? container;
    try {
      container = ProviderScope.containerOf(context, listen: false);
      if (propId.isEmpty) {
        propId = container.read(hotelPropertyContextProvider).propertyId;
      }
      await container.read(staffHrProvider.notifier).ensureLoaded();
      _staffList = container.read(staffHrProvider).staff;
    } catch (_) {}

    if (propId.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    try {
      final stLower = (widget.roomStatus ?? '').trim().toLowerCase();
      final isRoomInHk = const {'dirty', 'assigned', 'cleaning', 'inspection'}.contains(stLower);
      final results = await Future.wait([
        MaintenanceService.fetchTickets(propId),
        if (((widget.roomId ?? '').isNotEmpty || (widget.roomNumber ?? '').isNotEmpty) && (widget.roomStatus == null || isRoomInHk))
          HousekeepingService.fetchTasks(propId)
        else
          Future.value(const <Map<String, dynamic>>[]),
      ]);
      if (!mounted) return;
      final allTickets = results[0] as List<MaintenanceTicket>;
      final allTasks = results[1] as List<Map<String, dynamic>>;
      final hallQuery = (widget.hallName ?? '').trim().toLowerCase();
      final roomNum = (widget.roomNumber ?? '').trim().toLowerCase();

      setState(() {
        _tickets = allTickets.where((t) {
          if (t.status != 'Pending' && t.status != 'InProgress') return false;
          if ((widget.roomId ?? '').isNotEmpty) {
            return t.roomId == widget.roomId || (roomNum.isNotEmpty && (t.roomNumber ?? '').trim().toLowerCase() == roomNum);
          }
          if (hallQuery.isNotEmpty) return t.areaLabel.toLowerCase().contains(hallQuery);
          return false;
        }).toList();

        final matchingTasks = allTasks.where((tk) {
          final st = (tk['status'] ?? '').toString().toLowerCase();
          if (st == 'available' || st == 'clean' || st == 'completed') return false;
          final tRoomId = (tk['room_id'] ?? '').toString();
          final tRoomNum = (tk['room_number'] ?? '').toString().trim().toLowerCase();
          return ((widget.roomId ?? '').isNotEmpty && tRoomId == widget.roomId) ||
              (roomNum.isNotEmpty && tRoomNum == roomNum);
        }).toList();
        _hkTasks = matchingTasks.isNotEmpty ? [matchingTasks.first] : const [];

        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _roleSuffix(String? staffId, String name) {
    final staff = _staffList
        .where((s) => (staffId != null && s.id == staffId) || (name.isNotEmpty && s.fullName.toLowerCase() == name.toLowerCase()))
        .firstOrNull;
    if (staff == null) return '';
    if (staff.designation.isNotEmpty && staff.department.isNotEmpty) return ' (${staff.designation} • ${staff.department})';
    if (staff.designation.isNotEmpty) return ' (${staff.designation})';
    if (staff.department.isNotEmpty) return ' (${staff.department})';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const SizedBox.shrink();

    final roomNum = (widget.roomNumber ?? '').trim().toLowerCase();
    final hallQuery = (widget.hallName ?? '').trim().toLowerCase();
    final directStaff = _staffList.where((s) {
      final lbl = (s.currentAssignmentLabel ?? '').trim().toLowerCase();
      if (lbl.isEmpty) return false;
      if (roomNum.isNotEmpty && (lbl.contains('room $roomNum') || lbl == roomNum)) return true;
      if (hallQuery.isNotEmpty && lbl.contains(hallQuery)) return true;
      return false;
    }).toList();

    if (_tickets.isEmpty && _hkTasks.isEmpty && directStaff.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final maintBg = isDark ? const Color(0xFF451A03).withValues(alpha: 0.35) : const Color(0xFFFFFBEB);
    final maintBorder = isDark ? const Color(0xFFD97706).withValues(alpha: 0.4) : const Color(0xFFFDE68A);
    final hkBg = isDark ? const Color(0xFF1E3A8A).withValues(alpha: 0.25) : const Color(0xFFEFF6FF);
    final hkBorder = isDark ? const Color(0xFF3B82F6).withValues(alpha: 0.4) : const Color(0xFFBFDBFE);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_tickets.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text('Active Maintenance (${_tickets.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
          const SizedBox(height: 8),
          ..._tickets.map((t) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: maintBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: maintBorder)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.build_circle_outlined, size: 15, color: Color(0xFFD97706)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('${t.ticketCode} • ${t.category} (${t.priority})', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: textPrimary)),
                        ),
                        _badge(t.status, const Color(0xFFD97706)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Issue: ${t.issue}', style: TextStyle(fontSize: 12, color: textPrimary, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text(
                      'Assigned Staff: ${t.assignedTo.isNotEmpty ? t.assignedTo : 'Unassigned'}${_roleSuffix(t.assignedStaffId, t.assignedTo)}',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8)),
                    ),
                    if (t.reportedBy.isNotEmpty || t.createdAt.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${t.reportedBy.isNotEmpty ? 'Assigned By: ${t.reportedBy}' : 'Reported'}${t.createdAt.isNotEmpty ? ' • ${t.createdAt}' : ''}${t.estimatedCost > 0 ? ' • Est: ₹${t.estimatedCost.toStringAsFixed(0)}' : ''}',
                        style: TextStyle(fontSize: 11, color: textSecondary),
                      ),
                    ],
                    if (t.notes.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text('Notes: ${t.notes}', style: TextStyle(fontSize: 11, color: textSecondary)),
                    ],
                  ],
                ),
              )),
        ],
        if (_hkTasks.isNotEmpty || directStaff.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Staff & Housekeeping Assignment', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
          const SizedBox(height: 8),
          ..._hkTasks.map((tk) {
            final staffName = (tk['assigned_staff'] ?? tk['assigned_to_name'] ?? 'Unassigned').toString();
            final staffId = tk['assigned_to']?.toString();
            final type = (tk['cleaning_type'] ?? 'Cleaning').toString();
            final st = (tk['status'] ?? 'Assigned').toString();
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: hkBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: hkBorder)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.cleaning_services_rounded, size: 15, color: Color(0xFF1D4ED8)),
                      const SizedBox(width: 6),
                      Expanded(child: Text(type, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: textPrimary))),
                      _badge(st, const Color(0xFF1D4ED8)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Assigned Staff: $staffName${_roleSuffix(staffId, staffName)}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8))),
                ],
              ),
            );
          }),
          if (_hkTasks.isEmpty && _tickets.isEmpty)
            ...directStaff.map((s) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: hkBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: hkBorder)),
                  child: Row(
                    children: [
                      const Icon(Icons.assignment_ind_rounded, size: 16, color: Color(0xFF1D4ED8)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${s.fullName}${_roleSuffix(s.id, s.fullName)} • ${s.workStatus} (${s.currentAssignmentLabel ?? ''})',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8)),
                        ),
                      ),
                    ],
                  ),
                )),
        ],
      ],
    );
  }

  Widget _badge(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(999)),
        child: Text(label, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color)),
      );
}
