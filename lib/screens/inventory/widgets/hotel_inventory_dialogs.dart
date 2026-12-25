import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../models/hotel_inventory_models.dart';
import '../services/hotel_inventory_service.dart';

/// Shared read-only date picker field for optional expiry dates (YYYY-MM-DD).
class ExpiryDateField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onChanged;

  const ExpiryDateField({super.key, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: true,
      onTap: () async {
        final initial = DateTime.tryParse(controller.text.trim()) ?? DateTime.now().add(const Duration(days: 180));
        final picked = await showDatePicker(
          context: context,
          initialDate: initial,
          firstDate: DateTime.now().subtract(const Duration(days: 30)),
          lastDate: DateTime(2040),
        );
        if (picked != null) {
          controller.text = picked.toIso8601String().split('T').first;
          onChanged();
        }
      },
      decoration: InputDecoration(
        labelText: 'Expiry Date (opt)',
        hintText: 'Select date',
        border: const OutlineInputBorder(),
        isDense: true,
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(icon: const Icon(Icons.close_rounded, size: 16), onPressed: () { controller.clear(); onChanged(); })
            : const Icon(Icons.calendar_today_rounded, size: 16),
      ),
    );
  }
}

class HotelInventoryDialogs {
  static Future<void> showItemDialog(
    BuildContext context, {
    required String propertyId,
    required HotelInventoryState state,
    InventoryItem? existing,
    required VoidCallback onSaved,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final codeCtrl = TextEditingController(text: existing?.itemCode ?? '');
    final stockCtrl = TextEditingController(text: existing != null ? '${existing.currentStock}' : '0');
    final minCtrl = TextEditingController(text: existing != null ? '${existing.minStock}' : '10');
    final costCtrl = TextEditingController(text: existing != null ? '${existing.unitCost}' : '0');
    final batchCtrl = TextEditingController(text: existing?.batchNumber ?? '');
    final expCtrl = TextEditingController(text: existing?.expiryDate ?? '');
    String? storeId = existing?.storeId ?? (state.stores.isNotEmpty ? state.stores.first.id : null);
    String category = existing?.category ?? (state.categories.isNotEmpty ? state.categories.first.name : 'Toiletries');
    String unit = existing?.unit ?? (state.units.isNotEmpty ? state.units.first.shortCode : 'Pcs');
    String? err;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(existing == null ? 'Add Inventory Item' : 'Edit ${existing.name}'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                  Row(children: [
                    Expanded(flex: 2, child: TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Item Name *', hintText: 'e.g. Bath Soap', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Code (opt)', hintText: 'ITM-101', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        isExpanded: true,
                        initialValue: state.stores.any((s) => s.id == storeId) ? storeId : null,
                        decoration: const InputDecoration(labelText: 'Store', border: OutlineInputBorder(), isDense: true),
                        items: state.stores.map((s) => DropdownMenuItem<String?>(value: s.id, child: Text(s.name))).toList(),
                        onChanged: (v) => setS(() => storeId = v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: state.categories.any((c) => c.name == category) ? category : null,
                        decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder(), isDense: true),
                        items: state.categories.map((c) => DropdownMenuItem(value: c.name, child: Text(c.name))).toList(),
                        onChanged: (v) { if (v != null) setS(() => category = v); },
                      ),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: state.units.any((u) => u.shortCode == unit) ? unit : null,
                        decoration: const InputDecoration(labelText: 'Unit', border: OutlineInputBorder(), isDense: true),
                        items: state.units.map((u) => DropdownMenuItem(value: u.shortCode, child: Text('${u.shortCode} (${u.name})'))).toList(),
                        onChanged: (v) { if (v != null) setS(() => unit = v); },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Current Stock', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: minCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Min Stock', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Unit Cost (₹)', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: batchCtrl, decoration: const InputDecoration(labelText: 'Batch # (opt)', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: ExpiryDateField(controller: expCtrl, onChanged: () => setS(() {}))),
                  ]),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (nameCtrl.text.trim().isEmpty) { setS(() => err = 'Item Name is required.'); return; }
                      setS(() { saving = true; err = null; });
                      try {
                        final payload = <String, dynamic>{
                          'property_id': propertyId,
                          'store_id': storeId,
                          if (codeCtrl.text.trim().isNotEmpty) 'item_code': codeCtrl.text.trim(),
                          'name': nameCtrl.text.trim(),
                          'category': category,
                          'unit': unit,
                          'current_stock': double.tryParse(stockCtrl.text.trim()) ?? 0,
                          'min_stock': double.tryParse(minCtrl.text.trim()) ?? 0,
                          'unit_cost': double.tryParse(costCtrl.text.trim()) ?? 0,
                          if (batchCtrl.text.trim().isNotEmpty) 'batch_number': batchCtrl.text.trim(),
                          if (expCtrl.text.trim().isNotEmpty) 'expiry_date': expCtrl.text.trim(),
                        };
                        if (existing == null) {
                          await HotelInventoryService.createItem(payload);
                        } else {
                          await HotelInventoryService.updateItem(existing.id, payload);
                        }
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelInventoryService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Save Item'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showMovementDialog(
    BuildContext context, {
    required String propertyId,
    required HotelInventoryState state,
    required VoidCallback onSaved,
  }) async {
    if (state.items.isEmpty) return;
    String itemId = state.items.first.id;
    String type = 'IN';
    final qtyCtrl = TextEditingController(text: '10');
    final costCtrl = TextEditingController(text: '${state.items.first.unitCost}');
    final deptCtrl = TextEditingController(text: 'Housekeeping');
    final notesCtrl = TextEditingController();
    String? err;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Stock In / Stock Out'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: itemId,
                  decoration: const InputDecoration(labelText: 'Item', border: OutlineInputBorder(), isDense: true),
                  items: state.items.map((i) => DropdownMenuItem(value: i.id, child: Text('${i.name} (${i.storeName} • ${i.currentStock} ${i.unit})'))).toList(),
                  onChanged: (v) { if (v != null) setS(() => itemId = v); },
                ),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: type,
                      decoration: const InputDecoration(labelText: 'Type', border: OutlineInputBorder(), isDense: true),
                      items: const [DropdownMenuItem(value: 'IN', child: Text('Stock IN')), DropdownMenuItem(value: 'OUT', child: Text('Stock OUT'))],
                      onChanged: (v) { if (v != null) setS(() => type = v); },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder(), isDense: true))),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Unit Cost (₹)', border: OutlineInputBorder(), isDense: true))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: deptCtrl, decoration: const InputDecoration(labelText: 'Department', border: OutlineInputBorder(), isDense: true))),
                ]),
                const SizedBox(height: 10),
                TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes / Ref', border: OutlineInputBorder(), isDense: true)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (fromId == toId) { setS(() => err = 'Source and destination stores must be different.'); return; }
                      setS(() { saving = true; err = null; });
                      try {
                        final item = state.items.firstWhere((i) => i.id == itemId);
                        await HotelInventoryService.createMovement({
                          'property_id': propertyId,
                          'item_id': itemId,
                          'store_id': item.storeId,
                          'movement_type': type,
                          'quantity': double.tryParse(qtyCtrl.text.trim()) ?? 0,
                          'unit_cost': double.tryParse(costCtrl.text.trim()) ?? item.unitCost,
                          'department': deptCtrl.text.trim(),
                          if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
                        });
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelInventoryService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Submit'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showTransferDialog(
    BuildContext context, {
    required String propertyId,
    required HotelInventoryState state,
    required VoidCallback onSaved,
  }) async {
    if (state.items.isEmpty || state.stores.length < 2) return;
    String itemId = state.items.first.id;
    String fromId = state.items.first.storeId ?? state.stores.first.id;
    String toId = state.stores.firstWhere((s) => s.id != fromId, orElse: () => state.stores.last).id;
    final qtyCtrl = TextEditingController(text: '5');
    final notesCtrl = TextEditingController();
    String? err;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Inter-Store Stock Transfer'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: itemId,
                  decoration: const InputDecoration(labelText: 'Item', border: OutlineInputBorder(), isDense: true),
                  items: state.items.map((i) => DropdownMenuItem(value: i.id, child: Text('${i.name} (${i.currentStock} ${i.unit})'))).toList(),
                  onChanged: (v) { if (v != null) setS(() => itemId = v); },
                ),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: fromId,
                      decoration: const InputDecoration(labelText: 'From Store', border: OutlineInputBorder(), isDense: true),
                      items: state.stores.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setS(() {
                            fromId = v;
                            if (toId == fromId) {
                              toId = state.stores.firstWhere((s) => s.id != fromId, orElse: () => state.stores.first).id;
                            }
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      key: ValueKey('to_store_$fromId'),
                      initialValue: toId == fromId
                          ? state.stores.firstWhere((s) => s.id != fromId, orElse: () => state.stores.first).id
                          : toId,
                      decoration: const InputDecoration(labelText: 'To Store', border: OutlineInputBorder(), isDense: true),
                      items: state.stores.map((s) {
                        final isSource = s.id == fromId;
                        return DropdownMenuItem(
                          value: s.id,
                          enabled: !isSource,
                          child: Text(
                            isSource ? '${s.name} (Source)' : s.name,
                            style: isSource ? const TextStyle(color: Color(0xFF94A3B8)) : null,
                          ),
                        );
                      }).toList(),
                      onChanged: (v) { if (v != null && v != fromId) setS(() => toId = v); },
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder(), isDense: true)),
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
                      if (fromId == toId) { setS(() => err = 'Source and destination stores must be different.'); return; }
                      setS(() { saving = true; err = null; });
                      try {
                        await HotelInventoryService.createTransfer({
                          'property_id': propertyId,
                          'item_id': itemId,
                          'from_store_id': fromId,
                          'to_store_id': toId,
                          'quantity': double.tryParse(qtyCtrl.text.trim()) ?? 0,
                          if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
                        });
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelInventoryService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Transferring...' : 'Transfer'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showSimpleFormDialog(
    BuildContext context, {
    required String title,
    required List<({String key, String label, String initial})> fields,
    required Future<void> Function(Map<String, String> values) onSubmit,
  }) async {
    final ctrls = {for (final f in fields) f.key: TextEditingController(text: f.initial)};
    String? err;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                ...fields.map((f) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TextField(controller: ctrls[f.key], decoration: InputDecoration(labelText: f.label, border: const OutlineInputBorder(), isDense: true)),
                    )),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (fromId == toId) { setS(() => err = 'Source and destination stores must be different.'); return; }
                      setS(() { saving = true; err = null; });
                      try {
                        await onSubmit({for (final e in ctrls.entries) e.key: e.value.text.trim()});
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                      } catch (e) {
                        setS(() { saving = false; err = HotelInventoryService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
