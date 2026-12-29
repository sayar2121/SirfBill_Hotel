import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/staff_hr_provider.dart';
import '../../admin/services/staff_hr_service.dart';
import '../models/hotel_inventory_models.dart';
import '../services/hotel_inventory_service.dart';

/// Dialog for Inter-Department / Inter-Building Stock Transfers and Inter-Building Stock Requests with Transport Person / Staff assignment.
Future<void> showInventoryTransferDialog(
  BuildContext context, {
  required String propertyId,
  required HotelInventoryState state,
  required VoidCallback onSaved,
}) async {
  if (state.items.isEmpty || state.stores.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(state.stores.isEmpty ? 'No active stores found. Create a store first.' : 'No inventory items found to transfer.')),
    );
    return;
  }
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await container.read(staffHrProvider.notifier).ensureLoaded();
  } catch (_) {}
  if (!context.mounted) return;

  final propCtx = container.read(hotelPropertyContextProvider);
  final buildings = propCtx.buildings;
  final staffList = container.read(staffHrProvider).staff;

  final activeFilterBldId = propCtx.isBuildingRestricted ? propCtx.lockedBuildingId : state.selectedBuildingId;
  final isFromBuildingLocked = activeFilterBldId != null &&
      activeFilterBldId.isNotEmpty &&
      buildings.any((b) => b['id']?.toString() == activeFilterBldId);

  InventoryStore? resolveStoreForItem(InventoryItem item) {
    if (item.storeId != null) {
      final byId = state.stores.where((s) => s.id == item.storeId).firstOrNull;
      if (byId != null) return byId;
    }
    return state.stores.where((s) =>
      (item.buildingId == null || s.buildingId == item.buildingId) &&
      (s.name.toLowerCase() == item.storeName.toLowerCase() || s.department.toLowerCase() == item.department.toLowerCase())
    ).firstOrNull;
  }

  String? resolveBuildingForItem(InventoryItem item, InventoryStore? store) {
    final raw = (item.buildingId != null && item.buildingId!.isNotEmpty) ? item.buildingId : store?.buildingId;
    return (raw != null && buildings.any((b) => b['id']?.toString() == raw)) ? raw : null;
  }

  String requestType = 'Transfer'; // Transfer | Request
  String transferType = 'InterDepartment'; // InterDepartment | InterBuilding
  final firstItem = state.items.first;
  final firstStore = resolveStoreForItem(firstItem);
  String itemId = firstItem.id;
  String? fromBuildingId = isFromBuildingLocked ? activeFilterBldId : resolveBuildingForItem(firstItem, firstStore);
  String? toBuildingId = buildings.length > 1
      ? (buildings.firstWhere((b) => b['id']?.toString() != fromBuildingId, orElse: () => buildings.first)['id']?.toString())
      : fromBuildingId;
  String fromStoreId = firstStore?.id ?? state.stores.first.id;
  String toStoreId = state.stores.firstWhere((s) => s.id != fromStoreId, orElse: () => state.stores.first).id;

  bool assignStaff = staffList.isNotEmpty;
  String? transportStaffId = staffList.isNotEmpty ? staffList.first.id : null;
  final qtyCtrl = TextEditingController(text: '1');
  final personNameCtrl = TextEditingController();
  final personPhoneCtrl = TextEditingController();
  final vehicleCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  String? err;
  bool saving = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        if (isFromBuildingLocked) fromBuildingId = activeFilterBldId;
        final effectiveToBuildingId = transferType == 'InterDepartment' ? fromBuildingId : toBuildingId;

        final fromBld = buildings.where((b) => b['id']?.toString() == fromBuildingId).firstOrNull;
        final toBld = buildings.where((b) => b['id']?.toString() == effectiveToBuildingId).firstOrNull;
        final selectedStaff = staffList.where((s) => s.id == transportStaffId).firstOrNull;
        final isDiffBuilding = transferType == 'InterBuilding' && (fromBuildingId ?? '') != (effectiveToBuildingId ?? '');

        List<InventoryStore> storesFor(String? bId) {
          List<InventoryStore> raw;
          if (bId == null || bId.isEmpty) {
            final propStores = state.stores.where((s) => s.buildingId == null || s.buildingId!.isEmpty).toList();
            raw = propStores.isNotEmpty ? propStores : state.stores;
          } else {
            final exact = state.stores.where((s) => s.buildingId == bId).toList();
            if (exact.isNotEmpty) {
              raw = exact;
            } else {
              final shared = state.stores.where((s) => s.buildingId == null || s.buildingId!.isEmpty).toList();
              raw = shared.isNotEmpty ? shared : state.stores;
            }
          }
          final seen = <String>{};
          return raw.where((s) {
            final key = bId != null && bId.isNotEmpty
                ? '${s.name.trim().toLowerCase()}|${s.department.trim().toLowerCase()}'
                : '${s.buildingId ?? ''}|${s.name.trim().toLowerCase()}|${s.department.trim().toLowerCase()}';
            return seen.add(key);
          }).toList();
        }

        final fromStores = storesFor(fromBuildingId);
        final toStores = storesFor(effectiveToBuildingId);
        if (!fromStores.any((s) => s.id == fromStoreId) && fromStores.isNotEmpty) {
          fromStoreId = fromStores.first.id;
        }
        if (!toStores.any((s) => s.id == toStoreId) && toStores.isNotEmpty) {
          toStoreId = toStores.first.id;
        }
        if (!isDiffBuilding && toStoreId == fromStoreId && toStores.length > 1) {
          toStoreId = toStores.firstWhere((s) => s.id != fromStoreId, orElse: () => toStores.first).id;
        }

        final toBuildingOptions = (transferType == 'InterBuilding' && isFromBuildingLocked && buildings.length > 1)
            ? buildings.where((b) => b['id']?.toString() != fromBuildingId).toList()
            : buildings;
        if (transferType == 'InterBuilding' &&
            toBuildingId != null &&
            toBuildingOptions.isNotEmpty &&
            !toBuildingOptions.any((b) => b['id']?.toString() == toBuildingId)) {
          toBuildingId = toBuildingOptions.first['id']?.toString();
        }

        String buildingNameOf(String? bId) {
          if (bId == null || bId.isEmpty) return 'Property-Wide';
          return (buildings.where((b) => b['id']?.toString() == bId).firstOrNull?['name'] ?? 'Property-Wide').toString();
        }

        String storeLabel(InventoryStore s) {
          final bName = buildingNameOf(s.buildingId);
          return '$bName • ${s.name} (${s.department})';
        }

        return AlertDialog(
          title: Text(requestType == 'Request' ? 'Request Stock from Another Building' : 'Stock Transfer'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ChoiceChip(
                        label: const Text('Direct Transfer', style: TextStyle(fontSize: 12)),
                        selected: requestType == 'Transfer',
                        onSelected: (_) => setS(() => requestType = 'Transfer'),
                      ),
                      ChoiceChip(
                        label: const Text('Request Goods (From Another Building)', style: TextStyle(fontSize: 12)),
                        selected: requestType == 'Request',
                        onSelected: (_) => setS(() {
                          requestType = 'Request';
                          transferType = 'InterBuilding';
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Inter-Department', style: TextStyle(fontSize: 12)),
                        selected: transferType == 'InterDepartment',
                        onSelected: (_) => setS(() => transferType = 'InterDepartment'),
                      ),
                      ChoiceChip(
                        label: const Text('Inter-Building', style: TextStyle(fontSize: 12)),
                        selected: transferType == 'InterBuilding',
                        onSelected: (_) => setS(() => transferType = 'InterBuilding'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: state.items.any((i) => i.id == itemId) ? itemId : state.items.first.id,
                        decoration: const InputDecoration(labelText: 'Item *', border: OutlineInputBorder(), isDense: true),
                        items: state.items
                            .map((i) => DropdownMenuItem(
                                  value: i.id,
                                  child: Text('${i.name} (${i.currentStock.toStringAsFixed(0)} ${i.unit}${i.storeName.isNotEmpty ? ' • ${i.storeName}' : ''})', overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          final picked = state.items.where((i) => i.id == v).firstOrNull;
                          setS(() {
                            itemId = v;
                            if (picked != null) {
                              final matchedStore = resolveStoreForItem(picked);
                              if (!isFromBuildingLocked) {
                                fromBuildingId = resolveBuildingForItem(picked, matchedStore);
                              }
                              if (matchedStore != null) {
                                fromStoreId = matchedStore.id;
                              }
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity *', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  if (buildings.isNotEmpty || state.stores.any((s) => s.buildingId == null)) ...[
                    const SizedBox(height: 10),
                    if (transferType == 'InterDepartment')
                      DropdownButtonFormField<String?>(
                        key: ValueKey('deptBld_${isFromBuildingLocked}_$fromBuildingId'),
                        isExpanded: true,
                        initialValue: fromBuildingId != null && buildings.any((b) => b['id']?.toString() == fromBuildingId) ? fromBuildingId : null,
                        decoration: InputDecoration(
                          labelText: isFromBuildingLocked ? 'Building (Locked)' : 'Building / Scope *',
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: [
                          if (!isFromBuildingLocked) const DropdownMenuItem<String?>(value: null, child: Text('Property-Wide (Shared Stores)')),
                          ...buildings.map((b) => DropdownMenuItem<String?>(value: b['id']?.toString(), child: Text((b['name'] ?? 'Building').toString(), overflow: TextOverflow.ellipsis))),
                        ],
                        onChanged: isFromBuildingLocked ? null : (v) => setS(() => fromBuildingId = v),
                      )
                    else
                      Row(children: [
                        Expanded(
                          child: DropdownButtonFormField<String?>(
                            key: ValueKey('fromBld_${isFromBuildingLocked}_$fromBuildingId'),
                            isExpanded: true,
                            initialValue: fromBuildingId != null && buildings.any((b) => b['id']?.toString() == fromBuildingId) ? fromBuildingId : null,
                            decoration: InputDecoration(
                              labelText: isFromBuildingLocked ? 'From Building (Locked)' : 'From Building / Scope',
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                            items: [
                              if (!isFromBuildingLocked) const DropdownMenuItem<String?>(value: null, child: Text('Property-Wide (Shared Stores)')),
                              ...buildings.map((b) => DropdownMenuItem<String?>(value: b['id']?.toString(), child: Text((b['name'] ?? 'Building').toString(), overflow: TextOverflow.ellipsis))),
                            ],
                            onChanged: isFromBuildingLocked ? null : (v) => setS(() => fromBuildingId = v),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String?>(
                            key: ValueKey('toBld_${fromBuildingId}_$toBuildingId'),
                            isExpanded: true,
                            initialValue: toBuildingId != null && toBuildingOptions.any((b) => b['id']?.toString() == toBuildingId) ? toBuildingId : null,
                            decoration: const InputDecoration(labelText: 'To Building / Scope', border: OutlineInputBorder(), isDense: true),
                            items: [
                              const DropdownMenuItem<String?>(value: null, child: Text('Property-Wide (Shared Stores)')),
                              ...toBuildingOptions.map((b) => DropdownMenuItem<String?>(value: b['id']?.toString(), child: Text((b['name'] ?? 'Building').toString(), overflow: TextOverflow.ellipsis))),
                            ],
                            onChanged: (v) => setS(() => toBuildingId = v),
                          ),
                        ),
                      ]),
                  ],
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: ValueKey('fromStore_${transferType}_${fromBuildingId}_$fromStoreId'),
                        isExpanded: true,
                        initialValue: fromStores.any((s) => s.id == fromStoreId) ? fromStoreId : null,
                        decoration: const InputDecoration(labelText: 'From Store / Dept *', border: OutlineInputBorder(), isDense: true),
                        items: fromStores.map((s) => DropdownMenuItem<String>(value: s.id, child: Text(storeLabel(s), overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          setS(() {
                            fromStoreId = v;
                            if (!isDiffBuilding && toStoreId == fromStoreId) {
                              final alt = toStores.where((s) => s.id != fromStoreId).firstOrNull;
                              if (alt != null) toStoreId = alt.id;
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: ValueKey('toStore_${transferType}_${effectiveToBuildingId}_${fromStoreId}_$toStoreId'),
                        isExpanded: true,
                        initialValue: (!isDiffBuilding && toStoreId == fromStoreId) || !toStores.any((s) => s.id == toStoreId) ? null : toStoreId,
                        decoration: const InputDecoration(labelText: 'To Store / Dept *', border: OutlineInputBorder(), isDense: true),
                        items: toStores.map((s) {
                          final disabled = !isDiffBuilding && s.id == fromStoreId;
                          return DropdownMenuItem<String>(
                            value: s.id,
                            enabled: !disabled,
                            child: Text(
                              disabled ? '${storeLabel(s)} (Source)' : storeLabel(s),
                              overflow: TextOverflow.ellipsis,
                              style: disabled ? const TextStyle(color: Color(0xFF94A3B8)) : null,
                            ),
                          );
                        }).toList(),
                        onChanged: (v) { if (v != null && (isDiffBuilding || v != fromStoreId)) setS(() => toStoreId = v); },
                      ),
                    ),
                  ]),
                  if (!isDiffBuilding && toStores.length <= 1)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text('Create another store in this building or select Inter-Building transfer to choose a destination store.', style: TextStyle(fontSize: 11.5, color: Color(0xFFD97706))),
                    ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      const Text('Transport / Delivery Person', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      ChoiceChip(
                        label: const Text('Assign Staff', style: TextStyle(fontSize: 11)),
                        selected: assignStaff,
                        visualDensity: VisualDensity.compact,
                        onSelected: staffList.isEmpty ? null : (_) => setS(() => assignStaff = true),
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: const Text('External Person', style: TextStyle(fontSize: 11)),
                        selected: !assignStaff,
                        visualDensity: VisualDensity.compact,
                        onSelected: (_) => setS(() => assignStaff = false),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (assignStaff && staffList.isNotEmpty) ...[
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: staffList.any((s) => s.id == transportStaffId) ? transportStaffId : null,
                      decoration: const InputDecoration(labelText: 'Assigned Staff for Transport', border: OutlineInputBorder(), isDense: true),
                      items: staffList.map((s) {
                        final stColor = switch (s.workStatus.toLowerCase()) {
                          'free' => const Color(0xFF16A34A),
                          'assigned' || 'working' => const Color(0xFFD97706),
                          _ => const Color(0xFF64748B),
                        };
                        return DropdownMenuItem<String?>(
                          value: s.id,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${s.fullName} • ${s.designation} (${s.department})${s.buildingName.isNotEmpty ? ' • ${s.buildingName}' : ''}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: stColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                                child: Text(s.workStatus, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: stColor)),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (v) => setS(() => transportStaffId = v),
                    ),
                    if (selectedStaff != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE2E8F0))),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${selectedStaff.fullName} • ${selectedStaff.designation}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
                                  const SizedBox(height: 2),
                                  Text('${selectedStaff.department}${selectedStaff.buildingName.isNotEmpty ? ' • ${selectedStaff.buildingName}' : ''} • ${selectedStaff.phone.isNotEmpty ? selectedStaff.phone : 'No phone'}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                                  if ((selectedStaff.currentAssignmentLabel ?? '').isNotEmpty)
                                    Text('Current: ${selectedStaff.currentAssignmentType ?? 'Task'} — ${selectedStaff.currentAssignmentLabel}', style: const TextStyle(fontSize: 11, color: Color(0xFFD97706), fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (selectedStaff.workStatus.toLowerCase() == 'free' ? const Color(0xFF16A34A) : const Color(0xFFD97706)).withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(selectedStaff.workStatus, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: selectedStaff.workStatus.toLowerCase() == 'free' ? const Color(0xFF16A34A) : const Color(0xFFD97706))),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ] else
                    Row(children: [
                      Expanded(child: TextField(controller: personNameCtrl, decoration: const InputDecoration(labelText: 'Transport Person Name', border: OutlineInputBorder(), isDense: true))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: personPhoneCtrl, decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder(), isDense: true))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: vehicleCtrl, decoration: const InputDecoration(labelText: 'Vehicle No (opt)', border: OutlineInputBorder(), isDense: true))),
                    ]),
                  const SizedBox(height: 10),
                  TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes / Reason (opt)', border: OutlineInputBorder(), isDense: true)),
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
                      if (!isDiffBuilding && toStoreId == fromStoreId) {
                        setS(() => err = 'Select a different destination store or switch to Inter-Building.');
                        return;
                      }
                      setS(() { saving = true; err = null; });
                      try {
                        final nextStatus = requestType == 'Request'
                            ? 'Requested'
                            : (transferType == 'InterBuilding' ? 'Initiated' : 'Received');
                        await HotelInventoryService.createTransfer({
                          'property_id': propertyId,
                          'item_id': itemId,
                          'from_store_id': fromStoreId,
                          'to_store_id': toStoreId,
                          'transfer_type': transferType,
                          'request_type': requestType,
                          if (transferType == 'InterBuilding') ...{
                            'from_building_id': fromBuildingId,
                            'from_building_name': fromBld?['name']?.toString(),
                            'to_building_id': effectiveToBuildingId,
                            'to_building_name': toBld?['name']?.toString(),
                          },
                          if (assignStaff && selectedStaff != null) ...{
                            'transport_staff_id': selectedStaff.id,
                            'transport_person_name': selectedStaff.fullName,
                            'transport_person_phone': selectedStaff.phone,
                          } else ...{
                            if (personNameCtrl.text.trim().isNotEmpty) 'transport_person_name': personNameCtrl.text.trim(),
                            if (personPhoneCtrl.text.trim().isNotEmpty) 'transport_person_phone': personPhoneCtrl.text.trim(),
                            if (vehicleCtrl.text.trim().isNotEmpty) 'vehicle_no': vehicleCtrl.text.trim(),
                          },
                          'status': nextStatus,
                          'quantity': qty,
                          if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
                        });
                        if (assignStaff && selectedStaff != null && nextStatus != 'Received') {
                          final itemName = state.items.where((i) => i.id == itemId).firstOrNull?.name ?? 'Stock';
                          final fromLabel = fromBld?['name']?.toString() ?? 'Property-Wide';
                          final toLabel = toBld?['name']?.toString() ?? 'Property-Wide';
                          try {
                            await StaffHrService.updateStaff(selectedStaff.id, {
                              'work_status': 'Assigned',
                              'current_assignment_type': 'Stock Transfer',
                              'current_assignment_label': '$itemName ($fromLabel → $toLabel)',
                            });
                            container.read(staffHrProvider.notifier).loadAll();
                          } catch (_) {}
                        }
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = HotelInventoryService.extractError(e); });
                      }
                    },
              child: Text(saving ? 'Submitting...' : (requestType == 'Request' ? 'Send Request' : 'Transfer Stock')),
            ),
          ],
        );
      },
    ),
  );
}
