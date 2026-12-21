import 'package:material_ui/material_ui.dart';
import '../models/front_desk_booking_models.dart';

class BookingLiveSummaryCard extends StatelessWidget {
  final bool isReturningGuest;
  final String guestName;
  final AvailableRoomOption? selectedRoom;
  final int nights;
  final double nightlyRate;
  final double discountAmount;
  final double advancePaid;
  final bool checkInNow;
  final bool submitting;
  final VoidCallback onSubmit;
  final Color cardBg;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;

  const BookingLiveSummaryCard({
    super.key,
    required this.isReturningGuest,
    required this.guestName,
    required this.selectedRoom,
    required this.nights,
    required this.nightlyRate,
    required this.discountAmount,
    required this.advancePaid,
    required this.checkInNow,
    required this.submitting,
    required this.onSubmit,
    required this.cardBg,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final safeNights = nights > 0 ? nights : 0;
    final subtotal = (nightlyRate * safeNights) - discountAmount;
    final total = subtotal < 0 ? 0.0 : subtotal;
    final balanceDue = (total - advancePaid) < 0 ? 0.0 : (total - advancePaid);
    final isPaid = total > 0 && balanceDue <= 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.receipt_long_rounded, color: Color(0xFF1E3A8A)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Booking Summary',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: textPrimary),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: (isReturningGuest ? const Color(0xFF16A34A) : const Color(0xFF0284C7)).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isReturningGuest ? 'Returning Guest' : 'New Guest',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isReturningGuest ? const Color(0xFF16A34A) : const Color(0xFF0284C7),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: border),
          const SizedBox(height: 14),
          _row('Guest', guestName.trim().isEmpty ? '—' : guestName.trim(), textPrimary),
          _row(
            'Room',
            selectedRoom != null
                ? 'Room ${selectedRoom!.roomNumber} (${selectedRoom!.categoryName})'
                : 'Not selected',
            textPrimary,
          ),
          _row('Stay', '$safeNights Night(s)', textPrimary),
          _row('Nightly Rate', '₹${nightlyRate.toStringAsFixed(2)}', textPrimary),
          if (discountAmount > 0)
            _row('Discount', '- ₹${discountAmount.toStringAsFixed(2)}', const Color(0xFFD97706)),
          _row('Check-In Mode', checkInNow ? 'Check-In Immediately' : 'Reserve for Later', textPrimary),
          const SizedBox(height: 12),
          Divider(height: 1, color: border),
          const SizedBox(height: 12),
          _moneyRow('Total Amount', '₹${total.toStringAsFixed(2)}', textPrimary, bold: true),
          const SizedBox(height: 6),
          _moneyRow('Advance Paid', '₹${advancePaid.toStringAsFixed(2)}', const Color(0xFF16A34A)),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (isPaid ? const Color(0xFF16A34A) : const Color(0xFFD97706)).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isPaid ? 'PAID IN FULL' : 'Balance Due',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: isPaid ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                  ),
                ),
                Text(
                  '₹${balanceDue.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: isPaid ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: submitting ? null : onSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: checkInNow ? const Color(0xFF16A34A) : const Color(0xFF1E3A8A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: submitting
                  ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Icon(checkInNow ? Icons.login_rounded : Icons.check_circle_outline_rounded, size: 18),
              label: Text(
                submitting
                    ? 'Processing...'
                    : (checkInNow ? 'Confirm & Check-In Now' : 'Confirm Reservation'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String val, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12.5, color: textSecondary)),
          Flexible(
            child: Text(
              val,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: valueColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _moneyRow(String label, String val, Color color, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: bold ? 14 : 13, fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: textPrimary)),
        Text(val, style: TextStyle(fontSize: bold ? 15 : 13.5, fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }
}
