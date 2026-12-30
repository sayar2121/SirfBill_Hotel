import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../../housekeeping/services/housekeeping_service.dart';
import '../models/guest_crm_models.dart';
import '../models/pms_reservation_models.dart';
import '../services/guest_crm_service.dart';
import '../services/pms_reservation_service.dart';
import 'damage_notice_email_dialog.dart';
import 'reservation_detail_panel.dart';

/// Displays all housekeeping, damage/missing, consumable, and lost & found logs across a guest's current and past stays.
class GuestDamageLogsTab extends StatefulWidget {
  final GuestCrmProfile guest;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final ValueChanged<GuestCrmProfile>? onGuestUpdated;

  const GuestDamageLogsTab({
    super.key,
    required this.guest,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    this.onGuestUpdated,
  });

  @override
  State<GuestDamageLogsTab> createState() => _GuestDamageLogsTabState();
}

class _GuestDamageLogsTabState extends State<GuestDamageLogsTab> {
  List<PmsReservationFullDetails> _details = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant GuestDamageLogsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.guest.id != widget.guest.id || oldWidget.guest.reservations.length != widget.guest.reservations.length) {
      _load();
    }
  }

  Future<void> _load() async {
    final resList = widget.guest.reservations;
    if (resList.isEmpty) {
      if (mounted) setState(() { _details = const []; _loading = false; });
      return;
    }
    setState(() => _loading = true);
    try {
      final fetched = await Future.wait(resList.map((r) => PmsReservationService.fetchDetails(r.id)));
      if (!mounted) return;
      setState(() { _details = fetched; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Color _typeColor(String type) {
    switch (type.toLowerCase()) {
      case 'damage':
      case 'missing':
        return const Color(0xFFDC2626);
      case 'minibar':
        return const Color(0xFF7C3AED);
      case 'consumable':
        return const Color(0xFF0284C7);
      default:
        return const Color(0xFFD97706);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const AppTableSkeleton(rows: 4, columns: 4);
    final entries = <({PmsReservationFullDetails res, String type, String note, double amount, String room, String date})>[];
    for (final d in _details) {
      for (final n in d.housekeepingNotes) {
        entries.add((
          res: d,
          type: (n['type'] ?? 'Note').toString(),
          note: (n['note'] ?? '').toString(),
          amount: double.tryParse((n['amount'] ?? 0).toString()) ?? 0,
          room: (n['room_number'] ?? d.summary.roomNumber ?? '').toString(),
          date: (n['created_at'] ?? '').toString().split('T').first,
        ));
      }
      for (final lf in d.lostAndFound) {
        entries.add((
          res: d,
          type: 'Lost & Found',
          note: '${lf['item_name'] ?? 'Item'} (${lf['status'] ?? 'Stored'})',
          amount: 0,
          room: (lf['room_number'] ?? d.summary.roomNumber ?? '').toString(),
          date: (lf['created_at'] ?? '').toString().split('T').first,
        ));
      }
    }

    if (entries.isEmpty && widget.guest.damageReports.isEmpty) {
      return Text('No damage, missing item, or housekeeping logs recorded across this guest\'s stays.', style: TextStyle(color: widget.textSecondary));
    }

    final damageEntries = entries.where((e) => e.type.toLowerCase() == 'damage' || e.type.toLowerCase() == 'missing').toList();
    final totalDmgAmt = damageEntries.fold<double>(0, (s, e) => s + e.amount);
    final dmgSummary = damageEntries.map((e) => e.note).where((s) => s.isNotEmpty).join('; ');
    final reports = widget.guest.damageReports;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (reports.isNotEmpty) ...[
          Row(
            children: [
              Expanded(child: Text('Damage & Extra Fines (${reports.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: widget.textPrimary))),
              if (widget.guest.pendingDamageDues > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: const Color(0xFFDC2626).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                  child: Text('Pending Dues: ₹${widget.guest.pendingDamageDues.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFDC2626))),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ...reports.map((r) {
            final isRes = r.isPaymentResolved;
            final c = isRes ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: c.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(10), border: Border.all(color: c.withValues(alpha: 0.25))),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Room ${r.roomNumber}${r.bookingCode.isNotEmpty ? ' • ${r.bookingCode}' : ''} • ${r.description}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: widget.textPrimary)),
                        const SizedBox(height: 2),
                        Text('Fine: ₹${r.estimatedCost.toStringAsFixed(0)} • Severity: ${r.severity} • Status: ${isRes ? 'Resolved' : 'Due'}', style: TextStyle(fontSize: 11, color: widget.textSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        await HousekeepingService.updateDamageStatus(r.id, isRes ? 'Due' : 'Resolved');
                        final updated = await GuestCrmService.fetchGuestDetail(widget.guest.id);
                        widget.onGuestUpdated?.call(updated);
                        await _load();
                      } catch (e) {
                        messenger.showSnackBar(SnackBar(content: Text('Failed to update status: $e')));
                      }
                    },
                    style: OutlinedButton.styleFrom(foregroundColor: isRes ? const Color(0xFFD97706) : const Color(0xFF16A34A)),
                    child: Text(isRes ? 'Mark as Due' : 'Mark as Resolved', style: const TextStyle(fontSize: 11)),
                  ),
                ],
              ),
            );
          }),
          const Divider(height: 20),
        ],
        Row(
          children: [
            Expanded(child: Text('Guest Incident, Damage & Housekeeping Logs (${entries.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: widget.textPrimary))),
            if (entries.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () async {
                  final propId = ProviderScope.containerOf(context, listen: false).read(hotelPropertyContextProvider).propertyId;
                  final targetRes = (damageEntries.isNotEmpty ? damageEntries.first.res : entries.first.res).summary;
                  final sent = await showDamageNoticeEmailDialog(
                    context,
                    propertyId: propId,
                    reservationId: targetRes.id,
                    guestName: widget.guest.fullName,
                    guestEmail: widget.guest.email,
                    bookingCode: targetRes.bookingCode,
                    roomNumber: targetRes.roomNumber ?? '',
                    stayDates: '${targetRes.checkInDate} to ${targetRes.checkOutDate}',
                    defaultDesc: dmgSummary.isNotEmpty ? dmgSummary : null,
                    defaultAmount: totalDmgAmt > 0 ? totalDmgAmt : null,
                  );
                  if (sent && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Warning email sent to ${widget.guest.email.isNotEmpty ? widget.guest.email : widget.guest.fullName}.')),
                    );
                    _load();
                  }
                },
                style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                icon: const Icon(Icons.email_outlined, size: 15),
                label: const Text('Send Warning Email', style: TextStyle(fontSize: 12)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        ...entries.map((e) {
          final c = _typeColor(e.type);
          return InkWell(
            onTap: () => showReservationDetailPanel(context: context, reservationId: e.res.summary.id, onMutated: _load),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: c.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)),
                        child: Text(e.type, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: c)),
                      ),
                      const SizedBox(width: 8),
                      Text('${e.res.summary.bookingCode}${e.room.isNotEmpty ? ' • Room ${e.room}' : ''}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: widget.textPrimary)),
                      const Spacer(),
                      if (e.amount > 0) Text('₹${e.amount.toStringAsFixed(0)}  ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: c)),
                      if (e.date.isNotEmpty) Text(e.date, style: TextStyle(fontSize: 11, color: widget.textSecondary)),
                    ],
                  ),
                  if (e.note.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(e.note, style: TextStyle(fontSize: 12.5, color: widget.textPrimary)),
                  ],
                  const SizedBox(height: 3),
                  Text('Stay: ${e.res.summary.checkInDate} → ${e.res.summary.checkOutDate} (${e.res.summary.status}) • Tap to open reservation', style: TextStyle(fontSize: 10.5, color: widget.textSecondary)),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
