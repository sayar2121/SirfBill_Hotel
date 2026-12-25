import 'package:material_ui/material_ui.dart';
import '../../../widgets/app_skeletons.dart';
import '../../front_desk/models/hotel_floor_model.dart';
import '../../front_desk/services/hotel_floor_service.dart';
import '../../front_desk/widgets/add_room_to_floor_dialog.dart';
import '../models/hotel_building_model.dart';
import '../services/hotel_building_service.dart';
import '../widgets/room_management_card.dart';

class HotelRoomManagementScreen extends StatefulWidget {
  const HotelRoomManagementScreen({super.key});

  @override
  State<HotelRoomManagementScreen> createState() => _HotelRoomManagementScreenState();
}

class _HotelRoomManagementScreenState extends State<HotelRoomManagementScreen> {
  bool _isLoading = true;
  String? _error;
  String _propertyName = '';
  final List<HotelBuilding> _buildings = [];
  HotelBuilding? _selectedBuilding;
  final List<HotelFloorItem> _floors = [];
  String? _selectedFloorId;
  String _searchQuery = '';
  String _statusFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final fetched = await HotelBuildingService.fetchPropertyFullDetailsWithFallback('');
      if (fetched == null) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        return;
      }
      final propMap = fetched.data['property'] is Map<String, dynamic>
          ? fetched.data['property'] as Map<String, dynamic>
          : const <String, dynamic>{};
      final rawBuildings = fetched.data['buildings'];
      final buildings = rawBuildings is List
          ? rawBuildings
              .whereType<Map<String, dynamic>>()
              .map((e) => HotelBuilding.fromJson(e, fallbackPropertyId: fetched.propertyId))
              .toList()
          : <HotelBuilding>[];

      _propertyName = propMap['name']?.toString() ?? '';
      _buildings
        ..clear()
        ..addAll(buildings);
      if (_buildings.isNotEmpty) {
        _selectedBuilding = _buildings.firstWhere((b) => b.isMain, orElse: () => _buildings.first);
        await _loadFloors();
      }
      if (!mounted) return;
      setState(() => _isLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = HotelBuildingService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _loadFloors() async {
    final b = _selectedBuilding;
    if (b == null) return;
    try {
      final res = await HotelFloorService.fetchFloorsWithRooms(buildingId: b.id);
      if (!mounted) return;
      setState(() {
        _floors
          ..clear()
          ..addAll(res.floors);
        if (_selectedFloorId != null && !_floors.any((f) => f.id == _selectedFloorId)) {
          _selectedFloorId = null;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = HotelFloorService.extractErrorMessage(e));
    }
  }

  Future<void> _openAddRoomDialog() async {
    if (_floors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please create a floor first before adding a room.')),
      );
      return;
    }
    final targetFloor = _selectedFloorId != null
        ? _floors.firstWhere((f) => f.id == _selectedFloorId, orElse: () => _floors.first)
        : _floors.first;

    final added = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddRoomToFloorDialog(
        floor: targetFloor,
        buildingLabel: '${_selectedBuilding!.name} (${_selectedBuilding!.code})',
        onRoomCreated: () {
          _loadFloors();
        },
      ),
    );
    if (added == true) {
      await _loadFloors();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final allRooms = <({HotelFloorItem floor, FloorRoomSummary room})>[];
    for (final f in _floors) {
      if (_selectedFloorId != null && f.id != _selectedFloorId) continue;
      for (final r in f.rooms) {
        allRooms.add((floor: f, room: r));
      }
    }

    final filtered = allRooms.where((entry) {
      final q = _searchQuery.trim().toLowerCase();
      if (q.isNotEmpty) {
        final matchNum = entry.room.roomNumber.toLowerCase().contains(q);
        final matchType = entry.room.categoryId.toLowerCase().contains(q);
        final matchFloor = entry.floor.name.toLowerCase().contains(q);
        if (!matchNum && !matchType && !matchFloor) return false;
      }
      if (_statusFilter != 'All') {
        if (entry.room.status.toLowerCase() != _statusFilter.toLowerCase()) return false;
      }
      return true;
    }).toList();

    final availableCount = allRooms.where((e) => e.room.status.toLowerCase() == 'available').length;
    final occupiedCount = allRooms.where((e) => e.room.status.toLowerCase() == 'occupied').length;
    final maintCount = allRooms.where((e) {
      final s = e.room.status.toLowerCase();
      return s == 'maintenance' || s == 'out_of_order' || s == 'out_of_service';
    }).length;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A8A).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.meeting_room_rounded, color: Color(0xFF1E3A8A)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Room Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
                    Text(
                      '$_propertyName • Add and manage rooms by building & floor',
                      style: TextStyle(fontSize: 12, color: textSecondary),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _loadInitial,
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text('Refresh'),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _openAddRoomDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Room'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_buildings.isNotEmpty)
            Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DropdownButton<HotelBuilding>(
                  value: _selectedBuilding,
                  items: _buildings
                      .map((b) => DropdownMenuItem(value: b, child: Text('${b.name} (${b.code})')))
                      .toList(),
                  onChanged: (b) async {
                    if (b == null) return;
                    setState(() {
                      _selectedBuilding = b;
                      _selectedFloorId = null;
                    });
                    await _loadFloors();
                  },
                ),
                DropdownButton<String?>(
                  value: _selectedFloorId,
                  hint: const Text('All Floors'),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('All Floors')),
                    ..._floors.map((f) => DropdownMenuItem<String?>(value: f.id, child: Text(f.name))),
                  ],
                  onChanged: (val) => setState(() => _selectedFloorId = val),
                ),
              ],
            ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _kpi('Total Rooms', '${allRooms.length}', const Color(0xFF1E3A8A), cardBg, borderColor, textPrimary, textSecondary),
              _kpi('Available', '$availableCount', const Color(0xFF16A34A), cardBg, borderColor, textPrimary, textSecondary),
              _kpi('Occupied', '$occupiedCount', const Color(0xFF2563EB), cardBg, borderColor, textPrimary, textSecondary),
              _kpi('Maintenance', '$maintCount', const Color(0xFFDC2626), cardBg, borderColor, textPrimary, textSecondary),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search room number, category, floor...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    filled: true,
                    fillColor: cardBg,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Wrap(
                spacing: 6,
                children: ['All', 'Available', 'Occupied', 'Dirty', 'Maintenance'].map((s) {
                  final sel = _statusFilter == s;
                  return ChoiceChip(
                    label: Text(s),
                    selected: sel,
                    onSelected: (_) => setState(() => _statusFilter = s),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w600)),
            ),
          Expanded(
            child: _isLoading
                ? const SingleChildScrollView(child: AppCardGridSkeleton(count: 6, cardHeight: 220, hasImage: true))
                : filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No rooms found. Click "Add Room" to create one.',
                          style: TextStyle(color: textSecondary, fontSize: 13.5),
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 1000
                              ? 4
                              : (constraints.maxWidth >= 700 ? 3 : (constraints.maxWidth >= 460 ? 2 : 1));
                          final w = (constraints.maxWidth - 14 * (cols - 1)) / cols;
                          return SingleChildScrollView(
                            child: Wrap(
                              spacing: 14,
                              runSpacing: 14,
                              children: filtered.map((e) {
                                return SizedBox(
                                  width: w,
                                  child: RoomManagementCard(
                                    room: e.room,
                                    floorLabel: '${e.floor.name} (Floor #${e.floor.floorNumber})',
                                    cardBg: cardBg,
                                    borderColor: borderColor,
                                    textPrimary: textPrimary,
                                    textSecondary: textSecondary,
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _kpi(String label, String value, Color color, Color cardBg, Color borderColor, Color textPrimary, Color textSecondary) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11.5, color: textSecondary)),
        ],
      ),
    );
  }
}
