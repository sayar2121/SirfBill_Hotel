import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../widgets/app_skeletons.dart';
import '../../admin/models/hotel_building_model.dart';
import '../models/hotel_floor_model.dart';
import '../models/hotel_room_model.dart';
import '../services/hotel_floor_room_service.dart';
import '../services/hotel_rooms_service.dart';
import '../services/pms_reservation_service.dart';
import '../widgets/add_room_to_floor_dialog.dart';
import '../widgets/color_coded_room_card.dart';
import '../widgets/room_detail_drawer.dart';
import '../widgets/room_occupancy_badge.dart';

class HotelRoomsScreen extends StatefulWidget {
  const HotelRoomsScreen({super.key});

  @override
  State<HotelRoomsScreen> createState() => _HotelRoomsScreenState();
}

class _HotelRoomsScreenState extends State<HotelRoomsScreen> {
  final List<HotelBuilding> _buildings = [];
  final List<HotelFloorItem> _floors = [];
  final List<RoomCategoryOption> _categories = [];
  final List<HotelRoomItem> _rooms = [];
  final Map<String, RoomOccupancyInfo> _occupancyByRoomId = {};

  bool _isLoading = true;
  String? _errorMessage;
  String _propertyName = '';

  String _selectedBuildingId = 'ALL';
  bool _isBuildingRestricted = false;
  bool _canAddRoom = true;
  String _selectedFloorId = 'ALL';
  String _selectedStatus = 'All';
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadWorkspace();
  }

  Future<void> _loadWorkspace() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final assignedBld = (prefs.getString('assigned_building_id') ?? prefs.getString('assigned_outlet_id') ?? '').trim();
      final role = (prefs.getString('user_role') ?? '').trim().toLowerCase();
      final selectedModule = (prefs.getString('selected_hotel_role') ?? '').trim().toLowerCase();
      final isHk = selectedModule == 'housekeeping' || role.contains('housekeeping');
      final restricted = assignedBld.isNotEmpty && !{'admin', 'owner', 'hotel_admin', 'super_admin', 'manager'}.contains(role);
      final data = await HotelRoomsService.loadWorkspace();
      final occMap = <String, RoomOccupancyInfo>{};
      if (data.propertyId.isNotEmpty) {
        try {
          final now = DateUtils.dateOnly(DateTime.now());
          String fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
          final cal = await PmsReservationService.fetchCalendar(
            propertyId: data.propertyId,
            startDate: fmt(now),
            endDate: fmt(now.add(const Duration(days: 30))),
          );
          for (final rm in data.rooms) {
            final savedActor = await loadRoomStatusActor(rm.id);
            final activeRes = cal.reservations.where((res) {
              final match = res.roomId == rm.id || res.roomNumber == rm.roomNumber;
              return match && ['checkedin', 'checked_in', 'confirmed', 'tentative'].contains(res.status.toLowerCase());
            }).firstOrNull;
            final lowerSt = rm.status.toLowerCase();
            final isHkState = const {'dirty', 'assigned', 'cleaning', 'inspection', 'clean', 'inspected', 'available'}.contains(lowerSt);
            if (activeRes != null || savedActor != null || isHkState) {
              occMap[rm.id] = RoomOccupancyInfo(
                reservationId: activeRes?.id,
                guestName: activeRes?.guestName,
                bookingCode: activeRes?.bookingCode,
                checkInDate: activeRes?.checkInDate,
                checkOutDate: activeRes?.checkOutDate,
                reservationStatus: activeRes?.status,
                updatedByLabel: savedActor ?? (activeRes != null ? 'Front Desk Officer' : 'Housekeeping Officer'),
              );
            }
          }
        } catch (_) {}
      }
      if (!mounted) return;
      final visibleBlds = restricted ? data.buildings.where((b) => b.id == assignedBld).toList() : data.buildings;
      setState(() {
        _propertyName = data.propertyName;
        _canAddRoom = !isHk;
        _isBuildingRestricted = restricted && visibleBlds.isNotEmpty;
        if (_isBuildingRestricted) _selectedBuildingId = assignedBld;
        _buildings..clear()..addAll(visibleBlds.isNotEmpty ? visibleBlds : data.buildings);
        _floors..clear()..addAll(data.floors);
        _categories..clear()..addAll(data.categories);
        _rooms..clear()..addAll(data.rooms);
        _occupancyByRoomId..clear()..addAll(occMap);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = HotelRoomsService.extractErrorMessage(e);
      });
    }
  }

  List<HotelFloorItem> get _availableFloors {
    if (_selectedBuildingId == 'ALL') return _floors;
    return _floors.where((f) => f.buildingId == _selectedBuildingId).toList();
  }

  List<HotelRoomItem> get _filteredRooms {
    final q = _search.trim().toLowerCase();
    return _rooms.where((r) {
      if (_selectedBuildingId != 'ALL' && r.buildingId != _selectedBuildingId) return false;
      if (_selectedFloorId != 'ALL' && r.floorId != _selectedFloorId) return false;
      if (_selectedStatus != 'All') {
        final target = _selectedStatus.toLowerCase();
        final occ = _occupancyByRoomId[r.id];
        final resSt = occ?.reservationStatus?.toLowerCase() ?? '';
        final isUpcomingReserved = r.isReserved || resSt == 'confirmed' || resSt == 'tentative';
        final matchesReserved = target == 'reserved' && (r.status.toLowerCase() == 'reserved' || isUpcomingReserved);
        if (!matchesReserved && r.status.toLowerCase() != target) return false;
      }
      if (q.isEmpty) return true;
      return r.roomNumber.toLowerCase().contains(q) ||
          r.categoryName.toLowerCase().contains(q) ||
          r.buildingName.toLowerCase().contains(q) ||
          r.floorName.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _openAddRoom() async {
    if (!_canAddRoom) return;
    final floors = _availableFloors;
    if (floors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create a building and floor first before adding rooms.')),
      );
      return;
    }

    HotelFloorItem? picked = floors.first;
    if (_selectedFloorId != 'ALL') {
      picked = floors.where((f) => f.id == _selectedFloorId).firstOrNull ?? floors.first;
    } else if (floors.length > 1) {
      picked = await showDialog<HotelFloorItem>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: const Text('Select Floor for New Room'),
          children: floors.map((f) {
            final label = f.name.trim().isNotEmpty ? f.name : 'Floor ${f.floorNumber}';
            final bName = f.buildingName.isNotEmpty
                ? f.buildingName
                : (_buildings.where((b) => b.id == f.buildingId).firstOrNull?.name ?? 'Building');
            return SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, f),
              child: Text('$bName — $label (${f.roomsCount} rooms)'),
            );
          }).toList(),
        ),
      );
    }

    if (picked == null || !mounted) return;
    final bName = picked.buildingName.isNotEmpty
        ? picked.buildingName
        : (_buildings.where((b) => b.id == picked!.buildingId).firstOrNull?.name ?? 'Building');

    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddRoomToFloorDialog(
        floor: picked!,
        buildingLabel: bName,
        onRoomCreated: _loadWorkspace,
      ),
    );
  }

  void _openRoomDrawer(HotelRoomItem room) {
    final transferCandidates = _rooms
        .where((r) => ['available', 'clean', 'inspected'].contains(r.status.toLowerCase()))
        .toList();
    showRoomDetailDrawer(
      context: context,
      room: room,
      occupancyInfo: _occupancyByRoomId[room.id],
      categories: _categories,
      transferCandidates: transferCandidates,
      onUpdated: (updated) {
        setState(() {
          final idx = _rooms.indexWhere((r) => r.id == updated.id);
          if (idx >= 0) _rooms[idx] = updated;
        });
        _loadWorkspace();
      },
      onDeleted: (roomId) {
        setState(() => _rooms.removeWhere((r) => r.id == roomId));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room deleted.')));
      },
      onTransferred: _loadWorkspace,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final filtered = _filteredRooms;
    final availableCount = _rooms.where((r) => ['available', 'clean', 'inspected'].contains(r.status.toLowerCase())).length;
    final occupiedCount = _rooms.where((r) => r.status.toLowerCase() == 'occupied').length;
    final attentionCount = _rooms.where((r) => ['dirty', 'maintenance'].contains(r.status.toLowerCase())).length;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 14 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(isDark, borderColor, textPrimary, textSecondary),
          const SizedBox(height: 16),
          _buildKpiStrip(availableCount, occupiedCount, attentionCount, cardBg, borderColor, textPrimary, textSecondary, isDark),
          const SizedBox(height: 16),
          _buildFilters(cardBg, borderColor, textPrimary, textSecondary),
          const SizedBox(height: 16),
          if (_isLoading)
            const AppCardGridSkeleton(count: 6, cardHeight: 220, hasImage: true)
          else if (_errorMessage != null && _rooms.isEmpty)
            _statusBox(Icons.cloud_off_rounded, const Color(0xFFDC2626), 'Could not load rooms', _errorMessage!, cardBg, borderColor, textPrimary, textSecondary, showRetry: true)
          else if (filtered.isEmpty)
            _statusBox(Icons.meeting_room_outlined, textSecondary, 'No rooms found', 'Adjust filters or click "Add Room" to create one.', cardBg, borderColor, textPrimary, textSecondary)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final cols = w >= 1200 ? 4 : (w >= 860 ? 3 : (w >= 540 ? 2 : 1));
                final cardWidth = (w - 12 * (cols - 1)) / cols;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: filtered.map((room) {
                    return SizedBox(
                      width: cardWidth,
                      child: ColorCodedRoomCard(
                        room: room,
                        occupancyInfo: _occupancyByRoomId[room.id],
                        isDark: isDark,
                        onTap: () => _openRoomDrawer(room),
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

  Widget _buildHeader(bool isDark, Color borderColor, Color textPrimary, Color textSecondary) {
    return SizedBox(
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A8A).withValues(alpha: isDark ? 0.25 : 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.bed_rounded, size: 22, color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E3A8A)),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Room Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
                    Text(
                      _propertyName.isNotEmpty ? '$_propertyName • Click any room to view & edit' : 'Click any room card to view & edit details',
                      style: TextStyle(fontSize: 12, color: textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _loadWorkspace,
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text('Refresh'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: textPrimary,
                  side: BorderSide(color: borderColor),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              if (_canAddRoom)
                ElevatedButton.icon(
                  onPressed: _openAddRoom,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Room'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKpiStrip(int available, int occupied, int attention, Color cardBg, Color borderColor, Color textPrimary, Color textSecondary, bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 900 ? 4 : (w >= 420 ? 2 : 1);
        final itemW = (w - 12 * (cols - 1)) / cols;
        final kpis = [
          ('Total Rooms', '${_rooms.length}', Icons.bed_outlined, const Color(0xFF1E3A8A)),
          ('Available / Clean', '$available', Icons.check_circle_outline_rounded, const Color(0xFF16A34A)),
          ('Occupied', '$occupied', Icons.person_outline_rounded, const Color(0xFF2563EB)),
          ('Dirty / Maint.', '$attention', Icons.build_circle_outlined, const Color(0xFFD97706)),
        ];
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: kpis.map((k) {
            return SizedBox(
              width: itemW,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                child: Row(
                  children: [
                    CircleAvatar(radius: 19, backgroundColor: k.$4.withValues(alpha: isDark ? 0.22 : 0.12), child: Icon(k.$3, color: k.$4, size: 19)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(k.$2, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textPrimary)),
                          Text(k.$1, style: TextStyle(fontSize: 11.5, color: textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildFilters(Color cardBg, Color borderColor, Color textPrimary, Color textSecondary) {
    final searchField = TextField(
      onChanged: (v) => setState(() => _search = v),
      style: TextStyle(fontSize: 13.5, color: textPrimary),
      decoration: InputDecoration(
        hintText: 'Search room, category, floor...',
        hintStyle: TextStyle(color: textSecondary, fontSize: 13),
        prefixIcon: Icon(Icons.search_rounded, size: 18, color: textSecondary),
        filled: true,
        fillColor: cardBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
      ),
    );

    final buildingFilter = _buildings.isEmpty
        ? null
        : Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: borderColor)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _buildings.any((b) => b.id == _selectedBuildingId) ? _selectedBuildingId : (_isBuildingRestricted ? _buildings.first.id : 'ALL'),
                dropdownColor: cardBg,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _isBuildingRestricted ? textSecondary : textPrimary),
                items: [
                  if (!_isBuildingRestricted) const DropdownMenuItem(value: 'ALL', child: Text('All Buildings')),
                  ..._buildings.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))),
                ],
                onChanged: _isBuildingRestricted
                    ? null
                    : (v) {
                        if (v == null) return;
                        setState(() {
                          _selectedBuildingId = v;
                          _selectedFloorId = 'ALL';
                        });
                      },
              ),
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (buildingFilter == null) return searchField;
            if (constraints.maxWidth < 600) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [searchField, const SizedBox(height: 10), buildingFilter],
              );
            }
            return Row(
              children: [
                Expanded(flex: 2, child: searchField),
                const SizedBox(width: 10),
                Expanded(flex: 1, child: buildingFilter),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['All', ...hotelRoomStatuses].map((status) {
            final sel = _selectedStatus == status;
            final color = status == 'All' ? const Color(0xFF1E3A8A) : roomStatusColor(status);
            return ChoiceChip(
              label: Text(status),
              selected: sel,
              onSelected: (_) => setState(() => _selectedStatus = status),
              selectedColor: color.withValues(alpha: 0.18),
              labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? color : textSecondary),
              backgroundColor: cardBg,
              side: BorderSide(color: sel ? color : borderColor),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _statusBox(IconData icon, Color iconColor, String title, String subtitle, Color cardBg, Color borderColor, Color textPrimary, Color textSecondary, {bool showRetry = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        children: [
          Icon(icon, size: 36, color: iconColor),
          const SizedBox(height: 10),
          Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: textPrimary)),
          const SizedBox(height: 4),
          Text(subtitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: textSecondary)),
          if (showRetry) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(onPressed: _loadWorkspace, icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Retry')),
          ],
        ],
      ),
    );
  }
}
