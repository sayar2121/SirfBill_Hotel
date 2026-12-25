import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/hotel_room_model.dart';
import '../models/pms_reservation_models.dart';
import '../services/front_desk_booking_service.dart';
import '../services/pms_reservation_service.dart';
import '../widgets/partner_master_dialog.dart';
import '../widgets/reservation_detail_panel.dart';
import 'new_reservation_screen.dart';

class HotelReservationScreen extends ConsumerStatefulWidget {
  const HotelReservationScreen({super.key});

  @override
  ConsumerState<HotelReservationScreen> createState() => _HotelReservationScreenState();
}

class _HotelReservationScreenState extends ConsumerState<HotelReservationScreen> {
  final List<PmsReservationSummary> _reservations = [];
  Map<String, String> _guestNamesById = const {};
  bool _loading = true;
  String? _error;
  String _propertyId = '';
  int _total = 0;
  int _offset = 0;
  static const int _limit = 25;

  String? _sourceFilter;
  String? _statusFilter;
  String _search = '';
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final propId = await HotelBuildingService.resolveDefaultPropertyId();
      final fetched = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propId);
      _propertyId = fetched?.propertyId ?? propId;
      await _loadPage();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = PmsReservationService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _loadPage() async {
    if (_propertyId.isEmpty) {
      setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await PmsReservationService.fetchReservations(
        propertyId: _propertyId,
        q: _search,
        source: _sourceFilter,
        status: _statusFilter,
        limit: _limit,
        offset: _offset,
      );
      final nameMap = Map<String, String>.from(_guestNamesById);
      if (nameMap.isEmpty) {
        try {
          final guests = await FrontDeskBookingService.searchGuests(propertyId: _propertyId, query: '');
          for (final g in guests) {
            if (g.id.isNotEmpty && g.fullName.isNotEmpty) {
              nameMap[g.id] = g.fullName;
            }
          }
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _total = res.total;
        _guestNamesById = nameMap;
        _reservations
          ..clear()
          ..addAll(res.reservations);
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

  String _displayGuestName(PmsReservationSummary r) {
    return (r.guestName == 'Guest' || r.guestName.isEmpty)
        ? (_guestNamesById[r.guestId] ?? r.guestName)
        : r.guestName;
  }

  List<PmsReservationSummary> get _filtered {
    final q = _search.trim().toLowerCase();
    if (q.isEmpty) return _reservations;
    return _reservations.where((r) {
      return _displayGuestName(r).toLowerCase().contains(q) ||
          r.bookingCode.toLowerCase().contains(q) ||
          (r.roomNumber ?? '').toLowerCase().contains(q) ||
          r.source.toLowerCase().contains(q) ||
          r.status.toLowerCase().contains(q) ||
          r.checkInDate.toLowerCase().contains(q) ||
          r.checkOutDate.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final items = _filtered;

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_month_rounded, color: Color(0xFF1E3A8A), size: 24),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Reservations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
                        Text('$_total total booking(s) • Click any booking for details & actions', style: TextStyle(fontSize: 12, color: textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _propertyId.isEmpty
                        ? null
                        : () => showDialog(context: context, builder: (_) => PartnerMasterDialog(propertyId: _propertyId)),
                    icon: const Icon(Icons.handshake_outlined, size: 16),
                    label: const Text('Partners & Groups'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _loading ? null : _loadPage,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Refresh'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await showDialog<void>(
                        context: context,
                        builder: (ctx) => Dialog(
                          child: SizedBox(
                            width: 980,
                            height: 700,
                            child: NewReservationScreen(onBack: () => Navigator.pop(ctx)),
                          ),
                        ),
                      );
                      _loadPage();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text('New Booking'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: TextField(
              onChanged: (v) {
                setState(() {
                  _search = v;
                  _offset = 0;
                });
                _searchDebounce?.cancel();
                _searchDebounce = Timer(const Duration(milliseconds: 300), _loadPage);
              },
              decoration: InputDecoration(
                hintText: 'Search guest name, code, room, method...',
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                filled: true,
                fillColor: cardBg,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: border)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              DropdownButton<String?>(
                value: _sourceFilter,
                hint: const Text('All Sources'),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('All Sources')),
                  ...pmsBookingSources.map((s) => DropdownMenuItem<String?>(value: s, child: Text(s))),
                ],
                onChanged: (v) {
                  setState(() {
                    _sourceFilter = v;
                    _offset = 0;
                  });
                  _loadPage();
                },
              ),
              DropdownButton<String?>(
                value: _statusFilter,
                hint: const Text('All Statuses'),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('All Statuses')),
                  ...pmsReservationStatuses.map((s) => DropdownMenuItem<String?>(value: s, child: Text(s))),
                ],
                onChanged: (v) {
                  setState(() {
                    _statusFilter = v;
                    _offset = 0;
                  });
                  _loadPage();
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading)
            const AppCardGridSkeleton(count: 6, cardHeight: 200, hasImage: false)
          else if (_error != null)
            Center(child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626))))
          else if (items.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
              child: const Center(child: Text('No reservations match the current filters.')),
            )
          else
            LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                final cols = w >= 1100 ? 3 : (w >= 650 ? 2 : 1);
                final cardW = (w - 12 * (cols - 1)) / cols;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: items.map((r) {
                    final accent = reservationStatusColor(r.status);
                    final displayGuestName = _displayGuestName(r);
                    return SizedBox(
                      width: cardW,
                      child: InkWell(
                        onTap: () => showReservationDetailPanel(context: context, reservationId: r.id, onMutated: _loadPage),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: accent.withValues(alpha: 0.4)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: Text(displayGuestName, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: textPrimary))),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(color: accent.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
                                    child: Text(r.status, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: accent)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text('Booking Method: ${r.source}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textSecondary)),
                              const SizedBox(height: 4),
                              Text('${r.checkInDate} → ${r.checkOutDate} (${r.nights}N)', style: TextStyle(fontSize: 11.5, color: textSecondary)),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Builder(builder: (_) {
                                    if (r.roomNumber == null || r.roomNumber!.trim().isEmpty) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(6)),
                                        child: const Text('Room Not Assigned', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFB45309))),
                                      );
                                    }
                                    final propRooms = ref.watch(hotelPropertyContextProvider).rooms;
                                    final rm = propRooms.where((m) => (r.roomId != null && m['id']?.toString() == r.roomId) || m['room_number']?.toString() == r.roomNumber).firstOrNull;
                                    final rmSt = (rm?['status'] ?? '').toString();
                                    final isRes = rm?['is_reserved'] == true;
                                    final label = rmSt.isEmpty
                                        ? 'Room ${r.roomNumber}'
                                        : (rmSt.toLowerCase() == 'dirty' && isRes
                                            ? 'Room ${r.roomNumber} • Dirty & Reserved'
                                            : 'Room ${r.roomNumber} • $rmSt');
                                    final rmColor = rmSt.isNotEmpty ? roomStatusColor(rmSt) : textSecondary;
                                    return Flexible(
                                      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: rmColor)),
                                    );
                                  }),
                                  Text('₹${r.totalAmount.toStringAsFixed(0)}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: accent)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          if (_total > _limit) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: _offset > 0 ? () { setState(() => _offset = (_offset - _limit).clamp(0, _total)); _loadPage(); } : null,
                  child: const Text('Previous'),
                ),
                const SizedBox(width: 10),
                Text('${_offset + 1}–${(_offset + items.length).clamp(0, _total)} of $_total'),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: _offset + _limit < _total ? () { setState(() => _offset += _limit); _loadPage(); } : null,
                  child: const Text('Next'),
                ),
              ],
            ),
          ],
        ],
      ),
      ),
    );
  }
}
