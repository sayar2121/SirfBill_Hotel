import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../../../notifiers/hotel_purchase_notifier.dart';
import '../../../utils/form_validators.dart';
import '../../../widgets/app_skeletons.dart';
import '../models/hotel_purchase_models.dart';
import '../services/hotel_purchase_service.dart';
import 'hotel_inventory_dialogs.dart';

class HotelPurchaseDialogs {
  static Future<void> showVendorDialog(
    BuildContext context, {
    required String propertyId,
    PurchaseVendor? existing,
    required VoidCallback onSaved,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final gstCtrl = TextEditingController(text: existing?.gstin ?? '');
    final addrCtrl = TextEditingController(text: existing?.address ?? '');
    final catCtrl = TextEditingController(text: existing?.category ?? 'Housekeeping');
    final termsCtrl = TextEditingController(text: existing?.paymentTerms ?? 'Net 30');
    final openCtrl = TextEditingController(text: '${existing?.openingBalance ?? 0}');
    String? err;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(existing == null ? 'Register Vendor' : 'Edit ${existing.name}'),
          content: SizedBox(
            width: 500,
            child: Form(
              key: formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                    Row(children: [
                      Expanded(child: TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Vendor Name *', border: OutlineInputBorder(), isDense: true), validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null)),
                      const SizedBox(width: 8),
                      Expanded(child: TextFormField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone *', hintText: '9876543210', border: OutlineInputBorder(), isDense: true), validator: FormValidators.phone)),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: TextFormField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder(), isDense: true), validator: FormValidators.email)),
                      const SizedBox(width: 8),
                      Expanded(child: TextFormField(controller: gstCtrl, decoration: const InputDecoration(labelText: 'GSTIN', border: OutlineInputBorder(), isDense: true))),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: TextFormField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder(), isDense: true))),
                      const SizedBox(width: 8),
                      Expanded(child: TextFormField(controller: termsCtrl, decoration: const InputDecoration(labelText: 'Payment Terms', border: OutlineInputBorder(), isDense: true))),
                      const SizedBox(width: 8),
                      Expanded(child: TextFormField(controller: openCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Opening Bal (₹)', border: OutlineInputBorder(), isDense: true))),
                    ]),
                    const SizedBox(height: 10),
                    TextFormField(controller: addrCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Address', border: OutlineInputBorder(), isDense: true)),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      setS(() { saving = true; err = null; });
                      try {
                        final payload = {
                          'property_id': propertyId,
                          'name': nameCtrl.text.trim(),
                          'phone': phoneCtrl.text.trim(),
                          if (emailCtrl.text.trim().isNotEmpty) 'email': emailCtrl.text.trim(),
                          if (gstCtrl.text.trim().isNotEmpty) 'gstin': gstCtrl.text.trim(),
                          if (addrCtrl.text.trim().isNotEmpty) 'address': addrCtrl.text.trim(),
                          'category': catCtrl.text.trim(),
                          'payment_terms': termsCtrl.text.trim(),
                          'opening_balance': double.tryParse(openCtrl.text.trim()) ?? 0,
                        };
                        if (existing == null) {
                          await HotelPurchaseService.createVendor(payload);
                        } else {
                          await HotelPurchaseService.updateVendor(existing.id, payload);
                        }
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelPurchaseService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Save Vendor'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showRequisitionDialog(
    BuildContext context, {
    required String propertyId,
    required HotelInventoryState inv,
    required VoidCallback onSaved,
  }) async {
    String dept = 'Housekeeping';
    String priority = 'Medium';
    String? storeId = inv.stores.isNotEmpty ? inv.stores.first.id : null;
    String? itemId = inv.items.isNotEmpty ? inv.items.first.id : null;
    final itemCtrl = TextEditingController(text: inv.items.isNotEmpty ? inv.items.first.name : '');
    final qtyCtrl = TextEditingController(text: '20');
    final rateCtrl = TextEditingController(text: inv.items.isNotEmpty ? '${inv.items.first.unitCost}' : '100');
    final notesCtrl = TextEditingController();
    String? err;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('New Purchase Requisition'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                Row(children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: dept,
                      decoration: const InputDecoration(labelText: 'Department', border: OutlineInputBorder(), isDense: true),
                      items: const ['Housekeeping', 'Front Desk', 'Maintenance', 'Banquet', 'Kitchen', 'General'].map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                      onChanged: (v) { if (v != null) setS(() => dept = v); },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: priority,
                      decoration: const InputDecoration(labelText: 'Priority', border: OutlineInputBorder(), isDense: true),
                      items: const ['Low', 'Medium', 'High', 'Urgent'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                      onChanged: (v) { if (v != null) setS(() => priority = v); },
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                if (inv.stores.isNotEmpty)
                  DropdownButtonFormField<String?>(
                    isExpanded: true,
                    initialValue: storeId,
                    decoration: const InputDecoration(labelText: 'Target Store', border: OutlineInputBorder(), isDense: true),
                    items: inv.stores.map((s) => DropdownMenuItem<String?>(value: s.id, child: Text(s.name))).toList(),
                    onChanged: (v) => setS(() => storeId = v),
                  ),
                const SizedBox(height: 10),
                if (inv.items.isNotEmpty)
                  DropdownButtonFormField<String?>(
                    isExpanded: true,
                    initialValue: itemId,
                    decoration: const InputDecoration(labelText: 'Select Item', border: OutlineInputBorder(), isDense: true),
                    items: inv.items.map((i) => DropdownMenuItem<String?>(value: i.id, child: Text('${i.name} (${i.unit})'))).toList(),
                    onChanged: (v) {
                      final it = inv.items.where((x) => x.id == v).firstOrNull;
                      setS(() {
                        itemId = v;
                        if (it != null) {
                          itemCtrl.text = it.name;
                          rateCtrl.text = '${it.unitCost}';
                        }
                      });
                    },
                  )
                else
                  TextField(controller: itemCtrl, decoration: const InputDecoration(labelText: 'Item Name *', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder(), isDense: true))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: rateCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Est. Rate (₹)', border: OutlineInputBorder(), isDense: true))),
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
                      setS(() { saving = true; err = null; });
                      try {
                        final it = inv.items.where((x) => x.id == itemId).firstOrNull;
                        await HotelPurchaseService.createRequisition({
                          'property_id': propertyId,
                          'department': dept,
                          'store_id': storeId,
                          'priority': priority,
                          'items': [
                            {
                              'item_id': itemId,
                              'item_name': itemCtrl.text.trim().isNotEmpty ? itemCtrl.text.trim() : (it?.name ?? 'Item'),
                              'unit': it?.unit ?? 'Pcs',
                              'quantity': double.tryParse(qtyCtrl.text.trim()) ?? 1,
                              'estimated_rate': double.tryParse(rateCtrl.text.trim()) ?? 0,
                            }
                          ],
                          if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
                        });
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelPurchaseService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Submit Requisition'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showOrderDialog(
    BuildContext context, {
    required String propertyId,
    required HotelPurchaseState state,
    required HotelInventoryState inv,
    PurchaseRequisition? fromReq,
    required VoidCallback onSaved,
  }) async {
    if (state.vendors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Register a vendor first before creating a Purchase Order.')));
      return;
    }
    String vendorId = state.vendors.first.id;
    String? storeId = fromReq?.storeId ?? (inv.stores.isNotEmpty ? inv.stores.first.id : null);
    final reqItem = fromReq?.items.firstOrNull;
    String? itemId = reqItem?['item_id']?.toString() ?? (inv.items.isNotEmpty ? inv.items.first.id : null);
    final nameCtrl = TextEditingController(text: (reqItem?['item_name'] ?? (inv.items.isNotEmpty ? inv.items.first.name : '')).toString());
    final qtyCtrl = TextEditingController(text: '${reqItem?['quantity'] ?? 10}');
    final priceCtrl = TextEditingController(text: '${reqItem?['estimated_rate'] ?? (inv.items.isNotEmpty ? inv.items.first.unitCost : 100)}');
    final today = DateTime.now().toIso8601String().split('T').first;
    String? err;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(fromReq == null ? 'Create Purchase Order' : 'Convert ${fromReq.reqCode} to PO'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: vendorId,
                  decoration: const InputDecoration(labelText: 'Vendor *', border: OutlineInputBorder(), isDense: true),
                  items: state.vendors.map((v) => DropdownMenuItem(value: v.id, child: Text('${v.name} (${v.vendorCode})'))).toList(),
                  onChanged: (v) { if (v != null) setS(() => vendorId = v); },
                ),
                const SizedBox(height: 10),
                if (inv.stores.isNotEmpty)
                  DropdownButtonFormField<String?>(
                    isExpanded: true,
                    initialValue: storeId,
                    decoration: const InputDecoration(labelText: 'Store', border: OutlineInputBorder(), isDense: true),
                    items: inv.stores.map((s) => DropdownMenuItem<String?>(value: s.id, child: Text(s.name))).toList(),
                    onChanged: (v) => setS(() => storeId = v),
                  ),
                const SizedBox(height: 10),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Item Name *', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder(), isDense: true))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Unit Price (₹)', border: OutlineInputBorder(), isDense: true))),
                ]),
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
                        final q = double.tryParse(qtyCtrl.text.trim()) ?? 1;
                        final p = double.tryParse(priceCtrl.text.trim()) ?? 0;
                        await HotelPurchaseService.createOrder({
                          'property_id': propertyId,
                          'vendor_id': vendorId,
                          if (fromReq != null) 'requisition_id': fromReq.id,
                          'store_id': storeId,
                          'order_date': today,
                          'status': 'Sent',
                          'total_amount': q * p,
                          'items': [{'item_id': itemId, 'item_name': nameCtrl.text.trim(), 'unit': 'Pcs', 'quantity': q, 'unit_price': p, 'tax_rate': 0}],
                        });
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelPurchaseService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Creating...' : 'Create PO'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showGrnDialog(
    BuildContext context, {
    required String propertyId,
    required HotelPurchaseState state,
    required HotelInventoryState inv,
    PurchaseOrder? fromPo,
    required VoidCallback onSaved,
  }) async {
    if (state.vendors.isEmpty || inv.stores.isEmpty || inv.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ensure at least 1 Vendor, Store, and Inventory Item exist.')));
      return;
    }
    String vendorId = fromPo?.vendorId ?? state.vendors.first.id;
    String storeId = fromPo?.storeId ?? inv.stores.first.id;
    String itemId = fromPo?.items.firstOrNull?['item_id']?.toString() ?? inv.items.first.id;
    if (!inv.items.any((i) => i.id == itemId)) itemId = inv.items.first.id;
    final qtyCtrl = TextEditingController(text: '${fromPo?.items.firstOrNull?['quantity'] ?? 10}');
    final costCtrl = TextEditingController(text: '${fromPo?.items.firstOrNull?['unit_price'] ?? inv.items.first.unitCost}');
    final batchCtrl = TextEditingController();
    final expCtrl = TextEditingController();
    final today = DateTime.now().toIso8601String().split('T').first;
    String? err;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(fromPo == null ? 'Create Goods Received Note (GRN)' : 'Receive GRN for ${fromPo.poNumber}'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: storeId,
                  decoration: const InputDecoration(labelText: 'Receiving Store *', border: OutlineInputBorder(), isDense: true),
                  items: inv.stores.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
                  onChanged: (v) { if (v != null) setS(() => storeId = v); },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: itemId,
                  decoration: const InputDecoration(labelText: 'Inventory Item *', border: OutlineInputBorder(), isDense: true),
                  items: inv.items.map((i) => DropdownMenuItem(value: i.id, child: Text('${i.name} (${i.storeName})'))).toList(),
                  onChanged: (v) { if (v != null) setS(() => itemId = v); },
                ),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Received Qty', border: OutlineInputBorder(), isDense: true))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Unit Cost (₹)', border: OutlineInputBorder(), isDense: true))),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextField(controller: batchCtrl, decoration: const InputDecoration(labelText: 'Batch # (opt)', border: OutlineInputBorder(), isDense: true))),
                  const SizedBox(width: 8),
                  Expanded(child: ExpiryDateField(controller: expCtrl, onChanged: () => setS(() {}))),
                ]),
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
                        await HotelPurchaseService.createGrn({
                          'property_id': propertyId,
                          if (fromPo != null) 'po_id': fromPo.id,
                          'vendor_id': vendorId,
                          'store_id': storeId,
                          'received_date': today,
                          'items': [
                            {
                              'item_id': itemId,
                              'received_qty': double.tryParse(qtyCtrl.text.trim()) ?? 1,
                              'unit_cost': double.tryParse(costCtrl.text.trim()) ?? 0,
                              if (batchCtrl.text.trim().isNotEmpty) 'batch_number': batchCtrl.text.trim(),
                              if (expCtrl.text.trim().isNotEmpty) 'expiry_date': expCtrl.text.trim(),
                            }
                          ],
                        });
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelPurchaseService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Receiving...' : 'Post GRN & Update Stock'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showVendorLedgerDialog(BuildContext context, {required String vendorId, required String propertyId}) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => FutureBuilder<Map<String, dynamic>>(
        future: HotelPurchaseService.fetchVendorLedger(vendorId, propertyId),
        builder: (ctx, snap) {
          if (!snap.hasData) {
            return AlertDialog(title: const Text('Supplier Ledger'), content: SizedBox(width: 560, height: 220, child: snap.hasError ? Text('${snap.error}') : const AppTableSkeleton(rows: 4, columns: 5)));
          }
          final data = snap.data!;
          final entries = (data['entries'] is List) ? (data['entries'] as List).whereType<Map>().toList() : const <Map>[];
          return AlertDialog(
            title: Text('Ledger — ${data['vendor_name'] ?? 'Vendor'}'),
            content: SizedBox(
              width: 680,
              height: 400,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Opening: ₹${data['opening_balance'] ?? 0}   •   Current Outstanding: ₹${data['current_outstanding'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 10),
                  Expanded(
                    child: entries.isEmpty
                        ? const Center(child: Text('No ledger entries yet.'))
                        : SingleChildScrollView(
                            child: DataTable(
                              columns: const [DataColumn(label: Text('DATE')), DataColumn(label: Text('TYPE')), DataColumn(label: Text('REF')), DataColumn(label: Text('DEBIT')), DataColumn(label: Text('CREDIT')), DataColumn(label: Text('BALANCE'))],
                              rows: entries.map((e) => DataRow(cells: [
                                    DataCell(Text('${e['date'] ?? '-'}')),
                                    DataCell(Text('${e['type'] ?? '-'}')),
                                    DataCell(Text('${e['reference'] ?? '-'}')),
                                    DataCell(Text('₹${e['debit'] ?? 0}')),
                                    DataCell(Text('₹${e['credit'] ?? 0}')),
                                    DataCell(Text('₹${e['running_balance'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w700))),
                                  ])).toList(),
                            ),
                          ),
                  ),
                ],
              ),
            ),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
          );
        },
      ),
    );
  }
}
