import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../notifiers/banquet_notifier.dart';
import '../../../providers/banquet_provider.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../../../widgets/search_and_filter_bar.dart';
import '../../banquet/models/banquet_models.dart';
import '../../banquet/widgets/banquet_booking_calendar.dart';
import '../../banquet/widgets/banquet_hall_card.dart';
import '../../banquet/widgets/banquet_hall_detail_panel.dart';

/// Housekeeping module Hall Management screen (mirrors Admin hall cards + shows booking details).
class HotelHousekeepingHallManagementScreen extends ConsumerStatefulWidget {
  const HotelHousekeepingHallManagementScreen({super.key});

  @override
  ConsumerState<HotelHousekeepingHallManagementScreen> createState() =>
      _HotelHousekeepingHallManagementScreenState();
}

class _HotelHousekeepingHallManagementScreenState
    extends ConsumerState<HotelHousekeepingHallManagementScreen> {
  String _search = '';
  String _statusFilter = 'All';
  String? _selectedCalendarDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(banquetProvider.notifier).ensureLoaded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctx = ref.watch(hotelPropertyContextProvider);
    final bState = ref.watch(banquetProvider);
    final notifier = ref.read(banquetProvider.notifier);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final subBg = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final q = _search.trim().toLowerCase();
    final filteredHalls = bState.halls.where((h) {
      if (_statusFilter != 'All' && bState.effectiveHallStatus(h).toLowerCase() != _statusFilter.toLowerCase()) {
        return false;
      }
      if (q.isNotEmpty) {
        return h.name.toLowerCase().contains(q) ||
            h.hallType.toLowerCase().contains(q) ||
            h.buildingName.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final visibleBookings = bState.bookings
        .where((b) => b.status.toLowerCase() != 'cancelled')
        .where((b) {
          if (_selectedCalendarDate != null) {
            final end = b.eventEndDate.isNotEmpty ? b.eventEndDate : b.eventDate;
            if (!(b.eventDate.compareTo(_selectedCalendarDate!) <= 0 && end.compareTo(_selectedCalendarDate!) >= 0)) {
              return false;
            }
          }
          if (q.isEmpty) return true;
          return b.hallName.toLowerCase().contains(q) ||
              b.eventTitle.toLowerCase().contains(q) ||
              b.clientName.toLowerCase().contains(q) ||
              b.bookingCode.toLowerCase().contains(q);
        })
        .toList();

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 14 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3A8A).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.villa_rounded, size: 22, color: Color(0xFF1E3A8A)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hall Management', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textPrimary)),
                          Text('View halls, status, booking schedules & maintenance overrides', style: TextStyle(fontSize: 12.5, color: textSecondary)),
                        ],
                      ),
                    ],
                  ),
                  OutlinedButton.icon(
                    onPressed: bState.loading ? null : notifier.loadAll,
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: const Text('Refresh'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SearchAndFilterBar(
              searchHint: 'Search halls or bookings by name, event, client...',
              onSearchChanged: (v) => setState(() => _search = v),
              filters: const ['All', 'Dirty', 'Assigned', 'Cleaning', 'Inspection', 'Clean', 'Available', 'Reserved', 'Booked', 'Quoted', 'Maintenance'],
              selectedFilter: _statusFilter,
              onFilterChanged: (v) => setState(() => _statusFilter = v),
              cardBg: cardBg,
              borderColor: borderColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
            if (bState.error != null) ...[
              const SizedBox(height: 12),
              Text(bState.error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 13)),
            ],
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, c) {
                final bookingsCard = _buildBookingsSection(visibleBookings, cardBg, borderColor, isDark, textPrimary, textSecondary);
                final calendarCard = BanquetBookingCalendar(
                  bookings: bState.bookings,
                  selectedDate: _selectedCalendarDate,
                  onDateSelected: (d) => setState(() => _selectedCalendarDate = d),
                  onBookingTap: (b) {
                    final hall = bState.halls.where((h) => h.id == b.hallId).firstOrNull;
                    if (hall != null) {
                      showBanquetHallDetailPanel(
                        context: context,
                        hall: hall,
                        propertyId: ctx.propertyId,
                        buildings: ctx.buildings,
                        canEdit: false,
                        allowStatusOverride: true,
                        onMutated: notifier.loadAll,
                      );
                    }
                  },
                  cardBg: cardBg,
                  borderColor: borderColor,
                  isDark: isDark,
                );
                if (c.maxWidth < 1020) {
                  return Column(children: [calendarCard, const SizedBox(height: 16), bookingsCard]);
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: bookingsCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 4, child: calendarCard),
                  ],
                );
              },
            ),
            const SizedBox(height: 22),
            Text('Banquet Halls & Conference Rooms (${filteredHalls.length})', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: textPrimary)),
            const SizedBox(height: 12),
            if (bState.loading && bState.halls.isEmpty)
              const AppCardGridSkeleton(count: 6, cardHeight: 320, hasImage: true)
            else if (filteredHalls.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                child: const Center(child: Text('No banquet halls match your filter.')),
              )
            else
              _buildHallsGrid(filteredHalls, bState, ctx.propertyId, ctx.buildings, notifier.loadAll, cardBg, borderColor, subBg, textPrimary, textSecondary),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String s) => switch (s.toLowerCase()) {
        'dirty' || 'maintenance' => const Color(0xFFDC2626),
        'assigned' => const Color(0xFF2563EB),
        'cleaning' => const Color(0xFFD97706),
        'inspection' || 'booked' || 'quoted' => const Color(0xFF7C3AED),
        'clean' || 'available' => const Color(0xFF16A34A),
        _ => const Color(0xFF64748B),
      };

  Widget _buildHallsGrid(
    List<BanquetHall> halls,
    BanquetState bState,
    String propertyId,
    List<Map<String, dynamic>> buildings,
    VoidCallback onMutated,
    Color cardBg,
    Color borderColor,
    Color subBg,
    Color textPrimary,
    Color textSecondary,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 960 ? 3 : (constraints.maxWidth >= 600 ? 2 : 1);
        final cardW = (constraints.maxWidth - (cols - 1) * 14) / cols;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: halls
              .map((h) {
                final liveStatus = bState.effectiveHallStatus(h);
                return SizedBox(
                  width: cardW,
                  child: BanquetHallCard(
                    hall: h,
                    statusLabel: liveStatus,
                    statusColor: _statusColor(liveStatus),
                    cardBg: cardBg,
                    borderColor: borderColor,
                    subBg: subBg,
                    onTap: () => showBanquetHallDetailPanel(
                      context: context,
                      hall: h,
                      propertyId: propertyId,
                      buildings: buildings,
                      canEdit: false,
                      allowStatusOverride: true,
                      onMutated: onMutated,
                    ),
                  ),
                );
              })
              .toList(),
        );
      },
    );
  }

  Widget _buildBookingsSection(
    List<BanquetBooking> bookings,
    Color cardBg,
    Color borderColor,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hall Booking Details (${bookings.length})', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: textPrimary)),
                    const SizedBox(height: 2),
                    Text('Active & upcoming hall reservations so housekeeping can plan pre-event setup and post-event cleaning', style: TextStyle(fontSize: 12, color: textSecondary)),
                  ],
                ),
              ),
              if (_selectedCalendarDate != null)
                InputChip(
                  label: Text('Date: $_selectedCalendarDate', style: const TextStyle(fontSize: 11.5)),
                  onDeleted: () => setState(() => _selectedCalendarDate = null),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (bookings.isEmpty)
            const Padding(padding: EdgeInsets.all(16), child: Center(child: Text('No active hall bookings found.')))
          else
            LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                    columns: const [
                      DataColumn(label: Text('HALL')),
                      DataColumn(label: Text('EVENT')),
                      DataColumn(label: Text('DATES & TIME')),
                      DataColumn(label: Text('CLIENT')),
                      DataColumn(label: Text('GUESTS')),
                      DataColumn(label: Text('STATUS')),
                    ],
                    rows: bookings.map((b) {
                      return DataRow(cells: [
                        DataCell(Text(b.hallName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5))),
                        DataCell(Text(b.eventTitle.isNotEmpty ? '${b.eventTitle} (${b.eventType})' : b.eventType, style: const TextStyle(fontSize: 12))),
                        DataCell(Text('${b.eventEndDate.isNotEmpty && b.eventEndDate != b.eventDate ? '${b.eventDate} → ${b.eventEndDate} (${b.daysCount}d)' : b.eventDate}${b.startTime.isNotEmpty ? ' • ${b.startTime}-${b.endTime}' : ''}', style: const TextStyle(fontSize: 12))),
                        DataCell(Text('${b.clientName} • ${b.clientPhone}', style: const TextStyle(fontSize: 12))),
                        DataCell(Text('${b.expectedGuests}', style: const TextStyle(fontSize: 12))),
                        DataCell(Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(color: const Color(0xFF7C3AED).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
                          child: Text(b.status, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF7C3AED))),
                        )),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
