import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_inventory_provider.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../models/housekeeping_models.dart';
import '../services/housekeeping_service.dart';
import 'damage_report_detail_dialog.dart';

class HousekeepingLostAndDamageTab extends StatefulWidget {
  final String propertyId;
  final Color cardBg;
  final Color borderColor;

  const HousekeepingLostAndDamageTab({
    super.key,
    required this.propertyId,
    required this.cardBg,
    required this.borderColor,
  });

  @override
  State<HousekeepingLostAndDamageTab> createState() => _HousekeepingLostAndDamageTabState();
}

class _HousekeepingLostAndDamageTabState extends State<HousekeepingLostAndDamageTab> {
  List<LostFoundRecord> _lostFound = const [];
  List<DamageReportRecord> _damages = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant HousekeepingLostAndDamageTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.propertyId != widget.propertyId) _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await Future.wait([
      HousekeepingService.fetchLostFound(widget.propertyId),
      HousekeepingService.fetchDamageReports(widget.propertyId),
    ]);
    if (!mounted) return;
    setState(() {
      _lostFound = res[0] as List<LostFoundRecord>;
      _damages = res[1] as List<DamageReportRecord>;
      _loading = false;
    });
  }

  Future<void> _addLostFound() async {
    final rooms = ProviderScope.containerOf(context, listen: false).read(hotelPropertyContextProvider).rooms;
    String? roomId = rooms.isNotEmpty ? rooms.first['id']?.toString() : null;
    final itemCtrl = TextEditingController();
    final rmCtrl = TextEditingController(text: rooms.isNotEmpty ? (rooms.first['room_number'] ?? '').toString() : '');
    final byCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Log Lost & Found Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: itemCtrl, decoration: const InputDecoration(labelText: 'Item Description *', border: OutlineInputBorder(), isDense: true)),
              const SizedBox(height: 8),
              if (rooms.isNotEmpty)
                DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: roomId,
                  decoration: const InputDecoration(labelText: 'Room *', border: OutlineInputBorder(), isDense: true),
                  items: rooms.map((r) => DropdownMenuItem<String?>(value: r['id']?.toString(), child: Text('Room ${r['room_number']}'))).toList(),
                  onChanged: (v) {
                    final rm = rooms.where((r) => r['id']?.toString() == v).firstOrNull;
                    setS(() { roomId = v; rmCtrl.text = (rm?['room_number'] ?? '').toString(); });
                  },
                )
              else
                TextField(controller: rmCtrl, decoration: const InputDecoration(labelText: 'Room Number *', border: OutlineInputBorder(), isDense: true)),
              const SizedBox(height: 8),
              TextField(controller: byCtrl, decoration: const InputDecoration(labelText: 'Found By (Staff)', border: OutlineInputBorder(), isDense: true)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Log Item')),
          ],
        ),
      ),
    );
    if (ok == true && itemCtrl.text.trim().isNotEmpty) {
      try {
        await HousekeepingService.createLostFound({
          'property_id': widget.propertyId,
          if (roomId != null) 'room_id': roomId,
          'item_name': itemCtrl.text.trim(),
          'room_number': rmCtrl.text.trim(),
          if (byCtrl.text.trim().isNotEmpty) 'found_by_name': byCtrl.text.trim(),
        });
        await _load();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lost & Found item logged.')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to log Lost & Found: $e')));
        }
      }
    }
    itemCtrl.dispose();
    rmCtrl.dispose();
    byCtrl.dispose();
  }

  Future<void> _addDamage() async {
    final container = ProviderScope.containerOf(context, listen: false);
    await container.read(hotelInventoryProvider.notifier).ensureLoaded();
    if (!mounted) return;
    final rooms = container.read(hotelPropertyContextProvider).rooms;
    final inv = container.read(hotelInventoryProvider);

    String? roomId = rooms.isNotEmpty ? rooms.first['id']?.toString() : null;
    final rmCtrl = TextEditingController(text: rooms.isNotEmpty ? (rooms.first['room_number'] ?? '').toString() : '');
    final descCtrl = TextEditingController();
    final costCtrl = TextEditingController(text: '0');
    String? replItemId;
    final replQtyCtrl = TextEditingController(text: '1');
    var severity = 'Medium';
    bool chargeToGuest = true;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Report Damage / Missing Item'),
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
                        setS(() { roomId = v; rmCtrl.text = (rm?['room_number'] ?? '').toString(); });
                      },
                    )
                  else
                    TextField(controller: rmCtrl, decoration: const InputDecoration(labelText: 'Room Number *', border: OutlineInputBorder(), isDense: true)),
                  const SizedBox(height: 8),
                  TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Damage / Missing Description *', border: OutlineInputBorder(), isDense: true)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: severity,
                        decoration: const InputDecoration(labelText: 'Severity', border: OutlineInputBorder(), isDense: true),
                        items: const ['Low', 'Medium', 'High'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                        onChanged: (v) { if (v != null) setS(() => severity = v); },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Charge / Cost (₹)', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  if (inv.items.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: replItemId,
                      decoration: const InputDecoration(labelText: 'Replacement Item from Inventory (opt)', border: OutlineInputBorder(), isDense: true),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('No Inventory Replacement')),
                        ...inv.items.map((i) => DropdownMenuItem<String?>(value: i.id, child: Text('${i.name} (${i.currentStock.toStringAsFixed(0)} left)', overflow: TextOverflow.ellipsis))),
                      ],
                      onChanged: (v) => setS(() => replItemId = v),
                    ),
                    if (replItemId != null) ...[
                      const SizedBox(height: 8),
                      TextField(controller: replQtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Replacement Qty', border: OutlineInputBorder(), isDense: true)),
                    ],
                  ],
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Charge to Active Guest Folio', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    value: chargeToGuest,
                    onChanged: (v) => setS(() => chargeToGuest = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Report')),
          ],
        ),
      ),
    );
    if (ok == true && descCtrl.text.trim().isNotEmpty) {
      try {
        final replQty = double.tryParse(replQtyCtrl.text.trim()) ?? 1;
        await HousekeepingService.createDamageReport({
          'property_id': widget.propertyId,
          if (roomId != null) 'room_id': roomId,
          'room_number': rmCtrl.text.trim(),
          'item_name': descCtrl.text.trim().split(' ').take(3).join(' '),
          'description': descCtrl.text.trim(),
          'severity': severity,
          'estimated_cost': double.tryParse(costCtrl.text.trim()) ?? 0,
          'charge_to_guest': chargeToGuest,
          if (replItemId != null && replQty > 0) ...{
            'replacement_item_id': replItemId,
            'replacement_qty': replQty,
          },
        });
        if (replItemId != null) container.read(hotelInventoryProvider.notifier).loadAll();
        await _load();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Damage report submitted.')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to report damage: $e')));
        }
      }
    }
    rmCtrl.dispose();
    descCtrl.dispose();
    costCtrl.dispose();
    replQtyCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const AppTableSkeleton(rows: 5, columns: 4);
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: widget.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: widget.borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Expanded(child: Text('Lost & Found Register', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5))),
                TextButton.icon(onPressed: _addLostFound, icon: const Icon(Icons.add_rounded, size: 16), label: const Text('Log Found Item')),
              ]),
              const SizedBox(height: 8),
              if (_lostFound.isEmpty)
                const Text('No lost & found items logged.')
              else
                ..._lostFound.map((f) => ListTile(
                      dense: true,
                      title: Text('${f.itemName} (Room ${f.roomNumber})', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('Found by ${f.foundBy} • ${f.foundDate}'),
                      trailing: f.status == 'Stored' || f.status == 'Found'
                          ? OutlinedButton(
                              onPressed: () async { await HousekeepingService.updateLostFoundStatus(f.id, 'Claimed'); _load(); },
                              child: const Text('Mark Claimed', style: TextStyle(fontSize: 11)),
                            )
                          : Chip(label: Text(f.status, style: const TextStyle(fontSize: 11))),
                    )),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: widget.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: widget.borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Expanded(child: Text('Damage Reporting', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5))),
                TextButton.icon(onPressed: _addDamage, icon: const Icon(Icons.report_problem_outlined, size: 16), label: const Text('Report Damage')),
              ]),
              const SizedBox(height: 8),
              if (_damages.isEmpty)
                const Text('No room damages reported.')
              else
                ..._damages.map((d) => ListTile(
                      dense: true,
                      onTap: () => showDamageReportDetailDialog(context, report: d, onUpdated: _load),
                      title: Text('Room ${d.roomNumber}${d.guestName.isNotEmpty ? ' • ${d.guestName}' : ''} • ${d.description}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('Severity: ${d.severity} • Fine: ₹${d.estimatedCost.toStringAsFixed(0)} • Payment: ${d.isPaymentResolved ? 'Resolved' : 'Due'}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (d.status != 'Resolved' && d.status != 'ChargedToGuest') ...[
                            OutlinedButton(
                              onPressed: () async { await HousekeepingService.updateDamageStatus(d.id, 'ChargedToGuest'); _load(); },
                              child: const Text('Charge Guest', style: TextStyle(fontSize: 11)),
                            ),
                            const SizedBox(width: 6),
                          ],
                          OutlinedButton(
                            onPressed: () async {
                              await HousekeepingService.updateDamageStatus(d.id, d.isPaymentResolved ? 'Due' : 'Resolved');
                              _load();
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: d.isPaymentResolved ? const Color(0xFFD97706) : const Color(0xFF16A34A),
                            ),
                            child: Text(d.isPaymentResolved ? 'Mark as Due' : 'Mark as Resolved', style: const TextStyle(fontSize: 11)),
                          ),
                        ],
                      ),
                    )),
            ],
          ),
        ),
      ],
    );
  }
}
