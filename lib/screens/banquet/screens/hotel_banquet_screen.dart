import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/banquet_models.dart';
import '../services/banquet_service.dart';
import '../widgets/banquet_booking_calendar.dart';
import '../widgets/banquet_hall_card.dart';
import '../widgets/banquet_hall_detail_panel.dart';
import '../widgets/banquet_kpi_strip.dart';
import '../widgets/banquet_quotation_dialog.dart';
import '../widgets/banquet_settlement_dialog.dart';

class HotelBanquetScreen extends StatefulWidget {
  const HotelBanquetScreen({super.key});

  @override
  State<HotelBanquetScreen> createState() => _HotelBanquetScreenState();
}

class _HotelBanquetScreenState extends State<HotelBanquetScreen> {
  int _tab = 0;
  String _eventFilter = 'All';
  String _statusFilter = 'All';
  String _search = '';
  String? _selectedCalendarDate;
  String? _selectedBuildingId;
  Timer? _debounce;

  String _propertyId = '';
  List<Map<String, dynamic>> _buildings = const [];
  bool _loading = true;
  String? _error;

  BanquetStats _stats = const BanquetStats();
  List<BanquetBooking> _bookings = const [];
  List<BanquetHall> _halls = const [];
  List<BanquetPackage> _packages = const [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() { _loading = true; _error = null; });
    try {
      if (_propertyId.isEmpty) {
        final propId = await HotelBuildingService.resolveDefaultPropertyId();
        final full = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propId);
        _propertyId = full?.propertyId ?? propId;
        final rawBlds = full?.data['buildings'];
        if (rawBlds is List) {
          _buildings = rawBlds.whereType<Map>().map((b) => Map<String, dynamic>.from(b)).toList();
        }
      }
      if (_propertyId.isEmpty) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final results = await Future.wait([
        BanquetService.fetchStats(propertyId: _propertyId, buildingId: _selectedBuildingId),
        BanquetService.fetchBookings(
          propertyId: _propertyId,
          buildingId: _selectedBuildingId,
          eventType: _eventFilter,
          status: _statusFilter,
          q: _search,
        ),
        BanquetService.fetchHalls(propertyId: _propertyId, buildingId: _selectedBuildingId),
        BanquetService.fetchPackages(propertyId: _propertyId),
      ]);
      if (!mounted) return;
      final bookingPage = results[1] as ({int total, List<BanquetBooking> bookings});
      setState(() {
        _stats = results[0] as BanquetStats;
        _bookings = bookingPage.bookings;
        _halls = results[2] as List<BanquetHall>;
        _packages = results[3] as List<BanquetPackage>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = BanquetService.extractErrorMessage(e); });
    }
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final subBg = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            BanquetKpiStrip(stats: _stats, cardBg: cardBg, isDark: isDark),
            const SizedBox(height: 16),
            _buildTabs(borderColor, isDark),
            const SizedBox(height: 16),
            if (_loading)
              const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: Center(child: CircularProgressIndicator()))
            else if (_error != null)
              Text(_error!, style: const TextStyle(color: Color(0xFFDC2626)))
            else if (_tab == 0)
              _buildEventsView(cardBg, borderColor, subBg, isDark)
            else if (_tab == 1)
              _buildHallsView(cardBg, borderColor, subBg)
            else
              _buildPackagesView(cardBg, borderColor, subBg),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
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
            if (_buildings.isNotEmpty)
              DropdownButton<String?>(
                value: _buildings.any((b) => b['id']?.toString() == _selectedBuildingId) ? _selectedBuildingId : null,
                hint: const Text('All Buildings'),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('All Buildings')),
                  ..._buildings.map((b) => DropdownMenuItem<String?>(value: b['id']?.toString(), child: Text((b['name'] ?? 'Building').toString()))),
                ],
                onChanged: (v) { setState(() => _selectedBuildingId = v); _loadAll(); },
              ),
            OutlinedButton.icon(onPressed: _loadAll, icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Refresh')),
            ElevatedButton.icon(
              onPressed: _propertyId.isEmpty
                  ? null
                  : () => BanquetQuotationDialog.show(context, propertyId: _propertyId, buildingId: _selectedBuildingId, packages: _packages, onCreated: _loadAll),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('New Event Quotation', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTabs(Color borderColor, bool isDark) {
    final tabs = [
      'Event Bookings & Calendar (${_bookings.length})',
      'Halls & Conference Rooms (${_halls.length})',
      'Packages & Rentals (${_packages.length})',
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

  Widget _buildEventsView(Color cardBg, Color borderColor, Color subBg, bool isDark) {
    final visibleBookings = _selectedCalendarDate == null
        ? _bookings
        : _bookings.where((b) {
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
              _search = v;
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 300), _loadAll);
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
                final sel = _eventFilter == f;
                return ChoiceChip(
                  label: Text(f, style: TextStyle(fontSize: 12, color: sel ? Colors.white : null)),
                  selected: sel,
                  selectedColor: const Color(0xFF7C3AED),
                  onSelected: (_) { setState(() => _eventFilter = f); _loadAll(); },
                );
              }),
              DropdownButton<String>(
                value: _statusFilter,
                items: const ['All', 'Enquiry', 'Quoted', 'Confirmed', 'Completed', 'Cancelled']
                    .map((s) => DropdownMenuItem(value: s, child: Text('Status: $s', style: const TextStyle(fontSize: 12.5))))
                    .toList(),
                onChanged: (v) { if (v != null) { setState(() => _statusFilter = v); _loadAll(); } },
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

    void openPanel(BanquetBooking b, {bool edit = false}) => showBanquetBookingDetailPanel(
          context: context,
          bookingId: b.id,
          initialReceiptUrl: b.receiptUrl,
          initialEditing: edit,
          onMutated: _loadAll,
        );

    final calendar = BanquetBookingCalendar(
      bookings: _bookings,
      selectedDate: _selectedCalendarDate,
      onDateSelected: (d) => setState(() => _selectedCalendarDate = d),
      onBookingTap: (b) => openPanel(b),
      onEditBooking: (b) => openPanel(b, edit: true),
      cardBg: cardBg,
      borderColor: borderColor,
      isDark: isDark,
    );

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 1020) {
          return Column(children: [calendar, const SizedBox(height: 16), listSection]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 7, child: listSection),
            const SizedBox(width: 16),
            Expanded(flex: 4, child: calendar),
          ],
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
        onTap: () => showBanquetBookingDetailPanel(
          context: context,
          bookingId: b.id,
          initialReceiptUrl: b.receiptUrl,
          onMutated: _loadAll,
        ),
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
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              Text('Client: ${b.clientName} (${b.clientPhone})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              Text('Type: ${b.eventType}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              Text('Hall: ${b.hallName}${b.buildingName.isNotEmpty ? ' (${b.buildingName})' : ''}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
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
              Text(
                'Total: ₹${b.totalQuotation.toStringAsFixed(0)}  •  Paid: ₹${b.advancePaid.toStringAsFixed(0)}  •  Due: ₹${b.balanceDue.toStringAsFixed(0)} (${b.paymentStatus})',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (b.status != 'Cancelled')
                    OutlinedButton.icon(
                      onPressed: () => showBanquetBookingDetailPanel(context: context, bookingId: b.id, initialReceiptUrl: b.receiptUrl, initialEditing: true, onMutated: _loadAll),
                      icon: const Icon(Icons.edit_outlined, size: 15),
                      label: const Text('Edit', style: TextStyle(fontSize: 12)),
                    ),
                  ElevatedButton.icon(
                    onPressed: () => showBanquetBookingDetailPanel(context: context, bookingId: b.id, initialReceiptUrl: b.receiptUrl, onMutated: _loadAll),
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

  Widget _buildHallsView(Color cardBg, Color borderColor, Color subBg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Halls & Conference Rooms (Click any hall to inspect details)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
          const SizedBox(height: 14),
          if (_halls.isEmpty)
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
                  children: _halls.map((h) {
                    return SizedBox(
                      width: cardW,
                      child: BanquetHallCard(
                        hall: h,
                        cardBg: subBg,
                        borderColor: borderColor,
                        subBg: cardBg,
                        onTap: () => showBanquetHallDetailPanel(
                          context: context,
                          hall: h,
                          propertyId: _propertyId,
                          buildings: _buildings,
                          canEdit: false,
                          onMutated: _loadAll,
                        ),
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

  Widget _buildPackagesView(Color cardBg, Color borderColor, Color subBg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Packages & Rentals (Managed by Admin • Assigned during Event Quotation)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
          const SizedBox(height: 14),
          if (_packages.isEmpty)
            const Center(child: Text('No packages configured yet.'))
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _packages.map((p) => Container(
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
                  )).toList(),
            ),
        ],
      ),
    );
  }
}
