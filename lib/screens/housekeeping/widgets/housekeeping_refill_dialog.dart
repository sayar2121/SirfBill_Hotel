import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../providers/hotel_inventory_provider.dart';
import '../../front_desk/models/pms_reservation_models.dart';
import '../../front_desk/services/pms_reservation_service.dart';
import '../models/housekeeping_models.dart';
import '../services/housekeeping_service.dart';

/// Dialog for refilling/changing room consumables (Towel, Blanket, Soap, etc.) from Inventory with reservation-scoped history & optional guest billing.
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

  PmsReservationSummary? activeRes;
  final List<Map<String, dynamic>> history = [];
  String storageKey = 'hk_refills_room_${room.id}';

  try {
    final resPage = await PmsReservationService.fetchReservations(propertyId: propertyId, status: 'CheckedIn', limit: 200);
    activeRes = resPage.reservations.where((r) => r.roomId == room.id || (r.roomNumber ?? '') == room.roomNumber).firstOrNull;
    if (activeRes != null) {
      storageKey = 'hk_refills_${activeRes.id}';
      final details = await PmsReservationService.fetchDetails(activeRes.id);
      for (final n in details.housekeepingNotes) {
        if ((n['type'] ?? '').toString().toLowerCase() == 'consumable') {
          history.add({
            'label': (n['note'] ?? 'Consumable').toString(),
            'amount': double.tryParse((n['amount'] ?? 0).toString()) ?? 0,
            'date': (n['created_at'] ?? '').toString().split('T').first,
          });
        }
      }
    }
  } catch (_) {}

  final prefs = await SharedPreferences.getInstance();
  final rawSaved = prefs.getString(storageKey);
  if (rawSaved != null && rawSaved.isNotEmpty) {
    try {
      final decoded = (jsonDecode(rawSaved) as List).cast<Map<String, dynamic>>();
      for (final item in decoded) {
        final lbl = (item['label'] ?? '').toString();
        if (!history.any((h) => h['label'] == lbl && h['date'] == item['date'])) {
          history.add(item);
        }
      }
    } catch (_) {}
  }

  if (!context.mounted) return;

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
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (activeRes != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0284C7).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF0284C7).withValues(alpha: 0.25)),
                      ),
                      child: Text(
                        'Active Reservation: ${activeRes.guestName} (${activeRes.bookingCode}) • ${activeRes.checkInDate} → ${activeRes.checkOutDate}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0369A1)),
                      ),
                    ),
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
                  if (history.isNotEmpty) ...[
                    const Divider(height: 20),
                    Text('Refills & Consumables Added (${history.length})', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 150),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: history.length,
                        itemBuilder: (_, idx) {
                          final h = history[idx];
                          final amt = (h['amount'] as num?)?.toDouble() ?? 0;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle_outline_rounded, size: 14, color: Color(0xFF16A34A)),
                                const SizedBox(width: 6),
                                Expanded(child: Text((h['label'] ?? '').toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                                if (amt > 0) Text('₹${amt.toStringAsFixed(0)} ', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF0284C7))),
                                Text((h['date'] ?? '').toString(), style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: const Text('Close')),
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
                        final unitPrice = chargeToGuest ? (double.tryParse(priceCtrl.text.trim()) ?? 0) : 0.0;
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
                              'unit_price': unitPrice,
                            }
                          ],
                          if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
                        });
                        final noteTxt = notesCtrl.text.trim();
                        final entry = {
                          'label': '${selectedItem.name} × ${qty.toStringAsFixed(0)} ${selectedItem.unit}${noteTxt.isNotEmpty ? ' ($noteTxt)' : ''}',
                          'amount': unitPrice * qty,
                          'date': DateTime.now().toIso8601String().split('T').first,
                        };
                        history.insert(0, entry);
                        await prefs.setString(storageKey, jsonEncode(history));
                        await container.read(hotelInventoryProvider.notifier).loadAll();
                        if (!ctx.mounted) return;
                        qtyCtrl.text = '1';
                        notesCtrl.clear();
                        setS(() => saving = false);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = e.toString(); });
                      }
                    },
              child: Text(saving ? 'Adding...' : 'Add Refill & Deduct Stock'),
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
