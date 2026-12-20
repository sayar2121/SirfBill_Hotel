part of 'hotel_floor_room_management_screen.dart';

extension _HotelFloorRoomManagementRoomHelpers
    on HotelFloorRoomManagementScreen {
  Widget _buildFloorRoomGrid(
      BuildContext context,
      WidgetRef ref,
      FloorRoomManagementState state,
      FloorRoomManagementNotifier notifier,
      Color cardBg,
      Color borderColor,
      Color textPrimary,
      Color textSecondary,
      bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cols = width >= 1100 ? 3 : (width >= 650 ? 2 : 1);
        final cardWidth = (width - 14 * (cols - 1)) / cols;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: state.filteredFloors.map((floor) {
            final floorRoomSummaries = state.floorRoomSummaries(floor.id);
            return SizedBox(
              width: cardWidth,
              child: HotelFloorCard(
                floor: floor,
                buildingLabel: state.buildingLabel,
                cardBg: cardBg,
                borderColor: borderColor,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                isDark: isDark,
                onEdit: () => _HotelFloorRoomManagementPrimaryHelpers(this)
                    ._showEditFloorDialog(context, notifier, state, floor),
                onDelete: () => _HotelFloorRoomManagementPrimaryHelpers(this)
                    ._showDeleteFloorDialog(context, notifier, state, floor),
                onViewDetails: () =>
                    _openFloorDetails(context, state, notifier, floor),
                onAddRoom: () =>
                    _showAddRoomDialog(context, notifier, state, floor),
                onRefresh: () => _refreshFloor(context, notifier, floor),
                onToggleActive: (v) =>
                    _toggleFloorActive(context, notifier, floor, v),
                onRoomTap: (r) =>
                    _openRoomActionDialog(context, notifier, state, floor, r),
                rooms: floorRoomSummaries,
                categories: state.categories,
                onRoomCardTap: (room) =>
                    _openRoomDrawer(context, state, notifier, room),
                allRooms: state.rooms,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Future<void> _showAddRoomDialog(
      BuildContext context,
      FloorRoomManagementNotifier notifier,
      FloorRoomManagementState state,
      HotelFloorItem floor) async {
    final buildingLabel = floor.buildingName.isNotEmpty
        ? floor.buildingName
        : (state.buildings
                .where((b) => b.id == floor.buildingId)
                .firstOrNull
                ?.name ??
            'Building');
    final added = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddRoomToFloorDialog(
        floor: floor,
        buildingLabel: buildingLabel,
        onRoomCreated: () {},
      ),
    );
    if (added == true && context.mounted) {
      await notifier.loadInitial();
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Room added to floor.')));
    }
  }

  Future<void> _refreshFloor(BuildContext context,
      FloorRoomManagementNotifier notifier, HotelFloorItem floor) async {
    try {
      await notifier.refreshFloor(floor);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Refreshed ${floor.name}.')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              backgroundColor: const Color(0xFFDC2626),
              content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _toggleFloorActive(
      BuildContext context,
      FloorRoomManagementNotifier notifier,
      HotelFloorItem floor,
      bool active) async {
    try {
      await notifier.toggleFloorActive(floor, active);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              backgroundColor: const Color(0xFFDC2626),
              content: Text(e.toString())),
        );
      }
    }
  }

  void _openFloorDetails(BuildContext context, FloorRoomManagementState state,
      FloorRoomManagementNotifier notifier, HotelFloorItem floor) {
    showResponsiveDetailPanel<void>(
      context: context,
      barrierLabel: 'Floor Details',
      desktopWidth: 480,
      dialogMaxWidth: 620,
      child: FloorDetailsDialog(
        floor: floor,
        buildingLabel: state.buildingLabel,
        onAddRoom: () => _showAddRoomDialog(context, notifier, state, floor),
        onEditFloor: () => _HotelFloorRoomManagementPrimaryHelpers(this)
            ._showEditFloorDialog(context, notifier, state, floor),
        onRoomTap: (r) =>
            _openRoomActionDialog(context, notifier, state, floor, r),
      ),
    );
  }

  Future<void> _openRoomActionDialog(
      BuildContext context,
      FloorRoomManagementNotifier notifier,
      FloorRoomManagementState state,
      HotelFloorItem floor,
      FloorRoomSummary room) async {
    await showDialog<void>(
      context: context,
      builder: (_) => FloorRoomActionDialog(
        room: room,
        propertyId:
            floor.propertyId.isNotEmpty ? floor.propertyId : state.propertyId,
        onStatusUpdated: (_) => notifier.loadInitial(),
      ),
    );
  }

  void _openRoomDrawer(BuildContext context, FloorRoomManagementState state,
      FloorRoomManagementNotifier notifier, HotelRoomItem room) {
    final transferCandidates = state.rooms
        .where((r) => ['available', 'clean', 'inspected']
            .contains(r.status.toLowerCase()))
        .toList();
    showRoomDetailDrawer(
      context: context,
      room: room,
      categories: state.categories,
      transferCandidates: transferCandidates,
      onUpdated: (updated) {
        notifier.updateRoom(updated);
      },
      onDeleted: (roomId) {
        notifier.deleteRoom(roomId);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Room deleted.')));
      },
      onTransferred: notifier.loadInitial,
    );
  }

  Widget _buildStatusBox(
    IconData icon,
    Color iconColor,
    String title,
    String subtitle,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary, {
    bool showRetry = false,
    VoidCallback? onRetry,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor)),
      child: Column(
        children: [
          Icon(icon, size: 36, color: iconColor),
          const SizedBox(height: 10),
          Text(title,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textPrimary)),
          const SizedBox(height: 4),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: textSecondary)),
          if (showRetry) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Retry')),
          ],
        ],
      ),
    );
  }
}
