import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../notifiers/banquet_notifier.dart';
import '../../../providers/banquet_provider.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../models/banquet_models.dart';
import '../widgets/banquet_booking_calendar.dart';
import '../widgets/banquet_hall_card.dart';
import '../widgets/banquet_hall_detail_panel.dart';
import '../widgets/banquet_kpi_strip.dart';
import '../widgets/banquet_package_detail_panel.dart';
import '../widgets/banquet_settlement_dialog.dart';
import 'banquet_booking_page.dart';

class HotelBanquetScreen extends ConsumerStatefulWidget {
  const HotelBanquetScreen({super.key});

  @override
  ConsumerState<HotelBanquetScreen> createState() => _HotelBanquetScreenState();
}

class _HotelBanquetScreenState extends ConsumerState<HotelBanquetScreen> {
  int _tab = 0;
  bool _creatingBooking = false;
  String? _selectedCalendarDate;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(banquetProvider.notifier).ensureLoaded();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Color _statusColor(String status) {
    return switch (status.toLowerCase()) {
      'confirmed' => const Color(0xFF16A34A),
      'completed' => const Color(0xFF0284C7),
      'quoted' => const Color(0xFF7C3AED),
      'enquiry' => const Color(0xFFD97706),
      'cancelled' => const Color(0xFFDC2626),
      _ => const Color(0xFF64748B),
    };
  }

