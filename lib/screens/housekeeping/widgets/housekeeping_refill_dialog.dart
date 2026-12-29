import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_inventory_provider.dart';
import '../models/housekeeping_models.dart';
import '../services/housekeeping_service.dart';

/// Dialog for refilling/changing room consumables (Towel, Blanket, Soap, etc.) from Inventory with optional guest billing.
Future<void> showHousekeepingRefillDialog(
  BuildContext context, {
  required String propertyId,
  required HousekeepingRoomRow room,
  required VoidCallback onSaved,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  await container.read(hotelInventoryProvider.notifier).ensureLoaded();
  if (!context.mounted) return;

  final invState = container.read(hotelInventoryProvider);
  if (invState.items.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No inventory items found. Add items in Inventory first.')));
    return;
  }

  final hkStore = invState.stores.where((s) => s.name.toLowerCase().contains('housekeeping') || s.department.toLowerCase().contains('housekeeping')).firstOrNull;
  String? storeId = hkStore?.id ?? (invState.stores.isNotEmpty ? invState.stores.first.id : null);
  var selectedItem = invState.items.first;
  final qtyCtrl = TextEditingController(text: '1');
  final priceCtrl = TextEditingController(text: '${selectedItem.unitCost}');
  final notesCtrl = TextEditingController();
  bool chargeToGuest = false;
  bool saving = false;
  String? err;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final storeItems = storeId == null ? invState.items : invState.items.where((i) => i.storeId == storeId).toList();
        final itemOptions = storeItems.isNotEmpty ? storeItems : invState.items;
        if (!itemOptions.any((i) => i.id == selectedItem.id)) {
          selectedItem = itemOptions.first;
          priceCtrl.text = '${selectedItem.unitCost}';
        }

        return AlertDialog(
          title: Text('Refill / Consumables — Room ${room.roomNumber}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                  if (invState.stores.isNotEmpty) ...[
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: invState.stores.any((s) => s.id == storeId) ? storeId : null,
                      decoration: const InputDecoration(labelText: 'Deduct From Store', border: OutlineInputBorder(), isDense: true),
                      items: invState.stores.map((s) => DropdownMenuItem<String?>(value: s.id, child: Text('${s.name} (${s.department})', overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (v) => setS(() => storeId = v),
                    ),
                    const SizedBox(height: 10),
                  ],
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: selectedItem.id,
                    decoration: const InputDecoration(labelText: 'Consumable / Product *', border: OutlineInputBorder(), isDense: true),
                    items: itemOptions
                        .map((i) => DropdownMenuItem(value: i.id, child: Text('${i.name} (${i.currentStock.toStringAsFixed(0)} ${i.unit} left)', overflow: TextOverflow.ellipsis)))
                        .toList(),
                    onChanged: (v) {
                      final it = itemOptions.where((x) => x.id == v).firstOrNull;
                      if (it != null) {
                        setS(() {
                          selectedItem = it;
                          priceCtrl.text = '${it.unitCost}';
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity *', border: OutlineInputBorder(), isDense: true))),
                    if (chargeToGuest) ...[
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Unit Price (₹)', border: OutlineInputBorder(), isDense: true))),
                    ],
                  ]),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Charge to Active Guest Folio', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Posts charge & note to Reservation Details before Check-Out', style: TextStyle(fontSize: 11)),
                    value: chargeToGuest,
                    onChanged: (v) => setS(() => chargeToGuest = v),
                  ),
                  const SizedBox(height: 6),
                  TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes for Front Desk (opt)', border: OutlineInputBorder(), isDense: true)),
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
                        setS(() => err = 'Enter a valid quantity.');
                        return;
                      }
                      setS(() { saving = true; err = null; });
                      try {
                        await HousekeepingService.postConsumablesRefill({
                          'property_id': propertyId,
                          'room_id': room.id,
                          'room_number': room.roomNumber,
                          'store_id': storeId,
                          'items': [
                            {
                              'item_id': selectedItem.id,
                              'quantity': qty,
                              'charge_to_guest': chargeToGuest,
                              'unit_price': chargeToGuest ? (double.tryParse(priceCtrl.text.trim()) ?? 0) : 0.0,
                            }
                          ],
                          if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
                        });
                        await container.read(hotelInventoryProvider.notifier).loadAll();
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Refilled ${qty.toStringAsFixed(0)} ${selectedItem.unit} ${selectedItem.name} & deducted from Inventory.')),
                        );
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = e.toString(); });
                      }
                    },
              child: Text(saving ? 'Updating...' : 'Refill & Deduct Stock'),
            ),
          ],
        );
      },
    ),
  );
  qtyCtrl.dispose();
  priceCtrl.dispose();
  notesCtrl.dispose();
}
