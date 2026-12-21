import 'package:material_ui/material_ui.dart';
import '../widgets/banquet_kpi_strip.dart';
import '../widgets/banquet_quotation_dialog.dart';

class HotelBanquetScreen extends StatefulWidget {
  const HotelBanquetScreen({super.key});

  @override
  State<HotelBanquetScreen> createState() => _HotelBanquetScreenState();
}

class _HotelBanquetScreenState extends State<HotelBanquetScreen> {
  int _tab = 0;
  String _eventFilter = 'All';

  final _events = const [
    ('EVT-101', 'Sharma Wedding Reception', 'Wedding', 'Grand Maharaja Hall', '12 Dec 2026', 350, 50000, 80000, 20000, 10000, 60000, 42000, 'Confirmed'),
    ('EVT-102', 'TechCorp Annual Summit', 'Corporate', 'Emerald Conference Room', '15 Dec 2026', 120, 25000, 40000, 5000, 8000, 30000, 18000, 'Advance Paid'),
    ('EVT-103', 'Aarav 1st Birthday Bash', 'Birthday', 'Lotus Lawn & Hall', '18 Dec 2026', 80, 18000, 28000, 12000, 4000, 20000, 15000, 'Quotation'),
  ];

  final _halls = const [
    ('Grand Maharaja Hall', 'Banquet Hall', '400 Guests', '₹50,000 / day', 'Booked (12 Dec)', Color(0xFFDC2626)),
    ('Emerald Conference Room', 'Conference Room', '150 Guests', '₹25,000 / day', 'Available', Color(0xFF16A34A)),
    ('Lotus Lawn & Hall', 'Banquet Hall', '250 Guests', '₹35,000 / day', 'Available', Color(0xFF16A34A)),
    ('Boardroom Sapphire', 'Conference Room', '35 Guests', '₹12,000 / day', 'Available', Color(0xFF16A34A)),
  ];

  final _packages = const [
    ('Royal Floral Wedding Decor', 'Decoration Package', 'Stage, floral arch, ambient lighting', '₹20,000'),
    ('Grand Veg & Non-Veg Buffet', 'Catering Package', '₹800 / plate (Min 100 guests)', '₹80,000'),
    ('AV, Projector & DJ Sound', 'Equipment Rental', '4K projector, 2 wireless mics, DJ console', '₹10,000'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final subBg = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          BanquetKpiStrip(cardBg: cardBg, isDark: isDark),
          const SizedBox(height: 16),
          _buildTabs(borderColor, isDark),
          const SizedBox(height: 16),
          if (_tab == 0)
            _buildEventsView(cardBg, borderColor, subBg)
          else if (_tab == 1)
            _buildHallsView(cardBg, borderColor, subBg)
          else
            _buildPackagesView(cardBg, borderColor, subBg),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFF7C3AED).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.celebration_rounded, size: 22, color: Color(0xFF7C3AED)),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Banquet & Event Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                Text('Halls, conference rooms, event calendar, packages & final settlement', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ],
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () => BanquetQuotationDialog.show(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F172A),
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          icon: const Icon(Icons.add_rounded, size: 17),
          label: const Text('New Event Quotation', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildTabs(Color borderColor, bool isDark) {
    const tabs = ['Event Bookings & Calendar', 'Halls & Conference Rooms', 'Packages & Rentals'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Wrap(
        spacing: 4,
        children: List.generate(tabs.length, (i) {
          final sel = _tab == i;
          return InkWell(
            onTap: () => setState(() => _tab = i),
            borderRadius: BorderRadius.circular(8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: sel ? const Color(0xFF0F172A) : Colors.transparent, borderRadius: BorderRadius.circular(8)),
              child: Text(
                tabs[i],
                style: TextStyle(fontSize: 12.5, fontWeight: sel ? FontWeight.w600 : FontWeight.w500, color: sel ? Colors.white : null),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildEventsView(Color cardBg, Color borderColor, Color subBg) {
    final filtered = _events.where((e) => _eventFilter == 'All' || e.$3 == _eventFilter).toList();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: ['All', 'Wedding', 'Corporate', 'Birthday'].map((f) {
              final sel = _eventFilter == f;
              return GestureDetector(
                onTap: () => setState(() => _eventFilter = f),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFF0F172A) : subBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: sel ? const Color(0xFF0F172A) : borderColor),
                  ),
                  child: Text(f, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? Colors.white : null)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(subBg),
                  headingRowHeight: 40,
                  dataRowMinHeight: 54,
                  dataRowMaxHeight: 54,
                  columns: const [
                    DataColumn(label: Text('EVENT', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                    DataColumn(label: Text('TYPE', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                    DataColumn(label: Text('HALL / DATE', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                    DataColumn(label: Text('GUESTS', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                    DataColumn(label: Text('TOTAL BILL', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                    DataColumn(label: Text('ADVANCE', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                    DataColumn(label: Text('REMAINING', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                    DataColumn(label: Text('ACTION', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                  ],
                  rows: filtered.map((e) {
                    final total = e.$7 + e.$8 + e.$9 + e.$10;
                    final remaining = total - e.$11;
                    final typeColor = e.$3 == 'Wedding'
                        ? const Color(0xFF7C3AED)
                        : (e.$3 == 'Corporate' ? const Color(0xFF1D4ED8) : const Color(0xFFD97706));
                    return DataRow(cells: [
                      DataCell(Text('${e.$1} • ${e.$2}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5))),
                      DataCell(Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(color: typeColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                        child: Text(e.$3, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: typeColor)),
                      )),
                      DataCell(Text('${e.$4} (${e.$5})', style: const TextStyle(fontSize: 12))),
                      DataCell(Text('${e.$6}', style: const TextStyle(fontSize: 12.5))),
                      DataCell(Text('₹$total', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5))),
                      DataCell(Text('₹${e.$11}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5, color: Color(0xFF16A34A)))),
                      DataCell(Text('₹$remaining', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: Color(0xFF1D4ED8)))),
                      DataCell(ElevatedButton(
                        onPressed: () => BanquetQuotationDialog.show(
                          context,
                          eventName: e.$2,
                          hallName: e.$4,
                          hallRent: e.$7,
                          catering: e.$8,
                          decoration: e.$9,
                          additionalServices: e.$10,
                          advancePaid: e.$11,
                          eventExpenses: e.$12,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F172A),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Quotation / Settle', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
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

  Widget _buildHallsView(Color cardBg, Color borderColor, Color subBg) {
    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: _halls.map((h) {
        return Container(
          width: 280,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(h.$2, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: h.$6.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                    child: Text(h.$5, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: h.$6)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(h.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
              const SizedBox(height: 4),
              Text('Capacity: ${h.$3}  •  ${h.$4}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPackagesView(Color cardBg, Color borderColor, Color subBg) {
    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: _packages.map((p) {
        return Container(
          width: 290,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.$2, style: const TextStyle(fontSize: 11.5, color: Color(0xFF7C3AED), fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(p.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
              const SizedBox(height: 4),
              Text(p.$3, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              const SizedBox(height: 10),
              Text(p.$4, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF1D4ED8))),
            ],
          ),
        );
      }).toList(),
    );
  }
}
