part of 'hotel_room_service_screen.dart';

Widget _pill(String text, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8)),
    child: Text(text,
        style:
            TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
  );
}

Color _statusColor(String status) {
  return switch (status) {
    'Completed' => const Color(0xFF16A34A),
    'In Progress' => const Color(0xFF2563EB),
    'Preparing' => const Color(0xFFD97706),
    'Cancelled' => const Color(0xFFDC2626),
    _ => const Color(0xFF64748B),
  };
}

class _ServiceReq {
  final String id, room, guest, phone, service, amount, time, note;
  final int qty;
  String status;
  _ServiceReq(this.id, this.room, this.guest, this.phone, this.service,
      this.qty, this.amount, this.status, this.time, this.note);
}
