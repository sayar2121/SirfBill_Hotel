import 'package:material_ui/material_ui.dart';
import '../models/pms_reservation_models.dart';
import '../services/pms_partner_service.dart';

class PartnerMasterDialog extends StatefulWidget {
  final String propertyId;
  final VoidCallback? onChanged;

  const PartnerMasterDialog({
    super.key,
    required this.propertyId,
    this.onChanged,
  });

  @override
  State<PartnerMasterDialog> createState() => _PartnerMasterDialogState();
}

class _PartnerMasterDialogState extends State<PartnerMasterDialog>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  bool _loading = true;
  String? _error;
  List<PmsPartnerOption> _corporates = const [];
  List<PmsPartnerOption> _agents = const [];
  List<PmsPartnerOption> _otas = const [];
  List<PmsPartnerOption> _groups = const [];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        PmsPartnerService.fetchCorporates(widget.propertyId),
        PmsPartnerService.fetchTravelAgents(widget.propertyId),
        PmsPartnerService.fetchOtas(widget.propertyId),
        PmsPartnerService.fetchGroupBookings(widget.propertyId),
      ]);
      if (!mounted) return;
      setState(() {
        _corporates = results[0];
        _agents = results[1];
        _otas = results[2];
        _groups = results[3];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = PmsPartnerService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _openCreateOrEdit(int tabIdx, {PmsPartnerOption? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final codeCtrl = TextEditingController(text: existing?.code ?? '');
    final contactCtrl = TextEditingController(text: existing?.contactPerson ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final extraCtrl = TextEditingController(
      text: tabIdx == 1
          ? '${existing?.commissionPct ?? 10}'
          : (tabIdx == 3 ? '${existing?.totalRooms ?? 5}' : ''),
    );
    var isActive = existing?.isActive ?? true;
    String? formError;

    final title = switch (tabIdx) {
      0 => existing == null ? 'Add Corporate' : 'Edit Corporate',
      1 => existing == null ? 'Add Travel Agent' : 'Edit Travel Agent',
      2 => existing == null ? 'Add OTA' : 'Edit OTA',
      _ => existing == null ? 'Add Group Booking' : 'Edit Group Booking',
    };

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (formError != null) ...[
                    Text(formError!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12)),
                    const SizedBox(height: 8),
                  ],
                  TextField(controller: nameCtrl, decoration: InputDecoration(labelText: tabIdx == 3 ? 'Group Name *' : 'Name *', border: const OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Code', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: contactCtrl, decoration: const InputDecoration(labelText: 'Contact Person', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder())),
                  if (tabIdx == 1) ...[
                    const SizedBox(height: 10),
                    TextField(controller: extraCtrl, decoration: const InputDecoration(labelText: 'Commission %', border: OutlineInputBorder())),
                  ],
                  if (tabIdx == 3) ...[
                    const SizedBox(height: 10),
                    TextField(controller: extraCtrl, decoration: const InputDecoration(labelText: 'Total Rooms *', border: OutlineInputBorder())),
                  ],
                  if (existing != null)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Active'),
                      value: isActive,
                      onChanged: (v) => setLocal(() => isActive = v),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) {
                  setLocal(() => formError = 'Name is required');
                  return;
                }
                final body = <String, dynamic>{
                  'property_id': widget.propertyId,
                  if (tabIdx == 3) 'group_name': nameCtrl.text.trim() else 'name': nameCtrl.text.trim(),
                  if (codeCtrl.text.trim().isNotEmpty) (tabIdx == 3 ? 'group_code' : 'code'): codeCtrl.text.trim(),
                  if (contactCtrl.text.trim().isNotEmpty) 'contact_person': contactCtrl.text.trim(),
                  if (phoneCtrl.text.trim().isNotEmpty) 'phone': phoneCtrl.text.trim(),
                  if (tabIdx == 1) 'commission_percentage': double.tryParse(extraCtrl.text.trim()) ?? 10,
                  if (tabIdx == 3) 'total_rooms': int.tryParse(extraCtrl.text.trim()) ?? 5,
                  if (existing != null) 'is_active': isActive,
                };
                try {
                  if (existing == null) {
                    if (tabIdx == 0) await PmsPartnerService.createCorporate(body);
                    if (tabIdx == 1) await PmsPartnerService.createTravelAgent(body);
                    if (tabIdx == 2) await PmsPartnerService.createOta(body);
                    if (tabIdx == 3) await PmsPartnerService.createGroupBooking(body);
                  } else {
                    if (tabIdx == 0) await PmsPartnerService.updateCorporate(existing.id, body);
                    if (tabIdx == 1) await PmsPartnerService.updateTravelAgent(existing.id, body);
                    if (tabIdx == 2) await PmsPartnerService.updateOta(existing.id, body);
                    if (tabIdx == 3) await PmsPartnerService.updateGroupBooking(existing.id, body);
                  }
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } catch (e) {
                  setLocal(() => formError = PmsPartnerService.extractErrorMessage(e));
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      widget.onChanged?.call();
      _loadAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1E293B) : Colors.white;
    return Dialog(
      backgroundColor: bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 620),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 10, 8),
              child: Row(
                children: [
                  const Icon(Icons.handshake_outlined, color: Color(0xFF1E3A8A)),
                  const SizedBox(width: 10),
                  const Expanded(child: Text('Partners & Group Bookings', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
                  ElevatedButton.icon(
                    onPressed: () => _openCreateOrEdit(_tabCtrl.index),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Add'),
                  ),
                  const SizedBox(width: 6),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
                ],
              ),
            ),
            TabBar(
              controller: _tabCtrl,
              isScrollable: true,
              tabs: const [
                Tab(text: 'Corporates'),
                Tab(text: 'Travel Agents'),
                Tab(text: 'OTAs'),
                Tab(text: 'Group Bookings'),
              ],
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626))))
                      : TabBarView(
                          controller: _tabCtrl,
                          children: [
                            _list(_corporates, 0),
                            _list(_agents, 1),
                            _list(_otas, 2),
                            _list(_groups, 3),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(List<PmsPartnerOption> items, int tabIdx) {
    if (items.isEmpty) {
      return const Center(child: Text('No records yet. Click Add to create one.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final p = items[i];
        final sub = tabIdx == 3
            ? '${p.currentReservations}/${p.totalRooms} rooms'
            : (tabIdx == 1 ? '${p.commissionPct}% commission' : p.code);
        return ListTile(
          title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(sub.isEmpty ? (p.phone ?? '') : sub),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 10, color: p.isActive ? const Color(0xFF16A34A) : const Color(0xFFDC2626)),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18),
                onPressed: () => _openCreateOrEdit(tabIdx, existing: p),
              ),
            ],
          ),
        );
      },
    );
  }
}
