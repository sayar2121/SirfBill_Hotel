import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../models/hotel_inventory_models.dart';
import '../services/hotel_inventory_service.dart';
import 'hotel_inventory_item_dialog.dart';
import 'hotel_inventory_transfer_dialog.dart';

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
  }) =>
      showInventoryItemDialog(context, propertyId: propertyId, state: state, existing: existing, onSaved: onSaved);

  static Future<void> showCategoryDialog(
    BuildContext context, {
    required String propertyId,
    required VoidCallback onSaved,
  }) async {
    await showSimpleFormDialog(
      context,
      title: 'Create Item Category',
      fields: [
        (key: 'name', label: 'Category Name *', initial: ''),
        (key: 'description', label: 'Description (opt)', initial: ''),
      ],
      onSubmit: (v) async {
        final name = (v['name'] ?? '').trim();
        if (name.isEmpty) throw Exception('Category name is required.');
        await HotelInventoryService.createCategory({
          'property_id': propertyId,
          'name': name,
          if ((v['description'] ?? '').trim().isNotEmpty) 'description': v['description']!.trim(),
        });
        onSaved();
      },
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
  }) =>
      showInventoryTransferDialog(context, propertyId: propertyId, state: state, onSaved: onSaved);

  static Future<void> showAdjustmentDialog(
    BuildContext context, {
    required String propertyId,
    required HotelInventoryState state,
    required VoidCallback onSaved,
  }) async {
    if (state.items.isEmpty) return;
    String itemId = state.items.first.id;
    final qtyCtrl = TextEditingController(text: '${state.items.first.currentStock}');
    final reasonCtrl = TextEditingController(text: 'Physical count correction');
    final notesCtrl = TextEditingController();
    String? err;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final selectedItem = state.items.where((i) => i.id == itemId).firstOrNull ?? state.items.first;
          return AlertDialog(
            title: const Text('Stock Adjustment'),
            content: SizedBox(
              width: 440,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: itemId,
                    decoration: const InputDecoration(labelText: 'Select Item *', border: OutlineInputBorder(), isDense: true),
                    items: state.items
                        .map((i) => DropdownMenuItem(value: i.id, child: Text('${i.name} (${i.storeName}) • Curr: ${i.currentStock.toStringAsFixed(0)} ${i.unit}', overflow: TextOverflow.ellipsis)))
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      final it = state.items.where((i) => i.id == v).firstOrNull;
                      setS(() {
                        itemId = v;
                        if (it != null) qtyCtrl.text = '${it.currentStock}';
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  Text('Current System Stock: ${selectedItem.currentStock.toStringAsFixed(0)} ${selectedItem.unit}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1D4ED8))),
                  const SizedBox(height: 10),
                  TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'New Adjusted Qty *', border: OutlineInputBorder(), isDense: true)),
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
                        final adj = double.tryParse(qtyCtrl.text.trim());
                        if (adj == null || adj < 0 || reasonCtrl.text.trim().isEmpty) {
                          setS(() => err = 'Enter a valid non-negative quantity and reason.');
                          return;
                        }
                        setS(() { saving = true; err = null; });
                        try {
                          await HotelInventoryService.createAdjustment({
                            'property_id': propertyId,
                            'item_id': selectedItem.id,
                            'store_id': selectedItem.storeId,
                            'adjusted_qty': adj,
                            'reason': reasonCtrl.text.trim(),
                            if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
                          });
                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);
                          onSaved();
                        } catch (e) {
                          setS(() { saving = false; err = HotelInventoryService.extractError(e); });
                        }
                      },
                child: Text(saving ? 'Saving...' : 'Apply Adjustment'),
              ),
            ],
          );
        },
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

  static Future<void> showCreateStoreDialog(
    BuildContext context, {
    required String propertyId,
    required HotelInventoryState state,
    required VoidCallback onSaved,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final propCtx = container.read(hotelPropertyContextProvider);
    final buildings = propCtx.buildings;
    String? buildingId = propCtx.isBuildingRestricted
        ? propCtx.lockedBuildingId
        : (state.selectedBuildingId != null && buildings.any((b) => b['id']?.toString() == state.selectedBuildingId)
            ? state.selectedBuildingId
            : (buildings.isNotEmpty ? buildings.first['id']?.toString() : null));
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final deptCtrl = TextEditingController(text: 'Housekeeping');
    final mgrCtrl = TextEditingController();
    String? err;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Create Store'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                if (buildings.isNotEmpty) ...[
                  DropdownButtonFormField<String?>(
                    isExpanded: true,
                    initialValue: buildingId != null && buildings.any((b) => b['id']?.toString() == buildingId) ? buildingId : null,
                    decoration: InputDecoration(
                      labelText: propCtx.isBuildingRestricted ? 'Building (Locked)' : 'Building / Tower',
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      if (!propCtx.isBuildingRestricted) const DropdownMenuItem<String?>(value: null, child: Text('Property-Wide (All Buildings)')),
                      ...buildings.map((b) => DropdownMenuItem<String?>(value: b['id']?.toString(), child: Text((b['name'] ?? 'Building').toString(), overflow: TextOverflow.ellipsis))),
                    ],
                    onChanged: propCtx.isBuildingRestricted ? null : (v) => setS(() => buildingId = v),
                  ),
                  const SizedBox(height: 10),
                ],
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Store Name *', hintText: 'e.g., Tower 1 Linen Store', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Code *', hintText: 'e.g., T1-LIN', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                TextField(controller: deptCtrl, decoration: const InputDecoration(labelText: 'Department *', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                TextField(controller: mgrCtrl, decoration: const InputDecoration(labelText: 'Manager Name (opt)', border: OutlineInputBorder(), isDense: true)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (nameCtrl.text.trim().isEmpty || codeCtrl.text.trim().isEmpty) {
                        setS(() => err = 'Store Name and Code are required.');
                        return;
                      }
                      setS(() { saving = true; err = null; });
                      try {
                        await HotelInventoryService.createStore({
                          'property_id': propertyId,
                          if (buildingId != null && buildingId!.isNotEmpty) 'building_id': buildingId,
                          'name': nameCtrl.text.trim(),
                          'code': codeCtrl.text.trim(),
                          'department': deptCtrl.text.trim().isEmpty ? 'General' : deptCtrl.text.trim(),
                          if (mgrCtrl.text.trim().isNotEmpty) 'manager_name': mgrCtrl.text.trim(),
                        });
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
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
