import 'package:material_ui/material_ui.dart';
import '../models/pms_reservation_models.dart';

class ReservationHousekeepingSection extends StatelessWidget {
  final PmsReservationFullDetails details;
  final Color textPrimary;
  final Color textSecondary;

  const ReservationHousekeepingSection({
    super.key,
    required this.details,
    required this.textPrimary,
    required this.textSecondary,
  });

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
    final hasFolioItems = details.folioItems.isNotEmpty;
    final hasNotes = details.housekeepingNotes.isNotEmpty;
    final hasLostFound = details.lostAndFound.isNotEmpty;
    if (!hasFolioItems && !hasNotes && !hasLostFound) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasFolioItems) ...[
          const Divider(height: 22),
          Text('Folio Charges Breakdown (${details.folioItems.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
          const SizedBox(height: 6),
          ...details.folioItems.map((item) {
            final desc = (item['description'] ?? item['title'] ?? item['item_type'] ?? 'Charge').toString();
            final amt = double.tryParse((item['amount'] ?? item['total_amount'] ?? 0).toString()) ?? 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  Expanded(child: Text(desc, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary))),
                  Text('₹${amt.toStringAsFixed(2)}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textPrimary)),
                ],
              ),
            );
          }),
        ],
        if (hasNotes) ...[
          const Divider(height: 22),
          Text('Housekeeping Notes & Charges (${details.housekeepingNotes.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
          const SizedBox(height: 6),
          ...details.housekeepingNotes.map((n) {
            final type = (n['type'] ?? 'Note').toString();
            final note = (n['note'] ?? '').toString();
            final roomNo = (n['room_number'] ?? '').toString();
            final amt = double.tryParse((n['amount'] ?? 0).toString()) ?? 0;
            final date = (n['created_at'] ?? '').toString().split('T').first;
            final color = _typeColor(type);
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(6)),
                        child: Text(type, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
                      ),
                      if (roomNo.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Text('Room $roomNo', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textSecondary)),
                      ],
                      const Spacer(),
                      if (amt > 0)
                        Text('₹${amt.toStringAsFixed(0)}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: color)),
                      if (date.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Text(date, style: TextStyle(fontSize: 10.5, color: textSecondary)),
                      ],
                    ],
                  ),
                  if (note.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(note, style: TextStyle(fontSize: 12, color: textPrimary)),
                  ],
                ],
              ),
            );
          }),
        ],
        if (hasLostFound) ...[
          const Divider(height: 22),
          Text('Lost & Found (${details.lostAndFound.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
          const SizedBox(height: 6),
          ...details.lostAndFound.map((lf) {
            final item = (lf['item_name'] ?? 'Item').toString();
            final rm = (lf['room_number'] ?? '').toString();
            final st = (lf['status'] ?? 'Stored').toString();
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  Expanded(child: Text('$item${rm.isNotEmpty ? ' (Room $rm)' : ''}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary))),
                  Text(st, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: textSecondary)),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}
