import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../services/hotel_inventory_service.dart';
import 'hotel_inventory_detail_panels.dart';
import 'hotel_inventory_dialogs.dart';
import 'hotel_inventory_transfer_table.dart';

class HotelInventoryTabViews extends StatelessWidget {
  final int activeTab;
  final String propertyId;
  final HotelInventoryState state;
  final bool isDark;
  final Color cardBg;
  final Color borderColor;
  final VoidCallback onRefresh;

  const HotelInventoryTabViews({
    super.key,
    required this.activeTab,
    required this.propertyId,
    required this.state,
    required this.isDark,
    required this.cardBg,
    required this.borderColor,
    required this.onRefresh,
  });

  Widget _tableShell(BuildContext context, {required String title, Widget? trailing, required List<DataColumn> columns, required List<DataRow> rows, String emptyMsg = 'No records found.'}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700))),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 28), child: Center(child: Text(emptyMsg)))
          else
            LayoutBuilder(
              builder: (_, c) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: c.maxWidth),
                  child: DataTable(
                    showCheckboxColumn: false,
                    headingRowColor: WidgetStateProperty.all(isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                    columns: columns,
                    rows: rows,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
        child: Text(text, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c)),
      );

  Color _stockColor(String st) {
    final l = st.toLowerCase();
    if (l.contains('out')) return const Color(0xFFDC2626);
    if (l.contains('low')) return const Color(0xFFD97706);
    return const Color(0xFF16A34A);
  }

  @override
  Widget build(BuildContext context) {
    return switch (activeTab) {
      0 || 7 => _buildItemsTable(context, lowStockOnly: activeTab == 7),
      1 => _buildUnitsAndCats(context),
      2 => _buildStoresTable(context),
      3 => _buildMapTable(context, 'Stock In / Out Movements (${state.movements.length})', state.movements, ['item_name', 'movement_type', 'quantity', 'department', 'created_at']),
      4 => InventoryTransfersTable(
            propertyId: propertyId,
            state: state,
            isDark: isDark,
            cardBg: cardBg,
            borderColor: borderColor,
            onRefresh: onRefresh,
          ),
      5 => _buildMapTable(
          context,
          'Stock Adjustments (${state.adjustments.length})',
          state.adjustments,
          ['item_name', 'adjusted_qty', 'reason', 'notes', 'created_at'],
          trailing: OutlinedButton.icon(
            onPressed: state.items.isEmpty
                ? null
                : () => HotelInventoryDialogs.showSimpleFormDialog(
                      context,
                      title: 'New Stock Adjustment (${state.items.first.name})',
                      fields: [
                        (key: 'qty', label: 'Adjusted Qty', initial: '${state.items.first.currentStock}'),
                        (key: 'reason', label: 'Reason', initial: 'Physical count correction'),
                      ],
                      onSubmit: (v) async {
                        await HotelInventoryService.createAdjustment({
                          'property_id': propertyId,
                          'item_id': state.items.first.id,
                          'store_id': state.items.first.storeId,
                          'adjusted_qty': double.tryParse(v['qty'] ?? '0') ?? 0,
                          'reason': v['reason'] ?? 'Adjustment',
                        });
                        onRefresh();
                      },
                    ),
            icon: const Icon(Icons.tune_rounded, size: 15),
            label: const Text('Adjust Stock'),
          ),
        ),
      6 => _buildMapTable(
          context,
          'Batch & Expiry Tracking (${state.batches.length})',
          state.batches,
          ['item_name', 'batch_number', 'quantity', 'expiry_date', 'received_date'],
          trailing: state.items.isEmpty
              ? null
              : OutlinedButton.icon(
                  onPressed: () => HotelInventoryDialogs.showSimpleFormDialog(
                    context,
                    title: 'Add Batch (${state.items.first.name})',
                    fields: [
                      (key: 'batch', label: 'Batch Number *', initial: 'B-${DateTime.now().millisecondsSinceEpoch % 1000}'),
                      (key: 'qty', label: 'Quantity', initial: '25'),
                      (key: 'cost', label: 'Unit Cost (₹)', initial: '${state.items.first.unitCost}'),
                      (key: 'exp', label: 'Expiry (YYYY-MM-DD)', initial: DateTime.now().add(const Duration(days: 365)).toIso8601String().split('T').first),
                    ],
                    onSubmit: (v) async {
                      await HotelInventoryService.createBatch({
                        'property_id': propertyId,
                        'item_id': state.items.first.id,
                        'store_id': state.items.first.storeId,
                        'batch_number': v['batch'],
                        'quantity': double.tryParse(v['qty'] ?? '1') ?? 1,
                        'unit_cost': double.tryParse(v['cost'] ?? '0') ?? 0,
                        'expiry_date': v['exp'],
                        'received_date': DateTime.now().toIso8601String().split('T').first,
                      });
                      onRefresh();
                    },
                  ),
                  icon: const Icon(Icons.qr_code_2_rounded, size: 15),
                  label: const Text('Add Batch'),
                ),
        ),
      8 => _buildMapTable(
          context,
          'Wastage Tracking (${state.wastage.length})',
          state.wastage,
          ['item_name', 'quantity', 'reason', 'wastage_cost', 'created_at'],
          trailing: OutlinedButton.icon(
            onPressed: state.items.isEmpty
                ? null
                : () => HotelInventoryDialogs.showSimpleFormDialog(
                      context,
                      title: 'Log Wastage (${state.items.first.name})',
                      fields: [
                        (key: 'qty', label: 'Wasted Quantity', initial: '1'),
                        (key: 'reason', label: 'Reason', initial: 'Expired / Damaged'),
                        (key: 'cost', label: 'Wastage Cost (₹)', initial: '${state.items.first.unitCost}'),
                      ],
                      onSubmit: (v) async {
                        await HotelInventoryService.createWastage({
                          'property_id': propertyId,
                          'item_id': state.items.first.id,
                          'store_id': state.items.first.storeId,
                          'quantity': double.tryParse(v['qty'] ?? '1') ?? 1,
                          'reason': v['reason'] ?? 'Damaged',
                          'wastage_cost': double.tryParse(v['cost'] ?? '0') ?? 0,
                        });
                        onRefresh();
                      },
                    ),
            icon: const Icon(Icons.delete_sweep_outlined, size: 15),
            label: const Text('Log Wastage'),
          ),
        ),
      9 => _buildMapTable(
          context,
          'Physical Stock Audits (${state.audits.length})',
          state.audits,
          ['audit_date', 'store_name', 'total_items', 'variance_count', 'created_at'],
          trailing: state.items.isEmpty
              ? null
              : OutlinedButton.icon(
                  onPressed: () => HotelInventoryDialogs.showSimpleFormDialog(
                    context,
                    title: 'New Physical Audit (${state.items.first.name})',
                    fields: [
                      (key: 'phys', label: 'Physical Qty (System: ${state.items.first.currentStock})', initial: '${state.items.first.currentStock}'),
                      (key: 'notes', label: 'Notes', initial: 'Routine audit'),
                    ],
                    onSubmit: (v) async {
                      final it = state.items.first;
                      final phys = double.tryParse(v['phys'] ?? '${it.currentStock}') ?? it.currentStock;
                      await HotelInventoryService.createAudit({
                        'property_id': propertyId,
                        'store_id': it.storeId,
                        'audit_date': DateTime.now().toIso8601String().split('T').first,
                        'items': [
                          {'item_id': it.id, 'system_qty': it.currentStock, 'physical_qty': phys, 'variance': phys - it.currentStock, 'notes': v['notes'] ?? ''}
                        ],
                        'auto_adjust': true,
                      });
                      onRefresh();
                    },
                  ),
                  icon: const Icon(Icons.fact_check_outlined, size: 15),
                  label: const Text('New Audit'),
                ),
        ),
      10 => _buildValuationView(context),
      11 => _buildMapTable(
          context,
          'Department Consumption (${state.consumption.length})',
          state.consumption,
          ['department', 'item_name', 'quantity', 'store_name', 'created_at'],
          trailing: OutlinedButton.icon(
            onPressed: state.items.isEmpty
                ? null
                : () => HotelInventoryDialogs.showSimpleFormDialog(
                      context,
                      title: 'Record Dept Consumption (${state.items.first.name})',
                      fields: [
                        (key: 'dept', label: 'Department', initial: 'Housekeeping'),
                        (key: 'qty', label: 'Quantity', initial: '2'),
                        (key: 'notes', label: 'Notes', initial: 'Daily issue'),
                      ],
                      onSubmit: (v) async {
                        await HotelInventoryService.createConsumption({
                          'property_id': propertyId,
                          'item_id': state.items.first.id,
                          'store_id': state.items.first.storeId,
                          'department': v['dept'] ?? 'Housekeeping',
                          'quantity': double.tryParse(v['qty'] ?? '1') ?? 1,
                          'notes': v['notes'] ?? '',
                        });
                        onRefresh();
                      },
                    ),
            icon: const Icon(Icons.add_rounded, size: 15),
            label: const Text('Log Consumption'),
          ),
        ),
      _ => _buildItemsTable(context),
    };
  }

  Widget _buildItemsTable(BuildContext context, {bool lowStockOnly = false}) {
    final list = lowStockOnly ? state.lowStockAlerts : state.items;
    return _tableShell(
      context,
      title: '${lowStockOnly ? 'Minimum Stock Alerts' : 'Item Master'} (${list.length})',
      trailing: ElevatedButton.icon(
        onPressed: () => HotelInventoryDialogs.showItemDialog(context, propertyId: propertyId, state: state, onSaved: onRefresh),
        icon: const Icon(Icons.add_rounded, size: 16),
        label: const Text('Add Item'),
      ),
      columns: const [
        DataColumn(label: Text('CODE')),
        DataColumn(label: Text('ITEM NAME')),
        DataColumn(label: Text('CATEGORY')),
        DataColumn(label: Text('STORE')),
        DataColumn(label: Text('STOCK / UNIT')),
        DataColumn(label: Text('BATCH & EXPIRY')),
        DataColumn(label: Text('VALUATION')),
        DataColumn(label: Text('STATUS')),
        DataColumn(label: Text('ACTIONS')),
      ],
      rows: list.map((e) {
        final c = _stockColor(e.status);
        return DataRow(
          onSelectChanged: (_) => showInventoryItemDetailPanel(
            context,
            item: e,
            propertyId: propertyId,
            state: state,
            onMutated: onRefresh,
          ),
          cells: [
          DataCell(Text(e.itemCode, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
          DataCell(Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (e.fullPhotoUrl.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.network(e.fullPhotoUrl, width: 28, height: 28, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                ),
                const SizedBox(width: 8),
              ],
              Text(e.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
            ],
          )),
          DataCell(Text(e.category, style: const TextStyle(fontSize: 12))),
          DataCell(Text(e.storeName, style: const TextStyle(fontSize: 12))),
          DataCell(Text('${e.currentStock.toStringAsFixed(0)} ${e.unit} (Min ${e.minStock.toStringAsFixed(0)})', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
          DataCell(Text('Batch ${e.batchNumber ?? 'N/A'} • ${e.expiryDate ?? 'Exp N/A'}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)))),
          DataCell(Text('₹${e.valuation.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
          DataCell(_badge(e.status, c)),
          DataCell(Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(tooltip: 'Edit', icon: const Icon(Icons.edit_outlined, size: 17), onPressed: () => HotelInventoryDialogs.showItemDialog(context, propertyId: propertyId, state: state, existing: e, onSaved: onRefresh)),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline_rounded, size: 17, color: Color(0xFFDC2626)),
                onPressed: () async {
                  await HotelInventoryService.deleteItem(e.id);
                  onRefresh();
                },
              ),
            ],
          )),
        ]);
      }).toList(),
    );
  }

  Widget _buildStoresTable(BuildContext context) => _tableShell(
        context,
        title: 'Store Management (${state.stores.length})',
        trailing: ElevatedButton.icon(
          onPressed: () => HotelInventoryDialogs.showSimpleFormDialog(
            context,
            title: 'Create Store',
            fields: [
              (key: 'name', label: 'Store Name *', initial: ''),
              (key: 'code', label: 'Code *', initial: ''),
              (key: 'dept', label: 'Department', initial: 'Housekeeping'),
              (key: 'mgr', label: 'Manager Name (opt)', initial: ''),
            ],
            onSubmit: (v) async {
              await HotelInventoryService.createStore({
                'property_id': propertyId,
                'name': v['name'],
                'code': v['code'],
                'department': v['dept'],
                if ((v['mgr'] ?? '').isNotEmpty) 'manager_name': v['mgr'],
              });
              onRefresh();
            },
          ),
          icon: const Icon(Icons.add_business_outlined, size: 16),
          label: const Text('Add Store'),
        ),
        columns: const [DataColumn(label: Text('CODE')), DataColumn(label: Text('STORE NAME')), DataColumn(label: Text('DEPARTMENT')), DataColumn(label: Text('MANAGER')), DataColumn(label: Text('STATUS'))],
        rows: state.stores
            .map((s) => DataRow(
                  onSelectChanged: (_) => showInventoryStoreDetailPanel(context, store: s, onMutated: onRefresh),
                  cells: [
                  DataCell(Text(s.code, style: const TextStyle(fontWeight: FontWeight.w700))),
                  DataCell(Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                  DataCell(Text(s.department)),
                  DataCell(Text(s.managerName ?? '-')),
                  DataCell(_badge(s.isActive ? 'Active' : 'Inactive', s.isActive ? const Color(0xFF16A34A) : const Color(0xFF64748B))),
                ]))
            .toList(),
      );

  Widget _buildUnitsAndCats(BuildContext context) => Column(
        children: [
          _tableShell(
            context,
            title: 'Units (${state.units.length})',
            trailing: OutlinedButton.icon(
              onPressed: () => HotelInventoryDialogs.showSimpleFormDialog(
                context,
                title: 'Add Unit',
                fields: [(key: 'name', label: 'Unit Name', initial: ''), (key: 'code', label: 'Short Code', initial: '')],
                onSubmit: (v) async {
                  await HotelInventoryService.createUnit({'property_id': propertyId, 'name': v['name'], 'short_code': v['code']});
                  onRefresh();
                },
              ),
              icon: const Icon(Icons.add_rounded, size: 15),
              label: const Text('Add Unit'),
            ),
            columns: const [DataColumn(label: Text('SHORT CODE')), DataColumn(label: Text('UNIT NAME')), DataColumn(label: Text('ACTION'))],
            rows: state.units
                .map((u) => DataRow(cells: [
                      DataCell(Text(u.shortCode, style: const TextStyle(fontWeight: FontWeight.w700))),
                      DataCell(Text(u.name)),
                      DataCell(Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(tooltip: 'Edit', icon: const Icon(Icons.edit_outlined, size: 17), onPressed: () => showInventoryUnitDetailPanel(context, unit: u, propertyId: propertyId, onMutated: onRefresh)),
                          IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline, size: 17, color: Color(0xFFDC2626)), onPressed: () async { await HotelInventoryService.deleteUnit(u.id); onRefresh(); }),
                        ],
                      )),
                    ]))
                .toList(),
          ),
          const SizedBox(height: 16),
          _tableShell(
            context,
            title: 'Product Categories (${state.categories.length})',
            trailing: OutlinedButton.icon(
              onPressed: () => HotelInventoryDialogs.showSimpleFormDialog(
                context,
                title: 'Add Category',
                fields: [(key: 'name', label: 'Category Name', initial: ''), (key: 'desc', label: 'Description', initial: '')],
                onSubmit: (v) async {
                  await HotelInventoryService.createCategory({'property_id': propertyId, 'name': v['name'], 'description': v['desc']});
                  onRefresh();
                },
              ),
              icon: const Icon(Icons.add_rounded, size: 15),
              label: const Text('Add Category'),
            ),
            columns: const [DataColumn(label: Text('CATEGORY')), DataColumn(label: Text('DESCRIPTION')), DataColumn(label: Text('ACTION'))],
            rows: state.categories
                .map((c) => DataRow(cells: [
                      DataCell(Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700))),
                      DataCell(Text(c.description.isEmpty ? '-' : c.description)),
                      DataCell(IconButton(icon: const Icon(Icons.delete_outline, size: 17, color: Color(0xFFDC2626)), onPressed: () async { await HotelInventoryService.deleteCategory(c.id); onRefresh(); })),
                    ]))
                .toList(),
          ),
        ],
      );

  String _resolveMapValue(Map<String, dynamic> m, String key) {
    final raw = m[key];
    if (raw != null && raw.toString().trim().isNotEmpty) {
      final s = raw.toString().trim();
      if (key.contains('date') || key.endsWith('_at')) {
        return s.split('T').first;
      }
      return s;
    }
    if (key == 'item_name') {
      final id = m['item_id']?.toString();
      final match = state.items.where((i) => i.id == id).firstOrNull;
      if (match != null) return match.name;
    } else if (key == 'store_name') {
      final id = m['store_id']?.toString();
      final match = state.stores.where((s) => s.id == id).firstOrNull;
      if (match != null) return match.name;
    } else if (key == 'from_store_name') {
      final id = m['from_store_id']?.toString();
      final match = state.stores.where((s) => s.id == id).firstOrNull;
      if (match != null) return match.name;
    } else if (key == 'to_store_name') {
      final id = m['to_store_id']?.toString();
      final match = state.stores.where((s) => s.id == id).firstOrNull;
      if (match != null) return match.name;
    } else if (key == 'movement_type') {
      final t = m['type']?.toString();
      if (t != null && t.isNotEmpty) return t;
      final q = (m['quantity'] as num?) ?? 0;
      return q >= 0 ? 'IN' : 'OUT';
    } else if (key == 'category') {
      return 'Uncategorized';
    } else if (key == 'total_items' && m['items'] is List) {
      return '${(m['items'] as List).length}';
    } else if (key == 'variance_count' && m['items'] is List) {
      final vCount = (m['items'] as List).whereType<Map>().where((x) => ((x['variance'] as num?) ?? 0) != 0).length;
      return '$vCount';
    }
    return '-';
  }

  Widget _buildMapTable(BuildContext context, String title, List<Map<String, dynamic>> items, List<String> keys, {Widget? trailing}) => _tableShell(
        context,
        title: title,
        trailing: trailing,
        columns: keys.map((k) => DataColumn(label: Text(k.replaceAll('_', ' ').toUpperCase()))).toList(),
        rows: items.map((m) => DataRow(cells: keys.map((k) => DataCell(Text(_resolveMapValue(m, k), style: const TextStyle(fontSize: 12)))).toList())).toList(),
      );

  Widget _buildValuationView(BuildContext context) => Column(
        children: [
          _buildMapTable(context, 'Valuation by Store (Total: ₹${state.valuation.totalValuation.toStringAsFixed(0)})', state.valuation.byStore, ['store_name', 'item_count', 'valuation']),
          const SizedBox(height: 16),
          _buildMapTable(context, 'Valuation by Category', state.valuation.byCategory, ['category', 'item_count', 'valuation']),
        ],
      );
}
