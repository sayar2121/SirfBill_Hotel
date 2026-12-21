import 'package:material_ui/material_ui.dart';
import '../../admin/models/hotel_building_model.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/pms_reservation_models.dart';
import '../services/pms_reservation_service.dart';
import '../widgets/reservation_detail_panel.dart';
import 'new_reservation_screen.dart';

class HotelRoomCalendarScreen extends StatefulWidget {
  const HotelRoomCalendarScreen({super.key});

  @override
  State<HotelRoomCalendarScreen> createState() => _HotelRoomCalendarScreenState();
}

class _HotelRoomCalendarScreenState extends State<HotelRoomCalendarScreen> {
  bool _loading = true;
  String? _error;
  String _propertyId = '';
  String? _selectedBuildingId;
  DateTime _startDate = DateTime.now();
  List<HotelBuilding> _buildings = const [];
  List<Map<String, dynamic>> _rooms = const [];
  List<PmsReservationSummary> _reservations = const [];

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _loadInitial() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final propId = await HotelBuildingService.resolveDefaultPropertyId();
      final full = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propId);
      _propertyId = full?.propertyId ?? propId;
      final rawB = full?.data['buildings'];
      _buildings = rawB is List
          ? rawB.whereType<Map<String, dynamic>>().map((e) => HotelBuilding.fromJson(e, fallbackPropertyId: _propertyId)).toList()
          : const [];
      await _loadCalendar();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = PmsReservationService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _loadCalendar() async {
    if (_propertyId.isEmpty) {
      setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final end = _startDate.add(const Duration(days: 7));
      final cal = await PmsReservationService.fetchCalendar(
        propertyId: _propertyId,
        startDate: _fmt(_startDate),
        endDate: _fmt(end),
        buildingId: _selectedBuildingId,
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
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final days = List.generate(7, (i) => _startDate.add(Duration(days: i)));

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
              Text('Reservation Calendar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_buildings.isNotEmpty)
                    DropdownButton<String?>(
                      value: _selectedBuildingId,
                      hint: const Text('All Buildings'),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('All Buildings')),
                        ..._buildings.map((b) => DropdownMenuItem<String?>(value: b.id, child: Text(b.name))),
                      ],
                      onChanged: (v) {
                        setState(() => _selectedBuildingId = v);
                        _loadCalendar();
                      },
                    ),
                  OutlinedButton(onPressed: () { setState(() => _startDate = _startDate.subtract(const Duration(days: 7))); _loadCalendar(); }, child: const Text('< Prev 7d')),
                  OutlinedButton(onPressed: () { setState(() => _startDate = DateTime.now()); _loadCalendar(); }, child: const Text('Today')),
                  OutlinedButton(onPressed: () { setState(() => _startDate = _startDate.add(const Duration(days: 7))); _loadCalendar(); }, child: const Text('Next 7d >')),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await showDialog<void>(
                        context: context,
                        builder: (ctx) => Dialog(child: SizedBox(width: 980, height: 700, child: NewReservationScreen(onBack: () => Navigator.pop(ctx)))),
                      );
                      _loadCalendar();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('New Booking'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Center(child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626))))
          else if (_rooms.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
              child: const Center(child: Text('No rooms returned for this property/building.')),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
                child: DataTable(
                  columns: [
                    const DataColumn(label: Text('Room', style: TextStyle(fontWeight: FontWeight.w800))),
                    ...days.map((d) => DataColumn(label: Text('${d.month}/${d.day}', style: const TextStyle(fontWeight: FontWeight.w700)))),
                  ],
                  rows: _rooms.map((rm) {
                    final roomId = rm['id']?.toString() ?? '';
                    final roomNo = rm['room_number']?.toString() ?? 'Room';
                    return DataRow(
                      cells: [
                        DataCell(Text('Room $roomNo', style: TextStyle(fontWeight: FontWeight.w700, color: textPrimary))),
                        ...days.map((d) {
                          final ds = _fmt(d);
                          final match = _reservations.where((res) {
                            final rMatch = res.roomId == roomId || res.roomNumber == roomNo;
                            return rMatch && res.checkInDate.compareTo(ds) <= 0 && res.checkOutDate.compareTo(ds) > 0;
                          }).firstOrNull;
                          if (match == null) {
                            return const DataCell(Text('—', style: TextStyle(color: Color(0xFF94A3B8))));
                          }
                          final color = reservationStatusColor(match.status);
                          return DataCell(
                            InkWell(
                              onTap: () => showReservationDetailPanel(context: context, reservationId: match.id, onMutated: _loadCalendar),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(8), border: Border.all(color: color)),
                                child: Text(match.guestName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
        ],
      ),
      ),
    );
  }
}
