import 'package:material_ui/material_ui.dart';
import '../../front_desk/models/hotel_floor_model.dart';

class RoomManagementCard extends StatelessWidget {
  final FloorRoomSummary room;
  final String floorLabel;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback? onTap;

  const RoomManagementCard({
    super.key,
    required this.room,
    required this.floorLabel,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    this.onTap,
  });

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
      case 'clean':
        return const Color(0xFF16A34A);
      case 'occupied':
        return const Color(0xFF2563EB);
      case 'reserved':
        return const Color(0xFF7C3AED);
      case 'dirty':
        return const Color(0xFFD97706);
      case 'maintenance':
      case 'out_of_order':
      case 'out_of_service':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFF64748B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sColor = _statusColor(room.status);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A8A).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Room ${room.roomNumber}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: sColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    room.status.replaceAll('_', ' ').toUpperCase(),
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: sColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              room.categoryId.isNotEmpty ? 'Category: ${room.categoryId}' : 'Standard',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              floorLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: textSecondary),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.king_bed_outlined, size: 15, color: textSecondary),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    room.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(fontSize: 11.5, color: textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
