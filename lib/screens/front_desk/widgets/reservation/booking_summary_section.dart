import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../reservation_form_widgets.dart';
import 'reservation_data.dart';

class BookingSummarySection extends StatelessWidget {
  final List<Room> selectedRooms;
  final DateTime checkIn;
  final DateTime checkOut;
  final int nights;
  final int totalRent;
  final int totalTax;
  final int totalAmount;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;

  const BookingSummarySection({
    super.key,
    required this.selectedRooms,
    required this.checkIn,
    required this.checkOut,
    required this.nights,
    required this.totalRent,
    required this.totalTax,
    required this.totalAmount,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return ReservationSectionCard(
      title: 'Booking Summary',
      icon: Icons.receipt_long_outlined,
      cardBg: cardBg,
      borderColor: borderColor,
      child: Column(
        children: [
          if (selectedRooms.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.bed_outlined, size: 48, color: textSecondary.withValues(alpha: 0.5)),
                  const SizedBox(height: 12),
                  Text(
                    'No rooms selected',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Select rooms from the list above',
                    style: TextStyle(fontSize: 12, color: textSecondary),
                  ),
                ],
              ),
            )
          else ...[
            ...selectedRooms.map((r) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(
                              child: Icon(Icons.hotel_rounded, color: Colors.white, size: 20),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Room ${r.no}', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: textPrimary)),
                                Text('${r.type} • Floor ${r.floor} • Max ${r.capacity} guests', style: TextStyle(fontSize: 11, color: textSecondary)),
                              ],
                            ),
                          ),
                          Text('₹${r.rate}/night', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: textPrimary)),
                        ],
                      ),
                    ],
                  ),
                )),
            const Divider(height: 20),
            _buildSummaryRow('Check-in', DateFormat('dd MMM yyyy (EEE)').format(checkIn)),
            _buildSummaryRow('Check-out', DateFormat('dd MMM yyyy (EEE)').format(checkOut)),
            _buildSummaryRow('Nights', '$nights'),
            _buildSummaryRow('Rooms', '${selectedRooms.length}'),
            const Divider(height: 20),
            _buildSummaryRow('Room Rent', '₹${_formatNumber(totalRent)}'),
            _buildSummaryRow('Taxes (18%)', '₹${_formatNumber(totalTax)}'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1D4ED8).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.local_offer_rounded, size: 18, color: Color(0xFF1D4ED8)),
                      const SizedBox(width: 8),
                      Text('Total Amount:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textPrimary)),
                    ],
                  ),
                  Text(
                    '₹${_formatNumber(totalAmount)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF1D4ED8)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12.5, color: textSecondary)),
          Text(value, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: textPrimary)),
        ],
      ),
    );
  }

  String _formatNumber(int num) {
    return num.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }
}