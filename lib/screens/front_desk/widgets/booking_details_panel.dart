import 'package:material_ui/material_ui.dart';

class BookingDetailsPanel extends StatelessWidget {
  final BookingRow b;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;

  const BookingDetailsPanel({
    super.key,
    required this.b,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.bed_rounded, size: 20, color: Color(0xFF1E3A8A)),
                  SizedBox(width: 8),
                  Text('Booking Details',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: const Color(0xFF16A34A),
                    borderRadius: BorderRadius.circular(8)),
                child: const Text('View All →',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const CircleAvatar(radius: 24, child: Icon(Icons.person_rounded)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.guestName,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14.5)),
                    Text(b.mobile,
                        style: const TextStyle(
                            fontSize: 11.5, color: Color(0xFF64748B))),
                    Text(b.email,
                        style: const TextStyle(
                            fontSize: 11.5, color: Color(0xFF64748B))),
                  ],
                ),
              ),
              if (b.isVip)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('VIP',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF16A34A))),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF16A34A).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _miniStat('Booking ID', b.id),
                _miniStat('Room No.', b.roomNo),
                _miniStat('Total Amount', b.amount),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _detailRow('Check-In', '${b.checkIn} • 02:00 PM'),
          _detailRow('Check-Out', '${b.checkOut} • 11:00 AM'),
          _detailRow('Nights', '${b.nights}'),
          _detailRow('Meal Plan', b.mealPlan),
          _detailRow('Rate Plan', b.ratePlan),
          _detailRow('Payment', b.payment, highlight: true),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit Booking',
                      style: TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.receipt_long_outlined, size: 16),
                  label:
                      const Text('View Folio', style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
        Text(value,
            style:
                const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _detailRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: highlight ? const Color(0xFF16A34A) : null,
            ),
          ),
        ],
      ),
    );
  }



}

class BookingRow {
  final String id;
  final String guestName;
  final String mobile;
  final String email;
  final String roomNo;
  final String checkIn;
  final String checkOut;
  final int nights;
  final String amount;
  final String status;
  final String source;
  final String mealPlan;
  final String ratePlan;
  final String payment;
  final bool isVip;

  const BookingRow(
      this.id,
      this.guestName,
      this.mobile,
      this.email,
      this.roomNo,
      this.checkIn,
      this.checkOut,
      this.nights,
      this.amount,
      this.status,
      this.source,
      this.mealPlan,
      this.ratePlan,
      this.payment,
      this.isVip);
}

// ignore: unused_element
class _LegendDot extends StatelessWidget {
  final String label;
  final Color color;
  const _LegendDot(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
      ],
    );
  }
}
