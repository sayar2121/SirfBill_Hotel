import 'package:flutter/material.dart';
import '../models/hotel_floor_model.dart';

class HotelFloorCard extends StatelessWidget {
  final HotelFloorItem floor;
  final String buildingLabel;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final bool isDark;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const HotelFloorCard({
    super.key,
    required this.floor,
    required this.buildingLabel,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.isDark,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final hasRooms = floor.roomsCount > 0;
    final displayName = floor.name.trim().isNotEmpty
        ? floor.name
        : (floor.floorNumber == 0 ? 'Ground Floor' : 'Floor ${floor.floorNumber}');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A8A).withValues(alpha: isDark ? 0.25 : 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'F${floor.floorNumber}',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E3A8A),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textPrimary),
                    ),
                    Text(
                      'Building: $buildingLabel • Floor #${floor.floorNumber}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: textSecondary),
                    ),
                  ],
                ),
              ),
              _badge(
                floor.isActive ? 'Active' : 'Inactive',
                floor.isActive ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
              ),
            ],
          ),
          if (floor.description.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              floor.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, height: 1.35, color: textPrimary.withValues(alpha: 0.85)),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _badge('${floor.roomsCount} Room(s)', const Color(0xFF0284C7)),
              ...floor.rooms.take(6).map((r) => _roomChip(r, isDark, borderColor, textPrimary)),
              if (floor.rooms.length > 6) _badge('+${floor.rooms.length - 6} more', textSecondary),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: borderColor),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: const Text('Edit Floor'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1E3A8A),
                    side: BorderSide(color: const Color(0xFF1E3A8A).withValues(alpha: 0.4)),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: hasRooms ? 'Move or delete all ${floor.roomsCount} rooms first' : 'Delete Floor',
                child: IconButton(
                  onPressed: hasRooms ? null : onDelete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: hasRooms ? textSecondary.withValues(alpha: 0.45) : const Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roomChip(FloorRoomSummary room, bool isDark, Color borderColor, Color textPrimary) {
    final statusColor = room.status.toLowerCase() == 'available'
        ? const Color(0xFF16A34A)
        : const Color(0xFFD97706);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(
            room.roomNumber,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}
