import 'package:flutter/material.dart';
import '../widgets/add_room_dialog.dart';
import '../widgets/room_kpi_strip.dart';
import 'new_reservation_screen.dart';

class HotelRoomsScreen extends StatefulWidget {
  const HotelRoomsScreen({super.key});

  @override
  State<HotelRoomsScreen> createState() => _HotelRoomsScreenState();
}

class _HotelRoomsScreenState extends State<HotelRoomsScreen> {
  String _selectedFloor = 'All Floors';
  String _selectedStatus = 'All Status';
  String _search = '';

  final List<({String floor, List<_RoomItem> rooms})> _floors = [
    (
      floor: 'Ground Floor',
      rooms: [
        _RoomItem('101', 'Standard', 'Available'),
        _RoomItem('102', 'Standard', 'Available'),
        _RoomItem('103', 'Standard', 'Occupied'),
        _RoomItem('104', 'Deluxe', 'Reserved'),
        _RoomItem('105', 'Deluxe', 'Available'),
        _RoomItem('106', 'Deluxe', 'Maintenance'),
      ],
    ),
    (
      floor: '1st Floor',
      rooms: [
        _RoomItem('201', 'Suite', 'Reserved'),
        _RoomItem('202', 'Suite', 'Available'),
        _RoomItem('203', 'Suite', 'Available'),
        _RoomItem('204', 'Deluxe', 'Occupied'),
        _RoomItem('205', 'Deluxe', 'Available'),
        _RoomItem('206', 'Deluxe', 'Dirty'),
      ],
    ),
    (
      floor: '2nd Floor',
      rooms: [
        _RoomItem('301', 'Premium', 'Available'),
        _RoomItem('302', 'Premium', 'Available'),
        _RoomItem('303', 'Premium', 'Occupied'),
        _RoomItem('304', 'Deluxe', 'Available'),
        _RoomItem('305', 'Deluxe', 'Reserved'),
        _RoomItem('306', 'Deluxe', 'Available'),
      ],
    ),
    (
      floor: '3rd Floor',
      rooms: [
        _RoomItem('401', 'Standard', 'Occupied'),
        _RoomItem('402', 'Standard', 'Occupied'),
        _RoomItem('403', 'Standard', 'Available'),
        _RoomItem('404', 'Deluxe', 'Available'),
        _RoomItem('405', 'Deluxe', 'Reserved'),
        _RoomItem('406', 'Deluxe', 'Available'),
      ],
    ),
    (
      floor: '4th Floor',
      rooms: [
        _RoomItem('501', 'Suite', 'Available'),
        _RoomItem('502', 'Suite', 'Available'),
        _RoomItem('503', 'Suite', 'Dirty'),
        _RoomItem('504', 'Premium', 'Available'),
        _RoomItem('505', 'Premium', 'Maintenance'),
        _RoomItem('506', 'Premium', 'Available'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    final visibleFloors = _floors
        .where((f) => _selectedFloor == 'All Floors' || f.floor == _selectedFloor)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RoomKpiStrip(cardBg: cardBg, isDark: isDark),
          const SizedBox(height: 16),
          _buildHeaderBar(cardBg, borderColor),
          const SizedBox(height: 12),
          _buildFilterBar(cardBg, borderColor),
          const SizedBox(height: 16),
          ...visibleFloors.map((f) => _buildFloorRow(f.floor, f.rooms, cardBg, borderColor, isDark)),
        ],
      ),
    );
  }

