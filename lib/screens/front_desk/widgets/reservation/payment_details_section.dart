import 'package:material_ui/material_ui.dart';
import '../reservation_form_widgets.dart';

class PaymentDetailsSection extends StatelessWidget {
  final String paymentMode;
  final ValueChanged<String> onPaymentModeChanged;
  final TextEditingController advanceCtrl;
  final int balanceAmount;
  final int totalAmount;
  final bool sendConfirmation;
  final ValueChanged<bool> onSendConfirmationChanged;
  final bool isFormValid;
  final VoidCallback onPrintBooking;
  final VoidCallback onConfirmBooking;
  final List<dynamic> selectedRooms;
  final String guestName;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;

  const PaymentDetailsSection({
    super.key,
    required this.paymentMode,
    required this.onPaymentModeChanged,
    required this.advanceCtrl,
    required this.balanceAmount,
    required this.totalAmount,
    required this.sendConfirmation,
    required this.onSendConfirmationChanged,
    required this.isFormValid,
    required this.onPrintBooking,
    required this.onConfirmBooking,
    required this.selectedRooms,
    required this.guestName,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return ReservationSectionCard(
      title: 'Payment Details',
      icon: Icons.credit_card_rounded,
      cardBg: cardBg,
      borderColor: borderColor,
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            initialValue: paymentMode,
            decoration: InputDecoration(
              labelText: 'Payment Mode *',
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              filled: true,
              fillColor: isDark ? const Color(0xFF334155) : Colors.white,
            ),
            items: const ['Credit Card', 'UPI', 'Cash', 'Bank Transfer', 'Wallet']
                .map((e) => DropdownMenuItem(
                      value: e,
                      child: Text(e, style: TextStyle(fontSize: 13, color: textPrimary)),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) onPaymentModeChanged(v);
            },
            validator: (v) => v == null ? 'Select payment mode' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: advanceCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Advance Amount (₹)',
              isDense: true,
              prefixIcon: Icon(Icons.currency_rupee_rounded, size: 18, color: textSecondary),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              filled: true,
              fillColor: isDark ? const Color(0xFF334155) : Colors.white,
              hintText: 'Enter advance amount',
            ),
            style: TextStyle(fontSize: 13.5, color: textPrimary),
            onChanged: (_) {},
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: balanceAmount > 0
                  ? const Color(0xFFDC2626).withValues(alpha: 0.1)
                  : const Color(0xFF16A34A).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: balanceAmount > 0
                    ? const Color(0xFFDC2626).withValues(alpha: 0.3)
                    : const Color(0xFF16A34A).withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Balance Amount:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textSecondary)),
                Text(
                  '₹${_formatNumber(balanceAmount)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: balanceAmount > 0 ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => onSendConfirmationChanged(!sendConfirmation),
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Checkbox(
                  value: sendConfirmation,
                  onChanged: (v) => onSendConfirmationChanged(v ?? true),
                  activeColor: const Color(0xFF1D4ED8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                Expanded(
                  child: Text(
                    'Send Booking Confirmation to Guest (SMS & Email)',
                    style: TextStyle(fontSize: 12.5, color: textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: selectedRooms.isEmpty ? null : onPrintBooking,
                  icon: const Icon(Icons.print_outlined, size: 18),
                  label: const Text('Print Booking', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    side: BorderSide(color: borderColor),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isFormValid ? onConfirmBooking : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1D4ED8),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                    disabledBackgroundColor: const Color(0xFF94A3B8),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: Text(
                    selectedRooms.isEmpty ? 'Select Rooms First' : 'Confirm Booking',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatNumber(int num) {
    return num.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }
}