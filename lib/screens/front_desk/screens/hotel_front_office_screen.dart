import 'package:material_ui/material_ui.dart';
import '../../banquet/widgets/banquet_dashboard_kpi_section.dart';
import '../widgets/front_office_arrivals_table.dart';
import '../widgets/front_office_charts_panel.dart';
import '../widgets/front_office_kpi_grid.dart';
import '../widgets/guest_check_in_dialog.dart';
import '../widgets/guest_check_out_dialog.dart';
import 'new_reservation_screen.dart';

class HotelFrontOfficeScreen extends StatefulWidget {
  const HotelFrontOfficeScreen({super.key});

  @override
  State<HotelFrontOfficeScreen> createState() => _HotelFrontOfficeScreenState();
}

class _HotelFrontOfficeScreenState extends State<HotelFrontOfficeScreen> {
  final List<FrontOfficeMovement> _movements = const [
    FrontOfficeMovement('Amit Sen', '104 Deluxe', 'Check-In', 'Arrived', '09:30 — 12:00'),
    FrontOfficeMovement('Rahul Verma', '108 Standard', 'Check-In', 'Expected', '09:30 — 12:00'),
    FrontOfficeMovement('Priya Sharma', '105 Deluxe', 'Check-Out', 'Delayed', '09:30 — 12:00'),
    FrontOfficeMovement('Parth Sharma', '106 Deluxe', 'Check-Out', 'Delayed', '09:30 — 12:00'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final isWide = MediaQuery.of(context).size.width >= 1050;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: _buildLeftColumn(cardBg, borderColor, isDark)),
                const SizedBox(width: 16),
                Expanded(flex: 3, child: _buildRightColumn(cardBg, borderColor)),
              ],
            )
          : Column(
              children: [
                _buildLeftColumn(cardBg, borderColor, isDark),
                const SizedBox(height: 16),
                _buildRightColumn(cardBg, borderColor),
              ],
            ),
    );
  }

  Widget _buildLeftColumn(Color cardBg, Color borderColor, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.calendar_today_rounded, size: 24, color: Color(0xFF1D4ED8)),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Front Desk Dashboard', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('Manage front desk dashboard and room status.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        FrontOfficeKpiGrid(cardBg: cardBg, isDark: isDark),
        const SizedBox(height: 16),
        const BanquetDashboardKpiSection(),
        const SizedBox(height: 16),
        FrontOfficeArrivalsTable(movements: _movements, cardBg: cardBg, borderColor: borderColor, isDark: isDark),
        const SizedBox(height: 16),
        FrontOfficeChartsPanel(cardBg: cardBg, borderColor: borderColor, isDark: isDark),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Room Status Matrix', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
              const Text('Quick Overview', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _matrixTile('101', 'Available', const Color(0xFF16A34A), Icons.bed_rounded),
                  _matrixTile('102', 'Occupied', const Color(0xFF2563EB), Icons.person_rounded),
                  _matrixTile('103', 'Dirty / HK', const Color(0xFFD97706), Icons.cleaning_services_rounded),
                  _matrixTile('104', 'Reserved', const Color(0xFFEAB308), Icons.bookmark_rounded),
                  _matrixTile('105', 'Available', const Color(0xFF16A34A), Icons.bed_rounded),
                  _matrixTile('106', 'Occupied', const Color(0xFF2563EB), Icons.person_rounded),
                  _matrixTile('201', 'Available', const Color(0xFF16A34A), Icons.bed_rounded),
                  _matrixTile('202', 'Reserved', const Color(0xFFEAB308), Icons.bookmark_rounded),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRightColumn(Color cardBg, Color borderColor) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.bolt_rounded, size: 16, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 8),
                  const Text('Front Desk Activity', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => Dialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      clipBehavior: Clip.antiAlias,
                      child: SizedBox(width: 1100, height: 700, child: NewReservationScreen(onBack: () => Navigator.of(context).pop())),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F172A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.event_note_rounded, size: 17),
                  label: const Text('New Reservation', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 10),
              _activityBtn(Icons.directions_walk_rounded, 'Walk-In Check-In', const Color(0xFF0F766E), onTap: () => GuestCheckInDialog.show(context)),
              const SizedBox(height: 8),
              _activityBtn(Icons.logout_rounded, 'Quick Check-Out', const Color(0xFFEA580C), onTap: () => GuestCheckOutDialog.show(context)),
              const SizedBox(height: 8),
              _activityBtn(Icons.swap_horiz_rounded, 'Room Change', const Color(0xFF4F46E5)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(color: const Color(0xFFDC2626).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.notifications_active_rounded, size: 16, color: Color(0xFFDC2626)),
                      ),
                      const SizedBox(width: 8),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Live Alerts', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                          Text('Housekeeping & Service Requests', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                        ],
                      ),
                    ],
                  ),
                  const Chip(
                    label: Text('3 Active', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFFDC2626))),
                    backgroundColor: Color(0xFFFEE2E2),
                    side: BorderSide.none,
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _alertTile('Room 203 needs inspection (Housekeeping)', const Color(0xFFD97706)),
              const SizedBox(height: 8),
              _alertTile('Room 105 requested extra towels', const Color(0xFFD97706)),
              const SizedBox(height: 8),
              _alertTile('High Priority: Room 302 delayed check-out', const Color(0xFFDC2626)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Vitals', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
              Text('Cash Drawer Summary', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
              SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Shift Cashier:', style: TextStyle(fontSize: 12.5)), Text('Ramesh Kumar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5))]),
              SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Cash on Hand:', style: TextStyle(fontSize: 12.5)), Text('₹45,200', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5))]),
              SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Card Payments:', style: TextStyle(fontSize: 12.5)), Text('₹1,12,000', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5))]),
              SizedBox(height: 12),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Shift Collection', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF15803D))),
                      Text('₹1,57,200', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _matrixTile(String room, String status, Color color, IconData icon) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withValues(alpha: 0.35))),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(room, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)), Text(status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color))]),
        ],
      ),
    );
  }

  Widget _activityBtn(IconData icon, String label, Color color, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap ?? () {},
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.18)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: color.withValues(alpha: 0.14),
              child: Icon(icon, size: 15, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5))),
            Icon(Icons.chevron_right_rounded, size: 18, color: color),
          ],
        ),
      ),
    );
  }

  Widget _alertTile(String text, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(Icons.notifications_active_outlined, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
