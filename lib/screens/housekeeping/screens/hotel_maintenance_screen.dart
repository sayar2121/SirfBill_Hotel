import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/staff_hr_provider.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../models/maintenance_models.dart';
import '../services/maintenance_service.dart';

class HotelMaintenanceScreen extends ConsumerStatefulWidget {
  const HotelMaintenanceScreen({super.key});

  @override
  ConsumerState<HotelMaintenanceScreen> createState() => _HotelMaintenanceScreenState();
}

class _HotelMaintenanceScreenState extends ConsumerState<HotelMaintenanceScreen> {
  bool _loading = true;
  String? _error;
  String _propertyId = '';
  String _statusFilter = 'All';
  String _search = '';
  List<MaintenanceTicket> _tickets = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(staffHrProvider.notifier).ensureLoaded();
        _load();
      }
    });
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() { _loading = true; _error = null; });
    try {
      final ctx = await ref.read(hotelPropertyContextProvider.notifier).ensureLoaded();
      _propertyId = ctx.propertyId;
      if (_propertyId.isEmpty) {
        if (mounted) setState(() { _tickets = const []; _loading = false; });
        return;
      }
      final list = await MaintenanceService.fetchTickets(_propertyId);
      if (mounted) setState(() { _tickets = list; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = MaintenanceService.extractErrorMessage(e); });
    }
  }

  Future<void> _openCreateDialog() async {
    final rooms = ref.read(hotelPropertyContextProvider).rooms;
    final staff = ref.read(staffHrProvider).staff;
    String? selectedRoomId = rooms.isNotEmpty ? (rooms.first['id']?.toString()) : null;
    bool isCommonArea = rooms.isEmpty;
    String category = 'Electrical';
    String priority = 'Medium';
    bool blockRoom = rooms.isNotEmpty && (rooms.first['status']?.toString().toLowerCase() != 'occupied');
    final areaCtrl = TextEditingController(text: 'Floor 1 Corridor');
    final issueCtrl = TextEditingController();
    final assignedCtrl = TextEditingController(text: staff.isNotEmpty ? staff.first.fullName : '');
    final costCtrl = TextEditingController(text: '0');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('New Maintenance Ticket'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Common Area (not a specific room)', style: TextStyle(fontSize: 13)),
                    value: isCommonArea,
                    onChanged: (v) => setS(() { isCommonArea = v; if (v) blockRoom = false; }),
                  ),
                  if (!isCommonArea && rooms.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: selectedRoomId,
                      decoration: const InputDecoration(labelText: 'Room *', border: OutlineInputBorder(), isDense: true),
                      items: rooms.map((r) => DropdownMenuItem(value: r['id']?.toString(), child: Text('Room ${r['room_number']} (${r['status']})'))).toList(),
                      onChanged: (v) => setS(() {
                        selectedRoomId = v;
                        final st = rooms.where((r) => r['id']?.toString() == v).firstOrNull?['status']?.toString().toLowerCase() ?? '';
                        if (st == 'occupied') blockRoom = false;
                      }),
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
                      Expanded(child: TextField(controller: assignedCtrl, decoration: const InputDecoration(labelText: 'Assigned Technician', border: OutlineInputBorder(), isDense: true))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Est. Cost (₹)', border: OutlineInputBorder(), isDense: true))),
                    ],
                  ),
                  if (!isCommonArea)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Block Room (Mark Maintenance / Out-of-Order)', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                      value: blockRoom,
                      onChanged: (v) => setS(() => blockRoom = v),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create Ticket')),
          ],
        ),
      ),
    );

    if (ok == true && issueCtrl.text.trim().isNotEmpty) {
      try {
        final rm = !isCommonArea ? rooms.where((r) => r['id']?.toString() == selectedRoomId).firstOrNull : null;
        await MaintenanceService.createTicket({
          'property_id': _propertyId,
          if (!isCommonArea && selectedRoomId != null) 'room_id': selectedRoomId,
          if (rm != null) 'room_number': rm['room_number']?.toString(),
          if (isCommonArea) 'area_label': areaCtrl.text.trim(),
          'category': category,
          'issue': issueCtrl.text.trim(),
          'priority': priority,
          'assigned_to': assignedCtrl.text.trim().isEmpty ? 'Unassigned' : assignedCtrl.text.trim(),
          'block_room': !isCommonArea && blockRoom,
          'estimated_cost': double.tryParse(costCtrl.text.trim()) ?? 0,
        });
        if (!isCommonArea && blockRoom && selectedRoomId != null) {
          ref.read(hotelPropertyContextProvider.notifier).refresh();
        }
        _load();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(MaintenanceService.extractErrorMessage(e))));
      }
    }
    areaCtrl.dispose();
    issueCtrl.dispose();
    assignedCtrl.dispose();
    costCtrl.dispose();
  }

  Future<void> _changeStatus(MaintenanceTicket t, String nextStatus) async {
    try {
      await MaintenanceService.updateTicket(t.id, {'status': nextStatus});
      if (nextStatus == 'Completed' && t.blockRoom && (t.roomId ?? '').isNotEmpty) {
        ref.read(hotelPropertyContextProvider.notifier).refresh();
      }
      _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(MaintenanceService.extractErrorMessage(e))));
    }
  }

  void _openDetailPanel(MaintenanceTicket t) {
    showResponsiveDetailPanel(
      context: context,
      child: Builder(
        builder: (ctx) => Material(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(t.ticketCode.isNotEmpty ? t.ticketCode : 'Maintenance Ticket', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close_rounded)),
                    ],
                  ),
                  Text('${t.displayArea} • ${t.category} • ${t.priority} Priority', style: const TextStyle(color: Color(0xFF64748B))),
                  const Divider(height: 22),
                  Text('Issue: ${t.issue}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 8),
                  Text('Assigned To: ${t.assignedTo}'),
                  Text('Status: ${t.status}'),
                  Text('Room Blocked: ${t.blockRoom ? "Yes (Maintenance)" : "No"}'),
                  if ((t.previousRoomStatus ?? '').isNotEmpty)
                    Text('Previous Room Status: ${t.previousRoomStatus} (restored on complete)'),
                  Text('Est. Cost: ₹${t.estimatedCost.toStringAsFixed(0)}'),
                  if (t.createdAt.isNotEmpty) Text('Created: ${t.createdAt}'),
                  const Spacer(),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (t.status == 'Pending')
                        ElevatedButton(onPressed: () { Navigator.pop(ctx); _changeStatus(t, 'InProgress'); }, child: const Text('Start Work')),
                      if (t.status != 'Completed')
                        ElevatedButton(
                          onPressed: () { Navigator.pop(ctx); _changeStatus(t, 'Completed'); },
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                          child: Text(t.blockRoom ? 'Complete & Restore Room' : 'Mark Completed'),
                        ),
                      TextButton(
                        onPressed: () async {
                          await MaintenanceService.deleteTicket(t.id);
                          if (ctx.mounted) Navigator.pop(ctx);
                          _load();
                        },
                        style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

    final openCount = _tickets.where((t) => t.status == 'Pending' || t.status == 'InProgress').length;
    final blockedCount = _tickets.where((t) => t.blockRoom && t.status != 'Completed' && t.status != 'Cancelled').length;
    final completedCount = _tickets.where((t) => t.status == 'Completed').length;
    final totalCost = _tickets.fold<double>(0, (s, t) => s + (t.actualCost > 0 ? t.actualCost : t.estimatedCost));

    final filtered = _tickets.where((t) {
      if (_statusFilter != 'All' && t.status.toLowerCase() != _statusFilter.toLowerCase()) return false;
      if (_search.trim().isNotEmpty) {
        final q = _search.trim().toLowerCase();
        return t.ticketCode.toLowerCase().contains(q) || t.displayArea.toLowerCase().contains(q) || t.issue.toLowerCase().contains(q) || t.assignedTo.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _kpi('Open Tickets', '$openCount', Icons.build_circle_outlined, const Color(0xFFD97706), cardBg, borderColor),
              _kpi('Blocked Rooms', '$blockedCount', Icons.block_rounded, const Color(0xFFDC2626), cardBg, borderColor),
              _kpi('Completed', '$completedCount', Icons.task_alt_rounded, const Color(0xFF16A34A), cardBg, borderColor),
              _kpi('Total Cost', '₹${totalCost.toStringAsFixed(0)}', Icons.currency_rupee_rounded, const Color(0xFF1E3A8A), cardBg, borderColor),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Search ticket ID, room, issue, technician...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    filled: true,
                    fillColor: cardBg,
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(onPressed: _loading ? null : _load, icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Refresh')),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _openCreateDialog,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('New Maintenance Ticket'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: ['All', 'Pending', 'InProgress', 'Completed'].map((s) {
              final sel = _statusFilter == s;
              return ChoiceChip(
                label: Text(s, style: TextStyle(fontSize: 12, color: sel ? Colors.white : null)),
                selected: sel,
                selectedColor: const Color(0xFF0F172A),
                onSelected: (_) => setState(() => _statusFilter = s),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Maintenance Management', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const Text('Electrical, plumbing, AC servicing & automatic out-of-order room blocking', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                const SizedBox(height: 12),
                if (_loading)
                  const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                else if (_error != null)
                  Text(_error!, style: const TextStyle(color: Color(0xFFDC2626)))
                else if (filtered.isEmpty)
                  const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No maintenance tickets found.')))
                else
                  LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: constraints.maxWidth),
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                          columns: const [
                            DataColumn(label: Text('TICKET ID')),
                            DataColumn(label: Text('ROOM / AREA')),
                            DataColumn(label: Text('ISSUE')),
                            DataColumn(label: Text('ASSIGNED TO')),
                            DataColumn(label: Text('STATUS')),
                            DataColumn(label: Text('ACTION')),
                          ],
                          rows: filtered.map((t) {
                            final stColor = _statusColor(t.status);
                            return DataRow(
                              cells: [
                                DataCell(InkWell(onTap: () => _openDetailPanel(t), child: Text(t.ticketCode.isNotEmpty ? t.ticketCode : 'MNT', style: const TextStyle(fontWeight: FontWeight.w700)))),
                                DataCell(InkWell(onTap: () => _openDetailPanel(t), child: Text(t.displayArea))),
                                DataCell(InkWell(onTap: () => _openDetailPanel(t), child: Text('${t.issue}${t.blockRoom ? ' (Room Blocked)' : ''}'))),
                                DataCell(Text(t.assignedTo)),
                                DataCell(Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(color: stColor.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
                                  child: Text(t.status, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: stColor)),
                                )),
                                DataCell(Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (t.status == 'Pending')
                                      OutlinedButton(onPressed: () => _changeStatus(t, 'InProgress'), child: const Text('Start', style: TextStyle(fontSize: 11))),
                                    if (t.status == 'InProgress')
                                      ElevatedButton(
                                        onPressed: () => _changeStatus(t, 'Completed'),
                                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                                        child: const Text('Complete', style: TextStyle(fontSize: 11)),
                                      ),
                                    if (t.status == 'Completed')
                                      const Text('Resolved', style: TextStyle(fontSize: 11.5, color: Color(0xFF16A34A), fontWeight: FontWeight.w600)),
                                  ],
                                )),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String s) => switch (s.toLowerCase()) {
        'pending' => const Color(0xFFD97706),
        'inprogress' => const Color(0xFF2563EB),
        'completed' => const Color(0xFF16A34A),
        _ => const Color(0xFF64748B),
      };

  Widget _kpi(String label, String val, IconData icon, Color color, Color cardBg, Color borderColor) {
    return Container(
      width: 215,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Row(
        children: [
          CircleAvatar(radius: 18, backgroundColor: color.withValues(alpha: 0.14), child: Icon(icon, color: color, size: 18)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(val, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            ],
          ),
        ],
      ),
    );
  }
}
