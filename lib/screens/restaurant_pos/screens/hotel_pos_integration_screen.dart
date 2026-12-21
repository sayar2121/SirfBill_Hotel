import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class HotelPosIntegrationScreen extends StatefulWidget {
  const HotelPosIntegrationScreen({super.key});

  @override
  State<HotelPosIntegrationScreen> createState() =>
      _HotelPosIntegrationScreenState();
}

class _HotelPosIntegrationScreenState extends State<HotelPosIntegrationScreen> {
  String _selectedRoom = '204 (Meera Nair)';
  final List<({String orderId, String room, String items, String amount, String status})>
      _postings = [
    (orderId: 'POS-901', room: '204 • Meera Nair', items: '2x Paneer Tikka, 2x Butter Naan', amount: '₹850', status: 'Posted to Folio'),
    (orderId: 'POS-902', room: '101 • Aarav Sharma', items: '1x Club Sandwich, 2x Cold Coffee', amount: '₹620', status: 'Posted to Folio'),
    (orderId: 'POS-903', room: 'Walk-in Table 4', items: '1x Veg Thali', amount: '₹350', status: 'Paid (Immediate)'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SirfBill Restaurant POS Integration',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Post restaurant & bar orders directly to an occupied guest folio or open full POS.',
                      style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => context.go('/counter/billing'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.point_of_sale_rounded, size: 18),
                  label: const Text('Open Full Restaurant POS'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quick Room Folio Posting',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedRoom,
                        decoration: const InputDecoration(
                          labelText: 'Select Occupied Room',
                          isDense: true,
                        ),
                        items: const ['101 (Aarav Sharma)', '204 (Meera Nair)']
                            .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedRoom = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _postings.insert(0, (
                            orderId: 'POS-${904 + _postings.length}',
                            room: _selectedRoom,
                            items: 'Room Dining Order',
                            amount: '₹950',
                            status: 'Posted to Folio',
                          ));
                        });
                      },
                      child: const Text('Post ₹950 to Folio'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Order ID')),
                      DataColumn(label: Text('Room / Table')),
                      DataColumn(label: Text('Items')),
                      DataColumn(label: Text('Amount')),
                      DataColumn(label: Text('Status')),
                    ],
                    rows: _postings
                        .map(
                          (p) => DataRow(cells: [
                            DataCell(Text(p.orderId, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(p.room)),
                            DataCell(Text(p.items)),
                            DataCell(Text(p.amount, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(p.status)),
                          ]),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
