import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../banquet/widgets/banquet_dashboard_kpi_section.dart';
import '../models/hotel_room_model.dart';
import '../models/pms_reservation_models.dart';
import '../services/front_desk_booking_service.dart';
import '../services/pms_reservation_service.dart';
import '../widgets/front_office_arrivals_table.dart';
import '../widgets/front_office_charts_panel.dart';
import '../widgets/front_office_kpi_grid.dart';
import '../widgets/reservation_checkout_dialog.dart';
import '../widgets/reservation_detail_panel.dart';
import '../widgets/reservation_lifecycle_dialogs.dart';
import 'new_reservation_screen.dart';

class HotelFrontOfficeScreen extends ConsumerStatefulWidget {
  const HotelFrontOfficeScreen({super.key});

  @override
  ConsumerState<HotelFrontOfficeScreen> createState() => _HotelFrontOfficeScreenState();
}

class _HotelFrontOfficeScreenState extends ConsumerState<HotelFrontOfficeScreen> {
  bool _loadingMovements = true;
  List<FrontOfficeMovement> _movements = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMovements());
  }

  String _todayStr() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _loadMovements() async {
    if (!mounted) return;
    setState(() => _loadingMovements = true);
    try {
      final ctx = await ref.read(hotelPropertyContextProvider.notifier).ensureLoaded();
      if (ctx.propertyId.isEmpty) {
        if (mounted) setState(() { _movements = const []; _loadingMovements = false; });
        return;
      }
      final res = await PmsReservationService.fetchReservations(propertyId: ctx.propertyId, limit: 100);
      final today = _todayStr();
      final list = <FrontOfficeMovement>[];
      for (final r in res.reservations) {
        final st = r.status.toLowerCase();
        if (st == 'confirmed' || st == 'pending') {
          if (r.checkInDate.isNotEmpty) {
            final cmp = r.checkInDate.compareTo(today);
            list.add(_toMovement(
              r,
              type: 'Check-In',
              status: cmp < 0 ? 'Overdue' : (cmp == 0 ? 'Expected' : 'Booked'),
              canCheckIn: true,
              isEarlyCheckIn: cmp > 0,
            ));
          }
        } else if (st == 'checkedin') {
          if (r.checkOutDate.isNotEmpty) {
            final cmp = r.checkOutDate.compareTo(today);
            list.add(_toMovement(
              r,
              type: 'Check-Out',
              status: cmp < 0 ? 'Delayed' : (cmp == 0 ? 'Due Today' : 'In-House'),
              canCheckOut: true,
              isEarlyCheckOut: cmp > 0,
            ));
          }
        }
      }
      if (mounted) setState(() { _movements = list; _loadingMovements = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingMovements = false);
    }
  }

  FrontOfficeMovement _toMovement(
    PmsReservationSummary r, {
    required String type,
    required String status,
    bool canCheckIn = false,
    bool canCheckOut = false,
    bool isEarlyCheckIn = false,
    bool isEarlyCheckOut = false,
  }) {
    final room = (r.roomNumber ?? '').trim().isNotEmpty ? 'Room ${r.roomNumber}' : 'Room Not Assigned';
    return FrontOfficeMovement(
      reservationId: r.id,
      bookingCode: r.bookingCode,
      name: r.guestName,
      source: r.source,
      room: room,
      roomId: r.roomId,
      type: type,
      status: status,
      time: '${r.checkInDate} → ${r.checkOutDate} (${r.nights}N)',
      canCheckIn: canCheckIn,
      canCheckOut: canCheckOut,
      isEarlyCheckIn: isEarlyCheckIn,
      isEarlyCheckOut: isEarlyCheckOut,
    );
  }

  Future<void> _openCheckIn(FrontOfficeMovement m, List<HotelRoomItem> rooms) async {
    var candidates = rooms.where((r) {
      final st = r.status.toLowerCase();
      return st == 'available' || st == 'reserved' || st == 'clean' || st == 'inspected';
    }).toList();
    if (m.roomId == null || m.roomId!.isEmpty) {
      try {
        final details = await PmsReservationService.fetchDetails(m.reservationId);
        final catId = details.rooms.isNotEmpty ? (details.rooms.first['room_category_id']?.toString() ?? '') : '';
        final avail = await FrontDeskBookingService.fetchAvailableRooms(
          propertyId: details.summary.propertyId,
          checkInDate: details.summary.checkInDate,
          checkOutDate: details.summary.checkOutDate,
          categoryId: catId.isEmpty ? null : catId,
        );
        if (avail.isNotEmpty) {
          candidates = avail
              .map((a) => HotelRoomItem(
                    id: a.id,
                    buildingId: a.buildingId,
                    roomNumber: a.roomNumber,
                    categoryId: a.categoryId,
                    categoryName: a.categoryName,
                    status: 'Available',
                  ))
              .toList();
        }
      } catch (_) {}
    }
    if (!mounted) return;
    await showDialog<bool>(
      context: context,
      builder: (_) => ReservationCheckInDialog(
        reservationId: m.reservationId,
        candidateRooms: candidates,
        preselectedRoomId: m.roomId,
        isEarlyCheckIn: m.isEarlyCheckIn,
        onSuccess: () {
          ref.read(hotelPropertyContextProvider.notifier).refresh();
          _loadMovements();
        },
      ),
    );
  }

  Future<void> _openCheckOut(FrontOfficeMovement m) async {
    await showDialog<bool>(
      context: context,
      builder: (_) => ReservationCheckOutDialog(
        reservationId: m.reservationId,
        onSuccess: () {
          ref.read(hotelPropertyContextProvider.notifier).refresh();
          _loadMovements();
        },
      ),
    );
  }

  void _openDetailPanel(FrontOfficeMovement m) {
    showReservationDetailPanel(
      context: context,
      reservationId: m.reservationId,
      onMutated: () {
        ref.read(hotelPropertyContextProvider.notifier).refresh();
        _loadMovements();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final propCtx = ref.watch(hotelPropertyContextProvider);
    final rooms = propCtx.rooms.map((r) => HotelRoomItem(
      id: (r['id'] ?? '').toString(),
      buildingId: (r['building_id'] ?? '').toString(),
      roomNumber: (r['room_number'] ?? '').toString(),
      status: (r['status'] ?? 'Available').toString(),
      bedConfig: (r['bed_config'] ?? 'Queen').toString(),
      isReserved: r['is_reserved'] == true,
      nextReservationDate: r['next_reservation_date']?.toString(),
    )).toList();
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
                Expanded(flex: 7, child: _buildLeftColumn(rooms, cardBg, borderColor, isDark)),
                const SizedBox(width: 16),
                Expanded(flex: 3, child: _buildRightColumn(cardBg, borderColor)),
              ],
            )
          : Column(
              children: [
                _buildLeftColumn(rooms, cardBg, borderColor, isDark),
                const SizedBox(height: 16),
                _buildRightColumn(cardBg, borderColor),
              ],
            ),
    );
  }

  Widget _buildLeftColumn(List<HotelRoomItem> rooms, Color cardBg, Color borderColor, bool isDark) {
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
        FrontOfficeArrivalsTable(
          movements: _movements,
          loading: _loadingMovements,
          onRefresh: _loadMovements,
          onCheckIn: (m) => _openCheckIn(m, rooms),
          onCheckOut: _openCheckOut,
          onRowTap: _openDetailPanel,
          cardBg: cardBg,
          borderColor: borderColor,
          isDark: isDark,
        ),
        const SizedBox(height: 16),
        FrontOfficeChartsPanel(cardBg: cardBg, borderColor: borderColor, isDark: isDark),
        const SizedBox(height: 16),
        _buildRoomMatrix(rooms, cardBg, borderColor),
      ],
    );
  }

  Widget _buildRoomMatrix(List<HotelRoomItem> rooms, Color cardBg, Color borderColor) {
    Color statusColor(String st) => switch (st.toLowerCase()) {
          'available' => const Color(0xFF16A34A),
          'occupied' => const Color(0xFF2563EB),
          'dirty' || 'cleaning' => const Color(0xFFD97706),
          'reserved' => const Color(0xFFEAB308),
          'maintenance' => const Color(0xFFDC2626),
          _ => const Color(0xFF64748B),
        };
    IconData statusIcon(String st) => switch (st.toLowerCase()) {
          'occupied' => Icons.person_rounded,
          'dirty' || 'cleaning' => Icons.cleaning_services_rounded,
          'reserved' => Icons.bookmark_rounded,
          'maintenance' => Icons.build_rounded,
          _ => Icons.bed_rounded,
        };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Room Status Matrix', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
          Text('${rooms.length} Rooms • Live Status', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
          const SizedBox(height: 12),
          if (rooms.isEmpty)
            const Text('No rooms loaded yet.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B)))
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: rooms.take(12).map((r) {
                final stLabel = (r.status.toLowerCase() == 'dirty' && r.isReserved)
                    ? 'Dirty • Reserved'
                    : (r.isReserved && r.status.toLowerCase() == 'available' ? 'Reserved' : r.status);
                final stForColor = r.isReserved && r.status.toLowerCase() == 'available' ? 'Reserved' : r.status;
                return _matrixTile(r.roomNumber, stLabel, statusColor(stForColor), statusIcon(stForColor));
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildRightColumn(Color cardBg, Color borderColor) {
    final firstCheckOut = _movements.where((m) => m.canCheckOut).firstOrNull;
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
                      child: SizedBox(
                        width: 1100,
                        height: 700,
                        child: NewReservationScreen(onBack: () {
                          Navigator.of(context).pop();
                          _loadMovements();
                        }),
                      ),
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
                  label: const Text('New Reservation / Walk-In', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 10),
              _activityBtn(
                Icons.logout_rounded,
                'Quick Check-Out',
                const Color(0xFFEA580C),
                onTap: () {
                  if (firstCheckOut != null) {
                    _openCheckOut(firstCheckOut);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('No departures pending check-out right now.')),
                    );
                  }
                },
              ),
              const SizedBox(height: 8),
              _activityBtn(Icons.refresh_rounded, 'Sync OTA & Web Bookings', const Color(0xFF4F46E5), onTap: _loadMovements),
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
                decoration: BoxDecoration(color: Color(0xFFDCFCE7), borderRadius: BorderRadius.all(Radius.circular(8))),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(room, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(status, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
              ],
            ),
          ),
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
            CircleAvatar(radius: 14, backgroundColor: color.withValues(alpha: 0.14), child: Icon(icon, size: 15, color: color)),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5))),
            Icon(Icons.chevron_right_rounded, size: 18, color: color),
          ],
        ),
      ),
    );
  }
}
