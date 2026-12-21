import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../models/hotel_floor_model.dart';
import '../models/hotel_room_model.dart';
import '../widgets/add_room_to_floor_dialog.dart';
import '../widgets/floor_details_dialog.dart';
import '../widgets/floor_form_dialog.dart';
import '../widgets/floor_room_action_dialog.dart';
import '../widgets/hotel_floor_card.dart';
import '../widgets/room_detail_drawer.dart';
import '../../../providers/floor_room_management_provider.dart';

part 'hotel_floor_room_management_helpers.dart';
part 'hotel_floor_room_management_room_helpers.dart';

class HotelFloorRoomManagementScreen extends ConsumerWidget {
  const HotelFloorRoomManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(floorRoomManagementProvider);
    final notifier = ref.read(floorRoomManagementProvider.notifier);

    // Debug logging
    debugPrint(
        '[HotelFloorRoomManagementScreen] build: isLoading=${state.isLoading}, isLoadingFloors=${state.isLoadingFloors}, floors=${state.floors.length}, filteredFloors=${state.filteredFloors.length}, error=${state.errorMessage}, selectedBuilding=${state.selectedBuilding?.name}, statusFilter=${state.statusFilter}, selectedFloorId=${state.selectedFloorId}');

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 14 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, ref, state, notifier, isDark, borderColor,
              textPrimary, textSecondary),
          const SizedBox(height: 16),
          if (state.buildings.isNotEmpty) ...[
            _buildBuildingSelector(state, notifier, cardBg, borderColor,
                textPrimary, textSecondary),
            const SizedBox(height: 14),
          ],
          _buildKpiStrip(
              state, cardBg, borderColor, textPrimary, textSecondary, isDark),
          const SizedBox(height: 16),
          _buildFilters(
              state, notifier, cardBg, borderColor, textPrimary, textSecondary),
          const SizedBox(height: 16),
          if (state.isLoading || state.isLoadingFloors)
            const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()))
          else if (state.errorMessage != null && state.floors.isEmpty)
            _buildStatusBox(
                Icons.cloud_off_rounded,
                const Color(0xFFDC2626),
                'Could not load data',
                state.errorMessage!,
                cardBg,
                const Color(0xFFDC2626).withValues(alpha: 0.4),
                textPrimary,
                textSecondary,
                showRetry: true,
                onRetry: notifier.loadInitial)
          else if (state.buildings.isEmpty)
            _buildStatusBox(
                Icons.layers_clear_outlined,
                textSecondary,
                'No buildings found',
                'Add a building first so its floors and rooms appear here.',
                cardBg,
                borderColor,
                textPrimary,
                textSecondary)
          else if (state.filteredFloors.isEmpty)
            _buildStatusBox(
                Icons.layers_clear_outlined,
                textSecondary,
                'No floors match your filter',
                'Use "Add Floor" to add a floor to ${state.buildingLabel}.',
                cardBg,
                borderColor,
                textPrimary,
                textSecondary)
          else
            _buildFloorRoomGrid(context, ref, state, notifier, cardBg,
                borderColor, textPrimary, textSecondary, isDark),
        ],
      ),
    );
  }
}