  void _openBookingPanel(BanquetBooking b, {bool edit = false}) {
    showBanquetBookingDetailPanel(
      context: context,
      bookingId: b.id,
      initialReceiptUrl: b.receiptUrl,
      initialEditing: edit,
      onMutated: () => ref.read(banquetProvider.notifier).loadAll(),
    );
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

    if (_creatingBooking) {
      return BanquetBookingPage(
        propertyId: ctx.propertyId,
        buildingId: bState.selectedBuildingId,
        packages: bState.packages,
        onBack: () => setState(() => _creatingBooking = false),
        onCreated: () {
          setState(() => _creatingBooking = false);
          notifier.loadAll();
        },
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(ctx.propertyId, ctx.buildings, bState, notifier),
            const SizedBox(height: 16),
            BanquetKpiStrip(stats: bState.stats, cardBg: cardBg, isDark: isDark),
            const SizedBox(height: 16),
            _buildTabs(bState, borderColor, isDark),
            const SizedBox(height: 16),
            if (bState.loading && !bState.initialized)
              const Column(
                children: [
                  AppTableSkeleton(rows: 5, columns: 5),
                  SizedBox(height: 16),
                  AppCardGridSkeleton(count: 3, cardHeight: 280),
                ],
              )
            else if (bState.error != null)
              Text(bState.error!, style: const TextStyle(color: Color(0xFFDC2626)))
            else if (_tab == 0)
              _buildEventsView(bState, notifier, cardBg, borderColor, subBg, isDark)
            else if (_tab == 1)
              _buildHallsView(bState, ctx.propertyId, ctx.buildings, notifier.loadAll, cardBg, borderColor, subBg)
            else
              _buildPackagesView(bState, ctx.propertyId, notifier.loadAll, cardBg, borderColor, subBg),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String propertyId, List<Map<String, dynamic>> buildings, BanquetState bState, BanquetNotifier notifier) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFF7C3AED).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.celebration_rounded, size: 22, color: Color(0xFF7C3AED)),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Banquet & Event Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                Text('Event bookings, calendar, hall availability & settlement', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ],
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (buildings.isNotEmpty)
              DropdownButton<String?>(
                value: buildings.any((b) => b['id']?.toString() == bState.selectedBuildingId) ? bState.selectedBuildingId : null,
                hint: const Text('All Buildings'),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('All Buildings')),
                  ...buildings.map((b) => DropdownMenuItem<String?>(value: b['id']?.toString(), child: Text((b['name'] ?? 'Building').toString()))),
                ],
                onChanged: notifier.setBuilding,
              ),
            OutlinedButton.icon(onPressed: notifier.loadAll, icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Refresh')),
            ElevatedButton.icon(
              onPressed: propertyId.isEmpty ? null : () => setState(() => _creatingBooking = true),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('New Event Quotation', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTabs(BanquetState bState, Color borderColor, bool isDark) {
    final tabs = [
      'Event Bookings & Calendar (${bState.bookings.length})',
      'Halls & Conference Rooms (${bState.halls.length})',
      'Packages & Rentals (${bState.packages.length})',
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: List.generate(tabs.length, (i) {
          final sel = _tab == i;
          return ChoiceChip(
            label: Text(tabs[i], style: TextStyle(fontSize: 12.5, fontWeight: sel ? FontWeight.w600 : FontWeight.w500, color: sel ? Colors.white : null)),
            selected: sel,
            selectedColor: const Color(0xFF0F172A),
            onSelected: (_) => setState(() => _tab = i),
          );
        }),
      ),
    );
  }

  Widget _buildEventsView(BanquetState bState, BanquetNotifier notifier, Color cardBg, Color borderColor, Color subBg, bool isDark) {
    final visibleBookings = _selectedCalendarDate == null
        ? bState.bookings
        : bState.bookings.where((b) {
            final end = b.eventEndDate.isNotEmpty ? b.eventEndDate : b.eventDate;
            return b.eventDate.compareTo(_selectedCalendarDate!) <= 0 && end.compareTo(_selectedCalendarDate!) >= 0;
          }).toList();

    final listSection = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            onChanged: (v) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 300), () => notifier.setSearch(v));
            },
            decoration: InputDecoration(
              hintText: 'Search booking code, event title, client name or phone...',
              prefixIcon: const Icon(Icons.search_rounded, size: 18),
              filled: true,
              fillColor: subBg,
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...['All', 'Wedding', 'Corporate', 'Birthday', 'Anniversary'].map((f) {
                final sel = bState.eventFilter == f;
                return ChoiceChip(
                  label: Text(f, style: TextStyle(fontSize: 12, color: sel ? Colors.white : null)),
                  selected: sel,
                  selectedColor: const Color(0xFF7C3AED),
                  onSelected: (_) => notifier.setEventFilter(f),
                );
              }),
              DropdownButton<String>(
                value: bState.statusFilter,
                items: const ['All', 'Enquiry', 'Quoted', 'Confirmed', 'Completed', 'Cancelled']
                    .map((s) => DropdownMenuItem(value: s, child: Text('Status: $s', style: const TextStyle(fontSize: 12.5))))
                    .toList(),
                onChanged: (v) { if (v != null) notifier.setStatusFilter(v); },
              ),
              if (_selectedCalendarDate != null)
                InputChip(
                  label: Text('Date: $_selectedCalendarDate', style: const TextStyle(fontSize: 11.5)),
                  onDeleted: () => setState(() => _selectedCalendarDate = null),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (visibleBookings.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 28), child: Center(child: Text('No event bookings found.')))
          else
            ...visibleBookings.map((b) => _bookingCard(b, borderColor, subBg)),
        ],
      ),
    );

    final calendar = BanquetBookingCalendar(
      bookings: bState.bookings,
      selectedDate: _selectedCalendarDate,
      onDateSelected: (d) => setState(() => _selectedCalendarDate = d),
      onBookingTap: _openBookingPanel,
      onEditBooking: (b) => _openBookingPanel(b, edit: true),
      cardBg: cardBg,
      borderColor: borderColor,
      isDark: isDark,
    );

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 1020) return Column(children: [calendar, const SizedBox(height: 16), listSection]);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Expanded(flex: 7, child: listSection), const SizedBox(width: 16), Expanded(flex: 4, child: calendar)],
        );
      },
    );
  }

  Widget _bookingCard(BanquetBooking b, Color borderColor, Color subBg) {
    final stColor = _statusColor(b.status);
    final timeRange = (b.startTime.isNotEmpty || b.endTime.isNotEmpty) ? ' • ${b.startTime}${b.endTime.isNotEmpty ? '–${b.endTime}' : ''}' : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => _openBookingPanel(b),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: subBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('${b.hallName.isNotEmpty ? b.hallName : 'Banquet Hall'} • ${b.eventTitle}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: stColor.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)),
                    child: Text(b.status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: stColor)),
                  ),
                  const SizedBox(width: 6),
                  Builder(builder: (_) {
                    final paid = b.paymentStatus.toLowerCase() == 'paid' || b.balanceDue <= 0;
                    final pColor = paid ? const Color(0xFF16A34A) : (b.advancePaid > 0 ? const Color(0xFFD97706) : const Color(0xFF64748B));
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: pColor.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)),
                      child: Text(paid ? 'Paid' : b.paymentStatus, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: pColor)),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  Text('Client: ${b.clientName} (${b.clientPhone})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  Text('Type: ${b.eventType}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  Text('Date: ${b.eventDate}${b.daysCount > 1 ? ' → ${b.eventEndDate} (${b.daysCount}D)' : ''}$timeRange • ${b.expectedGuests} guests', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1D4ED8))),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Total: ₹${b.totalQuotation.toStringAsFixed(0)}  •  Paid: ₹${b.advancePaid.toStringAsFixed(0)}  •  Due: ₹${b.balanceDue.toStringAsFixed(0)} (${b.paymentStatus})', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (b.status != 'Cancelled')
                        OutlinedButton.icon(onPressed: () => _openBookingPanel(b, edit: true), icon: const Icon(Icons.edit_outlined, size: 15), label: const Text('Edit', style: TextStyle(fontSize: 12))),
                      ElevatedButton.icon(
                        onPressed: () => _openBookingPanel(b),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D4ED8), foregroundColor: Colors.white),
                        icon: const Icon(Icons.receipt_long_rounded, size: 15),
                        label: const Text('Quotation / Settle', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHallsView(BanquetState bState, String propertyId, List<Map<String, dynamic>> buildings, VoidCallback onMutated, Color cardBg, Color borderColor, Color subBg) {
    final halls = bState.halls;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Halls & Conference Rooms (Click any hall to inspect details)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
          const SizedBox(height: 14),
          if (halls.isEmpty)
            const Center(child: Text('No halls configured yet.'))
          else
            LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                final cols = w >= 1080 ? 3 : (w >= 680 ? 2 : 1);
                final cardW = (w - 12 * (cols - 1)) / cols;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: halls.map((h) {
                        final liveStatus = bState.effectiveHallStatus(h);
                        return SizedBox(
                          width: cardW,
                          child: BanquetHallCard(
                            hall: h,
                            statusLabel: liveStatus,
                            cardBg: subBg,
                            borderColor: borderColor,
                            subBg: cardBg,
                            onTap: () => showBanquetHallDetailPanel(context: context, hall: h, propertyId: propertyId, buildings: buildings, canEdit: false, onMutated: onMutated),
                          ),
                        );
                      }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildPackagesView(BanquetState bState, String propertyId, VoidCallback onMutated, Color cardBg, Color borderColor, Color subBg) {
    final packages = bState.packages;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Packages & Rentals (Click any package to view details or assign)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
          const SizedBox(height: 14),
          if (packages.isEmpty)
            const Center(child: Text('No packages configured yet.'))
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: packages.map((p) => InkWell(
                    onTap: () => showBanquetPackageDetailPanel(
                      context: context,
                      package: p,
                      propertyId: propertyId,
                      canEdit: false,
                      onMutated: onMutated,
                      onUseInQuotation: () => setState(() => _creatingBooking = true),
                    ),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 300,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: subBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                          const SizedBox(height: 3),
                          Text('${p.category}${p.eventType != null && p.eventType!.isNotEmpty ? ' • ${p.eventType}' : ''}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                          const SizedBox(height: 4),
                          Text('₹${p.price.toStringAsFixed(0)} / ${p.unit}', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF16A34A))),
                          if (p.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(p.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                          ],
                        ],
                      ),
                    ),
                  )).toList(),
            ),
        ],
      ),
    );
  }
}
