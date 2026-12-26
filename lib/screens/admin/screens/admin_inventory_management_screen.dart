import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_inventory_provider.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/hotel_purchase_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../../../widgets/building_scope_filter.dart';
import '../../../widgets/module_screen_header.dart';
import '../../inventory/widgets/hotel_inventory_detail_panels.dart';
import '../../inventory/widgets/hotel_inventory_transfer_table.dart';

/// Admin-only Inventory Management screen showing combined or building-wise stock, PO history, consumption & transfers.
class AdminInventoryManagementScreen extends ConsumerStatefulWidget {
  const AdminInventoryManagementScreen({super.key});

  @override
  ConsumerState<AdminInventoryManagementScreen> createState() => _AdminInventoryManagementScreenState();
}

class _AdminInventoryManagementScreenState extends ConsumerState<AdminInventoryManagementScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(hotelInventoryProvider.notifier).ensureLoaded();
      ref.read(hotelPurchaseProvider.notifier).ensureLoaded();
    });
  }

  void _refreshAll() {
    ref.read(hotelInventoryProvider.notifier).loadAll();
    ref.read(hotelPurchaseProvider.notifier).loadAll();
  }

  @override
  Widget build(BuildContext context) {
    final propCtx = ref.watch(hotelPropertyContextProvider);
    final inv = ref.watch(hotelInventoryProvider);
    final pur = ref.watch(hotelPurchaseProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final loading = (inv.loading && !inv.initialized) || (pur.loading && !pur.initialized);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleScreenHeader(
            icon: Icons.inventory_2_rounded,
            title: 'Inventory Management',
            subtitle: 'Combined & building-wise stock, order history, consumption & transfers',
            actions: [
              BuildingScopeFilter(
                propCtx: propCtx,
                selectedBuildingId: inv.selectedBuildingId,
                onChanged: (bid) {
                  ref.read(hotelInventoryProvider.notifier).setBuilding(bid);
                  ref.read(hotelPurchaseProvider.notifier).setBuilding(bid);
                },
                width: 195,
              ),
              OutlinedButton.icon(
                onPressed: (inv.loading || pur.loading) ? null : _refreshAll,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Refresh'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (loading)
            const Column(
              children: [
                AppKpiStripSkeleton(count: 4),
                SizedBox(height: 16),
                AppTableSkeleton(rows: 6, columns: 6),
              ],
            )
          else ...[
            _buildKpis(inv, pur, cardBg, border, isDark),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                'Stock & Stores (${inv.items.length})',
                'Order History (${pur.orders.length})',
                'Consumption (${inv.consumption.length})',
                'Stock Transfers (${inv.transfers.length})',
              ].asMap().entries.map((e) {
                final sel = _tab == e.key;
                return ChoiceChip(
                  label: Text(e.value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? Colors.white : null)),
                  selected: sel,
                  selectedColor: const Color(0xFF0F172A),
                  onSelected: (_) => setState(() => _tab = e.key),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            if (_tab == 0)
              _buildStockTable(inv, propCtx.propertyId, cardBg, border, isDark)
            else if (_tab == 1)
              _buildOrdersTable(pur, cardBg, border, isDark)
            else if (_tab == 2)
              _buildConsumptionTable(inv, cardBg, border, isDark)
            else
              InventoryTransfersTable(
                propertyId: propCtx.propertyId,
                state: inv,
                isDark: isDark,
                cardBg: cardBg,
                borderColor: border,
                onRefresh: _refreshAll,
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildKpis(dynamic inv, dynamic pur, Color cardBg, Color border, bool isDark) {
    final kpis = [
      ('Total Items', '${inv.stats.totalItems}', Icons.inventory_2_rounded, const Color(0xFF1D4ED8)),
      ('Stock Valuation', '₹${inv.stats.totalValuation.toStringAsFixed(0)}', Icons.currency_rupee_rounded, const Color(0xFF7C3AED)),
      ('Purchase Orders', '${pur.orders.length}', Icons.shopping_cart_outlined, const Color(0xFF0F766E)),
      ('Stock Transfers', '${inv.transfers.length}', Icons.swap_horiz_rounded, const Color(0xFFD97706)),
    ];
    return LayoutBuilder(builder: (_, c) {
      final cols = c.maxWidth >= 900 ? 4 : (c.maxWidth >= 460 ? 2 : 1);
      final w = (c.maxWidth - 12 * (cols - 1)) / cols;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: kpis.map((k) => SizedBox(
          width: w,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
            child: Row(
              children: [
                CircleAvatar(radius: 18, backgroundColor: k.$4.withValues(alpha: 0.12), child: Icon(k.$3, color: k.$4, size: 18)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(k.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      Text(k.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        )).toList(),
      );
    });
  }

  Widget _shell(String title, Color cardBg, Color border, bool isDark, List<DataColumn> cols, List<DataRow> rows) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 28), child: Center(child: Text('No records found.')))
          else
            LayoutBuilder(
              builder: (_, c) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: c.maxWidth),
                  child: DataTable(
                    showCheckboxColumn: false,
                    headingRowColor: WidgetStateProperty.all(isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                    columns: cols,
                    rows: rows,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStockTable(dynamic inv, String propId, Color cardBg, Color border, bool isDark) => _shell(
        'Stock & Stores (${inv.items.length})',
        cardBg,
        border,
        isDark,
        const [
          DataColumn(label: Text('CODE')),
          DataColumn(label: Text('ITEM')),
          DataColumn(label: Text('BUILDING / STORE')),
          DataColumn(label: Text('DEPT')),
          DataColumn(label: Text('STOCK')),
          DataColumn(label: Text('VALUATION')),
          DataColumn(label: Text('STATUS')),
        ],
        (inv.items as List).map((e) => DataRow(
          onSelectChanged: (_) => showInventoryItemDetailPanel(context, item: e, propertyId: propId, state: inv, onMutated: _refreshAll),
          cells: [
            DataCell(Text(e.itemCode, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
            DataCell(Text(e.name, style: const TextStyle(fontWeight: FontWeight.w600))),
            DataCell(Text('${(e.buildingName ?? '').isNotEmpty ? '${e.buildingName} • ' : ''}${e.storeName}')),
            DataCell(Text(e.department)),
            DataCell(Text('${e.currentStock.toStringAsFixed(0)} ${e.unit}')),
            DataCell(Text('₹${e.valuation.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700))),
            DataCell(Text(e.status, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
          ],
        )).toList(),
      );

  Widget _buildOrdersTable(dynamic pur, Color cardBg, Color border, bool isDark) => _shell(
        'Purchase Order History (${pur.orders.length})',
        cardBg,
        border,
        isDark,
        const [
          DataColumn(label: Text('PO #')),
          DataColumn(label: Text('VENDOR')),
          DataColumn(label: Text('CATEGORY')),
          DataColumn(label: Text('DATE')),
          DataColumn(label: Text('TOTAL')),
          DataColumn(label: Text('STATUS')),
        ],
        (pur.orders as List).map((po) {
          final vName = po.vendorName.isNotEmpty ? po.vendorName : '-';
          return DataRow(cells: [
            DataCell(Text(po.poNumber, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
            DataCell(Text(vName)),
            DataCell(Text(po.category.isEmpty ? '-' : po.category)),
            DataCell(Text(po.orderDate)),
            DataCell(Text('₹${po.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700))),
            DataCell(Text(po.status, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
          ]);
        }).toList(),
      );

  Widget _buildConsumptionTable(dynamic inv, Color cardBg, Color border, bool isDark) => _shell(
        'Department Consumption (${inv.consumption.length})',
        cardBg,
        border,
        isDark,
        const [
          DataColumn(label: Text('DEPARTMENT')),
          DataColumn(label: Text('ITEM')),
          DataColumn(label: Text('QUANTITY')),
          DataColumn(label: Text('STORE')),
          DataColumn(label: Text('DATE')),
        ],
        (inv.consumption as List<Map<String, dynamic>>).map((c) => DataRow(cells: [
          DataCell(Text((c['department'] ?? '-').toString(), style: const TextStyle(fontWeight: FontWeight.w600))),
          DataCell(Text((c['item_name'] ?? '-').toString())),
          DataCell(Text('${c['quantity'] ?? 0}')),
          DataCell(Text((c['store_name'] ?? '-').toString())),
          DataCell(Text((c['created_at'] ?? '-').toString().split('T').first)),
        ])).toList(),
      );
}