  Widget _buildHeaderBar(Color cardBg, Color borderColor) {
    return Wrap(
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
              decoration: BoxDecoration(
                color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.bed_rounded, size: 22, color: Color(0xFF1D4ED8)),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('All Rooms', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                Text('Complete view of all rooms with current status', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ],
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton.icon(
              onPressed: _openAddRoomDialog,
              icon: const Icon(Icons.add_home_outlined, size: 17),
              label: const Text('Add New Room', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => Dialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  clipBehavior: Clip.antiAlias,
                  child: SizedBox(
                    width: 1100,
                    height: 700,
                    child: NewReservationScreen(onBack: () => Navigator.of(context).pop()),
                  ),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('New Reservation', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterBar(Color cardBg, Color borderColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _dropdown(_selectedFloor, ['All Floors', 'Ground Floor', '1st Floor', '2nd Floor', '3rd Floor', '4th Floor'], (v) => setState(() => _selectedFloor = v), cardBg, borderColor),
            _dropdown(_selectedStatus, ['All Status', 'Available', 'Occupied', 'Reserved', 'Maintenance', 'Dirty'], (v) => setState(() => _selectedStatus = v), cardBg, borderColor),
            SizedBox(
              width: 220,
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  hintText: 'Search room...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  filled: true,
                  fillColor: cardBg,
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                ),
              ),
            ),
          ],
        ),
        const Wrap(
          spacing: 12,
          children: [
            _LegendDot('Available', Color(0xFF16A34A)),
            _LegendDot('Reserved', Color(0xFF2563EB)),
            _LegendDot('Occupied', Color(0xFFDC2626)),
            _LegendDot('Maintenance', Color(0xFFD97706)),
            _LegendDot('Dirty', Color(0xFF9333EA)),
          ],
        ),
      ],
      ),
    );
  }

  Widget _dropdown(String value, List<String> items, ValueChanged<String> onChanged, Color cardBg, Color borderColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: borderColor)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12.5)))).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }

  Widget _buildFloorRow(String floor, List<_RoomItem> rooms, Color cardBg, Color borderColor, bool isDark) {
    final filtered = rooms.where((r) {
      final matchesStatus = _selectedStatus == 'All Status' || r.status == _selectedStatus;
      final matchesSearch = _search.trim().isEmpty || r.number.contains(_search.trim());
      return matchesStatus && matchesSearch;
    }).toList();

    if (filtered.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.apartment_rounded, size: 18, color: Color(0xFF64748B)),
                const SizedBox(height: 4),
                Text(floor, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                Text('Rooms: ${filtered.length}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
              ],
            ),
          ),
          Expanded(
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: filtered.map((r) {
                final color = _statusColor(r.status);
                return InkWell(
                  onTap: () => _openStatusDialog(r),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 155,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.bed_rounded, color: color, size: 22),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.number, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(r.status, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: color)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    return switch (status) {
      'Available' => const Color(0xFF16A34A),
      'Occupied' => const Color(0xFFDC2626),
      'Reserved' => const Color(0xFF2563EB),
      'Maintenance' => const Color(0xFFD97706),
      'Dirty' => const Color(0xFF9333EA),
      _ => const Color(0xFF64748B),
    };
  }

  void _openStatusDialog(_RoomItem room) {
    String next = room.status;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Container(
            width: 380,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: _statusColor(next).withValues(alpha: 0.14),
                      child: Icon(Icons.bed_rounded, color: _statusColor(next), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Room ${room.number}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                          Text('${room.category} Room • Update Status', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                        ],
                      ),
                    ),
                    IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close_rounded, size: 20)),
                  ],
                ),
                const SizedBox(height: 16),
                ...['Available', 'Occupied', 'Reserved', 'Maintenance', 'Dirty'].map((s) {
                  final sel = next == s;
                  final c = _statusColor(s);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => setModalState(() => next = s),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: sel ? c.withValues(alpha: 0.1) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: sel ? c : const Color(0xFFE2E8F0), width: sel ? 1.5 : 1),
                        ),
                        child: Row(
                          children: [
                            Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
                            const SizedBox(width: 10),
                            Expanded(child: Text(s, style: TextStyle(fontWeight: sel ? FontWeight.bold : FontWeight.w500, fontSize: 13.5))),
                            if (sel) Icon(Icons.check_circle_rounded, color: c, size: 18),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        setState(() => room.status = next);
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D4ED8), foregroundColor: Colors.white),
                      child: const Text('Update Status'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openAddRoomDialog() {
    showDialog(
      context: context,
      builder: (_) => AddRoomDialog(
        floors: _floors.map((f) => f.floor).toList(),
        onAdd: (number, floor, category) => setState(() {
          _floors.firstWhere((f) => f.floor == floor).rooms.add(_RoomItem(number, category, 'Available'));
        }),
      ),
    );
  }
}

class _RoomItem {
  final String number;
  final String category;
  String status;
  _RoomItem(this.number, this.category, this.status);
}

class _LegendDot extends StatelessWidget {
  final String label;
  final Color color;
  const _LegendDot(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
      ],
    );
  }
}
