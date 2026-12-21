/// Room Grid View Widget
library;

import 'package:material_ui/material_ui.dart';
import '../models/room_inventory_models.dart';

class RoomGridView extends StatelessWidget {
  final List<RoomResponse> rooms;
  final List<HotelFloorItem> floors;
  final List<RoomCategoryResponse> categories;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const RoomGridView({
    super.key,
    required this.rooms,
    required this.floors,
    required this.categories,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final floorsWithRooms = floors
        .map((f) {
          final floorRooms = rooms.where((r) => r.floorId == f.id).toList();
          return (floor: f, rooms: floorRooms);
        })
        .where((e) => e.rooms.isNotEmpty)
        .toList();

    if (floorsWithRooms.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Text('No rooms configured',
              style: TextStyle(color: textSecondary)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Room Status Overview',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: textPrimary)),
        const SizedBox(height: 12),
        ...floorsWithRooms.map((e) => _FloorSection(
              floor: e.floor,
              rooms: e.rooms,
              categories: categories,
              cardBg: cardBg,
              borderColor: borderColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            )),
      ],
    );
  }
}

class _FloorSection extends StatelessWidget {
  final HotelFloorItem floor;
  final List<RoomResponse> rooms;
  final List<RoomCategoryResponse> categories;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _FloorSection({
    required this.floor,
    required this.rooms,
    required this.categories,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: const Color(0xFF1E3A8A).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8)),
                child: Text('${floor.name} (Floor ${floor.floorNumber})',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E3A8A))),
              ),
              const Spacer(),
              Text('${rooms.length} rooms',
                  style: TextStyle(fontSize: 12, color: textSecondary)),
            ],
          ),
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: rooms
              .map((r) => _RoomStatusChip(
                    room: r,
                    categoryName: categories
                        .firstWhere((c) => c.id == r.categoryId,
                            orElse: () => const RoomCategoryResponse(
                                id: '',
                                name: 'Unknown',
                                basePrice: '0',
                                maxAdults: 2,
                                maxChildren: 1,
                                standardOccupancy: 2,
                                extraBedCharge: '0',
                                amenities: [],
                                photos: []))
                        .name,
                    cardBg: cardBg,
                    borderColor: borderColor,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ))
              .toList(),
        ),
        const Divider(height: 24),
      ],
    );
  }
}

class _RoomStatusChip extends StatelessWidget {
  final RoomResponse room;
  final String categoryName;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _RoomStatusChip({
    required this.room,
    required this.categoryName,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = room.statusColor;
    return Container(
      width: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(room.roomNumber,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E3A8A))),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8)),
                child: Text(room.status,
                    style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(categoryName,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: textPrimary)),
          const SizedBox(height: 2),
          Text('${room.bedConfig} • ${room.floorNumber}',
              style: TextStyle(fontSize: 11, color: textSecondary)),
        ],
      ),
    );
  }
}
