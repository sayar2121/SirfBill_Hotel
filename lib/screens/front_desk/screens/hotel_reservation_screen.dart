import 'package:material_ui/material_ui.dart';
import '../widgets/booking_details_panel.dart';
import '../widgets/reservation_kpi_row.dart';
import 'new_reservation_screen.dart';
import '../widgets/reservation_calendar_widget.dart';

class HotelReservationScreen extends StatefulWidget {
  const HotelReservationScreen({super.key});

  @override
  State<HotelReservationScreen> createState() => _HotelReservationScreenState();
}

class _HotelReservationScreenState extends State<HotelReservationScreen> {
  String _selectedTab = 'All Bookings';
  int _selectedBookingIndex = 0;

  static const List<({String label, int count})> _tabs = [
    (label: 'All Bookings', count: 248),
    (label: 'Confirmed', count: 210),
    (label: 'Pending', count: 18),
    (label: 'Cancelled', count: 20),
    (label: 'No-Show', count: 5),
  ];



  final List<BookingRow> _bookings = [
    const BookingRow(
        'BK4285',
        'Ananya Sharma',
        '+91 98765 43210',
        'ananya@gmail.com',
        '204',
        '04 Dec, Thu',
        '06 Dec, Sat',
        2,
        '₹8,000',
        'Confirmed',
        'Direct',
        'Breakfast Included',
        'Flexible Rate',
        'Paid (₹8,000)',
        true),
    const BookingRow(
        'BK4284',
        'Rahul Mehta',
        '+91 98111 22334',
        'rahul@gmail.com',
        '108',
        '04 Dec, Thu',
        '05 Dec, Fri',
        1,
        '₹4,000',
        'Checked-in',
        'Booking.com',
        'Room Only',
        'Standard',
        'Paid (₹4,000)',
        false),
    const BookingRow(
        'BK4283',
        'Priya Das',
        '+91 99000 11223',
        'priya@gmail.com',
        '312',
        '05 Dec, Fri',
        '07 Dec, Sun',
        2,
        '₹7,000',
        'Pending',
        'MakeMyTrip',
        'Breakfast Included',
        'Seasonal',
        'Pending',
        false),
    const BookingRow(
        'BK4282',
        'Vikram Singh',
        '+91 98222 44556',
        'vikram@gmail.com',
        '101',
        '05 Dec, Fri',
        '06 Dec, Sat',
        1,
        '₹3,500',
        'Reserved',
        'Website',
        'Breakfast Included',
        'Standard',
        'Partial (₹1,500)',
        false),
    const BookingRow(
        'BK4281',
        'Sneha Roy',
        '+91 97654 32109',
        'sneha@gmail.com',
        '205',
        '06 Dec, Sat',
        '08 Dec, Mon',
        2,
        '₹7,000',
        'Confirmed',
        'Agoda',
        'MAP',
        'Flexible Rate',
        'Paid (₹7,000)',
        true),
    const BookingRow(
        'BK4280',
        'Amit Kumar',
        '+91 98450 55667',
        'amit@gmail.com',
        '110',
        '06 Dec, Sat',
        '07 Dec, Sun',
        1,
        '₹4,000',
        'Checked-in',
        'Walk-in',
        'Room Only',
        'Standard',
        'Paid (₹4,000)',
        false),
    const BookingRow(
        'BK4279',
        'Neha Kapoor',
        '+91 98333 77889',
        'neha@gmail.com',
        '303',
        '07 Dec, Sun',
        '09 Dec, Tue',
        2,
        '₹6,500',
        'Enquiry',
        'Phone',
        'Breakfast Included',
        'Corporate',
        'Pending',
        false),
    const BookingRow(
        'BK4278',
        'Rohan Patel',
        '+91 98123 99000',
        'rohan@gmail.com',
        '202',
        '07 Dec, Sun',
        '08 Dec, Mon',
        1,
        '₹4,500',
        'Cancelled',
        'Direct',
        'Room Only',
        'Standard',
        'Refunded',
        false),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final isWide = MediaQuery.of(context).size.width >= 1100;

    final filtered = _bookings.where((b) {
      if (_selectedTab == 'All Bookings') return true;
      return b.status.toLowerCase() == _selectedTab.toLowerCase();
    }).toList();

    final selectedBooking =
        _bookings[_selectedBookingIndex.clamp(0, _bookings.length - 1)];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReservationKpiRow(cardBg: cardBg, borderColor: borderColor, isDark: isDark),
          const SizedBox(height: 18),
          _buildFilterAndActionsRow(cardBg, borderColor, isDark),
          const SizedBox(height: 16),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    flex: 7,
                    child: _buildBookingsTable(
                        filtered, cardBg, borderColor, isDark)),
                const SizedBox(width: 16),
                Expanded(
                    flex: 3,
                    child: BookingDetailsPanel(
                        b: selectedBooking, cardBg: cardBg, borderColor: borderColor, isDark: isDark)),
              ],
            )
          else ...[
            _buildBookingsTable(filtered, cardBg, borderColor, isDark),
            const SizedBox(height: 16),
            BookingDetailsPanel(
                b: selectedBooking, cardBg: cardBg, borderColor: borderColor, isDark: isDark),
          ],
          const SizedBox(height: 18),
          const ReservationCalendarWidget(),
        ],
      ),
    );
  }

  Widget _buildFilterAndActionsRow(
      Color cardBg, Color borderColor, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _tabs.map((t) {
                  final selected = _selectedTab == t.label;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => setState(() => _selectedTab = t.label),
                      borderRadius: BorderRadius.circular(20),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFF0F172A)
                              : (isDark
                                  ? Colors.white10
                                  : const Color(0xFFF1F5F9)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${t.label} (${t.count})',
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : (isDark
                                    ? Colors.white70
                                    : const Color(0xFF334155)),
                            fontSize: 12.5,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => Dialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.94,
                  height: MediaQuery.of(context).size.height * 0.90,
                  child: NewReservationScreen(
                    onBack: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1D4ED8),
              foregroundColor: Colors.white,
              elevation: 0,
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('New Reservation',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text('Exporting reservations to Excel / PDF...')),
                );
              },
              icon: const Icon(Icons.download_rounded, size: 17),
              label: const Text('Export'),
            ),
      ],
      ),
    );
  }

  Widget _buildBookingsTable(
      List<BookingRow> items, Color cardBg, Color borderColor, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 380),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: DataTable(
                    showCheckboxColumn: true,
                    headingRowColor: WidgetStateProperty.all(
                      isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
                    ),
                    headingRowHeight: 44,
                dataRowMinHeight: 46,
                dataRowMaxHeight: 46,
                columns: const [
                  DataColumn(
                      label: Text('Booking ID',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(
                      label: Text('Guest Name',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(
                      label: Text('Room No.',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(
                      label: Text('Check-In',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(
                      label: Text('Check-Out',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(
                      label: Text('Nights',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(
                      label: Text('Amount',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(
                      label: Text('Status',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(
                      label: Text('Source',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(
                      label: Text('Actions',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12))),
                ],
                rows: List.generate(items.length, (i) {
                  final b = items[i];
                  final isSelected =
                      _bookings.indexOf(b) == _selectedBookingIndex;
                  return DataRow(
                    selected: isSelected,
                    onSelectChanged: (_) => setState(
                        () => _selectedBookingIndex = _bookings.indexOf(b)),
                    cells: [
                      DataCell(Text(b.id,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 12.5))),
                      DataCell(Text(b.guestName,
                          style: const TextStyle(fontSize: 12.5))),
                      DataCell(Text(b.roomNo,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 12.5))),
                      DataCell(Text(b.checkIn,
                          style: const TextStyle(fontSize: 12))),
                      DataCell(Text(b.checkOut,
                          style: const TextStyle(fontSize: 12))),
                      DataCell(Text('${b.nights}',
                          style: const TextStyle(fontSize: 12.5))),
                      DataCell(Text(b.amount,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 12.5))),
                      DataCell(_statusDotPill(b.status)),
                      DataCell(
                          Text(b.source, style: const TextStyle(fontSize: 12))),
                      DataCell(Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon:
                                const Icon(Icons.visibility_outlined, size: 17),
                            onPressed: () => setState(() =>
                                _selectedBookingIndex = _bookings.indexOf(b)),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 17),
                            onPressed: () {},
                          ),
                        ],
                      )),
                    ],
                  );
                }),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _statusDotPill(String status) {
    final color = switch (status) {
      'Confirmed' => const Color(0xFF16A34A),
      'Checked-in' => const Color(0xFF2563EB),
      'Pending' => const Color(0xFFD97706),
      'Reserved' => const Color(0xFF7C3AED),
      'Enquiry' => const Color(0xFF0F766E),
      'Cancelled' => const Color(0xFFDC2626),
      _ => const Color(0xFF64748B),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(status,
              style: TextStyle(
                  fontSize: 11.5, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

}
