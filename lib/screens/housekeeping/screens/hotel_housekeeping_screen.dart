import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../config/api_client.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../front_desk/services/hotel_floor_room_service.dart';
import '../widgets/housekeeping_kpi_strip.dart';
import '../widgets/housekeeping_operations_tabs.dart';

class HotelHousekeepingScreen extends ConsumerStatefulWidget {
  const HotelHousekeepingScreen({super.key});

  @override
  ConsumerState<HotelHousekeepingScreen> createState() => _HotelHousekeepingScreenState();
}

class _HotelHousekeepingScreenState extends ConsumerState<HotelHousekeepingScreen> {
  int _mainTab = 0;
  String _filter = 'All';
  bool _loading = true;
  String? _error;
  List<_HousekeepingRoom> _rooms = const [];
  final Map<String, String> _assignedStaff = {};

  static const _filters = ['All', 'Dirty', 'Dirty • Reserved', 'Cleaning', 'Reserved', 'Available'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRooms());
  }

  Future<void> _loadRooms() async {
    if (!mounted) return;
    setState(() { _loading = true; _error = null; });
    try {
      final ctx = await ref.read(hotelPropertyContextProvider.notifier).ensureLoaded();
      if (ctx.propertyId.isEmpty) {
        if (mounted) setState(() { _rooms = const []; _loading = false; });
        return;
      }
      List<dynamic> rawList = const [];
      try {
        final res = await ApiClient().dio.get(
          '/api/hotel/housekeeping/rooms',
          queryParameters: {'property_id': ctx.propertyId},
        );
        final data = res.data;
        if (data is List) {
          rawList = data;
        } else if (data is Map && data['rooms'] is List) {
          rawList = data['rooms'] as List;
        }
      } catch (_) {
        rawList = ctx.rooms;
      }

      final parsed = rawList.whereType<Map>().map((m) {
        final map = Map<String, dynamic>.from(m);
        return _HousekeepingRoom(
          id: (map['id'] ?? '').toString(),
          roomNumber: (map['room_number'] ?? '').toString(),
          categoryName: (map['category_name'] ?? map['bed_config'] ?? 'Room').toString(),
          status: (map['status'] ?? 'Available').toString(),
          isReserved: map['is_reserved'] == true,
          nextReservationDate: map['next_reservation_date']?.toString(),
        );
      }).toList()
        ..sort((a, b) {
          int rank(_HousekeepingRoom r) {
            final d = r.status.toLowerCase() == 'dirty';
            if (d && r.isReserved) return 0;
            if (d) return 1;
            if (r.status.toLowerCase() == 'cleaning') return 2;
            return 3;
          }
          final rCmp = rank(a).compareTo(rank(b));
          return rCmp != 0 ? rCmp : a.roomNumber.compareTo(b.roomNumber);
        });

      if (mounted) setState(() { _rooms = parsed; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = e.toString(); });
    }
  }

  Future<void> _updateRoomStatus(_HousekeepingRoom r, String nextStatus, {String? staff}) async {
    try {
      await HotelFloorRoomService.updateRoomStatus(roomId: r.id, status: nextStatus);
      if (staff != null && staff.trim().isNotEmpty) {
        _assignedStaff[r.id] = staff.trim();
      }
      ref.read(hotelPropertyContextProvider.notifier).refresh();
      await _loadRooms();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Room ${r.roomNumber} → $nextStatus (Synced to Front Desk)')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text('Failed: $e')),
      );
    }
  }

  Future<void> _scheduleCleaning(_HousekeepingRoom r) async {
    final ctrl = TextEditingController(text: _assignedStaff[r.id] ?? 'Sunita D.');
    final staff = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Schedule Cleaning — Room ${r.roomNumber}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (r.isReserved)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFFF3E8FF), borderRadius: BorderRadius.circular(8)),
                child: Text(
                  'Priority: Reserved for Check-In${r.nextReservationDate != null ? ' on ${r.nextReservationDate}' : ''}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF7C3AED)),
                ),
              ),
            TextField(
              controller: ctrl,
              decoration: const InputDecoration(labelText: 'Assign Housekeeping Staff', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim().isEmpty ? 'Assigned Staff' : ctrl.text.trim()),
            child: const Text('Schedule & Start Cleaning'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (staff != null) {
      await _updateRoomStatus(r, 'Cleaning', staff: staff);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    final filtered = _rooms.where((r) {
      final st = r.status.toLowerCase();
      return switch (_filter) {
        'Dirty' => st == 'dirty',
        'Dirty • Reserved' => st == 'dirty' && r.isReserved,
        'Cleaning' => st == 'cleaning',
        'Reserved' => st == 'reserved' || r.isReserved,
        'Available' => st == 'available' && !r.isReserved,
        _ => true,
      };
    }).toList();

    final dirtyCount = _rooms.where((r) => r.status.toLowerCase() == 'dirty').length;
    final cleaningCount = _rooms.where((r) => r.status.toLowerCase() == 'cleaning').length;
    final reservedDirtyCount = _rooms.where((r) => r.status.toLowerCase() == 'dirty' && r.isReserved).length;
    final readyCount = _rooms.where((r) => ['available', 'clean', 'inspected', 'reserved'].contains(r.status.toLowerCase())).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          HousekeepingKpiStrip(
            dirtyCount: dirtyCount,
            inProgressCount: cleaningCount,
            inspectionCount: reservedDirtyCount,
            readyCount: readyCount,
            cardBg: cardBg,
            isDark: isDark,
          ),
          const SizedBox(height: 16),
          _buildMainTabs(cardBg, borderColor, isDark),
          const SizedBox(height: 16),
          if (_mainTab == 0)
            _buildScheduleTable(filtered, cardBg, borderColor, isDark)
          else if (_mainTab == 1)
            HousekeepingLinenMinibarTab(cardBg: cardBg, borderColor: borderColor, isDark: isDark)
          else
            HousekeepingLostAndDamageTab(cardBg: cardBg, borderColor: borderColor),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.cleaning_services_rounded, size: 22, color: Color(0xFF1D4ED8)),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Housekeeping & Room Cleaning Schedule', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text('Live room status, Dirty + Reserved priority queue & staff scheduling', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                ],
              ),
            ],
          ),
          OutlinedButton.icon(
            onPressed: _loading ? null : _loadRooms,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  Widget _buildMainTabs(Color cardBg, Color borderColor, bool isDark) {
    const tabs = ['Daily Schedule & Tasks', 'Linen & Minibar', 'Lost & Found & Damage'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Wrap(
        spacing: 4,
        children: List.generate(tabs.length, (i) {
          final sel = _mainTab == i;
          return InkWell(
            onTap: () => setState(() => _mainTab = i),
            borderRadius: BorderRadius.circular(8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: sel ? const Color(0xFF0F172A) : Colors.transparent, borderRadius: BorderRadius.circular(8)),
              child: Text(
                tabs[i],
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: sel ? FontWeight.w600 : FontWeight.w500,
                  color: sel ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF475569)),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildScheduleTable(List<_HousekeepingRoom> items, Color cardBg, Color borderColor, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _filters.map((s) {
              final sel = _filter == s;
              return GestureDetector(
                onTap: () => setState(() => _filter = s),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFF0F172A) : (isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: sel ? const Color(0xFF0F172A) : borderColor),
                  ),
                  child: Text(s, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? Colors.white : null)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          if (_loading)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Padding(padding: const EdgeInsets.all(16), child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626))))
          else if (items.isEmpty)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No rooms match this filter.')))
          else
            LayoutBuilder(
              builder: (context, tableConstraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: tableConstraints.maxWidth),
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                      headingRowHeight: 42,
                      dataRowMinHeight: 58,
                      dataRowMaxHeight: 58,
                      columns: const [
                        DataColumn(label: Text('ROOM', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                        DataColumn(label: Text('UPCOMING CHECK-IN', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                        DataColumn(label: Text('ASSIGNED STAFF', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                        DataColumn(label: Text('STATUS', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                        DataColumn(label: Text('ACTION', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      ],
                      rows: items.map((r) {
                        final st = r.status.toLowerCase();
                        final color = _statusColor(r.status);
                        final staff = _assignedStaff[r.id] ?? 'Unassigned';
                        final readyTarget = r.isReserved ? 'Reserved' : 'Available';
                        return DataRow(cells: [
                          DataCell(Text('Room ${r.roomNumber} (${r.categoryName})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5))),
                          DataCell(
                            r.isReserved
                                ? Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(color: const Color(0xFFF3E8FF), borderRadius: BorderRadius.circular(8)),
                                    child: Text(
                                      'Reserved${r.nextReservationDate != null ? ' (${r.nextReservationDate})' : ''}',
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF7C3AED)),
                                    ),
                                  )
                                : const Text('None', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                          ),
                          DataCell(Text(staff, style: const TextStyle(fontSize: 12.5))),
                          DataCell(Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                                child: Text(r.status, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: color)),
                              ),
                              if (st == 'dirty' && r.isReserved) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: const Color(0xFF7C3AED).withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
                                  child: const Text('Priority', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF7C3AED))),
                                ),
                              ],
                            ],
                          )),
                          DataCell(Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (st == 'dirty')
                                ElevatedButton.icon(
                                  onPressed: () => _scheduleCleaning(r),
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                                  icon: const Icon(Icons.cleaning_services_rounded, size: 14),
                                  label: const Text('Schedule Cleaning', style: TextStyle(fontSize: 11.5)),
                                ),
                              if (st == 'dirty' || st == 'cleaning') ...[
                                if (st == 'dirty') const SizedBox(width: 6),
                                OutlinedButton.icon(
                                  onPressed: () => _updateRoomStatus(r, readyTarget),
                                  icon: const Icon(Icons.check_circle_outline_rounded, size: 14),
                                  label: Text('Mark $readyTarget', style: const TextStyle(fontSize: 11.5)),
                                ),
                              ],
                              if (st != 'dirty' && st != 'cleaning')
                                Text(r.isReserved ? 'Reserved for Check-In' : 'Ready', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF16A34A))),
                            ],
                          )),
                        ]);
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Color _statusColor(String s) => switch (s.toLowerCase()) {
        'dirty' => const Color(0xFFDC2626),
        'cleaning' => const Color(0xFFD97706),
        'reserved' => const Color(0xFF7C3AED),
        'occupied' => const Color(0xFF2563EB),
        'available' || 'clean' => const Color(0xFF16A34A),
        _ => const Color(0xFF64748B),
      };
}

class _HousekeepingRoom {
  final String id;
  final String roomNumber;
  final String categoryName;
  final String status;
  final bool isReserved;
  final String? nextReservationDate;

  const _HousekeepingRoom({
    required this.id,
    required this.roomNumber,
    required this.categoryName,
    required this.status,
    this.isReserved = false,
    this.nextReservationDate,
  });
}
