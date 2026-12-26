import 'package:material_ui/material_ui.dart';
import '../models/maintenance_models.dart';
import '../services/maintenance_service.dart';

/// Displays active maintenance tickets and assigned technician details inside RoomDetailDrawer.
class RoomMaintenanceInfoSection extends StatefulWidget {
  final String roomId;
  final String propertyId;

  const RoomMaintenanceInfoSection({
    super.key,
    required this.roomId,
    required this.propertyId,
  });

  @override
  State<RoomMaintenanceInfoSection> createState() => _RoomMaintenanceInfoSectionState();
}

class _RoomMaintenanceInfoSectionState extends State<RoomMaintenanceInfoSection> {
  List<MaintenanceTicket> _tickets = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.propertyId.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final all = await MaintenanceService.fetchTickets(widget.propertyId);
      if (!mounted) return;
      setState(() {
        _tickets = all
            .where((t) => t.roomId == widget.roomId && (t.status == 'Pending' || t.status == 'InProgress'))
            .toList();
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _tickets.isEmpty) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF451A03).withValues(alpha: 0.35) : const Color(0xFFFFFBEB);
    final border = isDark ? const Color(0xFFD97706).withValues(alpha: 0.4) : const Color(0xFFFDE68A);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Text('Active Maintenance (${_tickets.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
        const SizedBox(height: 8),
        ..._tickets.map((t) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: border)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.build_circle_outlined, size: 15, color: Color(0xFFD97706)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${t.ticketCode} • ${t.category} (${t.priority})',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: textPrimary),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: const Color(0xFFD97706).withValues(alpha: 0.16), borderRadius: BorderRadius.circular(999)),
                        child: Text(t.status, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFFD97706))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(t.issue, style: TextStyle(fontSize: 12, color: textPrimary)),
                  const SizedBox(height: 3),
                  Text(
                    'Assigned Staff: ${t.assignedTo.isNotEmpty ? t.assignedTo : 'Unassigned'}',
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8)),
                  ),
                  if (t.notes.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(t.notes, style: TextStyle(fontSize: 11, color: textSecondary)),
                  ],
                ],
              ),
            )),
      ],
    );
  }
}
