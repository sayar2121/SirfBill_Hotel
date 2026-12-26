import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../models/hotel_inventory_models.dart';
import '../services/hotel_inventory_service.dart';
import 'hotel_inventory_dialogs.dart';

/// Dialogs with Item selection for Batch & Expiry, Wastage Tracking, Physical Audit, and Dept Consumption.
class HotelInventoryOpsDialogs {
  static Widget _itemDropdown(
    List<InventoryItem> items,
    String itemId,
    ValueChanged<InventoryItem> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: itemId,
      decoration: const InputDecoration(labelText: 'Select Product / Item *', border: OutlineInputBorder(), isDense: true),
      items: items
          .map((i) => DropdownMenuItem(
                value: i.id,
                child: Text('${i.name} (${i.storeName}) • ${i.currentStock.toStringAsFixed(0)} ${i.unit}', overflow: TextOverflow.ellipsis),
              ))
          .toList(),
      onChanged: (v) {
        if (v == null) return;
        final it = items.where((i) => i.id == v).firstOrNull;
        if (it != null) onChanged(it);
      },
    );
  }

  static Future<void> showBatchDialog(
    BuildContext context, {
    required String propertyId,
    required HotelInventoryState state,
    required VoidCallback onSaved,
  }) async {
    if (state.items.isEmpty) return;
    var item = state.items.first;
    final batchCtrl = TextEditingController(text: 'B-${DateTime.now().millisecondsSinceEpoch % 10000}');
    final qtyCtrl = TextEditingController(text: '25');
    final costCtrl = TextEditingController(text: '${item.unitCost}');
    final expCtrl = TextEditingController(text: DateTime.now().add(const Duration(days: 365)).toIso8601String().split('T').first);
    String? err;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add Batch & Expiry'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                _itemDropdown(state.items, item.id, (it) => setS(() {
                  item = it;
                  costCtrl.text = '${it.unitCost}';
                })),
                const SizedBox(height: 10),
                TextField(controller: batchCtrl, decoration: const InputDecoration(labelText: 'Batch Number *', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity *', border: OutlineInputBorder(), isDense: true))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Unit Cost (₹)', border: OutlineInputBorder(), isDense: true))),
                ]),
                const SizedBox(height: 10),
                ExpiryDateField(controller: expCtrl, onChanged: () => setS(() {})),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                      if (batchCtrl.text.trim().isEmpty || qty <= 0) {
                        setS(() => err = 'Batch number and valid quantity required.');
                        return;
                      }
                      setS(() { saving = true; err = null; });
                      try {
                        await HotelInventoryService.createBatch({
                          'property_id': propertyId,
                          'item_id': item.id,
                          'store_id': item.storeId,
                          'batch_number': batchCtrl.text.trim(),
                          'quantity': qty,
                          'unit_cost': double.tryParse(costCtrl.text.trim()) ?? 0,
                          if (expCtrl.text.trim().isNotEmpty) 'expiry_date': expCtrl.text.trim(),
                          'received_date': DateTime.now().toIso8601String().split('T').first,
                        });
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelInventoryService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Save Batch'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showWastageDialog(
    BuildContext context, {
    required String propertyId,
    required HotelInventoryState state,
    required VoidCallback onSaved,
  }) async {
    if (state.items.isEmpty) return;
    var item = state.items.first;
    final qtyCtrl = TextEditingController(text: '1');
    final reasonCtrl = TextEditingController(text: 'Expired / Damaged');
    final costCtrl = TextEditingController(text: '${item.unitCost}');
    final notesCtrl = TextEditingController();
    String? err;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Log Wastage'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                _itemDropdown(state.items, item.id, (it) => setS(() {
                  item = it;
                  final q = double.tryParse(qtyCtrl.text.trim()) ?? 1;
                  costCtrl.text = (it.unitCost * q).toStringAsFixed(2);
                })),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: qtyCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setS(() {
                        final q = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                        costCtrl.text = (item.unitCost * q).toStringAsFixed(2);
                      }),
                      decoration: const InputDecoration(labelText: 'Wasted Qty *', border: OutlineInputBorder(), isDense: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Wastage Cost (₹)', border: OutlineInputBorder(), isDense: true))),
                ]),
                const SizedBox(height: 10),
                TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'Reason *', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes (opt)', border: OutlineInputBorder(), isDense: true)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                      if (qty <= 0 || reasonCtrl.text.trim().isEmpty) {
                        setS(() => err = 'Valid quantity and reason required.');
                        return;
                      }
                      setS(() { saving = true; err = null; });
                      try {
                        await HotelInventoryService.createWastage({
                          'property_id': propertyId,
                          'item_id': item.id,
                          'store_id': item.storeId,
                          'quantity': qty,
                          'reason': reasonCtrl.text.trim(),
                          'wastage_cost': double.tryParse(costCtrl.text.trim()) ?? 0,
                          if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
                        });
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelInventoryService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Log Wastage'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showAuditDialog(
    BuildContext context, {
    required String propertyId,
    required HotelInventoryState state,
    required VoidCallback onSaved,
  }) async {
    if (state.items.isEmpty) return;
    var item = state.items.first;
    final physCtrl = TextEditingController(text: '${item.currentStock}');
    final notesCtrl = TextEditingController(text: 'Routine audit');
    String? err;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('New Physical Stock Audit'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                _itemDropdown(state.items, item.id, (it) => setS(() {
                  item = it;
                  physCtrl.text = '${it.currentStock}';
                })),
                const SizedBox(height: 8),
                Text('System Stock: ${item.currentStock.toStringAsFixed(0)} ${item.unit}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1D4ED8))),
                const SizedBox(height: 10),
                TextField(controller: physCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Physical Count Qty *', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes', border: OutlineInputBorder(), isDense: true)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      final phys = double.tryParse(physCtrl.text.trim());
                      if (phys == null || phys < 0) {
                        setS(() => err = 'Valid physical count required.');
                        return;
                      }
                      setS(() { saving = true; err = null; });
                      try {
                        await HotelInventoryService.createAudit({
                          'property_id': propertyId,
                          'store_id': item.storeId,
                          'audit_date': DateTime.now().toIso8601String().split('T').first,
                          'items': [
                            {'item_id': item.id, 'system_qty': item.currentStock, 'physical_qty': phys, 'variance': phys - item.currentStock, 'notes': notesCtrl.text.trim()}
                          ],
                          'auto_adjust': true,
                        });
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelInventoryService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Submit Audit'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showConsumptionDialog(
    BuildContext context, {
    required String propertyId,
    required HotelInventoryState state,
    required VoidCallback onSaved,
  }) async {
    if (state.items.isEmpty) return;
    var item = state.items.first;
    final deptCtrl = TextEditingController(text: 'Housekeeping');
    final qtyCtrl = TextEditingController(text: '2');
    final notesCtrl = TextEditingController(text: 'Daily issue');
    String? err;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Record Dept Consumption'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                _itemDropdown(state.items, item.id, (it) => setS(() => item = it)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextField(controller: deptCtrl, decoration: const InputDecoration(labelText: 'Department *', border: OutlineInputBorder(), isDense: true))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity *', border: OutlineInputBorder(), isDense: true))),
                ]),
                const SizedBox(height: 10),
                TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes', border: OutlineInputBorder(), isDense: true)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                      if (qty <= 0 || deptCtrl.text.trim().isEmpty) {
                        setS(() => err = 'Valid department and quantity required.');
                        return;
                      }
                      setS(() { saving = true; err = null; });
                      try {
                        await HotelInventoryService.createConsumption({
                          'property_id': propertyId,
                          'item_id': item.id,
                          'store_id': item.storeId,
                          'department': deptCtrl.text.trim(),
                          'quantity': qty,
                          'notes': notesCtrl.text.trim(),
                        });
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelInventoryService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Log Consumption'),
            ),
          ],
        ),
      ),
    );
  }
}
