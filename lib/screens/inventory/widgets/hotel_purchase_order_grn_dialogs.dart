import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../../../notifiers/hotel_purchase_notifier.dart';
import '../models/hotel_purchase_models.dart';
import '../services/hotel_purchase_service.dart';
import 'hotel_inventory_dialogs.dart';

/// Purchase Order creation dialog with Category filter, Supplier selection, PDF generation & Email sending.
Future<void> showPurchaseOrderDialog(
  BuildContext context, {
  required String propertyId,
  required HotelPurchaseState state,
  required HotelInventoryState inv,
  PurchaseRequisition? fromReq,
  required VoidCallback onSaved,
}) async {
  if (state.vendors.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Register a supplier/vendor first before creating a Purchase Order.')));
    return;
  }
  final catNames = <String>{'All', ...inv.categories.map((c) => c.name).where((n) => n.isNotEmpty)}.toList();
  String category = catNames.first;
  String vendorId = state.vendors.first.id;
  String? storeId = fromReq?.storeId ?? (inv.stores.isNotEmpty ? inv.stores.first.id : null);
  final reqItem = fromReq?.items.firstOrNull;
  String? itemId = reqItem?['item_id']?.toString() ?? (inv.items.isNotEmpty ? inv.items.first.id : null);
  final nameCtrl = TextEditingController(text: (reqItem?['item_name'] ?? (inv.items.isNotEmpty ? inv.items.first.name : '')).toString());
  final qtyCtrl = TextEditingController(text: '${reqItem?['quantity'] ?? 10}');
  final priceCtrl = TextEditingController(text: '${reqItem?['estimated_rate'] ?? (inv.items.isNotEmpty ? inv.items.first.unitCost : 100)}');
  final taxCtrl = TextEditingController(text: '18');
  final notesCtrl = TextEditingController();
  bool sendEmail = true;
  final today = DateTime.now().toIso8601String().split('T').first;
  String? err;
  bool saving = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final filteredItems = category == 'All' ? inv.items : inv.items.where((i) => i.category.toLowerCase() == category.toLowerCase()).toList();
        final selectedVendor = state.vendors.where((v) => v.id == vendorId).firstOrNull;
        final q = double.tryParse(qtyCtrl.text.trim()) ?? 0;
        final p = double.tryParse(priceCtrl.text.trim()) ?? 0;
        final taxPct = double.tryParse(taxCtrl.text.trim()) ?? 0;
        final sub = q * p;
        final total = sub + (sub * taxPct / 100);

        return AlertDialog(
          title: Text(fromReq == null ? 'Create Purchase Order' : 'Convert ${fromReq.reqCode} to PO'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                  Row(children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: category,
                        decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder(), isDense: true),
                        items: catNames.map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          setS(() {
                            category = v;
                            final next = category == 'All' ? inv.items : inv.items.where((i) => i.category.toLowerCase() == category.toLowerCase()).toList();
                            if (next.isNotEmpty) {
                              itemId = next.first.id;
                              nameCtrl.text = next.first.name;
                              priceCtrl.text = '${next.first.unitCost}';
                              taxCtrl.text = '${next.first.gstRate}';
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: vendorId,
                        decoration: const InputDecoration(labelText: 'Supplier / Vendor *', border: OutlineInputBorder(), isDense: true),
                        items: state.vendors.map((v) => DropdownMenuItem(value: v.id, child: Text('${v.name} (${v.vendorCode})', overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) { if (v != null) setS(() => vendorId = v); },
                      ),
                    ),
                  ]),
                  if (selectedVendor != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        selectedVendor.email.isNotEmpty ? 'Vendor Email: ${selectedVendor.email}' : 'Vendor has no email saved (PDF will still be generated).',
                        style: TextStyle(fontSize: 11.5, color: selectedVendor.email.isNotEmpty ? const Color(0xFF16A34A) : const Color(0xFFD97706)),
                      ),
                    ),
                  const SizedBox(height: 10),
                  if (inv.stores.isNotEmpty)
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: storeId,
                      decoration: const InputDecoration(labelText: 'Store', border: OutlineInputBorder(), isDense: true),
                      items: inv.stores.map((s) => DropdownMenuItem<String?>(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (v) => setS(() => storeId = v),
                    ),
                  if (filteredItems.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: filteredItems.any((i) => i.id == itemId) ? itemId : null,
                      decoration: const InputDecoration(labelText: 'Select Item from Master', border: OutlineInputBorder(), isDense: true),
                      items: filteredItems.map((i) => DropdownMenuItem<String?>(value: i.id, child: Text('${i.name} (${i.itemCode})', overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (v) {
                        final it = filteredItems.where((x) => x.id == v).firstOrNull;
                        setS(() {
                          itemId = v;
                          if (it != null) {
                            nameCtrl.text = it.name;
                            priceCtrl.text = '${it.unitCost}';
                            taxCtrl.text = '${it.gstRate}';
                          }
                        });
                      },
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Item Name *', border: OutlineInputBorder(), isDense: true)),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, onChanged: (_) => setS(() {}), decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: priceCtrl, keyboardType: TextInputType.number, onChanged: (_) => setS(() {}), decoration: const InputDecoration(labelText: 'Unit Price (₹)', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: taxCtrl, keyboardType: TextInputType.number, onChanged: (_) => setS(() {}), decoration: const InputDecoration(labelText: 'GST %', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  const SizedBox(height: 8),
                  Text('Total Amount (incl. GST): ₹${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: Color(0xFF1D4ED8))),
                  const SizedBox(height: 8),
                  TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes (opt)', border: OutlineInputBorder(), isDense: true)),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Generate PDF & Email to Vendor', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    value: sendEmail && (selectedVendor?.email.isNotEmpty == true),
                    onChanged: (selectedVendor?.email.isNotEmpty == true) ? (v) => setS(() => sendEmail = v) : null,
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
                      setS(() { saving = true; err = null; });
                      try {
                        final it = inv.items.where((x) => x.id == itemId).firstOrNull;
                        final created = await HotelPurchaseService.createOrder({
                          'property_id': propertyId,
                          'vendor_id': vendorId,
                          if (fromReq != null) 'requisition_id': fromReq.id,
                          'store_id': storeId,
                          if (category != 'All') 'category': category,
                          'order_date': today,
                          'status': 'Sent',
                          'send_email': sendEmail && (selectedVendor?.email.isNotEmpty == true),
                          'total_amount': total,
                          if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
                          'items': [
                            {
                              'item_id': itemId,
                              'item_name': nameCtrl.text.trim(),
                              'unit': it?.unit ?? 'Pcs',
                              'quantity': q,
                              'unit_price': p,
                              'tax_rate': taxPct,
                            }
                          ],
                        });
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(created.emailSent ? 'PO ${created.poNumber} created, PDF generated & emailed to vendor.' : 'PO ${created.poNumber} created & PDF generated.'),
                        ));
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelPurchaseService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Creating...' : 'Create PO'),
            ),
          ],
        );
      },
    ),
  );
}

/// GRN creation dialog: select PO, upload Invoice (PDF or Camera/Gallery Photo), edit GSTIN / GST % / GST Amount & Notes.
Future<void> showPurchaseGrnDialog(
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
  final openPos = state.orders.where((o) => o.status.toLowerCase() != 'cancelled' && o.status.toLowerCase() != 'received').toList();
  String? selectedPoId = fromPo?.id ?? (openPos.isNotEmpty ? openPos.first.id : null);
  PurchaseOrder? activePo = fromPo ?? openPos.where((o) => o.id == selectedPoId).firstOrNull;

  String vendorId = activePo?.vendorId ?? state.vendors.first.id;
  String storeId = activePo?.storeId ?? inv.stores.first.id;
  String itemId = activePo?.items.firstOrNull?['item_id']?.toString() ?? inv.items.first.id;
  if (!inv.items.any((i) => i.id == itemId)) itemId = inv.items.first.id;

  final qtyCtrl = TextEditingController(text: '${activePo?.items.firstOrNull?['quantity'] ?? 10}');
  final costCtrl = TextEditingController(text: '${activePo?.items.firstOrNull?['unit_price'] ?? inv.items.first.unitCost}');
  final invNoCtrl = TextEditingController();
  final gstinCtrl = TextEditingController(text: state.vendors.where((v) => v.id == vendorId).firstOrNull?.gstin ?? '');
  final gstPctCtrl = TextEditingController(text: '${activePo?.items.firstOrNull?['tax_rate'] ?? 18}');
  final gstAmtCtrl = TextEditingController();
  final batchCtrl = TextEditingController();
  final expCtrl = TextEditingController();
  final notesCtrl = TextEditingController();

  void recalcGst() {
    final q = double.tryParse(qtyCtrl.text.trim()) ?? 0;
    final c = double.tryParse(costCtrl.text.trim()) ?? 0;
    final pct = double.tryParse(gstPctCtrl.text.trim()) ?? 0;
    gstAmtCtrl.text = (q * c * pct / 100).toStringAsFixed(2);
  }

  recalcGst();

  Uint8List? invoiceBytes;
  String? invoiceFilename;
  final today = DateTime.now().toIso8601String().split('T').first;
  String? err;
  bool saving = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final sub = (double.tryParse(qtyCtrl.text.trim()) ?? 0) * (double.tryParse(costCtrl.text.trim()) ?? 0);
        final gstAmt = double.tryParse(gstAmtCtrl.text.trim()) ?? 0;
        final total = sub + gstAmt;

        return AlertDialog(
          title: Text(activePo == null ? 'Create Goods Received Note (GRN)' : 'Receive GRN (${activePo!.poNumber})'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                  if (openPos.isNotEmpty) ...[
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: openPos.any((o) => o.id == selectedPoId) ? selectedPoId : null,
                      decoration: const InputDecoration(labelText: 'Select Purchase Order (PO)', border: OutlineInputBorder(), isDense: true),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('Direct GRN (No PO)')),
                        ...openPos.map((po) => DropdownMenuItem<String?>(value: po.id, child: Text('${po.poNumber} • ${po.vendorName} (₹${po.totalAmount.toStringAsFixed(0)})', overflow: TextOverflow.ellipsis))),
                      ],
                      onChanged: (v) {
                        setS(() {
                          selectedPoId = v;
                          activePo = openPos.where((o) => o.id == v).firstOrNull;
                          if (activePo != null) {
                            vendorId = activePo!.vendorId;
                            if ((activePo!.storeId ?? '').isNotEmpty) storeId = activePo!.storeId!;
                            final poIt = activePo!.items.firstOrNull;
                            if (poIt != null) {
                              final poItemId = poIt['item_id']?.toString();
                              if (poItemId != null && inv.items.any((i) => i.id == poItemId)) itemId = poItemId;
                              qtyCtrl.text = '${poIt['quantity'] ?? 10}';
                              costCtrl.text = '${poIt['unit_price'] ?? 0}';
                              gstPctCtrl.text = '${poIt['tax_rate'] ?? 18}';
                            }
                            gstinCtrl.text = state.vendors.where((x) => x.id == vendorId).firstOrNull?.gstin ?? '';
                            recalcGst();
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: storeId,
                        decoration: const InputDecoration(labelText: 'Receiving Store *', border: OutlineInputBorder(), isDense: true),
                        items: inv.stores.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) { if (v != null) setS(() => storeId = v); },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: itemId,
                        decoration: const InputDecoration(labelText: 'Inventory Item *', border: OutlineInputBorder(), isDense: true),
                        items: inv.items.map((i) => DropdownMenuItem(value: i.id, child: Text('${i.name} (${i.storeName})', overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) { if (v != null) setS(() => itemId = v); },
                      ),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, onChanged: (_) { recalcGst(); setS(() {}); }, decoration: const InputDecoration(labelText: 'Received Qty *', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: costCtrl, keyboardType: TextInputType.number, onChanged: (_) { recalcGst(); setS(() {}); }, decoration: const InputDecoration(labelText: 'Unit Cost (₹)', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: invNoCtrl, decoration: const InputDecoration(labelText: 'Invoice Number', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(flex: 2, child: TextField(controller: gstinCtrl, decoration: const InputDecoration(labelText: 'Supplier GSTIN', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: gstPctCtrl, keyboardType: TextInputType.number, onChanged: (_) { recalcGst(); setS(() {}); }, decoration: const InputDecoration(labelText: 'GST %', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: gstAmtCtrl, keyboardType: TextInputType.number, onChanged: (_) => setS(() {}), decoration: const InputDecoration(labelText: 'GST Amt (₹)', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  const SizedBox(height: 6),
                  Text('Subtotal: ₹${sub.toStringAsFixed(2)}  •  Grand Total: ₹${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Color(0xFF1D4ED8))),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(controller: batchCtrl, decoration: const InputDecoration(labelText: 'Batch # (opt)', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: ExpiryDateField(controller: expCtrl, onChanged: () => setS(() {}))),
                  ]),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final res = await FilePicker.platform.pickFiles(
                            type: FileType.custom,
                            allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
                            withData: true,
                          );
                          if (res != null && res.files.isNotEmpty && res.files.first.bytes != null) {
                            setS(() {
                              invoiceBytes = res.files.first.bytes;
                              invoiceFilename = res.files.first.name;
                            });
                          }
                        },
                        icon: const Icon(Icons.upload_file_rounded, size: 16),
                        label: const Text('Upload Invoice (PDF / Photo)'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final photo = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 85);
                          if (photo != null) {
                            final bytes = await photo.readAsBytes();
                            setS(() {
                              invoiceBytes = bytes;
                              invoiceFilename = photo.name;
                            });
                          }
                        },
                        icon: const Icon(Icons.camera_alt_outlined, size: 16),
                        label: const Text('Click Photo'),
                      ),
                      if (invoiceFilename != null)
                        Chip(
                          label: Text(invoiceFilename!, style: const TextStyle(fontSize: 11)),
                          onDeleted: () => setS(() { invoiceBytes = null; invoiceFilename = null; }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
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
                      setS(() { saving = true; err = null; });
                      try {
                        final created = await HotelPurchaseService.createGrn({
                          'property_id': propertyId,
                          if (activePo != null) 'po_id': activePo!.id,
                          'vendor_id': vendorId,
                          'store_id': storeId,
                          'received_date': today,
                          if (invNoCtrl.text.trim().isNotEmpty) 'invoice_number': invNoCtrl.text.trim(),
                          if (invNoCtrl.text.trim().isNotEmpty) 'invoice_ref': invNoCtrl.text.trim(),
                          if (gstinCtrl.text.trim().isNotEmpty) 'gstin': gstinCtrl.text.trim(),
                          'gst_percentage': double.tryParse(gstPctCtrl.text.trim()) ?? 0,
                          'gst_amount': gstAmt,
                          'subtotal': sub,
                          'total_amount': total,
                          if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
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
                        final grnId = (created['id'] ?? '').toString();
                        if (grnId.isNotEmpty && invoiceBytes != null && invoiceFilename != null) {
                          await HotelPurchaseService.uploadGrnInvoiceFile(grnId, invoiceBytes!, invoiceFilename!);
                        }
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
        );
      },
    ),
  );
}
