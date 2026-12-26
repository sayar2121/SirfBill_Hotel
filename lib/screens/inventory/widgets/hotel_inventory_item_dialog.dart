import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../../../providers/hotel_inventory_provider.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/hotel_purchase_provider.dart';
import '../../../providers/staff_hr_provider.dart';
import '../models/hotel_inventory_models.dart';
import '../services/hotel_inventory_service.dart';
import 'hotel_inventory_dialogs.dart';

/// Rich create/edit dialog for Inventory Items (Building, Department, Photo, Category, Supplier, Cost, Min Stock, HSN/GST).
Future<void> showInventoryItemDialog(
  BuildContext context, {
  required String propertyId,
  required HotelInventoryState state,
  InventoryItem? existing,
  required VoidCallback onSaved,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  await Future.wait([
    container.read(hotelPurchaseProvider.notifier).ensureLoaded(),
    container.read(staffHrProvider.notifier).ensureLoaded(),
  ]);
  if (!context.mounted) return;

  final buildings = container.read(hotelPropertyContextProvider).buildings;
  final vendors = container.read(hotelPurchaseProvider).vendors;
  final departments = <String>{
    'General',
    'Housekeeping',
    'Maintenance',
    'Front Desk',
    'Banquet',
    'Kitchen',
    ...container.read(staffHrProvider).propertyDepartments,
  }.toList();

  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final stockCtrl = TextEditingController(text: existing != null ? '${existing.currentStock}' : '0');
  final minCtrl = TextEditingController(text: existing != null ? '${existing.minStock}' : '10');
  final reorderCtrl = TextEditingController(text: existing != null ? '${existing.reorderQty}' : '25');
  final costCtrl = TextEditingController(text: existing != null ? '${existing.unitCost}' : '0');
  final hsnCtrl = TextEditingController(text: existing?.hsnCode ?? '');
  final gstCtrl = TextEditingController(text: existing != null ? '${existing.gstRate}' : '18');
  final locCtrl = TextEditingController(text: existing?.storageLocation ?? '');
  final notesCtrl = TextEditingController(text: existing?.notes ?? '');
  final batchCtrl = TextEditingController(text: existing?.batchNumber ?? '');
  final expCtrl = TextEditingController(text: existing?.expiryDate ?? '');

  String? buildingId = existing?.buildingId ?? (buildings.isNotEmpty ? buildings.first['id']?.toString() : null);
  String department = departments.contains(existing?.department) ? existing!.department : departments.first;
  String? storeId = existing?.storeId ?? (state.stores.isNotEmpty ? state.stores.first.id : null);
  String? vendorId = existing?.vendorId;
  var categories = List<InventoryCategory>.from(state.categories);
  String category = existing?.category ?? (categories.isNotEmpty ? categories.first.name : '');
  String unit = existing?.unit ?? (state.units.isNotEmpty ? state.units.first.shortCode : 'Pcs');

  Uint8List? pickedPhotoBytes;
  String? pickedPhotoName;
  String? err;
  bool saving = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final filteredStores = buildingId == null
            ? state.stores
            : state.stores.where((s) => s.buildingId == null || s.buildingId == buildingId).toList();
        final storeOptions = filteredStores.isNotEmpty ? filteredStores : state.stores;
        if (storeId != null && !storeOptions.any((s) => s.id == storeId)) {
          storeId = storeOptions.isNotEmpty ? storeOptions.first.id : null;
        }
        final selectedBuilding = buildings.where((b) => b['id']?.toString() == buildingId).firstOrNull;
        final selectedVendor = vendors.where((v) => v.id == vendorId).firstOrNull;

        return AlertDialog(
          title: Text(existing == null ? 'Add Inventory Item' : 'Edit ${existing.name}'),
          content: SizedBox(
            width: 600,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                  Row(
                    children: [
                      InkWell(
                        onTap: () async {
                          final res = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
                          if (res != null && res.files.isNotEmpty && res.files.first.bytes != null) {
                            setS(() {
                              pickedPhotoBytes = res.files.first.bytes;
                              pickedPhotoName = res.files.first.name;
                            });
                          }
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                            color: const Color(0xFFF8FAFC),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: pickedPhotoBytes != null
                              ? Image.memory(pickedPhotoBytes!, fit: BoxFit.cover)
                              : (existing != null && existing.fullPhotoUrl.isNotEmpty
                                  ? Image.network(existing.fullPhotoUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.add_a_photo_outlined))
                                  : const Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add_a_photo_outlined, size: 20, color: Color(0xFF64748B)),
                                        SizedBox(height: 2),
                                        Text('Photo', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                                      ],
                                    )),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: nameCtrl,
                              decoration: const InputDecoration(labelText: 'Item Name *', hintText: 'e.g. Bath Soap', border: OutlineInputBorder(), isDense: true),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              existing == null ? 'Item code (ITM-XXXXXX) will be auto-generated on save.' : 'Item Code: ${existing.itemCode}',
                              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        isExpanded: true,
                        initialValue: buildings.any((b) => b['id']?.toString() == buildingId) ? buildingId : null,
                        decoration: const InputDecoration(labelText: 'Building', border: OutlineInputBorder(), isDense: true),
                        items: [
                          const DropdownMenuItem<String?>(value: null, child: Text('Property-Wide')),
                          ...buildings.map((b) => DropdownMenuItem<String?>(value: b['id']?.toString(), child: Text((b['name'] ?? 'Building').toString(), overflow: TextOverflow.ellipsis))),
                        ],
                        onChanged: (v) => setS(() => buildingId = v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: department,
                        decoration: const InputDecoration(labelText: 'Department *', border: OutlineInputBorder(), isDense: true),
                        items: departments.map((d) => DropdownMenuItem(value: d, child: Text(d, overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) { if (v != null) setS(() => department = v); },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        isExpanded: true,
                        initialValue: storeOptions.any((s) => s.id == storeId) ? storeId : null,
                        decoration: const InputDecoration(labelText: 'Store', border: OutlineInputBorder(), isDense: true),
                        items: storeOptions.map((s) => DropdownMenuItem<String?>(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) => setS(() => storeId = v),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: categories.any((c) => c.name == category) ? category : null,
                        decoration: const InputDecoration(labelText: 'Category *', border: OutlineInputBorder(), isDense: true),
                        items: categories.map((c) => DropdownMenuItem(value: c.name, child: Text(c.name, overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) { if (v != null) setS(() => category = v); },
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: 'Create New Category',
                      icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF1D4ED8)),
                      onPressed: () async {
                        await HotelInventoryDialogs.showCategoryDialog(ctx, propertyId: propertyId, onSaved: () async {
                          await container.read(hotelInventoryProvider.notifier).loadAll();
                          categories = List<InventoryCategory>.from(container.read(hotelInventoryProvider).categories);
                          if (categories.isNotEmpty) category = categories.last.name;
                          setS(() {});
                        });
                      },
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        isExpanded: true,
                        initialValue: vendors.any((v) => v.id == vendorId) ? vendorId : null,
                        decoration: const InputDecoration(labelText: 'Supplier / Vendor', border: OutlineInputBorder(), isDense: true),
                        items: [
                          const DropdownMenuItem<String?>(value: null, child: Text('No Preferred Supplier')),
                          ...vendors.map((v) => DropdownMenuItem<String?>(value: v.id, child: Text('${v.name} (${v.vendorCode})', overflow: TextOverflow.ellipsis))),
                        ],
                        onChanged: (v) => setS(() => vendorId = v),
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
                    Expanded(child: TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Unit Price (₹)', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Current Stock', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: minCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Min Stock', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(controller: reorderCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Reorder Qty', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: hsnCtrl, decoration: const InputDecoration(labelText: 'HSN / SAC Code', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: gstCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'GST %', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: locCtrl, decoration: const InputDecoration(labelText: 'Rack / Bin', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(controller: batchCtrl, decoration: const InputDecoration(labelText: 'Batch # (opt)', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: ExpiryDateField(controller: expCtrl, onChanged: () => setS(() {}))),
                  ]),
                  const SizedBox(height: 10),
                  TextField(controller: notesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Notes / Specifications (opt)', border: OutlineInputBorder(), isDense: true)),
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
                      if (nameCtrl.text.trim().isEmpty || category.isEmpty) {
                        setS(() => err = 'Item Name and Category are required.');
                        return;
                      }
                      setS(() { saving = true; err = null; });
                      try {
                        final payload = <String, dynamic>{
                          'property_id': propertyId,
                          'building_id': buildingId,
                          'building_name': selectedBuilding?['name']?.toString(),
                          'department': department,
                          'store_id': storeId,
                          'vendor_id': vendorId,
                          'vendor_name': selectedVendor?.name,
                          'name': nameCtrl.text.trim(),
                          'category': category,
                          'unit': unit,
                          'current_stock': double.tryParse(stockCtrl.text.trim()) ?? 0,
                          'min_stock': double.tryParse(minCtrl.text.trim()) ?? 0,
                          'reorder_qty': double.tryParse(reorderCtrl.text.trim()) ?? 0,
                          'unit_cost': double.tryParse(costCtrl.text.trim()) ?? 0,
                          if (hsnCtrl.text.trim().isNotEmpty) 'hsn_code': hsnCtrl.text.trim(),
                          'gst_rate': double.tryParse(gstCtrl.text.trim()) ?? 0,
                          if (locCtrl.text.trim().isNotEmpty) 'storage_location': locCtrl.text.trim(),
                          if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
                          if (batchCtrl.text.trim().isNotEmpty) 'batch_number': batchCtrl.text.trim(),
                          if (expCtrl.text.trim().isNotEmpty) 'expiry_date': expCtrl.text.trim(),
                        };
                        String itemId;
                        if (existing == null) {
                          final created = await HotelInventoryService.createItem(payload);
                          itemId = created.id;
                        } else {
                          await HotelInventoryService.updateItem(existing.id, payload);
                          itemId = existing.id;
                        }
                        if (pickedPhotoBytes != null && pickedPhotoName != null) {
                          await HotelInventoryService.uploadItemPhoto(itemId, pickedPhotoBytes!, pickedPhotoName!);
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
        );
      },
    ),
  );
}
