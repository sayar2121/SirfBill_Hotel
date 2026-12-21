import 'package:material_ui/material_ui.dart';

class HotelBanquetScreen extends StatefulWidget {
  const HotelBanquetScreen({super.key});

  @override
  State<HotelBanquetScreen> createState() => _HotelBanquetScreenState();
}

class _HotelBanquetScreenState extends State<HotelBanquetScreen> {
  String _query = '';

  static const _events = [
    ('BNQ-301', 'Grand Ballroom', 'Wedding Reception • Gupta Family', '12 Dec', '350 Guests', '₹1,60,000', '₹50,000 Paid'),
    ('BNQ-302', 'Conference Hall A', 'TechCorp Annual Meet', '15 Dec', '80 Guests', '₹65,000', 'Quotation Sent'),
    ('BNQ-303', 'Lawn & Poolside', 'Birthday Gala • Verma', '18 Dec', '120 Guests', '₹95,000', '₹30,000 Paid'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    final filtered = _events.where((e) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return e.$1.toLowerCase().contains(q) ||
          e.$2.toLowerCase().contains(q) ||
          e.$3.toLowerCase().contains(q);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              _kpiCard('Upcoming Events', '3', Icons.celebration_outlined, const Color(0xFF7C3AED), cardBg, borderColor, isDark),
              _kpiCard('Total Halls', '4', Icons.meeting_room_outlined, const Color(0xFF1E3A8A), cardBg, borderColor, isDark),
              _kpiCard('Event Revenue', '₹3,20,000', Icons.currency_rupee_rounded, const Color(0xFF16A34A), cardBg, borderColor, isDark),
              _kpiCard('Advance Collected', '₹80,000', Icons.payments_outlined, const Color(0xFF0F766E), cardBg, borderColor, isDark),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 300,
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search Event ID, Hall, Client...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    filled: true,
                    fillColor: cardBg,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: borderColor),
                    ),
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('New Event Booking — ready for backend integration.')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('New Event Booking'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Banquet & Event Bookings', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                const Text('Wedding halls, conference rooms, catering packages & final settlement', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: constraints.maxWidth),
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(
                            const Color(0xFF1E3A8A).withValues(alpha: isDark ? 0.2 : 0.05),
                          ),
                          columns: const [
                            DataColumn(label: Text('Event ID', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Hall / Venue', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Event', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Capacity', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Total', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Settlement', style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                          rows: filtered.map((e) {
                            final isPaid = e.$7.contains('Paid');
                            final color = isPaid ? const Color(0xFF16A34A) : const Color(0xFFD97706);
                            return DataRow(cells: [
                              DataCell(Text(e.$1, style: const TextStyle(fontWeight: FontWeight.w600))),
                              DataCell(Text(e.$2)),
                              DataCell(Text(e.$3)),
                              DataCell(Text(e.$4)),
                              DataCell(Text(e.$5)),
                              DataCell(Text(e.$6, style: const TextStyle(fontWeight: FontWeight.w600))),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    e.$7,
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
                                  ),
                                ),
                              ),
                            ]);
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpiCard(String label, String value, IconData icon, Color color, Color cardBg, Color borderColor, bool isDark) {
    return SizedBox(
      width: 220,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
