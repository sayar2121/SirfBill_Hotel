import 'package:material_ui/material_ui.dart';
import '../models/hotel_floor_model.dart';
import '../models/hotel_room_model.dart';
import '../services/hotel_floor_room_service.dart';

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
  final VoidCallback? onAddRoom;
  final VoidCallback? onRefresh;
  final VoidCallback? onViewDetails;
  final ValueChanged<bool>? onToggleActive;
  final ValueChanged<FloorRoomSummary>? onRoomTap;

  // New params for integrated view
  final List<FloorRoomSummary>? rooms;
  final List<RoomCategoryOption>? categories;
  final ValueChanged<HotelRoomItem>? onRoomCardTap;
  final List<HotelRoomItem>? allRooms;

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
    this.onAddRoom,
    this.onRefresh,
    this.onViewDetails,
    this.onToggleActive,
    this.onRoomTap,
    this.rooms,
    this.categories,
    this.onRoomCardTap,
    this.allRooms,
  });

  String _formatDate(String? iso) {
    if (iso == null || iso.trim().isEmpty) return '—';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    final y = dt.year.toString();
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final hasRooms = floor.roomsCount > 0;
    final displayName = floor.name.trim().isNotEmpty
        ? floor.name
        : (floor.floorNumber == 0 ? 'Ground Floor' : 'Floor ${floor.floorNumber}');
    const maxPreviewRooms = 4;

    // Use provided rooms if available (integrated view), otherwise use floor.rooms
    final floorRooms = rooms ?? floor.rooms;
    final previewRooms = floorRooms.take(maxPreviewRooms).toList();
    final extraRoomsCount = floorRooms.length > maxPreviewRooms
        ? floorRooms.length - maxPreviewRooms
        : 0;

    // Check if we're in integrated mode (rooms param provided)
    final isIntegrated = rooms != null;

    return InkWell(
      onTap: onViewDetails,
      borderRadius: BorderRadius.circular(16),
      child: Container(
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
                width: 40,
                height: 40,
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
              if (onToggleActive != null)
                Tooltip(
                  message: floor.isActive ? 'Disable floor' : 'Enable floor',
                  child: Transform.scale(
                    scale: 0.82,
                    child: Switch(
                      value: floor.isActive,
                      onChanged: onToggleActive,
                      activeThumbColor: const Color(0xFF16A34A),
                    ),
                  ),
                )
              else
                _badge(
                  floor.isActive ? 'Active' : 'Inactive',
                  floor.isActive ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                ),
            ],
          ),
          if (floor.description.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              floor.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, height: 1.35, color: textPrimary.withValues(alpha: 0.85)),
            ),
          ],
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ID: ${floor.id}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, color: textSecondary, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  'Created: ${_formatDate(floor.createdAt)}  •  Updated: ${_formatDate(floor.updatedAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, color: textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (isIntegrated) ...[
            // Integrated view: show room grid
            if (floorRooms.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor, style: BorderStyle.solid),
                ),
                child: Column(
                  children: [
                    Icon(Icons.bed_outlined, size: 28, color: textSecondary.withValues(alpha: 0.5)),
                    const SizedBox(height: 8),
                    Text('No rooms on this floor', style: TextStyle(fontSize: 13, color: textSecondary)),
                    const SizedBox(height: 12),
                    if (onAddRoom != null)
                      ElevatedButton.icon(
                        onPressed: onAddRoom,
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('Add First Room'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F766E),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                  ],
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: floorRooms.map((roomSummary) {
                  // Find full room details if available
                  final fullRoom = allRooms?.where((r) => r.id == roomSummary.id).firstOrNull;
                  final tapCallback = onRoomCardTap != null
                      ? (fullRoom != null ? () => onRoomCardTap!(fullRoom) : null)
                      : (onRoomTap != null ? () => onRoomTap!(roomSummary) : null);
                  return _buildRoomChip(
                    roomSummary,
                    fullRoom,
                    isDark,
                    borderColor,
                    textPrimary,
                    textSecondary,
                    onTap: tapCallback,
                  );
                }).toList(),
              ),
          ] else ...[
            // Original preview mode
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _badge('${floor.roomsCount} Room(s)', const Color(0xFF0284C7)),
                _badge(floor.isActive ? 'Active' : 'Inactive', floor.isActive ? const Color(0xFF16A34A) : const Color(0xFFDC2626)),
                ...previewRooms.map((r) => _roomChip(r, isDark, borderColor, textPrimary)),
                if (extraRoomsCount > 0)
                  _badge('+$extraRoomsCount more', textSecondary),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Divider(height: 1, color: borderColor),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (onAddRoom != null)
                ElevatedButton.icon(
                  onPressed: onAddRoom,
                  icon: const Icon(Icons.add_rounded, size: 15),
                  label: const Text('Add Room'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              OutlinedButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 15),
                label: const Text('Edit'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1E3A8A),
                  side: BorderSide(color: const Color(0xFF1E3A8A).withValues(alpha: 0.4)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onRefresh != null)
                    IconButton(
                      tooltip: 'Refresh floor details',
                      onPressed: onRefresh,
                      icon: Icon(Icons.refresh_rounded, size: 18, color: textSecondary),
                    ),
                  Tooltip(
                    message: hasRooms ? 'Cannot delete floor with ${floor.roomsCount} rooms. Move or delete rooms first.' : 'Delete Floor',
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
        ],
      ),
      ),
    );
  }

  Widget _roomChip(FloorRoomSummary room, bool isDark, Color borderColor, Color textPrimary) {
    final lower = room.status.toLowerCase();
    final statusColor = switch (lower) {
      'available' || 'clean' || 'inspected' => const Color(0xFF16A34A),
      'occupied' => const Color(0xFF2563EB),
      'dirty' => const Color(0xFFD97706),
      _ => const Color(0xFFDC2626),
    };
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withValues(alpha: 0.45)),
      ),
      child: Text(
        room.roomNumber,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: textPrimary),
      ),
    );
    if (onRoomTap == null) return chip;
    return InkWell(
      onTap: () => onRoomTap!(room),
      borderRadius: BorderRadius.circular(8),
      child: chip,
    );
  }

  Widget _buildRoomChip(
    FloorRoomSummary summary,
    HotelRoomItem? fullRoom,
    bool isDark,
    Color borderColor,
    Color textPrimary,
    Color textSecondary, {
    VoidCallback? onTap,
  }) {
    final status = (fullRoom?.status ?? summary.status).toLowerCase();
    final statusColor = switch (status) {
      'available' || 'clean' || 'inspected' => const Color(0xFF16A34A),
      'occupied' => const Color(0xFF2563EB),
      'dirty' => const Color(0xFFD97706),
      'maintenance' => const Color(0xFFD97706),
      _ => const Color(0xFFDC2626),
    };
    final categoryName = fullRoom?.categoryName ?? '';
    final roomNumber = summary.roomNumber;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 120,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: statusColor.withValues(alpha: 0.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    roomNumber,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (categoryName.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                categoryName,
                style: TextStyle(fontSize: 10.5, color: textSecondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                status.toUpperCase(),
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: statusColor),
              ),
            ),
          ],
        ),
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
