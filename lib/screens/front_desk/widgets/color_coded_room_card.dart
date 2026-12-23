import 'package:material_ui/material_ui.dart';
import '../models/hotel_room_model.dart';
import 'room_occupancy_badge.dart';

class ColorCodedRoomCard extends StatelessWidget {
  final HotelRoomItem room;
  final RoomOccupancyInfo? occupancyInfo;
  final bool isDark;
  final VoidCallback onTap;

  const ColorCodedRoomCard({
    super.key,
    required this.room,
    this.occupancyInfo,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final resSt = occupancyInfo?.reservationStatus?.toLowerCase() ?? '';
    final isUpcomingReserved = room.isReserved || resSt == 'confirmed' || resSt == 'tentative';
    final lowerRoomSt = room.status.toLowerCase();
    final showEffectiveReserved = isUpcomingReserved &&
        (lowerRoomSt == 'available' || lowerRoomSt == 'clean' || lowerRoomSt == 'inspected');
    final showDualReserved = isUpcomingReserved && !showEffectiveReserved && lowerRoomSt != 'occupied' && lowerRoomSt != 'reserved';
    final displayStatus = showEffectiveReserved ? 'Reserved' : room.status;
    final accent = roomStatusColor(displayStatus);
    final bgTint = isDark
        ? Color.alphaBlend(accent.withValues(alpha: 0.14), const Color(0xFF1E293B))
        : Color.alphaBlend(accent.withValues(alpha: 0.06), Colors.white);
    final borderTint = accent.withValues(alpha: isDark ? 0.55 : 0.36);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
    final photoUrl = room.photos.isNotEmpty ? HotelRoomItem.fullPhotoUrl(room.photos.first) : '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: bgTint,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderTint, width: 1.25),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: isDark ? 0.12 : 0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 112,
                    width: double.infinity,
                    child: photoUrl.isNotEmpty
                        ? Image.network(
                            photoUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _placeholder(accent, isDark),
                          )
                        : _placeholder(accent, isDark),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.62),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Room ${room.roomNumber}',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (showDualReserved) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: roomStatusColor('Reserved'),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              room.nextReservationDate != null && room.nextReservationDate!.isNotEmpty
                                  ? 'Reserved (${room.nextReservationDate})'
                                  : 'Reserved',
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            displayStatus,
                            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Container(height: 3, width: double.infinity, color: accent),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.category_outlined, size: 13.5, color: accent),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            room.categoryName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${room.buildingName} • ${room.floorName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: textSecondary),
                    ),
                    const SizedBox(height: 6),
                    RoomOccupancyBanner(
                      roomStatus: room.status,
                      info: occupancyInfo,
                      accent: accent,
                      compact: true,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        if (room.basePrice > 0)
                          Text(
                            '₹${room.basePrice.toStringAsFixed(0)}/night',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: accent),
                          ),
                        Text(
                          '${room.bedConfig} • ${room.maxAdults}A ${room.maxChildren}C',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder(Color accent, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: isDark ? 0.28 : 0.16),
            accent.withValues(alpha: isDark ? 0.12 : 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(Icons.bed_rounded, size: 38, color: accent.withValues(alpha: 0.75)),
      ),
    );
  }
}
