import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../../../providers/staff_hr_provider.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../../admin/services/staff_hr_service.dart';
import '../services/hotel_inventory_service.dart';
import 'hotel_inventory_dialogs.dart';

/// Displays Inter-Department & Inter-Building Stock Transfers and Stock Requests with clickable detail panel and building-scoped status updates.
class InventoryTransfersTable extends StatefulWidget {
  final String propertyId;
  final HotelInventoryState state;
  final bool isDark;
  final Color cardBg;
  final Color borderColor;
  final VoidCallback onRefresh;

  const InventoryTransfersTable({
    super.key,
    required this.propertyId,
    required this.state,
    required this.isDark,
    required this.cardBg,
    required this.borderColor,
    required this.onRefresh,
  });

  @override
  State<InventoryTransfersTable> createState() => _InventoryTransfersTableState();
}

class _InventoryTransfersTableState extends State<InventoryTransfersTable> {
  String _myBuildingId = '';

  @override
  void initState() {
    super.initState();
    _loadMyBuilding();
  }

  Future<void> _loadMyBuilding() async {
    final prefs = await SharedPreferences.getInstance();
    final role = (prefs.getString('hotel_role') ?? prefs.getString('user_role') ?? '').trim().toLowerCase();
    final isAdmin = role.contains('admin') || role == 'owner';
    final id = isAdmin ? '' : (prefs.getString('assigned_outlet_id') ?? '').trim();
    if (mounted && id != _myBuildingId) setState(() => _myBuildingId = id);
  }

  bool _canApproveOrDispatch(Map<String, dynamic> r) {
    final isInterBld = (r['transfer_type'] ?? '').toString().toLowerCase() == 'interbuilding';
    if (!isInterBld || _myBuildingId.isEmpty) return true;
    final fromBldId = (r['from_building_id'] ?? '').toString().trim();
    return fromBldId.isEmpty || _myBuildingId == fromBldId;
  }

  bool _canReceiveOrAccept(Map<String, dynamic> r) {
    final isInterBld = (r['transfer_type'] ?? '').toString().toLowerCase() == 'interbuilding';
    if (!isInterBld || _myBuildingId.isEmpty) return true;
    final toBldId = (r['to_building_id'] ?? '').toString().trim();
    return toBldId.isNotEmpty && _myBuildingId == toBldId;
  }

  Color _statusColor(String st) => switch (st.toLowerCase()) {
        'received' || 'approved' => const Color(0xFF16A34A),
        'dispatched' => const Color(0xFF0284C7),
        'initiated' || 'requested' => const Color(0xFFD97706),
        'rejected' => const Color(0xFFDC2626),
        _ => const Color(0xFF64748B),
      };

