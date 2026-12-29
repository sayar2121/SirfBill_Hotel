import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_inventory_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../../front_desk/models/pms_reservation_models.dart';
import '../../front_desk/services/pms_reservation_service.dart';
import '../services/housekeeping_service.dart';
import 'housekeeping_guest_charges_panel.dart';

/// Housekeeping tab showing current (CheckedIn) and past (CheckedOut) reservations,
/// guest details, applied charges, damage/missing charge logging, and payment/police-warning email notices.
class HousekeepingGuestChargesTab extends StatefulWidget {
  final String propertyId;
  final Color cardBg;
  final Color borderColor;

  const HousekeepingGuestChargesTab({
    super.key,
    required this.propertyId,
    required this.cardBg,
    required this.borderColor,
  });

  @override
  State<HousekeepingGuestChargesTab> createState() => _HousekeepingGuestChargesTabState();
}

class _HousekeepingGuestChargesTabState extends State<HousekeepingGuestChargesTab> {
  List<PmsReservationSummary> _reservations = const [];
  bool _loading = true;
  String _statusFilter = 'All'; // All | CheckedIn | CheckedOut
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant HousekeepingGuestChargesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.propertyId != widget.propertyId) _load();
  }

  Future<void> _load() async {
    if (widget.propertyId.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await PmsReservationService.fetchReservations(propertyId: widget.propertyId, limit: 200);
      final list = res.reservations
          .where((r) => r.status == 'CheckedIn' || r.status == 'CheckedOut')
          .toList();
      if (!mounted) return;
      setState(() {
        _reservations = list;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool> _showAddDamageChargeDialog(PmsReservationSummary res) async {
    final container = ProviderScope.containerOf(context, listen: false);
    await container.read(hotelInventoryProvider.notifier).ensureLoaded();
    if (!mounted) return false;
    final inv = container.read(hotelInventoryProvider);

    final descCtrl = TextEditingController();
    final costCtrl = TextEditingController();
    String severity = 'Medium';
    String? replItemId;
    final replQtyCtrl = TextEditingController(text: '1');
    bool added = false;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text('Damage / Missing Charge • Room ${res.roomNumber ?? '-'}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          content: SizedBox(
            width: 450,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${res.guestName} • ${res.bookingCode} (${res.status})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
                  const SizedBox(height: 10),
                  TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Damaged / Missing Item & Details *', border: OutlineInputBorder(), isDense: true)),
                  const SizedBox(height: 10),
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
                    Expanded(child: TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Charge Amount (₹) *', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  if (inv.items.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: replItemId,
                      decoration: const InputDecoration(labelText: 'Replacement from Inventory (opt)', border: OutlineInputBorder(), isDense: true),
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
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Apply Charge')),
          ],
        ),
      ),
    );

    if (ok == true && descCtrl.text.trim().isNotEmpty) {
      final cost = double.tryParse(costCtrl.text.trim()) ?? 0;
      final replQty = double.tryParse(replQtyCtrl.text.trim()) ?? 1;
      try {
        await HousekeepingService.createDamageReport({
          'property_id': widget.propertyId,
          if (res.roomId != null) 'room_id': res.roomId,
          'room_number': res.roomNumber ?? '',
          'reservation_id': res.id,
          'item_name': descCtrl.text.trim().split(' ').take(3).join(' '),
          'description': descCtrl.text.trim(),
          'severity': severity,
          'estimated_cost': cost,
          'charge_to_guest': true,
          if (replItemId != null && replQty > 0) ...{
            'replacement_item_id': replItemId,
            'replacement_qty': replQty,
          },
        });
        if (replItemId != null) container.read(hotelInventoryProvider.notifier).loadAll();
        added = true;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Charge ₹${cost.toStringAsFixed(0)} logged for ${res.guestName}.')),
          );
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to log charge: $e')));
      }
    }
    descCtrl.dispose();
    costCtrl.dispose();
    replQtyCtrl.dispose();
    return added;
  }

  Future<void> _showSendWarningEmailDialog(PmsReservationFullDetails details, {String? defaultDesc, double? defaultAmount}) async {
    final guestEmail = (details.guest?['email'] ?? '').toString().trim();
    final emailCtrl = TextEditingController(text: guestEmail);
    final subjectCtrl = TextEditingController(
      text: 'Urgent: Damage / Missing Item Payment Request — ${details.summary.bookingCode} (Room ${details.summary.roomNumber ?? '-'})',
    );
    final amountCtrl = TextEditingController(text: (defaultAmount ?? 0).toStringAsFixed(0));
    final itemsCtrl = TextEditingController(text: defaultDesc ?? 'Damaged / Missing Room Property');
    final bodyCtrl = TextEditingController(
      text: 'Dear ${details.summary.guestName},\n\n'
          'During housekeeping inspection of Room ${details.summary.roomNumber ?? '-'} for your stay (${details.summary.bookingCode}: ${details.summary.checkInDate} to ${details.summary.checkOutDate}), '
          'the following damage / missing item(s) were recorded:\n'
          '- Item / Details: ${defaultDesc ?? 'Damaged / Missing Room Property'}\n'
          '- Amount Payable: ₹${(defaultAmount ?? 0).toStringAsFixed(2)}\n\n'
          'Please settle this amount within 48 hours. Failure to pay or respond will compel us to file a formal police complaint along with your stay and ID records.\n\n'
          'Regards,\nHotel Management & Housekeeping',
    );
    bool sending = false;
    String? err;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626)),
              SizedBox(width: 8),
              Expanded(child: Text('Send Payment Request & Police Warning Email', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800))),
            ],
          ),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                  TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Guest Email *', border: OutlineInputBorder(), isDense: true)),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(flex: 2, child: TextField(controller: itemsCtrl, decoration: const InputDecoration(labelText: 'Item / Damage Details *', border: OutlineInputBorder(), isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: amountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (₹) *', border: OutlineInputBorder(), isDense: true))),
                  ]),
                  const SizedBox(height: 10),
                  TextField(controller: subjectCtrl, decoration: const InputDecoration(labelText: 'Email Subject *', border: OutlineInputBorder(), isDense: true)),
                  const SizedBox(height: 10),
                  TextField(controller: bodyCtrl, maxLines: 7, decoration: const InputDecoration(labelText: 'Warning & Payment Request Message *', border: OutlineInputBorder(), isDense: true)),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: sending ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton.icon(
              onPressed: sending
                  ? null
                  : () async {
                      if (emailCtrl.text.trim().isEmpty || !emailCtrl.text.contains('@')) {
                        setS(() => err = 'Valid guest email is required.');
                        return;
                      }
                      setS(() { sending = true; err = null; });
                      try {
                        await HousekeepingService.sendDamageNoticeEmail({
                          'property_id': widget.propertyId,
                          'reservation_id': details.summary.id,
                          'room_number': details.summary.roomNumber ?? '',
                          'guest_name': details.summary.guestName,
                          'guest_email': emailCtrl.text.trim(),
                          'amount': double.tryParse(amountCtrl.text.trim()) ?? 0,
                          'item_details': itemsCtrl.text.trim(),
                          'subject': subjectCtrl.text.trim(),
                          'message': bodyCtrl.text.trim(),
                        });
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Payment request & warning email sent to ${emailCtrl.text.trim()}.')),
                          );
                        }
                      } catch (e) {
                        setS(() { sending = false; err = PmsReservationService.extractErrorMessage(e); });
                      }
                    },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white),
              icon: const Icon(Icons.send_rounded, size: 16),
              label: Text(sending ? 'Sending...' : 'Send Warning Email'),
            ),
          ],
        ),
      ),
    );
    emailCtrl.dispose();
    subjectCtrl.dispose();
    amountCtrl.dispose();
    itemsCtrl.dispose();
    bodyCtrl.dispose();
  }

  void _openReservationPanel(PmsReservationSummary res) {
    showResponsiveDetailPanel<void>(
      context: context,
      barrierLabel: 'Guest & Charges Details',
      desktopWidth: 460,
      child: HousekeepingGuestChargesPanel(
        reservation: res,
        onAddDamage: () => _showAddDamageChargeDialog(res),
        onSendWarningEmail: (d, {defaultDesc, defaultAmount}) =>
            _showSendWarningEmailDialog(d, defaultDesc: defaultDesc, defaultAmount: defaultAmount),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const AppTableSkeleton(rows: 6, columns: 6);
    final filtered = _reservations.where((r) {
      if (_statusFilter != 'All' && r.status != _statusFilter) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        return r.guestName.toLowerCase().contains(q) ||
            r.bookingCode.toLowerCase().contains(q) ||
            (r.roomNumber ?? '').toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: widget.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: widget.borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Current & Past Room Reservations (${filtered.length})', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              Wrap(
                spacing: 6,
                children: ['All', 'CheckedIn', 'CheckedOut'].map((st) {
                  final sel = _statusFilter == st;
                  return ChoiceChip(
                    label: Text(st == 'CheckedIn' ? 'Current (CheckedIn)' : (st == 'CheckedOut' ? 'Past (CheckedOut)' : 'All'), style: TextStyle(fontSize: 11.5, color: sel ? Colors.white : null)),
                    selected: sel,
                    selectedColor: const Color(0xFF0F172A),
                    onSelected: (_) => setState(() => _statusFilter = st),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            onChanged: (v) => setState(() => _query = v.trim()),
            decoration: const InputDecoration(
              hintText: 'Search by room number, guest name, or booking code...',
              prefixIcon: Icon(Icons.search_rounded, size: 18),
              isDense: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 28), child: Center(child: Text('No matching current or past reservations.')))
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                showCheckboxColumn: false,
                headingRowHeight: 40,
                columns: const [
                  DataColumn(label: Text('ROOM')),
                  DataColumn(label: Text('BOOKING #')),
                  DataColumn(label: Text('GUEST')),
                  DataColumn(label: Text('STAY DATES')),
                  DataColumn(label: Text('STATUS')),
                  DataColumn(label: Text('TOTAL')),
                  DataColumn(label: Text('ACTIONS')),
                ],
                rows: filtered.map((r) {
                  final isCurrent = r.status == 'CheckedIn';
                  final stColor = isCurrent ? const Color(0xFF16A34A) : const Color(0xFF64748B);
                  return DataRow(
                    onSelectChanged: (_) => _openReservationPanel(r),
                    cells: [
                      DataCell(Text('Room ${r.roomNumber ?? '-'}', style: const TextStyle(fontWeight: FontWeight.w700))),
                      DataCell(Text(r.bookingCode, style: const TextStyle(fontSize: 12))),
                      DataCell(Text(r.guestName, style: const TextStyle(fontWeight: FontWeight.w600))),
                      DataCell(Text('${r.checkInDate} → ${r.checkOutDate}', style: const TextStyle(fontSize: 12))),
                      DataCell(Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: stColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                        child: Text(r.status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: stColor)),
                      )),
                      DataCell(Text('₹${r.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700))),
                      DataCell(Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _showAddDamageChargeDialog(r),
                            icon: const Icon(Icons.report_problem_outlined, size: 14),
                            label: const Text('Add Charge', style: TextStyle(fontSize: 11)),
                          ),
                          const SizedBox(width: 6),
                          TextButton(onPressed: () => _openReservationPanel(r), child: const Text('Details & Notice', style: TextStyle(fontSize: 11.5))),
                        ],
                      )),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
