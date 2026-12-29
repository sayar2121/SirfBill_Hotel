import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'reservation_detail_panel.dart';

class RoomOccupancyInfo {
  final String? reservationId;
  final String? guestName;
  final String? bookingCode;
  final String? checkInDate;
  final String? checkOutDate;
  final String? reservationStatus;
  final String? updatedByLabel;

  const RoomOccupancyInfo({
    this.reservationId,
    this.guestName,
    this.bookingCode,
    this.checkInDate,
    this.checkOutDate,
    this.reservationStatus,
    this.updatedByLabel,
  });

  bool get hasGuest => guestName != null && guestName!.trim().isNotEmpty;
}

Future<String> currentActorLabel() async {
  final prefs = await SharedPreferences.getInstance();
  final mod = (prefs.getString('selected_hotel_role') ?? prefs.getString('role_login_name') ?? '').trim().toLowerCase();
  final rawRole = (prefs.getString('user_role') ?? prefs.getString('role') ?? '').trim().toLowerCase();
  if (mod.contains('housekeeping') || rawRole.contains('housekeeping') || rawRole.contains('hk')) return 'Housekeeping Officer';
  if (mod.contains('front') || mod.contains('reception') || rawRole.contains('front') || rawRole.contains('reception')) return 'Front Desk Officer';
  if (rawRole.contains('manager')) return 'Building Manager';
  if (rawRole.contains('admin') || mod.contains('admin')) return 'Hotel Admin';
  return 'Front Desk / Admin';
}

Future<void> saveRoomStatusActor(String roomId) async {
  if (roomId.isEmpty) return;
  final prefs = await SharedPreferences.getInstance();
  final actor = await currentActorLabel();
  await prefs.setString('room_status_actor_$roomId', actor);
}

Future<String?> loadRoomStatusActor(String roomId) async {
  if (roomId.isEmpty) return null;
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('room_status_actor_$roomId');
}

Future<bool> confirmOccupiedStatusOverride(
  BuildContext context, {
  required String currentStatus,
  required String nextStatus,
  String? guestName,
}) async {
  final lowerCur = currentStatus.toLowerCase();
  if (lowerCur == nextStatus.toLowerCase()) return true;
  if (lowerCur != 'occupied' && lowerCur != 'reserved') return true;

  final guestTxt = (guestName != null && guestName.isNotEmpty) ? ' by $guestName' : '';
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Confirm Room Status Override'),
      content: Text(
        'This room is currently $currentStatus$guestTxt (managed by Front Desk). '
        'Changing status to "$nextStatus" manually may desync it from the active reservation.\n\n'
        'Are you sure you want to continue?',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep Current')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD97706), foregroundColor: Colors.white),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Override Status'),
        ),
      ],
    ),
  );
  return ok == true;
}

class RoomOccupancyBanner extends StatelessWidget {
  final String roomStatus;
  final RoomOccupancyInfo? info;
  final Color accent;
  final bool compact;
  final VoidCallback? onTap;
  final VoidCallback? onReservationMutated;

  const RoomOccupancyBanner({
    super.key,
    required this.roomStatus,
    this.info,
    required this.accent,
    this.compact = false,
    this.onTap,
    this.onReservationMutated,
  });

  @override
  Widget build(BuildContext context) {
    final lower = roomStatus.toLowerCase();
    final hasGuest = info?.hasGuest == true;
    final actor = info?.updatedByLabel ??
        ((lower == 'occupied' || lower == 'reserved')
            ? 'Front Desk Officer'
            : (['dirty', 'assigned', 'cleaning', 'inspection', 'clean', 'inspected', 'available'].contains(lower)
                ? 'Housekeeping Officer'
                : 'Front Desk / Admin'));

    if (!hasGuest && actor.isEmpty) {
      return const SizedBox.shrink();
    }

    final guestLine = hasGuest
        ? '${lower == 'occupied' ? 'Guest' : 'Booked'}: ${info!.guestName}'
            '${(info!.checkOutDate ?? '').isNotEmpty ? ' (till ${info!.checkOutDate})' : ''}'
        : null;

    final hasResId = (info?.reservationId ?? '').isNotEmpty;
    final VoidCallback? effectiveTap = onTap ??
        (hasResId && !compact
            ? () => showReservationDetailPanel(
                  context: context,
                  reservationId: info!.reservationId!,
                  onMutated: onReservationMutated ?? () {},
                )
            : null);
    final canTap = effectiveTap != null && hasResId;
    final box = Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: compact ? 5 : 7),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (guestLine != null)
                  Text(
                    guestLine,
                    maxLines: compact ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: compact ? 10.5 : 12, fontWeight: FontWeight.w700, color: accent),
                  ),
                if (actor.isNotEmpty)
                  Text(
                    'Updated by: $actor',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: compact ? 10 : 11, fontWeight: FontWeight.w600, color: accent.withValues(alpha: 0.85)),
                  ),
              ],
            ),
          ),
          if (canTap && !compact) ...[
            const SizedBox(width: 6),
            Text('View →', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: accent)),
          ],
        ],
      ),
    );
    if (!canTap) return box;
    return InkWell(onTap: effectiveTap, borderRadius: BorderRadius.circular(8), child: box);
  }
}
