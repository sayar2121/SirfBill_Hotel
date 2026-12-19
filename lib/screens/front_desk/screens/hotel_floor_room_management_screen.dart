import 'package:flutter/material.dart';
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

class HotelFloorRoomManagementScreen extends ConsumerWidget {
  const HotelFloorRoomManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(floorRoomManagementProvider);
    final notifier = ref.read(floorRoomManagementProvider.notifier);

    // Debug logging
    debugPrint('[HotelFloorRoomManagementScreen] build: isLoading=${state.isLoading}, isLoadingFloors=${state.isLoadingFloors}, floors=${state.floors.length}, filteredFloors=${state.filteredFloors.length}, error=${state.errorMessage}, selectedBuilding=${state.selectedBuilding?.name}, statusFilter=${state.statusFilter}, selectedFloorId=${state.selectedFloorId}');

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 14 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, ref, state, notifier, isDark, borderColor, textPrimary, textSecondary),
          const SizedBox(height: 16),
          if (state.buildings.isNotEmpty) ...[
            _buildBuildingSelector(state, notifier, cardBg, borderColor, textPrimary, textSecondary),
            const SizedBox(height: 14),
          ],
          _buildKpiStrip(state, cardBg, borderColor, textPrimary, textSecondary, isDark),
          const SizedBox(height: 16),
          _buildFilters(state, notifier, cardBg, borderColor, textPrimary, textSecondary),
          const SizedBox(height: 16),
          if (state.isLoading || state.isLoadingFloors)
            const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: Center(child: CircularProgressIndicator()))
          else if (state.errorMessage != null && state.floors.isEmpty)
            _buildStatusBox(Icons.cloud_off_rounded, const Color(0xFFDC2626), 'Could not load data', state.errorMessage!, cardBg, const Color(0xFFDC2626).withValues(alpha: 0.4), textPrimary, textSecondary, showRetry: true, onRetry: notifier.loadInitial)
          else if (state.buildings.isEmpty)
            _buildStatusBox(Icons.layers_clear_outlined, textSecondary, 'No buildings found', 'Add a building first so its floors and rooms appear here.', cardBg, borderColor, textPrimary, textSecondary)
          else if (state.filteredFloors.isEmpty)
            _buildStatusBox(Icons.layers_clear_outlined, textSecondary, 'No floors match your filter', 'Use "Add Floor" to add a floor to ${state.buildingLabel}.', cardBg, borderColor, textPrimary, textSecondary)
          else
            _buildFloorRoomGrid(context, ref, state, notifier, cardBg, borderColor, textPrimary, textSecondary, isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, FloorRoomManagementState state, FloorRoomManagementNotifier notifier, bool isDark, Color borderColor, Color textPrimary, Color textSecondary) {
    final sub = state.propertyName.isNotEmpty
        ? '${state.propertyName} \u2022 Manage floors and rooms by building'
        : 'Manage floors and rooms by building';
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A8A).withValues(alpha: isDark ? 0.25 : 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.layers_rounded, size: 22, color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E3A8A)),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Floor & Room Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
                    Text(sub, style: TextStyle(fontSize: 12, color: textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: state.isLoading ? null : () => notifier.loadInitial(),
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text('Refresh All'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: textPrimary,
                  side: BorderSide(color: borderColor),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              ElevatedButton.icon(
                onPressed: state.selectedBuilding == null ? null : () => _showAddFloorDialog(context, notifier, state),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Floor'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showAddFloorDialog(BuildContext context, FloorRoomManagementNotifier notifier, FloorRoomManagementState state) async {
    final building = state.selectedBuilding!;
    await showDialog<HotelFloorItem>(
      context: context,
      barrierDismissible: false,
      builder: (_) => FloorFormDialog(
        building: building,
        propertyName: state.propertyName,
        tenantId: state.tenantId,
        suggestedFloorNumber: state.nextSuggestedFloorNumber,
        existing: null,
        onSaved: (item) {
          Navigator.pop(context, item);
        },
      ),
    ).then((savedItem) async {
      if (savedItem != null && context.mounted) {
        try {
          await notifier.addFloor(building, savedItem);
          // ignore: use_build_context_synchronously
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Floor added successfully.')));
        } catch (e) {
          // ignore: use_build_context_synchronously
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(e.toString())),
          );
        }
      }
    });
  }

  Future<void> _showEditFloorDialog(BuildContext context, FloorRoomManagementNotifier notifier, FloorRoomManagementState state, HotelFloorItem floor) async {
    final building = state.selectedBuilding!;
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => FloorFormDialog(
        building: building,
        propertyName: state.propertyName,
        tenantId: state.tenantId,
        suggestedFloorNumber: state.nextSuggestedFloorNumber,
        existing: floor,
        onSaved: (item) {
          Navigator.pop(context, true);
        },
      ),
    ).then((saved) async {
      if (saved == true && context.mounted) {
        try {
          await notifier.updateFloor(building, floor);
          // ignore: use_build_context_synchronously
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Floor updated successfully.')));
        } catch (e) {
          // ignore: use_build_context_synchronously
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(e.toString())),
          );
        }
      }
    });
  }

  Future<void> _showDeleteFloorDialog(BuildContext context, FloorRoomManagementNotifier notifier, FloorRoomManagementState state, HotelFloorItem floor) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${floor.name.isNotEmpty ? floor.name : 'Floor ${floor.floorNumber}'}?'),
        content: Text('Remove this floor and all its rooms from ${state.selectedBuilding?.name ?? 'this building'}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await notifier.deleteFloor(floor);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Floor deleted.')));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(e.toString())),
          );
        }
      }
    }
  }

  Widget _buildBuildingSelector(FloorRoomManagementState state, FloorRoomManagementNotifier notifier, Color cardBg, Color borderColor, Color textPrimary, Color textSecondary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [Icon(Icons.domain_rounded, size: 18, color: textSecondary), const SizedBox(width: 8), Text('Select Building:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textPrimary))],
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: state.selectedBuilding?.id,
              dropdownColor: cardBg,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: textPrimary),
              items: state.buildings.map((b) => DropdownMenuItem<String>(value: b.id, child: Text('${b.name} (${b.code}) \u2014 ${b.totalFloors} floor(s)'))).toList(),
              onChanged: (id) {
                if (id == null) return;
                final picked = state.buildings.where((b) => b.id == id).firstOrNull;
                if (picked != null) notifier.onBuildingChanged(picked);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiStrip(FloorRoomManagementState state, Color cardBg, Color borderColor, Color textPrimary, Color textSecondary, bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 1100 ? 6 : (w >= 700 ? 4 : (w >= 420 ? 2 : 1));
        final itemW = (w - 12 * (cols - 1)) / cols;
        final kpis = [
          ('Total Floors', '${state.floors.length}', Icons.layers_rounded, const Color(0xFF1E3A8A)),
          ('Active Floors', '${state.activeFloors}', Icons.check_circle_outline_rounded, const Color(0xFF16A34A)),
          ('Total Rooms', '${state.totalRooms}', Icons.bed_outlined, const Color(0xFF7C3AED)),
          ('Available / Clean', '${state.availableCount}', Icons.check_circle_outline_rounded, const Color(0xFF16A34A)),
          ('Occupied', '${state.occupiedCount}', Icons.person_outline_rounded, const Color(0xFF2563EB)),
          ('Dirty / Maint.', '${state.attentionCount}', Icons.build_circle_outlined, const Color(0xFFD97706)),
        ];
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: kpis.map((k) {
            return SizedBox(
              width: itemW,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                child: Row(
                  children: [
                    CircleAvatar(radius: 19, backgroundColor: k.$4.withValues(alpha: isDark ? 0.22 : 0.12), child: Icon(k.$3, color: k.$4, size: 19)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(k.$2, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textPrimary)),
                          Text(k.$1, style: TextStyle(fontSize: 11.5, color: textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildFilters(FloorRoomManagementState state, FloorRoomManagementNotifier notifier, Color cardBg, Color borderColor, Color textPrimary, Color textSecondary) {
    final searchField = TextField(
      onChanged: notifier.setSearchQuery,
      style: TextStyle(fontSize: 13.5, color: textPrimary),
      decoration: InputDecoration(
        hintText: 'Search floor name or number...',
        hintStyle: TextStyle(color: textSecondary, fontSize: 13),
        prefixIcon: Icon(Icons.search_rounded, size: 18, color: textSecondary),
        filled: true,
        fillColor: cardBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
      ),
    );

    final floorFilter = state.filteredFloors.isEmpty
        ? null
        : Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: borderColor)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: state.selectedFloorId,
                dropdownColor: cardBg,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
                items: [
                  const DropdownMenuItem(value: 'ALL', child: Text('All Floors')),
                  ...state.filteredFloors.map((f) {
                    final label = f.name.trim().isNotEmpty ? f.name : 'Floor ${f.floorNumber}';
                    return DropdownMenuItem(value: f.id, child: Text(label));
                  }),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  notifier.setSelectedFloorId(v);
                },
              ),
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (floorFilter == null) return searchField;
            if (constraints.maxWidth < 600) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [searchField, const SizedBox(height: 10), floorFilter],
              );
            }
            return Row(
              children: [
                Expanded(flex: 2, child: searchField),
                const SizedBox(width: 10),
                Expanded(flex: 1, child: floorFilter),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['All', 'Active', 'Inactive'].map((status) {
            final sel = state.statusFilter == status;
            final color = status == 'All' ? const Color(0xFF1E3A8A) : (status == 'Active' ? const Color(0xFF16A34A) : const Color(0xFFDC2626));
            return ChoiceChip(
              label: Text(status),
              selected: sel,
              onSelected: (_) => notifier.setStatusFilter(status),
              selectedColor: color.withValues(alpha: 0.18),
              labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? color : textSecondary),
              backgroundColor: cardBg,
              side: BorderSide(color: sel ? color : borderColor),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFloorRoomGrid(BuildContext context, WidgetRef ref, FloorRoomManagementState state, FloorRoomManagementNotifier notifier, Color cardBg, Color borderColor, Color textPrimary, Color textSecondary, bool isDark) {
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
                onEdit: () => _showEditFloorDialog(context, notifier, state, floor),
                onDelete: () => _showDeleteFloorDialog(context, notifier, state, floor),
                onViewDetails: () => _openFloorDetails(context, state, notifier, floor),
                onAddRoom: () => _showAddRoomDialog(context, notifier, state, floor),
                onRefresh: () => _refreshFloor(context, notifier, floor),
                onToggleActive: (v) => _toggleFloorActive(context, notifier, floor, v),
                onRoomTap: (r) => _openRoomActionDialog(context, notifier, state, floor, r),
                rooms: floorRoomSummaries,
                categories: state.categories,
                onRoomCardTap: (room) => _openRoomDrawer(context, state, notifier, room),
                allRooms: state.rooms,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Future<void> _showAddRoomDialog(BuildContext context, FloorRoomManagementNotifier notifier, FloorRoomManagementState state, HotelFloorItem floor) async {
    final buildingLabel = floor.buildingName.isNotEmpty
        ? floor.buildingName
        : (state.buildings.where((b) => b.id == floor.buildingId).firstOrNull?.name ?? 'Building');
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room added to floor.')));
    }
  }

  Future<void> _refreshFloor(BuildContext context, FloorRoomManagementNotifier notifier, HotelFloorItem floor) async {
    try {
      await notifier.refreshFloor(floor);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Refreshed ${floor.name}.')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _toggleFloorActive(BuildContext context, FloorRoomManagementNotifier notifier, HotelFloorItem floor, bool active) async {
    try {
      await notifier.toggleFloorActive(floor, active);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(e.toString())),
        );
      }
    }
  }

  void _openFloorDetails(BuildContext context, FloorRoomManagementState state, FloorRoomManagementNotifier notifier, HotelFloorItem floor) {
    showResponsiveDetailPanel<void>(
      context: context,
      barrierLabel: 'Floor Details',
      desktopWidth: 480,
      dialogMaxWidth: 620,
      child: FloorDetailsDialog(
        floor: floor,
        buildingLabel: state.buildingLabel,
        onAddRoom: () => _showAddRoomDialog(context, notifier, state, floor),
        onEditFloor: () => _showEditFloorDialog(context, notifier, state, floor),
        onRoomTap: (r) => _openRoomActionDialog(context, notifier, state, floor, r),
      ),
    );
  }

  Future<void> _openRoomActionDialog(BuildContext context, FloorRoomManagementNotifier notifier, FloorRoomManagementState state, HotelFloorItem floor, FloorRoomSummary room) async {
    await showDialog<void>(
      context: context,
      builder: (_) => FloorRoomActionDialog(
        room: room,
        propertyId: floor.propertyId.isNotEmpty ? floor.propertyId : state.propertyId,
        onStatusUpdated: (_) => notifier.loadInitial(),
      ),
    );
  }

  void _openRoomDrawer(BuildContext context, FloorRoomManagementState state, FloorRoomManagementNotifier notifier, HotelRoomItem room) {
    final transferCandidates = state.rooms
        .where((r) => ['available', 'clean', 'inspected'].contains(r.status.toLowerCase()))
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
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room deleted.')));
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
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        children: [
          Icon(icon, size: 36, color: iconColor),
          const SizedBox(height: 10),
          Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: textPrimary)),
          const SizedBox(height: 4),
          Text(subtitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: textSecondary)),
          if (showRetry) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Retry')),
          ],
        ],
      ),
    );
  }
}