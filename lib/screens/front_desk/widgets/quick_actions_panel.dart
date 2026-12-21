/// Quick Actions Panel Widget
library;

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../models/auth_models.dart';
import '../models/guest_models.dart';
import '../models/room_inventory_models.dart';
import '../models/reservation_models.dart';
import '../services/index.dart';
import '../../admin/services/hotel_building_service.dart'
    show HotelBuildingService;

part 'walk_in_checkin_dialog.dart';

class QuickActionsPanel extends StatelessWidget {
  final BuildingDetails? building;
  final List<RoomResponse> rooms;
  final List<RoomCategoryResponse> categories;
  final List<PricingPlanResponse> ratePlans;
  final VoidCallback onCompleted;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const QuickActionsPanel({
    super.key,
    required this.building,
    required this.rooms,
    required this.categories,
    required this.ratePlans,
    required this.onCompleted,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final availableRooms =
        rooms.where((r) => r.status.toLowerCase() == 'available').toList();

    final actions = [
      _QuickAction(
        icon: Icons.add_rounded,
        label: 'Walk-in Check-in',
        subtitle: building == null
            ? 'Building information unavailable'
            : availableRooms.isEmpty
                ? 'No rooms available'
                : '${availableRooms.length} rooms ready',
        color: const Color(0xFF16A34A),
        enabled: building != null && availableRooms.isNotEmpty,
        onTap: () => _showWalkInDialog(context),
      ),
      _QuickAction(
        icon: Icons.phone_rounded,
        label: 'Phone Reservation',
        subtitle: 'Take booking over phone',
        color: const Color(0xFF2563EB),
        onTap: () => _showPhoneReservationDialog(context),
      ),
      _QuickAction(
        icon: Icons.person_add_rounded,
        label: 'New Guest',
        subtitle: 'Create guest profile',
        color: const Color(0xFF7C3AED),
        onTap: () => _showNewGuestDialog(context),
      ),
      _QuickAction(
        icon: Icons.swap_horiz_rounded,
        label: 'Room Transfer',
        subtitle: 'Move guest to another room',
        color: const Color(0xFFD97706),
        onTap: () => _showRoomTransferDialog(context),
      ),
      _QuickAction(
        icon: Icons.cleaning_services_rounded,
        label: 'Housekeeping',
        subtitle: 'Create cleaning task',
        color: const Color(0xFF06B6D4),
        onTap: () => _showHousekeepingDialog(context),
      ),
      _QuickAction(
        icon: Icons.room_service_rounded,
        label: 'Room Service',
        subtitle: 'Post charge to room',
        color: const Color(0xFFEC4899),
        onTap: () => _showRoomServiceDialog(context),
      ),
      _QuickAction(
        icon: Icons.build_rounded,
        label: 'Maintenance',
        subtitle: 'Report room issue',
        color: const Color(0xFFEF4444),
        onTap: () => _showMaintenanceDialog(context),
      ),
      _QuickAction(
        icon: Icons.receipt_long_rounded,
        label: 'Checkout',
        subtitle: 'Settle folio & release room',
        color: const Color(0xFF6366F1),
        onTap: () => _showCheckoutDialog(context),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: textPrimary)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: actions
              .map((a) => _QuickActionCard(
                  action: a, cardBg: cardBg, borderColor: borderColor))
              .toList(),
        ),
      ],
    );
  }

  void _showWalkInDialog(BuildContext context) {
    final currentBuilding = building;
    if (currentBuilding == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Building information is unavailable')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => _WalkInCheckInDialog(
        building: currentBuilding,
        rooms: rooms,
        categories: categories,
        ratePlans: ratePlans,
        onCompleted: onCompleted,
      ),
    );
  }

  void _showPhoneReservationDialog(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Phone Reservation - Coming Soon')));
  }

  void _showNewGuestDialog(BuildContext context) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('New Guest - Coming Soon')));
  }

  void _showRoomTransferDialog(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room Transfer - Coming Soon')));
  }

  void _showHousekeepingDialog(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Housekeeping - Coming Soon')));
  }

  void _showRoomServiceDialog(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room Service - Coming Soon')));
  }

  void _showMaintenanceDialog(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maintenance - Coming Soon')));
  }

  void _showCheckoutDialog(BuildContext context) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Checkout - Coming Soon')));
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    this.enabled = true,
    required this.onTap,
  });
}

class _QuickActionCard extends StatelessWidget {
  final _QuickAction action;
  final Color cardBg;
  final Color borderColor;

  const _QuickActionCard(
      {required this.action, required this.cardBg, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: action.enabled ? action.onTap : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 170,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: action.enabled ? cardBg : cardBg.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: action.enabled
                  ? borderColor
                  : borderColor.withValues(alpha: 0.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: action.color
                      .withValues(alpha: action.enabled ? 0.12 : 0.05),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(action.icon,
                  size: 24,
                  color: action.enabled
                      ? action.color
                      : action.color.withValues(alpha: 0.5)),
            ),
            const SizedBox(height: 10),
            Text(action.label,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: action.enabled
                        ? action.color
                        : action.color.withValues(alpha: 0.5)),
                textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(action.subtitle,
                style: TextStyle(
                    fontSize: 11,
                    color:
                        action.enabled ? Colors.grey[600] : Colors.grey[400]),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
