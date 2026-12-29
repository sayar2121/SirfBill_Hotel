import 'package:material_ui/material_ui.dart';
import '../services/pms_reservation_service.dart';

/// Dialog for adding optional charges (Extra Bed, Laundry, Room Service, Late Check-Out, etc.) to a guest folio.
Future<bool> showAddFolioChargeDialog(
  BuildContext context, {
  required String folioId,
  required String bookingCode,
}) async {
  const chargeTypes = [
    'Extra Bed',
    'Room Service',
    'Laundry',
    'Late Check-Out',
    'Airport Pickup',
    'Minibar',
    'Damage / Missing',
    'Other',
  ];
  String selectedType = chargeTypes.first;
  final descCtrl = TextEditingController();
  final qtyCtrl = TextEditingController(text: '1');
  final priceCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  String? err;
  bool saving = false;
  bool added = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final qty = double.tryParse(qtyCtrl.text.trim()) ?? 1;
        final unitP = double.tryParse(priceCtrl.text.trim()) ?? 0;
        final total = qty * unitP;

        return AlertDialog(
          title: Text('Add Folio Charge • $bookingCode', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (err != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12)),
                    ),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: selectedType,
                    decoration: const InputDecoration(labelText: 'Charge Category *', border: OutlineInputBorder(), isDense: true),
                    items: chargeTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (v) { if (v != null) setS(() => selectedType = v); },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Charge Description / Details *',
                      hintText: 'e.g., Extra Mattress (2 Nights)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setS(() {}),
                        decoration: const InputDecoration(labelText: 'Qty *', border: OutlineInputBorder(), isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setS(() {}),
                        decoration: const InputDecoration(labelText: 'Unit Price (₹) *', border: OutlineInputBorder(), isDense: true),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text('Total Charge: ₹${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF1E3A8A))),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(labelText: 'Notes / Reference (opt)', border: OutlineInputBorder(), isDense: true),
                  ),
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
                      if (descCtrl.text.trim().isEmpty || total <= 0) {
                        setS(() => err = 'Enter description and a valid price.');
                        return;
                      }
                      setS(() { saving = true; err = null; });
                      try {
                        await PmsReservationService.addFolioCharge(
                          folioId: folioId,
                          payload: {
                            'item_type': selectedType,
                            'description': descCtrl.text.trim(),
                            'quantity': qty,
                            'unit_price': unitP,
                            'amount': total,
                            if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
                          },
                        );
                        added = true;
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                      } catch (e) {
                        setS(() { saving = false; err = PmsReservationService.extractErrorMessage(e); });
                      }
                    },
              child: Text(saving ? 'Adding...' : 'Add to Folio'),
            ),
          ],
        );
      },
    ),
  );

  descCtrl.dispose();
  qtyCtrl.dispose();
  priceCtrl.dispose();
  notesCtrl.dispose();
  return added;
}
