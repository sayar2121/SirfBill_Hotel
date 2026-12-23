import 'package:material_ui/material_ui.dart';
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

  Future<void> _addLinen() async {
    final nameCtrl = TextEditingController();
    final cleanCtrl = TextEditingController(text: '100');
    final laundryCtrl = TextEditingController(text: '0');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add / Update Linen Stock'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Item Name (e.g. Bath Towels)', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: cleanCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Clean Count', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: laundryCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'In Laundry Count', border: OutlineInputBorder())),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      try {
        await HousekeepingService.saveLinen({
          'property_id': widget.propertyId,
          'item_name': nameCtrl.text.trim(),
          'clean_count': int.tryParse(cleanCtrl.text.trim()) ?? 0,
          'laundry_count': int.tryParse(laundryCtrl.text.trim()) ?? 0,
        });
        _load();
      } catch (_) {}
    }
    nameCtrl.dispose();
    cleanCtrl.dispose();
    laundryCtrl.dispose();
  }

  Future<void> _logMinibar() async {
    final rmCtrl = TextEditingController();
    final itemsCtrl = TextEditingController();
    final amtCtrl = TextEditingController(text: '0');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Minibar Check'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: rmCtrl, decoration: const InputDecoration(labelText: 'Room Number *', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: itemsCtrl, decoration: const InputDecoration(labelText: 'Items Consumed (or "No consumption")', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Charge Amount (₹)', border: OutlineInputBorder())),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Record')),
        ],
      ),
    );
    if (ok == true && rmCtrl.text.trim().isNotEmpty) {
      try {
        await HousekeepingService.logMinibar({
          'property_id': widget.propertyId,
          'room_number': rmCtrl.text.trim(),
          'items_summary': itemsCtrl.text.trim().isEmpty ? 'No consumption' : itemsCtrl.text.trim(),
          'amount': double.tryParse(amtCtrl.text.trim()) ?? 0,
        });
        _load();
      } catch (_) {}
    }
    rmCtrl.dispose();
    itemsCtrl.dispose();
    amtCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));

    final linenPanel = _panel(
      title: 'Linen Management',
      icon: Icons.dry_cleaning_rounded,
      action: TextButton.icon(onPressed: _addLinen, icon: const Icon(Icons.add_rounded, size: 16), label: const Text('Add Linen')),
      child: _linen.isEmpty
          ? const Text('No linen records yet. Add linen inventory to track clean vs. laundry counts.')
          : Column(
              children: _linen.map((l) => ListTile(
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
    final itemCtrl = TextEditingController();
    final rmCtrl = TextEditingController();
    final byCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Lost & Found Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: itemCtrl, decoration: const InputDecoration(labelText: 'Item Description *', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: rmCtrl, decoration: const InputDecoration(labelText: 'Room Number *', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: byCtrl, decoration: const InputDecoration(labelText: 'Found By (Staff)', border: OutlineInputBorder())),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Log Item')),
        ],
      ),
    );
    if (ok == true && itemCtrl.text.trim().isNotEmpty) {
      try {
        await HousekeepingService.createLostFound({
          'property_id': widget.propertyId,
          'item_name': itemCtrl.text.trim(),
          'room_number': rmCtrl.text.trim(),
          'found_by_name': byCtrl.text.trim(),
        });
        _load();
      } catch (_) {}
    }
    itemCtrl.dispose();
    rmCtrl.dispose();
    byCtrl.dispose();
  }

  Future<void> _addDamage() async {
    final rmCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final costCtrl = TextEditingController(text: '0');
    var severity = 'Medium';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Report Room Damage'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: rmCtrl, decoration: const InputDecoration(labelText: 'Room Number *', border: OutlineInputBorder())),
              const SizedBox(height: 8),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Damage Description *', border: OutlineInputBorder())),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: severity,
                decoration: const InputDecoration(labelText: 'Severity', border: OutlineInputBorder()),
                items: const ['Low', 'Medium', 'High'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) { if (v != null) setS(() => severity = v); },
              ),
              const SizedBox(height: 8),
              TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Estimated Repair Cost (₹)', border: OutlineInputBorder())),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Report Damage')),
          ],
        ),
      ),
    );
    if (ok == true && descCtrl.text.trim().isNotEmpty) {
      try {
        await HousekeepingService.createDamageReport({
          'property_id': widget.propertyId,
          'room_number': rmCtrl.text.trim(),
          'item_name': descCtrl.text.trim().split(' ').take(3).join(' '),
          'description': descCtrl.text.trim(),
          'severity': severity,
          'estimated_cost': double.tryParse(costCtrl.text.trim()) ?? 0,
        });
        _load();
      } catch (_) {}
    }
    rmCtrl.dispose();
    descCtrl.dispose();
    costCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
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
                      title: Text('Room ${d.roomNumber} • ${d.description}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('Severity: ${d.severity} • Est. ₹${d.estimatedCost.toStringAsFixed(0)}'),
                      trailing: d.status != 'Resolved'
                          ? OutlinedButton(
                              onPressed: () async { await HousekeepingService.updateDamageStatus(d.id, 'Resolved'); _load(); },
                              child: const Text('Resolve', style: TextStyle(fontSize: 11)),
                            )
                          : const Chip(label: Text('Resolved', style: TextStyle(fontSize: 11, color: Color(0xFF16A34A)))),
                    )),
            ],
          ),
        ),
      ],
    );
  }
}
