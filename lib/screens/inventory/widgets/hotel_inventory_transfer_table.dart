import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../services/hotel_inventory_service.dart';
import 'hotel_inventory_dialogs.dart';

/// Displays Inter-Department & Inter-Building Stock Transfers and Stock Requests with clickable detail panel and status updates.
class InventoryTransfersTable extends StatelessWidget {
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

  Future<void> _updateStatus(BuildContext context, String id, String nextStatus) async {
    try {
      await HotelInventoryService.updateTransferStatus(id, {'status': nextStatus});
      onRefresh();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(HotelInventoryService.extractError(e))));
      }
    }
  }

  void _openDetailPanel(BuildContext context, Map<String, dynamic> r) {
    final id = (r['id'] ?? '').toString();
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
                    if (stLower == 'requested') ...[
                      ElevatedButton(
                        onPressed: () async { Navigator.pop(context); await _updateStatus(context, id, 'Approved'); },
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                        child: const Text('Approve'),
                      ),
                      OutlinedButton(
                        onPressed: () async { Navigator.pop(context); await _updateStatus(context, id, 'Rejected'); },
                        style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                        child: const Text('Reject'),
                      ),
                    ] else if (stLower == 'approved')
                      ElevatedButton(
                        onPressed: () async { Navigator.pop(context); await _updateStatus(context, id, 'Dispatched'); },
                        child: const Text('Mark Dispatched'),
                      )
                    else if (stLower == 'initiated' || stLower == 'dispatched')
                      ElevatedButton(
                        onPressed: () async { Navigator.pop(context); await _updateStatus(context, id, 'Received'); },
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                        child: const Text('Mark Received'),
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

  @override
  Widget build(BuildContext context) {
    final rows = state.transfers;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Stock Transfers & Requests (${rows.length})', style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700))),
              ElevatedButton.icon(
                onPressed: () => HotelInventoryDialogs.showTransferDialog(context, propertyId: propertyId, state: state, onSaved: onRefresh),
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
                    headingRowColor: WidgetStateProperty.all(isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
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
                      final id = (r['id'] ?? '').toString();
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
                              if (stLower == 'requested') ...[
                                TextButton(onPressed: () => _updateStatus(context, id, 'Approved'), child: const Text('Approve', style: TextStyle(fontSize: 11.5))),
                                TextButton(onPressed: () => _updateStatus(context, id, 'Rejected'), style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)), child: const Text('Reject', style: TextStyle(fontSize: 11.5))),
                              ] else if (stLower == 'approved')
                                TextButton(onPressed: () => _updateStatus(context, id, 'Dispatched'), child: const Text('Dispatch', style: TextStyle(fontSize: 11.5)))
                              else if (stLower == 'initiated' || stLower == 'dispatched')
                                ElevatedButton(
                                  onPressed: () => _updateStatus(context, id, 'Received'),
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                                  child: const Text('Mark Received', style: TextStyle(fontSize: 11)),
                                )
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
