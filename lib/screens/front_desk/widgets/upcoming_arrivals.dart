import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../models/reservation_models.dart';
import '../models/room_inventory_models.dart';

/// Upcoming Arrivals Widget
class UpcomingArrivals extends StatelessWidget {
  final List<HotelReservation> reservations;
  final List<RoomResponse> rooms;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const UpcomingArrivals({
    super.key,
    required this.reservations,
    required this.rooms,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final upcoming = reservations
        .where((r) =>
            r.status == ReservationStatus.confirmed ||
            r.status == ReservationStatus.pending)
        .toList()
      ..sort((a, b) => a.checkInDate.compareTo(b.checkInDate));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Upcoming Arrivals',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: textPrimary)),
              Text('${upcoming.length} reservations',
                  style: TextStyle(fontSize: 12, color: textSecondary)),
            ],
          ),
          const SizedBox(height: 12),
          if (upcoming.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('No upcoming arrivals',
                    style: TextStyle(color: textSecondary)),
              ),
            )
          else
            Column(
              children: upcoming
                  .take(5)
                  .map((r) => _ArrivalItem(
                        reservation: r,
                        roomNumber: _getRoomNumber(r),
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ))
                  .toList(),
            ),
          if (upcoming.length > 5) ...[
            const SizedBox(height: 8),
            Center(
              child: Text('+${upcoming.length - 5} more',
                  style: TextStyle(fontSize: 11, color: textSecondary)),
            ),
          ],
        ],
      ),
    );
  }

  String _getRoomNumber(HotelReservation r) {
    if (r.rooms.isNotEmpty && r.rooms.first.roomId != null) {
      final room = rooms.firstWhere(
        (rm) => rm.id == r.rooms.first.roomId,
        orElse: () => const RoomResponse(
            id: '',
            roomNumber: '',
            floorNumber: 0,
            floorId: '',
            categoryId: '',
            bedConfig: '',
            status: '',
            isActive: true,
            amenities: [],
            photos: []),
      );
      if (room.roomNumber.isNotEmpty) return 'Room ${room.roomNumber}';
    }
    return 'Room TBD';
  }
}

class _ArrivalItem extends StatelessWidget {
  final HotelReservation reservation;
  final String roomNumber;
  final Color textPrimary;
  final Color textSecondary;

  const _ArrivalItem({
    required this.reservation,
    required this.roomNumber,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E3A8A).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border:
            Border.all(color: const Color(0xFF1E3A8A).withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
                color: const Color(0xFF1E3A8A).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6)),
            child: Text(reservation.bookingCode,
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E3A8A))),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reservation.guest?.fullName ?? 'Guest',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textPrimary)),
                const SizedBox(height: 2),
                Text(
                    '$roomNumber • ${reservation.adults}A/${reservation.children}C • ${reservation.nights} nights',
                    style: TextStyle(fontSize: 11, color: textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(dateFormat.format(DateTime.parse(reservation.checkInDate)),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: textPrimary)),
              Text('Check-in',
                  style: TextStyle(fontSize: 10, color: textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}
