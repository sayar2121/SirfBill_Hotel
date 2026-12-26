import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../services/hotel_inventory_service.dart';
import 'hotel_inventory_dialogs.dart';

/// Displays Inter-Department & Inter-Building Stock Transfers and Stock Requests with status updation actions.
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
        'requested' => const Color(0xFFD97706),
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
                      final st = (r['status'] ?? 'Received').toString();
                      final stLower = st.toLowerCase();
                      final fromBld = (r['from_building_name'] ?? '').toString();
                      final toBld = (r['to_building_name'] ?? '').toString();
                      final fromLabel = '${fromBld.isNotEmpty ? '$fromBld • ' : ''}${r['from_store_name'] ?? '-'}';
                      final toLabel = '${toBld.isNotEmpty ? '$toBld • ' : ''}${r['to_store_name'] ?? '-'}';
                      final person = (r['transport_person_name'] ?? '').toString();
                      final vehicle = (r['vehicle_no'] ?? '').toString();
                      final transportLabel = person.isNotEmpty ? '$person${vehicle.isNotEmpty ? ' ($vehicle)' : ''}' : '-';

                      return DataRow(cells: [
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
                            else if (stLower == 'dispatched')
                              ElevatedButton(
                                onPressed: () => _updateStatus(context, id, 'Received'),
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                                child: const Text('Mark Received', style: TextStyle(fontSize: 11)),
                              )
                            else
                              const Text('—', style: TextStyle(color: Color(0xFF94A3B8))),
                          ],
                        )),
                      ]);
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
