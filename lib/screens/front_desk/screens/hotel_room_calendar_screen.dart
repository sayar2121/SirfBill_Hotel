import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../widgets/app_skeletons.dart';
import '../../../widgets/module_screen_header.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/pms_reservation_models.dart';
import '../services/pms_reservation_service.dart';
import '../widgets/monthly_reservation_calendar.dart';
import '../widgets/reservation_detail_panel.dart';
import 'new_reservation_screen.dart';

class HotelRoomCalendarScreen extends StatefulWidget {
  const HotelRoomCalendarScreen({super.key});

  @override
  State<HotelRoomCalendarScreen> createState() => _HotelRoomCalendarScreenState();
}

class _HotelRoomCalendarScreenState extends State<HotelRoomCalendarScreen> {
  String _viewMode = 'Month';
  String _roomFilter = 'All Room Types';
  DateTime _baseDate = DateTime.now();
  bool _loading = true;
  String? _error;
  String _propertyId = '';
  String _selectedBuildingId = '';
  List<Map<String, dynamic>> _buildings = const [];
  List<Map<String, dynamic>> _rooms = const [];
  List<PmsReservationSummary> _reservations = const [];

  @override
  void initState() {
    super.initState();
    _loadCalendar();
  }

  int get _dayCount => _viewMode == 'Day' ? 1 : (_viewMode == 'Month' ? 30 : 7);

