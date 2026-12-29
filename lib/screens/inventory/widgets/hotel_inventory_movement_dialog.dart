import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../models/hotel_inventory_models.dart';
import '../services/hotel_inventory_service.dart';
import 'hotel_inventory_dialogs.dart';

/// Building- and store/department-scoped Stock In / Stock Out dialog.
Future<void> showInventoryMovementDialog(
  BuildContext context, {
  required String propertyId,
  required HotelInventoryState state,
  required VoidCallback onSaved,
}) async {
  if (state.items.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No inventory items found.')));
    return;
  }

  final container = ProviderScope.containerOf(context, listen: false);
  final propCtx = container.read(hotelPropertyContextProvider);
  final buildings = propCtx.buildings;
  final activeFilterBldId = propCtx.isBuildingRestricted ? propCtx.lockedBuildingId : state.selectedBuildingId;
  final isBuildingLocked = activeFilterBldId != null &&
      activeFilterBldId.isNotEmpty &&
      buildings.any((b) => b['id']?.toString() == activeFilterBldId);

  final firstItem = state.items.first;
  String? buildingId = isBuildingLocked
      ? activeFilterBldId
      : (firstItem.buildingId != null && buildings.any((b) => b['id']?.toString() == firstItem.buildingId)
          ? firstItem.buildingId
          : null);
  String? storeId = firstItem.storeId ?? (state.stores.isNotEmpty ? state.stores.first.id : null);
  String itemId = firstItem.id;
  String type = 'IN';

  final qtyCtrl = TextEditingController(text: '1');
  final costCtrl = TextEditingController(text: '${firstItem.unitCost}');
  final batchCtrl = TextEditingController();
  final expiryCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  String? err;
  bool saving = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        if (isBuildingLocked) buildingId = activeFilterBldId;

        List<InventoryStore> storesFor(String? bId) {
          List<InventoryStore> raw;
          if (bId == null || bId.isEmpty) {
            final shared = state.stores.where((s) => s.buildingId == null || s.buildingId!.isEmpty).toList();
            raw = shared.isNotEmpty ? shared : state.stores;
          } else {
            final exact = state.stores.where((s) => s.buildingId == bId).toList();
            raw = exact.isNotEmpty ? exact : state.stores.where((s) => s.buildingId == null || s.buildingId!.isEmpty).toList();
            if (raw.isEmpty) raw = state.stores;
          }
          final seen = <String>{};
          return raw.where((s) => seen.add('${s.buildingId ?? ''}|${s.name.toLowerCase()}|${s.department.toLowerCase()}')).toList();
        }

        final scopedStores = storesFor(buildingId);
        if (scopedStores.isNotEmpty && !scopedStores.any((s) => s.id == storeId)) {
          storeId = scopedStores.first.id;
        }

        final storeItems = storeId == null
            ? state.items
            : state.items.where((i) => i.storeId == storeId || (buildingId != null && i.buildingId == buildingId)).toList();
        final itemOptions = storeItems.isNotEmpty ? storeItems : state.items;
        if (!itemOptions.any((i) => i.id == itemId)) {
          itemId = itemOptions.first.id;
          costCtrl.text = '${itemOptions.first.unitCost}';
        }

        String bldName(String? bId) {
          if (bId == null || bId.isEmpty) return 'Property-Wide';
          return (buildings.where((b) => b['id']?.toString() == bId).firstOrNull?['name'] ?? 'Property-Wide').toString();
        }

        return AlertDialog(
          title: const Text('Stock In / Stock Out'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                  if (buildings.isNotEmpty || state.stores.any((s) => s.buildingId == null)) ...[
                    DropdownButtonFormField<String?>(
                      key: ValueKey('movBld_${isBuildingLocked}_$buildingId'),
                      isExpanded: true,
                      initialValue: buildingId != null && buildings.any((b) => b['id']?.toString() == buildingId) ? buildingId : null,
                      decoration: InputDecoration(
                        labelText: isBuildingLocked ? 'Building (Locked)' : 'Building / Scope',
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [
                        if (!isBuildingLocked) const DropdownMenuItem<String?>(value: null, child: Text('Property-Wide (Shared Stores)')),
                        ...buildings.map((b) => DropdownMenuItem<String?>(value: b['id']?.toString(), child: Text((b['name'] ?? 'Building').toString(), overflow: TextOverflow.ellipsis))),
                      ],
                      onChanged: isBuildingLocked ? null : (v) => setS(() => buildingId = v),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (scopedStores.isNotEmpty) ...[
                    DropdownButtonFormField<String?>(
                      key: ValueKey('movStore_${buildingId}_$storeId'),
                      isExpanded: true,
                      initialValue: scopedStores.any((s) => s.id == storeId) ? storeId : null,
                      decoration: const InputDecoration(labelText: 'Store / Department *', border: OutlineInputBorder(), isDense: true),
                      items: scopedStores
                          .map((s) => DropdownMenuItem<String?>(
                                value: s.id,
                                child: Text('${bldName(s.buildingId)} • ${s.name} (${s.department})', overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) => setS(() => storeId = v),
                    ),
                    const SizedBox(height: 10),
                  ],
                  DropdownButtonFormField<String>(
                    key: ValueKey('movItem_${storeId}_$itemId'),
                    isExpanded: true,
                    initialValue: itemOptions.any((i) => i.id == itemId) ? itemId : itemOptions.first.id,
                    decoration: const InputDecoration(labelText: 'Item *', border: OutlineInputBorder(), isDense: true),
                    items: itemOptions
                        .map((i) => DropdownMenuItem(value: i.id, child: Text('${i.name} (${i.storeName} • ${i.currentStock.toStringAsFixed(0)} ${i.unit})', overflow: TextOverflow.ellipsis)))
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      final picked = itemOptions.where((i) => i.id == v).firstOrNull;
                      setS(() {
                        itemId = v;
                        if (picked != null) costCtrl.text = '${picked.unitCost}';
                      });
                    },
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
                    Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity *', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Unit Cost (₹)', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(flex: 2, child: TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes / Ref', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(controller: batchCtrl, decoration: const InputDecoration(labelText: 'Batch Number (opt)', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: ExpiryDateField(controller: expiryCtrl, onChanged: () => setS(() {}))),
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
                      final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                      if (qty <= 0) {
                        setS(() => err = 'Valid quantity required.');
                        return;
                      }
                      setS(() { saving = true; err = null; });
                      try {
                        final item = state.items.firstWhere((i) => i.id == itemId);
                        final selectedStore = scopedStores.where((s) => s.id == storeId).firstOrNull;
                        final unitCost = double.tryParse(costCtrl.text.trim()) ?? item.unitCost;
                        final batchNo = batchCtrl.text.trim();
                        final expiryDate = expiryCtrl.text.trim();
                        await HotelInventoryService.createMovement({
                          'property_id': propertyId,
                          if (buildingId != null && buildingId!.isNotEmpty) 'building_id': buildingId,
                          'item_id': itemId,
                          'store_id': storeId ?? item.storeId,
                          'movement_type': type,
                          'quantity': qty,
                          'unit_cost': unitCost,
                          'department': selectedStore?.department ?? item.department,
                          if (batchNo.isNotEmpty) 'batch_number': batchNo,
                          if (expiryDate.isNotEmpty) 'expiry_date': expiryDate,
                          if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
                        });
                        if (type == 'IN' && batchNo.isNotEmpty && expiryDate.isNotEmpty) {
                          try {
                            await HotelInventoryService.createBatch({
                              'property_id': propertyId,
                              if (buildingId != null && buildingId!.isNotEmpty) 'building_id': buildingId,
                              'item_id': itemId,
                              'store_id': storeId ?? item.storeId,
                              'batch_number': batchNo,
                              'quantity': qty,
                              'unit_cost': unitCost,
                              'expiry_date': expiryDate,
                              'received_date': DateTime.now().toIso8601String().split('T').first,
                            });
                          } catch (_) {}
                        }
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelInventoryService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Record Movement'),
            ),
          ],
        );
      },
    ),
  );
  qtyCtrl.dispose();
  costCtrl.dispose();
  batchCtrl.dispose();
  expiryCtrl.dispose();
  notesCtrl.dispose();
}
