import 'package:material_ui/material_ui.dart';
import '../../housekeeping/models/housekeeping_models.dart';
import '../../housekeeping/services/housekeeping_service.dart';
import '../models/pms_reservation_models.dart';

class ReservationHousekeepingSection extends StatefulWidget {
  final PmsReservationFullDetails details;
  final Color textPrimary;
  final Color textSecondary;

  const ReservationHousekeepingSection({
    super.key,
    required this.details,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  State<ReservationHousekeepingSection> createState() => _ReservationHousekeepingSectionState();
}

class _ReservationHousekeepingSectionState extends State<ReservationHousekeepingSection> {
  List<DamageReportRecord> _damageReports = const [];

  @override
  void initState() {
    super.initState();
    _loadDamages();
  }

  @override
  void didUpdateWidget(covariant ReservationHousekeepingSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.details.summary.id != widget.details.summary.id) _loadDamages();
  }

  Future<void> _loadDamages() async {
    final propId = widget.details.summary.propertyId;
    if (propId.isEmpty) return;
    try {
      final all = await HousekeepingService.fetchDamageReports(propId);
      if (!mounted) return;
      setState(() {
        _damageReports = all.where((r) => r.reservationId == widget.details.summary.id).toList();
      });
    } catch (_) {}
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
    final d = widget.details;
    final tp = widget.textPrimary;
    final ts = widget.textSecondary;
    final filteredNotes = _damageReports.isEmpty
        ? d.housekeepingNotes
        : d.housekeepingNotes.where((n) => (n['type'] ?? '').toString().toLowerCase() != 'damage').toList();

    final hasFolioItems = d.folioItems.isNotEmpty;
    final hasDamages = _damageReports.isNotEmpty;
    final hasNotes = filteredNotes.isNotEmpty;
    final hasLostFound = d.lostAndFound.isNotEmpty;
    if (!hasFolioItems && !hasDamages && !hasNotes && !hasLostFound) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasFolioItems) ...[
          const Divider(height: 22),
          Text('Folio Charges Breakdown (${d.folioItems.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: tp)),
          const SizedBox(height: 6),
          ...d.folioItems.map((item) {
            final desc = (item['description'] ?? item['title'] ?? item['item_type'] ?? 'Charge').toString();
            final amt = double.tryParse((item['amount'] ?? item['total_amount'] ?? 0).toString()) ?? 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  Expanded(child: Text(desc, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: tp))),
                  Text('₹${amt.toStringAsFixed(2)}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tp)),
                ],
              ),
            );
          }),
        ],
        if (hasDamages) ...[
          const Divider(height: 22),
          Text('Damage & Extra Fines (${_damageReports.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: tp)),
          const SizedBox(height: 6),
          ..._damageReports.map((r) {
            final isRes = r.isPaymentResolved;
            final c = isRes ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: c.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(8), border: Border.all(color: c.withValues(alpha: 0.25))),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: c.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(6)),
                            child: Text(isRes ? 'Resolved' : 'Due', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: c)),
                          ),
                          const SizedBox(width: 6),
                          Text('Room ${r.roomNumber}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ts)),
                          const Spacer(),
                          Text('₹${r.estimatedCost.toStringAsFixed(0)}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: c)),
                        ]),
                        const SizedBox(height: 4),
                        Text(r.description, style: TextStyle(fontSize: 12, color: tp)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () async {
                      await HousekeepingService.updateDamageStatus(r.id, isRes ? 'Due' : 'Resolved');
                      await _loadDamages();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isRes ? const Color(0xFFD97706) : const Color(0xFF16A34A),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    ),
                    child: Text(isRes ? 'Mark Due' : 'Resolve', style: const TextStyle(fontSize: 11)),
                  ),
                ],
              ),
            );
          }),
        ],
        if (hasNotes) ...[
          const Divider(height: 22),
          Text('Housekeeping Notes & Charges (${filteredNotes.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: tp)),
          const SizedBox(height: 6),
          ...filteredNotes.map((n) {
            final type = (n['type'] ?? 'Note').toString();
            final note = (n['note'] ?? '').toString();
            final roomNo = (n['room_number'] ?? '').toString();
            final amt = double.tryParse((n['amount'] ?? 0).toString()) ?? 0;
            final date = (n['created_at'] ?? '').toString().split('T').first;
            final color = _typeColor(type);
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withValues(alpha: 0.25))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(6)),
                      child: Text(type, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
                    ),
                    if (roomNo.isNotEmpty) ...[const SizedBox(width: 6), Text('Room $roomNo', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ts))],
                    const Spacer(),
                    if (amt > 0) Text('₹${amt.toStringAsFixed(0)}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: color)),
                    if (date.isNotEmpty) ...[const SizedBox(width: 6), Text(date, style: TextStyle(fontSize: 10.5, color: ts))],
                  ]),
                  if (note.isNotEmpty) ...[const SizedBox(height: 4), Text(note, style: TextStyle(fontSize: 12, color: tp))],
                ],
              ),
            );
          }),
        ],
        if (hasLostFound) ...[
          const Divider(height: 22),
          Text('Lost & Found (${d.lostAndFound.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: tp)),
          const SizedBox(height: 6),
          ...d.lostAndFound.map((lf) {
            final item = (lf['item_name'] ?? 'Item').toString();
            final rm = (lf['room_number'] ?? '').toString();
            final st = (lf['status'] ?? 'Stored').toString();
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(children: [
                Expanded(child: Text('$item${rm.isNotEmpty ? ' (Room $rm)' : ''}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: tp))),
                Text(st, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ts)),
              ]),
            );
          }),
        ],
      ],
    );
  }
}