  String _fmtApi(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _loadCalendar() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_propertyId.isEmpty) {
        final propId = await HotelBuildingService.resolveDefaultPropertyId();
        final full = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propId);
        _propertyId = full?.propertyId ?? propId;
        final rawBlds = full?.data['buildings'];
        if (rawBlds is List) {
          _buildings = rawBlds
              .whereType<Map>()
              .map((b) => Map<String, dynamic>.from(b))
              .where((b) => (b['id']?.toString() ?? '').isNotEmpty)
              .toList();
          if (_selectedBuildingId.isEmpty && _buildings.isNotEmpty) {
            final prefs = await SharedPreferences.getInstance();
            final assigned = prefs.getString('assigned_outlet_id')?.trim() ?? '';
            final match = _buildings.any((b) => b['id']?.toString() == assigned);
            _selectedBuildingId = match ? assigned : _buildings.first['id'].toString();
          }
        }
      }
      if (_propertyId.isEmpty) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final DateTime start;
      final DateTime end;
      if (_viewMode == 'Month') {
        final first = DateTime(_baseDate.year, _baseDate.month, 1);
        final last = DateTime(_baseDate.year, _baseDate.month + 1, 0);
        start = first.subtract(Duration(days: first.weekday % 7));
        end = last.add(Duration(days: 7 - (last.weekday % 7)));
      } else {
        start = DateTime(_baseDate.year, _baseDate.month, _baseDate.day);
        end = start.add(Duration(days: _dayCount));
      }
      final cal = await PmsReservationService.fetchCalendar(
        propertyId: _propertyId,
        startDate: _fmtApi(start),
        endDate: _fmtApi(end),
        buildingId: _selectedBuildingId.isEmpty ? null : _selectedBuildingId,
      );
      if (!mounted) return;
      setState(() {
        _rooms = cal.rooms;
        _reservations = cal.reservations;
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
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    final types = <String>{
      'All Room Types',
      ..._rooms.map((r) => (r['category_name'] ?? 'Standard').toString()),
    }.toList();
    final filteredRooms = _rooms
        .where((r) => _roomFilter == 'All Room Types' || (r['category_name'] ?? 'Standard').toString() == _roomFilter)
        .toList();

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleScreenHeader(
              icon: Icons.date_range_rounded,
              title: 'Room Calendar',
              subtitle: 'Visual room occupancy, check-ins, check-outs & availability timeline',
              actions: [
                OutlinedButton.icon(
                  onPressed: _loading ? null : _loadCalendar,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Refresh'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildTopKpis(cardBg, borderColor, isDark),
            const SizedBox(height: 16),
            _buildControlsBar(types, cardBg, borderColor, isDark),
            const SizedBox(height: 16),
            if (_loading)
              const AppTableSkeleton(rows: 7, columns: 7)
            else if (_error != null)
              Center(child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626))))
            else if (_viewMode == 'Month')
              MonthlyReservationCalendar(
                monthDate: _baseDate,
                reservations: _roomFilter == 'All Room Types'
                    ? _reservations
                    : _reservations.where((res) {
                        final ids = filteredRooms.map((r) => r['id']?.toString() ?? '').toSet();
                        final nums = filteredRooms.map((r) => r['room_number']?.toString() ?? '').toSet();
                        return ids.contains(res.roomId) || nums.contains(res.roomNumber);
                      }).toList(),
                cardBg: cardBg,
                borderColor: borderColor,
                isDark: isDark,
                onMutated: _loadCalendar,
              )
            else
              _buildTimelineGrid(filteredRooms, cardBg, borderColor, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildTopKpis(Color cardBg, Color borderColor, bool isDark) {
    int countStatus(List<String> keys) => _rooms
        .where((r) => keys.contains((r['status'] ?? '').toString().toLowerCase()))
        .length;
    final kpis = [
      ('Total Rooms', '${_rooms.length}', Icons.hotel_rounded, const Color(0xFF2563EB)),
      ('Available', '${countStatus(['available', 'clean', 'inspected'])}', Icons.check_circle_rounded, const Color(0xFF16A34A)),
      ('Occupied', '${countStatus(['occupied'])}', Icons.bed_rounded, const Color(0xFFDC2626)),
      ('Reserved', '${countStatus(['reserved'])}', Icons.calendar_today_rounded, const Color(0xFF7C3AED)),
      ('Maintenance', '${countStatus(['maintenance', 'dirty'])}', Icons.build_rounded, const Color(0xFFD97706)),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 250,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.calendar_month_rounded, size: 22, color: Color(0xFF1D4ED8)),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Room Calendar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    Text('View and manage room bookings', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  ],
                ),
              ),
            ],
          ),
        ),
        ...kpis.map((k) {
          return Container(
            width: 165,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: k.$4.withValues(alpha: isDark ? 0.3 : 0.18)),
              gradient: isDark ? null : LinearGradient(colors: [Colors.white, k.$4.withValues(alpha: 0.07)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Row(
              children: [
                CircleAvatar(radius: 18, backgroundColor: k.$4.withValues(alpha: 0.12), child: Icon(k.$3, color: k.$4, size: 18)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(k.$2, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                      Text(k.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildControlsBar(List<String> types, Color cardBg, Color borderColor, bool isDark) {
    final segmentBg = isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF1F5F9);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: segmentBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: borderColor)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () {
                        setState(() {
                          _baseDate = _viewMode == 'Month'
                              ? DateTime(_baseDate.year, _baseDate.month - 1, 1)
                              : _baseDate.subtract(Duration(days: _dayCount));
                        });
                        _loadCalendar();
                      },
                      child: const Padding(padding: EdgeInsets.all(4), child: Icon(Icons.chevron_left_rounded, size: 18)),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.calendar_today_outlined, size: 14, color: Color(0xFF1D4ED8)),
                    const SizedBox(width: 6),
                    Text(
                      _viewMode == 'Month'
                          ? DateFormat('MMMM yyyy').format(_baseDate)
                          : DateFormat('MMM d, yyyy').format(_baseDate),
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _baseDate = _viewMode == 'Month'
                              ? DateTime(_baseDate.year, _baseDate.month + 1, 1)
                              : _baseDate.add(Duration(days: _dayCount));
                        });
                        _loadCalendar();
                      },
                      child: const Padding(padding: EdgeInsets.all(4), child: Icon(Icons.chevron_right_rounded, size: 18)),
                    ),
                  ],
                ),
              ),
              Container(
                height: 38,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(color: segmentBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: borderColor)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: ['Day', 'Week', 'Month'].map((m) {
                    final active = _viewMode == m;
                    return InkWell(
                      onTap: () { setState(() => _viewMode = m); _loadCalendar(); },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: active ? const Color(0xFF1D4ED8) : Colors.transparent, borderRadius: BorderRadius.circular(8)),
                        child: Text(m, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: active ? Colors.white : const Color(0xFF64748B))),
                      ),
                    );
                  }).toList(),
                ),
              ),
              if (_buildings.isNotEmpty)
                DropdownButton<String>(
                  value: _buildings.any((b) => b['id']?.toString() == _selectedBuildingId)
                      ? _selectedBuildingId
                      : _buildings.first['id']?.toString(),
                  items: _buildings.map((b) {
                    final id = b['id']?.toString() ?? '';
                    final name = b['name']?.toString() ?? 'Building';
                    return DropdownMenuItem(value: id, child: Text(name, style: const TextStyle(fontSize: 12.5)));
                  }).toList(),
                  onChanged: (v) {
                    if (v != null && v != _selectedBuildingId) {
                      setState(() => _selectedBuildingId = v);
                      _loadCalendar();
                    }
                  },
                ),
              DropdownButton<String>(
                value: types.contains(_roomFilter) ? _roomFilter : 'All Room Types',
                items: types.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 12.5)))).toList(),
                onChanged: (v) { if (v != null) setState(() => _roomFilter = v); },
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await showDialog<void>(
                context: context,
                builder: (ctx) => Dialog(child: SizedBox(width: 1050, height: 720, child: NewReservationScreen(onBack: () => Navigator.pop(ctx)))),
              );
              _loadCalendar();
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D4ED8), foregroundColor: Colors.white),
            icon: const Icon(Icons.add_rounded, size: 17),
            label: const Text('New Booking'),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineGrid(List<Map<String, dynamic>> rooms, Color cardBg, Color borderColor, bool isDark) {
    if (rooms.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
        child: const Center(child: Text('No rooms found for this filter.')),
      );
    }

    final start = DateTime(_baseDate.year, _baseDate.month, _baseDate.day);
    final days = List.generate(_dayCount, (i) => start.add(Duration(days: i)));
    const double roomColW = 140;
    const double dayColW = 120;

    return Container(
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: roomColW + dayColW * days.length,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: borderColor))),
                child: Row(
                  children: [
                    const SizedBox(width: roomColW, child: Padding(padding: EdgeInsets.only(left: 14), child: Text('Room', style: TextStyle(fontWeight: FontWeight.w800)))),
                    ...days.map((d) => SizedBox(width: dayColW, child: Center(child: Text(DateFormat('EEE, MMM d').format(d), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))))),
                  ],
                ),
              ),
              ...rooms.map((rm) {
                final roomId = rm['id']?.toString() ?? '';
                final roomNo = rm['room_number']?.toString() ?? 'Room';
                final cat = rm['category_name']?.toString() ?? '';
                return Container(
                  height: 52,
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: borderColor))),
                  child: Row(
                    children: [
                      SizedBox(
                        width: roomColW,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Room $roomNo', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                              if (cat.isNotEmpty) Text(cat, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
                            ],
                          ),
                        ),
                      ),
                      ...days.map((d) {
                        final ds = _fmtApi(d);
                        final match = _reservations.where((res) {
                          final rMatch = res.roomId == roomId || res.roomNumber == roomNo;
                          return rMatch && res.checkInDate.compareTo(ds) <= 0 && res.checkOutDate.compareTo(ds) > 0;
                        }).firstOrNull;
                        return Container(
                          width: dayColW,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(border: Border(left: BorderSide(color: borderColor))),
                          child: match == null
                              ? const SizedBox.shrink()
                              : InkWell(
                                  onTap: () => showReservationDetailPanel(context: context, reservationId: match.id, onMutated: _loadCalendar),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    alignment: Alignment.centerLeft,
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    decoration: BoxDecoration(
                                      color: reservationStatusColor(match.status).withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: reservationStatusColor(match.status)),
                                    ),
                                    child: Text(match.guestName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: reservationStatusColor(match.status))),
                                  ),
                                ),
                        );
                      }),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
