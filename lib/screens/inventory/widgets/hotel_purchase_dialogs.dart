import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../../../notifiers/hotel_purchase_notifier.dart';
import '../../../providers/hotel_inventory_provider.dart';
import '../../../utils/form_validators.dart';
import '../../../widgets/app_skeletons.dart';
import '../models/hotel_purchase_models.dart';
import '../services/hotel_purchase_service.dart';
import 'hotel_inventory_dialogs.dart';
import 'hotel_purchase_invoice_dialog.dart';
import 'hotel_purchase_order_grn_dialogs.dart';

class HotelPurchaseDialogs {
  static Future<void> showVendorDialog(
    BuildContext context, {
    required String propertyId,
    PurchaseVendor? existing,
    required VoidCallback onSaved,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    await container.read(hotelInventoryProvider.notifier).ensureLoaded();
    if (!context.mounted) return;

    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final gstCtrl = TextEditingController(text: existing?.gstin ?? '');
    final addrCtrl = TextEditingController(text: existing?.address ?? '');
    var catOptions = <String>{
      ...container.read(hotelInventoryProvider).categories.map((c) => c.name.trim()).where((n) => n.isNotEmpty),
      if ((existing?.category ?? '').trim().isNotEmpty) existing!.category.trim(),
    }.toList();
    String selectedCategory = (existing?.category ?? '').trim().isNotEmpty
        ? existing!.category.trim()
        : (catOptions.isNotEmpty ? catOptions.first : '');
    final termsCtrl = TextEditingController(text: existing?.paymentTerms ?? 'Net 30');
    final openCtrl = TextEditingController(text: '${existing?.openingBalance ?? 0}');
    final contactCtrl = TextEditingController(text: existing?.contactPerson ?? '');
    final panCtrl = TextEditingController(text: existing?.panNumber ?? '');
    final bankCtrl = TextEditingController(text: existing?.bankName ?? '');
    final acctCtrl = TextEditingController(text: existing?.accountNumber ?? '');
    final ifscCtrl = TextEditingController(text: existing?.ifscCode ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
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
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: catOptions.contains(selectedCategory) ? selectedCategory : null,
                          decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder(), isDense: true),
                          items: catOptions.map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis))).toList(),
                          onChanged: (v) { if (v != null) setS(() => selectedCategory = v); },
                        ),
                      ),
                      IconButton(
                        tooltip: 'Create New Category',
                        icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF1D4ED8)),
                        onPressed: () async {
                          await HotelInventoryDialogs.showCategoryDialog(ctx, propertyId: propertyId, onSaved: () async {
                            await container.read(hotelInventoryProvider.notifier).loadAll();
                            final latest = container.read(hotelInventoryProvider).categories.map((c) => c.name.trim()).where((n) => n.isNotEmpty).toList();
                            setS(() {
                              catOptions = <String>{...latest, if (selectedCategory.isNotEmpty) selectedCategory}.toList();
                              if (latest.isNotEmpty) selectedCategory = latest.last;
                            });
                          });
                        },
                      ),
                      const SizedBox(width: 6),
                      Expanded(child: TextFormField(controller: termsCtrl, decoration: const InputDecoration(labelText: 'Payment Terms', border: OutlineInputBorder(), isDense: true))),
                      const SizedBox(width: 8),
                      Expanded(child: TextFormField(controller: openCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Opening Bal (₹)', border: OutlineInputBorder(), isDense: true))),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: TextFormField(controller: contactCtrl, decoration: const InputDecoration(labelText: 'Contact Person', border: OutlineInputBorder(), isDense: true))),
                      const SizedBox(width: 8),
                      Expanded(child: TextFormField(controller: panCtrl, decoration: const InputDecoration(labelText: 'PAN Number', border: OutlineInputBorder(), isDense: true))),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: TextFormField(controller: bankCtrl, decoration: const InputDecoration(labelText: 'Bank Name', border: OutlineInputBorder(), isDense: true))),
                      const SizedBox(width: 8),
                      Expanded(child: TextFormField(controller: acctCtrl, decoration: const InputDecoration(labelText: 'Account No', border: OutlineInputBorder(), isDense: true))),
                      const SizedBox(width: 8),
                      Expanded(child: TextFormField(controller: ifscCtrl, decoration: const InputDecoration(labelText: 'IFSC Code', border: OutlineInputBorder(), isDense: true))),
                    ]),
                    const SizedBox(height: 10),
                    TextFormField(controller: addrCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Business Address', border: OutlineInputBorder(), isDense: true)),
                    const SizedBox(height: 10),
                    TextFormField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes (opt)', border: OutlineInputBorder(), isDense: true)),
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
                          if (selectedCategory.isNotEmpty) 'category': selectedCategory,
                          'payment_terms': termsCtrl.text.trim(),
                          'opening_balance': double.tryParse(openCtrl.text.trim()) ?? 0,
                          if (contactCtrl.text.trim().isNotEmpty) 'contact_person': contactCtrl.text.trim(),
                          if (panCtrl.text.trim().isNotEmpty) 'pan_number': panCtrl.text.trim(),
                          if (bankCtrl.text.trim().isNotEmpty) 'bank_name': bankCtrl.text.trim(),
                          if (acctCtrl.text.trim().isNotEmpty) 'account_number': acctCtrl.text.trim(),
                          if (ifscCtrl.text.trim().isNotEmpty) 'ifsc_code': ifscCtrl.text.trim(),
                          if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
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
  }) =>
      showPurchaseOrderDialog(context, propertyId: propertyId, state: state, inv: inv, fromReq: fromReq, onSaved: onSaved);

  static Future<void> showGrnDialog(
    BuildContext context, {
    required String propertyId,
    required HotelPurchaseState state,
    required HotelInventoryState inv,
    PurchaseOrder? fromPo,
    required VoidCallback onSaved,
  }) =>
      showPurchaseGrnDialog(context, propertyId: propertyId, state: state, inv: inv, fromPo: fromPo, onSaved: onSaved);

  static Future<void> showInvoiceDialog(
    BuildContext context, {
    required String propertyId,
    required HotelPurchaseState state,
    required VoidCallback onSaved,
  }) =>
      showPurchaseInvoiceDialog(context, propertyId: propertyId, state: state, onSaved: onSaved);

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
