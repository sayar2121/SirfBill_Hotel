import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/banquet_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../../../widgets/extra_fines_dashboard_section.dart';
import '../../../widgets/module_screen_header.dart';
import '../../admin/services/hotel_building_service.dart';
import '../../banquet/widgets/banquet_dashboard_kpi_section.dart';
import '../models/hotel_room_model.dart';
import '../models/pms_reservation_models.dart';
import '../services/pms_reservation_service.dart';
import '../widgets/reservation_detail_panel.dart';

class HotelReservationDashboardScreen extends ConsumerStatefulWidget {
  const HotelReservationDashboardScreen({super.key});

  @override
  ConsumerState<HotelReservationDashboardScreen> createState() => _HotelReservationDashboardScreenState();
}

class _HotelReservationDashboardScreenState extends ConsumerState<HotelReservationDashboardScreen> {
  bool _loading = true;
  String? _error;
  List<PmsSourceAnalyticsItem> _sources = const [];
  List<PmsReservationSummary> _reservations = const [];
  List<Map<String, dynamic>> _rooms = const [];
  int _totalBookings = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _todayStr() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final propId = await HotelBuildingService.resolveDefaultPropertyId();
      final full = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propId);
      final resolvedId = full?.propertyId ?? propId;
      final rawRooms = full?.data['rooms'];
      final roomsList = rawRooms is List
          ? rawRooms.whereType<Map>().map((r) => Map<String, dynamic>.from(r)).toList()
          : <Map<String, dynamic>>[];

      if (resolvedId.isEmpty) {
        setState(() {
          _rooms = roomsList;
          _loading = false;
        });
        return;
      }
      final results = await Future.wait([
        PmsReservationService.fetchSourceBreakdown(propertyId: resolvedId),
        PmsReservationService.fetchReservations(propertyId: resolvedId, limit: 100),
      ]);
      if (!mounted) return;
      final resPage = results[1] as ({int total, int offset, int limit, List<PmsReservationSummary> reservations});
      setState(() {
        _sources = results[0] as List<PmsSourceAnalyticsItem>;
        _reservations = resPage.reservations;
        _totalBookings = resPage.total;
        _rooms = roomsList;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = PmsReservationService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final today = _todayStr();
    final arrivals = _reservations
        .where((r) => r.checkInDate == today && ['confirmed', 'tentative'].contains(r.status.toLowerCase()))
        .toList();
    final departures = _reservations
        .where((r) => r.checkOutDate == today && ['checkedin', 'checked_in'].contains(r.status.toLowerCase()))
        .toList();
    final inHouse = _reservations
        .where((r) => ['checkedin', 'checked_in'].contains(r.status.toLowerCase()))
        .length;
    final pending = _reservations
        .where((r) => ['confirmed', 'tentative'].contains(r.status.toLowerCase()))
        .length;
    final totalRevenue = _sources.fold<double>(0, (s, item) => s + item.revenue);
    final advanceCollected = _reservations.fold<double>(0, (s, r) => s + r.advanceAmount);
    final totalEstimated = _reservations.fold<double>(0, (s, r) => s + r.totalAmount);
    final balanceDue = (totalEstimated - advanceCollected).clamp(0, double.infinity);

    int roomCount(List<String> keys) => _rooms
        .where((r) => keys.contains((r['status'] ?? '').toString().toLowerCase()))
        .length;

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleScreenHeader(
              icon: Icons.dashboard_rounded,
              title: 'Front Desk & Reservation Dashboard',
              subtitle: 'Arrivals, departures, room readiness, revenue & source analytics',
              actions: [
                OutlinedButton.icon(
                  onPressed: _loading
                      ? null
                      : () {
                          _load();
                          ref.read(banquetProvider.notifier).loadAll();
                        },
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Refresh'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Column(
                children: [
                  AppKpiStripSkeleton(count: 8),
                  SizedBox(height: 18),
                  AppDashboardSectionsSkeleton(),
                ],
              )
            else if (_error != null)
              Text(_error!, style: const TextStyle(color: Color(0xFFDC2626)))
            else ...[
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _kpi('Total Reservations', '$_totalBookings', Icons.book_online_rounded, const Color(0xFF1E3A8A), cardBg, border, textPrimary, textSecondary),
                  _kpi("Today's Arrivals", '${arrivals.length}', Icons.login_rounded, const Color(0xFF0284C7), cardBg, border, textPrimary, textSecondary),
                  _kpi("Today's Departures", '${departures.length}', Icons.logout_rounded, const Color(0xFFD97706), cardBg, border, textPrimary, textSecondary),
                  _kpi('In-House Guests', '$inHouse', Icons.hotel_rounded, const Color(0xFF16A34A), cardBg, border, textPrimary, textSecondary),
                  _kpi('Upcoming / Pending', '$pending', Icons.schedule_rounded, const Color(0xFF7C3AED), cardBg, border, textPrimary, textSecondary),
                  _kpi('Source Revenue', '₹${totalRevenue.toStringAsFixed(0)}', Icons.payments_outlined, const Color(0xFF0F766E), cardBg, border, textPrimary, textSecondary),
                  _kpi('Advance Collected', '₹${advanceCollected.toStringAsFixed(0)}', Icons.account_balance_wallet_outlined, const Color(0xFF16A34A), cardBg, border, textPrimary, textSecondary),
                  _kpi('Balance Due', '₹${balanceDue.toStringAsFixed(0)}', Icons.receipt_long_outlined, const Color(0xFFDC2626), cardBg, border, textPrimary, textSecondary),
                ],
              ),
              const SizedBox(height: 20),
              Text('Bookings by Source', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textPrimary)),
              const SizedBox(height: 10),
              if (_sources.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
                  child: const Center(child: Text('No source breakdown data yet.')),
                )
              else
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _sources.map((s) {
                    return Container(
                      width: 210,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.source, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: textPrimary)),
                          const SizedBox(height: 6),
                          Text('${s.count} booking(s)', style: TextStyle(fontSize: 12.5, color: textSecondary)),
                          Text('₹${s.revenue.toStringAsFixed(0)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F766E))),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              if (_rooms.isNotEmpty) ...[
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('Room Readiness (${_rooms.length}):', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                      _pill('Available / Clean: ${roomCount(['available', 'clean', 'inspected'])}', const Color(0xFF16A34A)),
                      _pill('Occupied: ${roomCount(['occupied'])}', const Color(0xFFDC2626)),
                      _pill('Reserved: ${roomCount(['reserved'])}', const Color(0xFF7C3AED)),
                      _pill('Dirty / Maint: ${roomCount(['dirty', 'maintenance'])}', const Color(0xFFD97706)),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              const BanquetDashboardKpiSection(),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 820;
                  final arrCard = _bookingListCard("Today's Arrivals (${arrivals.length})", arrivals, 'No arrivals scheduled for today.', cardBg, border, textPrimary, textSecondary);
                  final depCard = _bookingListCard("Today's Departures (${departures.length})", departures, 'No departures scheduled for today.', cardBg, border, textPrimary, textSecondary);
                  if (!wide) {
                    return Column(children: [arrCard, const SizedBox(height: 14), depCard]);
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: arrCard),
                      const SizedBox(width: 14),
                      Expanded(child: depCard),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              _bookingListCard(
                'Recent Reservations (${_reservations.length})',
                _reservations.take(8).toList(),
                'No reservations found.',
                cardBg,
                border,
                textPrimary,
                textSecondary,
              ),
              const SizedBox(height: 20),
              const ExtraFinesDashboardSection(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _bookingListCard(
    String title,
    List<PmsReservationSummary> items,
    String emptyMsg,
    Color cardBg,
    Color border,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: textPrimary)),
          const SizedBox(height: 10),
          if (items.isEmpty)
            Text(emptyMsg, style: TextStyle(fontSize: 12.5, color: textSecondary))
          else
            ...items.map((r) {
              final stColor = reservationStatusColor(r.status);
              final hasRoom = (r.roomNumber ?? '').trim().isNotEmpty;
              final rm = hasRoom
                  ? _rooms.where((m) => (r.roomId != null && m['id']?.toString() == r.roomId) || m['room_number']?.toString() == r.roomNumber).firstOrNull
                  : null;
              final rmSt = (rm?['status'] ?? '').toString();
              final isRes = rm?['is_reserved'] == true;
              final roomBadge = !hasRoom
                  ? 'Room Not Assigned'
                  : (rmSt.isEmpty
                      ? 'Rm ${r.roomNumber}'
                      : (rmSt.toLowerCase() == 'dirty' && isRes
                          ? 'Rm ${r.roomNumber} • Dirty & Reserved'
                          : 'Rm ${r.roomNumber} • $rmSt'));
              final roomBadgeColor = !hasRoom
                  ? const Color(0xFFD97706)
                  : (rmSt.isNotEmpty ? roomStatusColor(rmSt) : const Color(0xFF64748B));
              return InkWell(
                onTap: () => showReservationDetailPanel(context: context, reservationId: r.id, onMutated: _load),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.guestName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                            Text('${r.bookingCode} • ${r.checkInDate} → ${r.checkOutDate} • ${r.source}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: textSecondary)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _pill(roomBadge, roomBadgeColor),
                      const SizedBox(width: 6),
                      _pill(r.status, stColor),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _pill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }

  Widget _kpi(String label, String val, IconData icon, Color color, Color cardBg, Color border, Color textPrimary, Color textSecondary) {
    return Container(
      width: 215,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
      child: Row(
        children: [
          CircleAvatar(radius: 19, backgroundColor: color.withValues(alpha: 0.14), child: Icon(icon, color: color, size: 19)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(val, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textPrimary)),
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
