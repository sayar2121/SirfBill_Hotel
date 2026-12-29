import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_inventory_provider.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../models/housekeeping_models.dart';
import '../services/housekeeping_service.dart';

class HousekeepingLinenMinibarTab extends StatefulWidget {
  final String propertyId;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;

  const HousekeepingLinenMinibarTab({
    super.key,
    required this.propertyId,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
  });

  @override
  State<HousekeepingLinenMinibarTab> createState() => _HousekeepingLinenMinibarTabState();
}

class _HousekeepingLinenMinibarTabState extends State<HousekeepingLinenMinibarTab> {
  List<HousekeepingLinenItem> _linen = const [];
  List<MinibarCheckRecord> _minibar = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await Future.wait([
      HousekeepingService.fetchLinen(widget.propertyId),
      HousekeepingService.fetchMinibar(widget.propertyId),
    ]);
    if (!mounted) return;
    setState(() {
      _linen = res[0] as List<HousekeepingLinenItem>;
      _minibar = res[1] as List<MinibarCheckRecord>;
      _loading = false;
    });
  }

  Future<void> _addLinen({HousekeepingLinenItem? existing}) async {
    final container = ProviderScope.containerOf(context, listen: false);
    await container.read(hotelInventoryProvider.notifier).ensureLoaded();
    if (!mounted) return;
    final inv = container.read(hotelInventoryProvider);

    final nameCtrl = TextEditingController(text: existing?.itemName ?? '');
    final cleanCtrl = TextEditingController(text: '${existing?.cleanCount ?? 100}');
    final laundryCtrl = TextEditingController(text: '${existing?.laundryCount ?? 0}');
    final dmgCtrl = TextEditingController(text: '0');
    final deductCtrl = TextEditingController(text: '0');
    String? invItemId;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(existing == null ? 'Add Linen Stock' : 'Update ${existing.itemName}'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Item Name (e.g. Bath Towels) *', border: OutlineInputBorder(), isDense: true)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: TextField(controller: cleanCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Clean Count', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: laundryCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'In Laundry', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: dmgCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Damaged', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  if (inv.items.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: invItemId,
                      decoration: const InputDecoration(labelText: 'Deduct Issued/Damaged from Inventory (opt)', border: OutlineInputBorder(), isDense: true),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('No Inventory Deduction')),
                        ...inv.items.map((i) => DropdownMenuItem<String?>(value: i.id, child: Text('${i.name} (${i.currentStock.toStringAsFixed(0)} ${i.unit})', overflow: TextOverflow.ellipsis))),
                      ],
                      onChanged: (v) => setS(() => invItemId = v),
                    ),
                    if (invItemId != null) ...[
                      const SizedBox(height: 8),
                      TextField(controller: deductCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Deduct Qty from Inventory', border: OutlineInputBorder(), isDense: true)),
                    ],
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
          ],
        ),
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      try {
        final deductQty = double.tryParse(deductCtrl.text.trim()) ?? 0;
        final payload = <String, dynamic>{
          'property_id': widget.propertyId,
          'item_name': nameCtrl.text.trim(),
          'clean_count': int.tryParse(cleanCtrl.text.trim()) ?? 0,
          'laundry_count': int.tryParse(laundryCtrl.text.trim()) ?? 0,
          'damaged_count': int.tryParse(dmgCtrl.text.trim()) ?? 0,
          if (invItemId != null && deductQty > 0) ...{
            'inventory_item_id': invItemId,
            'deduct_qty': deductQty,
          },
        };
        if (existing == null) {
          await HousekeepingService.saveLinen(payload);
        } else {
          await HousekeepingService.updateLinen(existing.id, payload);
        }
        if (invItemId != null && deductQty > 0) container.read(hotelInventoryProvider.notifier).loadAll();
        _load();
      } catch (_) {}
    }
    nameCtrl.dispose();
    cleanCtrl.dispose();
    laundryCtrl.dispose();
    dmgCtrl.dispose();
    deductCtrl.dispose();
  }

  Future<void> _logMinibar() async {
    final container = ProviderScope.containerOf(context, listen: false);
    await container.read(hotelInventoryProvider.notifier).ensureLoaded();
    if (!mounted) return;
    final rooms = container.read(hotelPropertyContextProvider).rooms;
    final inv = container.read(hotelInventoryProvider);

    String? roomId = rooms.isNotEmpty ? rooms.first['id']?.toString() : null;
    final rmCtrl = TextEditingController(text: rooms.isNotEmpty ? (rooms.first['room_number'] ?? '').toString() : '');
    String? invItemId;
    final itemsCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final amtCtrl = TextEditingController(text: '0');
    bool chargeToGuest = true;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Log Minibar Check'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (rooms.isNotEmpty)
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: roomId,
                      decoration: const InputDecoration(labelText: 'Room *', border: OutlineInputBorder(), isDense: true),
                      items: rooms.map((r) => DropdownMenuItem<String?>(value: r['id']?.toString(), child: Text('Room ${r['room_number']} (${r['status']})'))).toList(),
                      onChanged: (v) {
                        final rm = rooms.where((r) => r['id']?.toString() == v).firstOrNull;
                        setS(() {
                          roomId = v;
                          rmCtrl.text = (rm?['room_number'] ?? '').toString();
                        });
                      },
                    )
                  else
                    TextField(controller: rmCtrl, decoration: const InputDecoration(labelText: 'Room Number *', border: OutlineInputBorder(), isDense: true)),
                  if (inv.items.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: invItemId,
                      decoration: const InputDecoration(labelText: 'Consumed Inventory Product (opt)', border: OutlineInputBorder(), isDense: true),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('Custom / No Inventory Link')),
                        ...inv.items.map((i) => DropdownMenuItem<String?>(value: i.id, child: Text('${i.name} (₹${i.unitCost.toStringAsFixed(0)} • ${i.currentStock.toStringAsFixed(0)} left)', overflow: TextOverflow.ellipsis))),
                      ],
                      onChanged: (v) {
                        final it = inv.items.where((x) => x.id == v).firstOrNull;
                        setS(() {
                          invItemId = v;
                          if (it != null) {
                            final q = double.tryParse(qtyCtrl.text.trim()) ?? 1;
                            itemsCtrl.text = '${q.toStringAsFixed(0)}x ${it.name}';
                            amtCtrl.text = (it.unitCost * q).toStringAsFixed(0);
                          }
                        });
                      },
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Qty', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(flex: 2, child: TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Charge Amount (₹)', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  const SizedBox(height: 8),
                  TextField(controller: itemsCtrl, decoration: const InputDecoration(labelText: 'Items Summary (e.g. 2x Soda)', border: OutlineInputBorder(), isDense: true)),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Post Charge to Active Guest Folio', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    value: chargeToGuest,
                    onChanged: (v) => setS(() => chargeToGuest = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Record')),
          ],
        ),
      ),
    );
    if (ok == true && rmCtrl.text.trim().isNotEmpty) {
      try {
        final it = invItemId != null ? inv.items.where((x) => x.id == invItemId).firstOrNull : null;
        final qty = double.tryParse(qtyCtrl.text.trim()) ?? 1;
        final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
        await HousekeepingService.logMinibar({
          'property_id': widget.propertyId,
          if (roomId != null) 'room_id': roomId,
          'room_number': rmCtrl.text.trim(),
          'items_summary': itemsCtrl.text.trim().isEmpty ? 'No consumption' : itemsCtrl.text.trim(),
          'amount': amt,
          'charge_to_guest': chargeToGuest && amt > 0,
          if (it != null) ...{
            'store_id': it.storeId,
            'items': [
              {'item_id': it.id, 'name': it.name, 'quantity': qty, 'unit_price': qty > 0 ? amt / qty : amt}
            ],
          },
        });
        if (it != null) container.read(hotelInventoryProvider.notifier).loadAll();
        _load();
      } catch (_) {}
    }
    rmCtrl.dispose();
    itemsCtrl.dispose();
    qtyCtrl.dispose();
    amtCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const AppTableSkeleton(rows: 5, columns: 4);

    final linenPanel = _panel(
      title: 'Linen Management',
      icon: Icons.dry_cleaning_rounded,
      action: TextButton.icon(onPressed: _addLinen, icon: const Icon(Icons.add_rounded, size: 16), label: const Text('Add Linen')),
      child: _linen.isEmpty
          ? const Text('No linen records yet. Add linen inventory to track clean vs. laundry counts.')
          : Column(
              children: _linen.map((l) => ListTile(
                    onTap: () => _addLinen(existing: l),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.itemName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    subtitle: Text('Clean: ${l.cleanCount}  •  Laundry: ${l.laundryCount}', style: const TextStyle(fontSize: 11.5)),
                    trailing: _badge(l.status, l.status.toLowerCase().contains('low') ? const Color(0xFFD97706) : const Color(0xFF16A34A)),
                  )).toList(),
            ),
    );

    final minibarPanel = _panel(
      title: 'Minibar Checking',
      icon: Icons.local_bar_rounded,
      action: TextButton.icon(onPressed: _logMinibar, icon: const Icon(Icons.add_rounded, size: 16), label: const Text('Log Check')),
      child: _minibar.isEmpty
          ? const Text('No minibar checks logged yet.')
          : Column(
              children: _minibar.map((m) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('Room ${m.roomNumber}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    subtitle: Text('${m.itemsSummary} (₹${m.amount.toStringAsFixed(0)})', style: const TextStyle(fontSize: 11.5)),
                    trailing: _badge(m.status, const Color(0xFF1D4ED8)),
                  )).toList(),
            ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 700) {
          return Column(children: [linenPanel, const SizedBox(height: 14), minibarPanel]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Expanded(child: linenPanel), const SizedBox(width: 14), Expanded(child: minibarPanel)],
        );
      },
    );
  }

  Widget _panel({required String title, required IconData icon, Widget? action, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: widget.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: widget.borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Icon(icon, size: 18, color: const Color(0xFF1D4ED8)), const SizedBox(width: 8), Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5))), if (action != null) action]),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
        child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
      );
}

