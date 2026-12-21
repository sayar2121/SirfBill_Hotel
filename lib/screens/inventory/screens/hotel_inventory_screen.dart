import 'package:material_ui/material_ui.dart';
import '../widgets/inventory_kpi_strip.dart';

class HotelInventoryScreen extends StatefulWidget {
  const HotelInventoryScreen({super.key});

  @override
  State<HotelInventoryScreen> createState() => _HotelInventoryScreenState();
}

class _HotelInventoryScreenState extends State<HotelInventoryScreen> {
  String _selectedStore = 'All Stores';
  String _selectedCategory = 'All';
  int _activeFeature = 0;

  static const _stores = ['All Stores', 'Main Store', 'Housekeeping Store', 'Maintenance Store', 'Front Desk Store'];
  static const _categories = [
    'All',
    'Housekeeping supplies',
    'Toiletries',
    'Linen',
    'Electrical items',
    'Furniture',
    'Maintenance supplies',
    'Stationery',
  ];
  static const _features = [
    'Item Master',
    'Unit Management',
    'Store Management',
    'Stock In/Out',
    'Stock Transfer',
    'Stock Adjustment',
    'Batch & Expiry',
    'Min Stock Alerts',
    'Wastage Tracking',
    'Physical Audit',
    'Stock Valuation',
    'Dept Consumption',
  ];

  final _items = const [
    ('INV-101', 'Bath Towels (White)', 'Linen', 'Housekeeping Store', '220 Pcs', 'Batch #B24 • Exp N/A', '₹66,000', 'In Stock'),
    ('INV-102', 'Herbal Shampoo 30ml', 'Toiletries', 'Housekeeping Store', '45 Btl', 'Batch #T12 • 12/2027', '₹2,700', 'Low Stock'),
    ('INV-103', 'Floor Disinfectant 5L', 'Housekeeping supplies', 'Main Store', '32 Can', 'Batch #C09 • 08/2027', '₹14,400', 'In Stock'),
    ('INV-104', 'LED Bulb 12W Warm', 'Electrical items', 'Maintenance Store', '18 Pcs', 'Batch #E18 • Exp N/A', '₹3,240', 'Low Stock'),
    ('INV-105', 'King Bed Frame', 'Furniture', 'Main Store', '8 Unit', 'Batch #F02 • Exp N/A', '₹1,44,000', 'In Stock'),
    ('INV-106', 'PVC Pipe & Sealant', 'Maintenance supplies', 'Maintenance Store', '24 Set', 'Batch #M11 • 05/2028', '₹7,200', 'In Stock'),
    ('INV-107', 'Key Card Envelopes', 'Stationery', 'Front Desk Store', '450 Pcs', 'Batch #S04 • Exp N/A', '₹2,250', 'In Stock'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final fieldFill = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);

    final filtered = _items.where((e) {
      final storeOk = _selectedStore == 'All Stores' || e.$4 == _selectedStore;
      final catOk = _selectedCategory == 'All' || e.$3 == _selectedCategory;
      final alertOk = _activeFeature != 7 || e.$8 == 'Low Stock';
      return storeOk && catOk && alertOk;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          InventoryKpiStrip(cardBg: cardBg, isDark: isDark),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 220,
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedStore,
                        isDense: true,
                        decoration: InputDecoration(
                          labelText: 'Store / Department',
                          filled: true,
                          fillColor: fieldFill,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                        ),
                        items: _stores.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12.5)))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedStore = v);
                        },
                      ),
                    ),
                    SizedBox(
                      width: 230,
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        isDense: true,
                        decoration: InputDecoration(
                          labelText: 'Category',
                          filled: true,
                          fillColor: fieldFill,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                        ),
                        items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 12.5)))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedCategory = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List.generate(_features.length, (i) {
                    final sel = _activeFeature == i;
                    return InkWell(
                      onTap: () => setState(() => _activeFeature = i),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                        decoration: BoxDecoration(
                          color: sel ? const Color(0xFF0F172A) : fieldFill,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: sel ? const Color(0xFF0F172A) : borderColor),
                        ),
                        child: Text(
                          _features[i],
                          style: TextStyle(fontSize: 11.5, fontWeight: sel ? FontWeight.w600 : FontWeight.w500, color: sel ? Colors.white : null),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_features[_activeFeature]} (${filtered.length})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(fieldFill),
                    headingRowHeight: 40,
                    dataRowMinHeight: 50,
                    dataRowMaxHeight: 50,
                    columns: const [
                      DataColumn(label: Text('CODE', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('ITEM NAME', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('CATEGORY', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('STORE', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('STOCK / UNIT', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('BATCH & EXPIRY', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('VALUATION', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('STATUS', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                    ],
                    rows: filtered.map((e) {
                      final low = e.$8 == 'Low Stock';
                      final color = low ? const Color(0xFFD97706) : const Color(0xFF16A34A);
                      return DataRow(cells: [
                        DataCell(Text(e.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5))),
                        DataCell(Text(e.$2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5))),
                        DataCell(Text(e.$3, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)))),
                        DataCell(Text(e.$4, style: const TextStyle(fontSize: 12))),
                        DataCell(Text(e.$5, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5))),
                        DataCell(Text(e.$6, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)))),
                        DataCell(Text(e.$7, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5))),
                        DataCell(Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                          child: Text(e.$8, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
                        )),
                      ]);
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.inventory_2_rounded, size: 22, color: Color(0xFF1D4ED8)),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Inventory Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                Text('Multi-store stock, batch tracking, audits & department consumption', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ],
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Stock Transfer initiated'))),
              icon: const Icon(Icons.swap_horiz_rounded, size: 17),
              label: const Text('Stock Transfer', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Stock In / Out recorded'))),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('Stock In / Out', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
            ),
          ],
        ),
      ],
    );
  }
}
