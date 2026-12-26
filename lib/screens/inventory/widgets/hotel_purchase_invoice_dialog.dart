import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../../../notifiers/hotel_purchase_notifier.dart';
import '../services/hotel_purchase_service.dart';

/// Dialog for creating a Purchase Invoice with Vendor & optional GRN selection, date pickers, and GST calculation.
Future<void> showPurchaseInvoiceDialog(
  BuildContext context, {
  required String propertyId,
  required HotelPurchaseState state,
  required VoidCallback onSaved,
}) async {
  if (state.vendors.isEmpty) return;
  String vendorId = state.vendors.first.id;
  String? grnId;
  String? poId;
  final noCtrl = TextEditingController(text: 'INV-${DateTime.now().millisecondsSinceEpoch % 10000}');
  final invDateCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
  final dueDateCtrl = TextEditingController(text: DateTime.now().add(const Duration(days: 30)).toIso8601String().split('T').first);
  final subCtrl = TextEditingController(text: '1000');
  final taxCtrl = TextEditingController(text: '180');
  final paidCtrl = TextEditingController(text: '0');
  String? err;
  bool saving = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final sub = double.tryParse(subCtrl.text.trim()) ?? 0;
        final tax = double.tryParse(taxCtrl.text.trim()) ?? 0;
        final total = sub + tax;
        return AlertDialog(
          title: const Text('Add Purchase Invoice'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: vendorId,
                    decoration: const InputDecoration(labelText: 'Supplier / Vendor *', border: OutlineInputBorder(), isDense: true),
                    items: state.vendors.map((v) => DropdownMenuItem(value: v.id, child: Text('${v.name} (${v.vendorCode})', overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) { if (v != null) setS(() => vendorId = v); },
                  ),
                  if (state.grns.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: grnId,
                      decoration: const InputDecoration(labelText: 'Link GRN (Optional)', border: OutlineInputBorder(), isDense: true),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('Direct Invoice (No GRN)')),
                        ...state.grns.map((g) => DropdownMenuItem<String?>(
                              value: (g['id'] ?? '').toString(),
                              child: Text('${g['grn_number'] ?? 'GRN'} • ₹${g['total_amount'] ?? 0}', overflow: TextOverflow.ellipsis),
                            )),
                      ],
                      onChanged: (v) {
                        setS(() {
                          grnId = v;
                          final g = state.grns.where((x) => (x['id'] ?? '').toString() == v).firstOrNull;
                          if (g != null) {
                            final gv = (g['vendor_id'] ?? '').toString();
                            if (state.vendors.any((x) => x.id == gv)) vendorId = gv;
                            poId = g['po_id']?.toString();
                            final invNo = (g['invoice_number'] ?? g['invoice_ref'] ?? '').toString();
                            if (invNo.isNotEmpty) noCtrl.text = invNo;
                            final gSub = (g['subtotal'] as num?)?.toDouble() ?? 0;
                            final gTax = (g['gst_amount'] as num?)?.toDouble() ?? 0;
                            if (gSub > 0) subCtrl.text = gSub.toStringAsFixed(2);
                            taxCtrl.text = gTax.toStringAsFixed(2);
                          }
                        });
                      },
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(controller: noCtrl, decoration: const InputDecoration(labelText: 'Invoice Number *', border: OutlineInputBorder(), isDense: true)),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: TextField(
                        controller: invDateCtrl,
                        readOnly: true,
                        onTap: () async {
                          final d = await showDatePicker(context: ctx, initialDate: DateTime.tryParse(invDateCtrl.text) ?? DateTime.now(), firstDate: DateTime(2024), lastDate: DateTime(2035));
                          if (d != null) setS(() => invDateCtrl.text = d.toIso8601String().split('T').first);
                        },
                        decoration: const InputDecoration(labelText: 'Invoice Date', border: OutlineInputBorder(), isDense: true, suffixIcon: Icon(Icons.calendar_today_rounded, size: 15)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: dueDateCtrl,
                        readOnly: true,
                        onTap: () async {
                          final d = await showDatePicker(context: ctx, initialDate: DateTime.tryParse(dueDateCtrl.text) ?? DateTime.now(), firstDate: DateTime(2024), lastDate: DateTime(2035));
                          if (d != null) setS(() => dueDateCtrl.text = d.toIso8601String().split('T').first);
                        },
                        decoration: const InputDecoration(labelText: 'Due Date', border: OutlineInputBorder(), isDense: true, suffixIcon: Icon(Icons.calendar_today_rounded, size: 15)),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(controller: subCtrl, keyboardType: TextInputType.number, onChanged: (_) => setS(() {}), decoration: const InputDecoration(labelText: 'Subtotal (₹) *', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: taxCtrl, keyboardType: TextInputType.number, onChanged: (_) => setS(() {}), decoration: const InputDecoration(labelText: 'Tax / GST (₹)', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: paidCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Paid Amt (₹)', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  const SizedBox(height: 8),
                  Text('Total Invoice Amount: ₹${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: Color(0xFF1D4ED8))),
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
                      if (noCtrl.text.trim().isEmpty || sub <= 0) {
                        setS(() => err = 'Invoice number and valid subtotal required.');
                        return;
                      }
                      setS(() { saving = true; err = null; });
                      try {
                        await HotelPurchaseService.createInvoice({
                          'property_id': propertyId,
                          'vendor_id': vendorId,
                          if (grnId != null && grnId!.isNotEmpty) 'grn_id': grnId,
                          if (poId != null && poId!.isNotEmpty) 'po_id': poId,
                          'invoice_number': noCtrl.text.trim(),
                          'invoice_date': invDateCtrl.text.trim(),
                          if (dueDateCtrl.text.trim().isNotEmpty) 'due_date': dueDateCtrl.text.trim(),
                          'subtotal': sub,
                          'tax_amount': tax,
                          'total_amount': total,
                          'paid_amount': double.tryParse(paidCtrl.text.trim()) ?? 0,
                        });
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelPurchaseService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Save Invoice'),
            ),
          ],
        );
      },
    ),
  );
}

/// Dialog for creating a Purchase Return (Debit Note) with Vendor, optional GRN, Store, and Item selection.
Future<void> showPurchaseReturnDialog(
  BuildContext context, {
  required String propertyId,
  required HotelPurchaseState state,
  required HotelInventoryState inv,
  required VoidCallback onSaved,
}) async {
  if (state.vendors.isEmpty || inv.stores.isEmpty || inv.items.isEmpty) return;
  String vendorId = state.vendors.first.id;
  String? grnId;
  var item = inv.items.first;
  String storeId = item.storeId ?? inv.stores.first.id;
  final qtyCtrl = TextEditingController(text: '1');
  final costCtrl = TextEditingController(text: '${item.unitCost}');
  final reasonCtrl = TextEditingController(text: 'Damaged on delivery');
  final notesCtrl = TextEditingController();
  String? err;
  bool saving = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
        final cost = double.tryParse(costCtrl.text.trim()) ?? 0;
        final total = qty * cost;
        return AlertDialog(
          title: const Text('Create Purchase Return (Debit Note)'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: vendorId,
                    decoration: const InputDecoration(labelText: 'Supplier / Vendor *', border: OutlineInputBorder(), isDense: true),
                    items: state.vendors.map((v) => DropdownMenuItem(value: v.id, child: Text('${v.name} (${v.vendorCode})', overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) { if (v != null) setS(() => vendorId = v); },
                  ),
                  if (state.grns.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: grnId,
                      decoration: const InputDecoration(labelText: 'Link GRN (Optional)', border: OutlineInputBorder(), isDense: true),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('Direct Return (No GRN)')),
                        ...state.grns.map((g) => DropdownMenuItem<String?>(
                              value: (g['id'] ?? '').toString(),
                              child: Text('${g['grn_number'] ?? 'GRN'} • ₹${g['total_amount'] ?? 0}', overflow: TextOverflow.ellipsis),
                            )),
                      ],
                      onChanged: (v) {
                        setS(() {
                          grnId = v;
                          final g = state.grns.where((x) => (x['id'] ?? '').toString() == v).firstOrNull;
                          if (g != null) {
                            final gv = (g['vendor_id'] ?? '').toString();
                            if (state.vendors.any((x) => x.id == gv)) vendorId = gv;
                            final gs = (g['store_id'] ?? '').toString();
                            if (inv.stores.any((x) => x.id == gs)) storeId = gs;
                          }
                        });
                      },
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: inv.stores.any((s) => s.id == storeId) ? storeId : inv.stores.first.id,
                        decoration: const InputDecoration(labelText: 'From Store *', border: OutlineInputBorder(), isDense: true),
                        items: inv.stores.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) { if (v != null) setS(() => storeId = v); },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: item.id,
                        decoration: const InputDecoration(labelText: 'Product / Item *', border: OutlineInputBorder(), isDense: true),
                        items: inv.items.map((i) => DropdownMenuItem(value: i.id, child: Text('${i.name} (${i.currentStock.toStringAsFixed(0)} ${i.unit})', overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          final it = inv.items.where((i) => i.id == v).firstOrNull;
                          if (it != null) {
                            setS(() {
                              item = it;
                              if ((it.storeId ?? '').isNotEmpty && inv.stores.any((s) => s.id == it.storeId)) storeId = it.storeId!;
                              costCtrl.text = '${it.unitCost}';
                            });
                          }
                        },
                      ),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, onChanged: (_) => setS(() {}), decoration: const InputDecoration(labelText: 'Return Qty *', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: costCtrl, keyboardType: TextInputType.number, onChanged: (_) => setS(() {}), decoration: const InputDecoration(labelText: 'Unit Cost (₹)', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  const SizedBox(height: 8),
                  Text('Total Return Amount: ₹${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: Color(0xFFDC2626))),
                  const SizedBox(height: 10),
                  TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'Reason *', border: OutlineInputBorder(), isDense: true)),
                  const SizedBox(height: 10),
                  TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes (opt)', border: OutlineInputBorder(), isDense: true)),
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
                      if (qty <= 0 || reasonCtrl.text.trim().isEmpty) {
                        setS(() => err = 'Valid return quantity and reason required.');
                        return;
                      }
                      setS(() { saving = true; err = null; });
                      try {
                        await HotelPurchaseService.createReturn({
                          'property_id': propertyId,
                          'vendor_id': vendorId,
                          if (grnId != null && grnId!.isNotEmpty) 'grn_id': grnId,
                          'store_id': storeId,
                          'items': [
                            {'item_id': item.id, 'quantity': qty, 'unit_cost': cost, 'reason': reasonCtrl.text.trim()}
                          ],
                          'total_return_amount': total,
                          if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
                        });
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelPurchaseService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Submitting...' : 'Submit Return'),
            ),
          ],
        );
      },
    ),
  );
}