  Widget _badge(String text, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
        child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c)),
      );

  Future<void> _updateStatus(BuildContext context, Map<String, dynamic> r, String nextStatus) async {
    final id = (r['id'] ?? '').toString();
    try {
      await HotelInventoryService.updateTransferStatus(id, {'status': nextStatus});
      final staffId = (r['transport_staff_id'] ?? '').toString().trim();
      if (staffId.isNotEmpty) {
        try {
          if (nextStatus == 'Received' || nextStatus == 'Rejected') {
            await StaffHrService.updateStaff(staffId, {
              'work_status': 'Free',
              'current_assignment_type': null,
              'current_assignment_label': null,
            });
          } else if (nextStatus == 'Dispatched') {
            await StaffHrService.updateStaff(staffId, {'work_status': 'Working'});
          }
          if (context.mounted) ProviderScope.containerOf(context, listen: false).read(staffHrProvider.notifier).loadAll();
        } catch (_) {}
      }
      widget.onRefresh();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(HotelInventoryService.extractError(e))));
      }
    }
  }

  void _openDetailPanel(BuildContext context, Map<String, dynamic> r) {
    final st = (r['status'] ?? 'Initiated').toString();
    final stLower = st.toLowerCase();
    final accent = _statusColor(st);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bg = isDarkMode ? const Color(0xFF0F172A) : Colors.white;
    final border = isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDarkMode ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    Widget kv(String k, String v) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 130, child: Text(k, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary))),
              Expanded(child: Text(v.isEmpty ? '-' : v, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textPrimary))),
            ],
          ),
        );

    showResponsiveDetailPanel<void>(
      context: context,
      barrierLabel: 'Transfer Details',
      desktopWidth: 440,
      child: Material(
        color: bg,
        elevation: 16,
        child: SafeArea(
          child: Column(
            children: [
              DetailPanelHeader(
                title: '${r['item_name'] ?? 'Item'} × ${r['quantity'] ?? 0}',
                subtitle: '${r['transfer_type'] ?? 'InterDepartment'} • $st',
                icon: Icons.swap_horiz_rounded,
                accent: accent,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      kv('Status', st),
                      kv('Request Type', (r['request_type'] ?? 'Transfer').toString()),
                      kv('Transfer Type', (r['transfer_type'] ?? 'InterDepartment').toString()),
                      kv('From Building', (r['from_building_name'] ?? 'Property-Wide').toString()),
                      kv('From Store', (r['from_store_name'] ?? '-').toString()),
                      kv('To Building', (r['to_building_name'] ?? 'Property-Wide').toString()),
                      kv('To Store', (r['to_store_name'] ?? '-').toString()),
                      kv('Transport Person', (r['transport_person_name'] ?? '-').toString()),
                      kv('Transport Phone', (r['transport_person_phone'] ?? '-').toString()),
                      kv('Vehicle No', (r['vehicle_no'] ?? '-').toString()),
                      kv('Notes', (r['notes'] ?? '-').toString()),
                      kv('Created At', (r['created_at'] ?? '-').toString().split('T').first),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: border))),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (stLower == 'requested' && _canApproveOrDispatch(r)) ...[
                      ElevatedButton(
                        onPressed: () async { Navigator.pop(context); await _updateStatus(context, r, 'Approved'); },
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                        child: const Text('Approve'),
                      ),
                      OutlinedButton(
                        onPressed: () async { Navigator.pop(context); await _updateStatus(context, r, 'Rejected'); },
                        style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                        child: const Text('Reject'),
                      ),
                    ] else if (stLower == 'approved' && _canApproveOrDispatch(r))
                      ElevatedButton(
                        onPressed: () async { Navigator.pop(context); await _updateStatus(context, r, 'Dispatched'); },
                        child: const Text('Mark Dispatched'),
                      )
                    else if ((stLower == 'initiated' || stLower == 'dispatched') && _canReceiveOrAccept(r))
                      ElevatedButton(
                        onPressed: () async { Navigator.pop(context); await _updateStatus(context, r, 'Received'); },
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                        child: const Text('Mark Received'),
                      )
                    else if (stLower != 'received' && stLower != 'rejected')
                      Text('Awaiting other building officer', style: TextStyle(fontSize: 12, color: textSecondary, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.state.transfers;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: widget.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: widget.borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Stock Transfers & Requests (${rows.length})', style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700))),
              ElevatedButton.icon(
                onPressed: () => HotelInventoryDialogs.showTransferDialog(context, propertyId: widget.propertyId, state: widget.state, onSaved: widget.onRefresh),
                icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                label: const Text('New Transfer / Request'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 28), child: Center(child: Text('No stock transfers or requests yet.')))
          else
            LayoutBuilder(
              builder: (_, c) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: c.maxWidth),
                  child: DataTable(
                    showCheckboxColumn: false,
                    headingRowColor: WidgetStateProperty.all(widget.isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                    columns: const [
                      DataColumn(label: Text('ITEM & QTY')),
                      DataColumn(label: Text('TYPE')),
                      DataColumn(label: Text('FROM')),
                      DataColumn(label: Text('TO')),
                      DataColumn(label: Text('TRANSPORT')),
                      DataColumn(label: Text('STATUS')),
                      DataColumn(label: Text('ACTIONS')),
                    ],
                    rows: rows.map((r) {
                      final st = (r['status'] ?? 'Initiated').toString();
                      final stLower = st.toLowerCase();
                      final fromBld = (r['from_building_name'] ?? '').toString();
                      final toBld = (r['to_building_name'] ?? '').toString();
                      final fromLabel = '${fromBld.isNotEmpty ? '$fromBld • ' : ''}${r['from_store_name'] ?? '-'}';
                      final toLabel = '${toBld.isNotEmpty ? '$toBld • ' : ''}${r['to_store_name'] ?? '-'}';
                      final person = (r['transport_person_name'] ?? '').toString();
                      final vehicle = (r['vehicle_no'] ?? '').toString();
                      final transportLabel = person.isNotEmpty ? '$person${vehicle.isNotEmpty ? ' ($vehicle)' : ''}' : '-';

                      return DataRow(
                        onSelectChanged: (_) => _openDetailPanel(context, r),
                        cells: [
                          DataCell(Text('${r['item_name'] ?? '-'} × ${r['quantity'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
                          DataCell(Text('${r['transfer_type'] ?? 'InterDepartment'} (${r['request_type'] ?? 'Transfer'})', style: const TextStyle(fontSize: 11.5))),
                          DataCell(Text(fromLabel, style: const TextStyle(fontSize: 12))),
                          DataCell(Text(toLabel, style: const TextStyle(fontSize: 12))),
                          DataCell(Text(transportLabel, style: const TextStyle(fontSize: 12))),
                          DataCell(_badge(st, _statusColor(st))),
                          DataCell(Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (stLower == 'requested' && _canApproveOrDispatch(r)) ...[
                                TextButton(onPressed: () => _updateStatus(context, r, 'Approved'), child: const Text('Approve', style: TextStyle(fontSize: 11.5))),
                                TextButton(onPressed: () => _updateStatus(context, r, 'Rejected'), style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)), child: const Text('Reject', style: TextStyle(fontSize: 11.5))),
                              ] else if (stLower == 'approved' && _canApproveOrDispatch(r))
                                TextButton(onPressed: () => _updateStatus(context, r, 'Dispatched'), child: const Text('Dispatch', style: TextStyle(fontSize: 11.5)))
                              else if ((stLower == 'initiated' || stLower == 'dispatched') && _canReceiveOrAccept(r))
                                ElevatedButton(
                                  onPressed: () => _updateStatus(context, r, 'Received'),
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                                  child: const Text('Mark Received', style: TextStyle(fontSize: 11)),
                                )
                              else if (stLower != 'received' && stLower != 'rejected')
                                const Text('Awaiting Dest.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B)))
                              else
                                const Text('—', style: TextStyle(color: Color(0xFF94A3B8))),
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
    );
  }
}
