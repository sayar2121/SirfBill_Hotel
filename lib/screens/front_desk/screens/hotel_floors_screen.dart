import 'package:flutter/material.dart';
import '../../admin/models/hotel_building_model.dart';
import '../models/hotel_floor_model.dart';
import '../services/hotel_floor_service.dart';
import '../widgets/floor_form_dialog.dart';
import '../widgets/hotel_floor_card.dart';

class HotelFloorsScreen extends StatefulWidget {
  const HotelFloorsScreen({super.key});

  @override
  State<HotelFloorsScreen> createState() => _HotelFloorsScreenState();
}

class _HotelFloorsScreenState extends State<HotelFloorsScreen> {
  final List<HotelBuilding> _buildings = [];
  final List<HotelFloorItem> _floors = [];

  bool _isLoading = true;
  bool _isLoadingFloors = false;
  String? _errorMessage;
  String _propertyId = '';
  String _propertyName = '';
  String _tenantId = '';
  HotelBuilding? _selectedBuilding;
  String _searchQuery = '';
  String _statusFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await HotelFloorService.fetchPropertyAndBuildings();
      if (!mounted) return;
      _propertyId = result.propertyId;
      _propertyName = result.propertyName;
      _tenantId = result.tenantId;
      _buildings
        ..clear()
        ..addAll(result.buildings);

      if (_buildings.isNotEmpty) {
        final main = _buildings.where((b) => b.isMain).firstOrNull;
        _selectedBuilding = _selectedBuilding != null
            ? _buildings.where((b) => b.id == _selectedBuilding!.id).firstOrNull ?? main ?? _buildings.first
            : main ?? _buildings.first;
        await _loadFloorsForBuilding(_selectedBuilding!);
      } else {
        _floors.clear();
      }
      if (!mounted) return;
      setState(() => _isLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = HotelFloorService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _loadFloorsForBuilding(HotelBuilding building) async {
    setState(() {
      _isLoadingFloors = true;
      _errorMessage = null;
    });
    try {
      final res = await HotelFloorService.fetchFloorsWithRooms(
        buildingId: building.id,
        fallbackPropertyId: _propertyId,
        fallbackTenantId: _tenantId,
      );
      if (!mounted) return;
      setState(() {
        _floors
          ..clear()
          ..addAll(res.floors);
        _isLoadingFloors = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingFloors = false;
        _errorMessage = HotelFloorService.extractErrorMessage(e);
      });
    }
  }

  List<HotelFloorItem> get _filteredFloors {
    final q = _searchQuery.trim().toLowerCase();
    return _floors.where((f) {
      final matchesStatus = switch (_statusFilter) {
        'Active' => f.isActive,
        'Inactive' => !f.isActive,
        _ => true,
      };
      if (!matchesStatus) return false;
      if (q.isEmpty) return true;
      return f.name.toLowerCase().contains(q) ||
          '${f.floorNumber}'.contains(q) ||
          f.description.toLowerCase().contains(q);
    }).toList();
  }

  int get _nextSuggestedFloorNumber {
    if (_floors.isEmpty) return 0;
    final maxNum = _floors.map((f) => f.floorNumber).reduce((a, b) => a > b ? a : b);
    return maxNum + 1;
  }

  Future<void> _openFloorDialog({HotelFloorItem? existing}) async {
    final b = _selectedBuilding;
    if (b == null) return;

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => FloorFormDialog(
        building: b,
        propertyName: _propertyName,
        tenantId: _tenantId,
        suggestedFloorNumber: _nextSuggestedFloorNumber,
        existing: existing,
        onSaved: (item) {
          setState(() {
            final idx = _floors.indexWhere((f) => f.id == item.id);
            if (idx >= 0) {
              _floors[idx] = item;
            } else {
              _floors.add(item);
              _floors.sort((a, c) => a.floorNumber.compareTo(c.floorNumber));
            }
          });
        },
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(existing == null ? 'Floor added successfully.' : 'Floor updated successfully.')),
      );
    }
  }

  Future<void> _confirmDeleteFloor(HotelFloorItem floor) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${floor.name.isNotEmpty ? floor.name : 'Floor ${floor.floorNumber}'}?'),
        content: Text('Remove this floor from ${_selectedBuilding?.name ?? 'this building'}?'),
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
    if (confirmed != true) return;

    try {
      await HotelFloorService.deleteFloor(floor.id);
      if (!mounted) return;
      setState(() => _floors.removeWhere((f) => f.id == floor.id));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Floor deleted.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(HotelFloorService.extractErrorMessage(e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final activeFloors = _floors.where((f) => f.isActive).length;
    final totalRooms = _floors.fold<int>(0, (sum, f) => sum + f.roomsCount);
    final filtered = _filteredFloors;
    final buildingLabel = _selectedBuilding != null
        ? '${_selectedBuilding!.name} (${_selectedBuilding!.code})'
        : 'No Building';

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 14 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(isDark, borderColor, textPrimary, textSecondary),
          const SizedBox(height: 16),
          if (_buildings.isNotEmpty) ...[
            _buildBuildingSelector(cardBg, borderColor, textPrimary, textSecondary),
            const SizedBox(height: 14),
          ],
          _buildKpiStrip(buildingLabel, activeFloors, totalRooms, cardBg, borderColor, textPrimary, textSecondary, isDark),
          const SizedBox(height: 16),
          _buildSearchAndFilter(cardBg, borderColor, textPrimary, textSecondary),
          const SizedBox(height: 16),
          if (_isLoading || _isLoadingFloors)
            const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: Center(child: CircularProgressIndicator()))
          else if (_errorMessage != null && _floors.isEmpty)
            _buildStatusBox(Icons.cloud_off_rounded, const Color(0xFFDC2626), 'Could not load floors', _errorMessage!, cardBg, const Color(0xFFDC2626).withValues(alpha: 0.4), textPrimary, textSecondary, showRetry: true)
          else if (_buildings.isEmpty)
            _buildStatusBox(Icons.layers_clear_outlined, textSecondary, 'No buildings found', 'Add a building first so its floors appear here.', cardBg, borderColor, textPrimary, textSecondary)
          else if (filtered.isEmpty)
            _buildStatusBox(Icons.layers_clear_outlined, textSecondary, 'No floors match your filter', 'Use "Add Floor" to add a floor to $buildingLabel.', cardBg, borderColor, textPrimary, textSecondary)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final cols = width >= 1100 ? 3 : (width >= 650 ? 2 : 1);
                final cardWidth = (width - 14 * (cols - 1)) / cols;
                return Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: filtered.map((f) {
                    return SizedBox(
                      width: cardWidth,
                      child: HotelFloorCard(
                        floor: f,
                        buildingLabel: buildingLabel,
                        cardBg: cardBg,
                        borderColor: borderColor,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                        isDark: isDark,
                        onEdit: () => _openFloorDialog(existing: f),
                        onDelete: () => _confirmDeleteFloor(f),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark, Color borderColor, Color textPrimary, Color textSecondary) {
    final sub = _propertyName.isNotEmpty
        ? '$_propertyName • Manage auto-created & custom floors by building'
        : 'Manage auto-created & custom floors by building';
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
                    Text('Floor Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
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
                onPressed: _isLoading ? null : _loadInitial,
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text('Refresh'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: textPrimary,
                  side: BorderSide(color: borderColor),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _selectedBuilding == null ? null : () => _openFloorDialog(),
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

  Widget _buildBuildingSelector(Color cardBg, Color borderColor, Color textPrimary, Color textSecondary) {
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
            children: [
              Icon(Icons.domain_rounded, size: 18, color: textSecondary),
              const SizedBox(width: 8),
              Text('Select Building:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textPrimary)),
            ],
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedBuilding?.id,
              dropdownColor: cardBg,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: textPrimary),
              items: _buildings.map((b) {
                return DropdownMenuItem<String>(
                  value: b.id,
                  child: Text('${b.name} (${b.code}) — ${b.totalFloors} floor(s)'),
                );
              }).toList(),
              onChanged: (id) {
                if (id == null) return;
                final picked = _buildings.where((b) => b.id == id).firstOrNull;
                if (picked != null && picked.id != _selectedBuilding?.id) {
                  setState(() => _selectedBuilding = picked);
                  _loadFloorsForBuilding(picked);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiStrip(
    String buildingLabel,
    int activeFloors,
    int totalRooms,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
    bool isDark,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cols = width >= 900 ? 4 : (width >= 420 ? 2 : 1);
        final itemWidth = (width - 12 * (cols - 1)) / cols;
        final kpis = [
          ('Building', buildingLabel, Icons.domain_rounded, const Color(0xFF1E3A8A)),
          ('Total Floors', '${_floors.length}', Icons.layers_outlined, const Color(0xFF0284C7)),
          ('Active Floors', '$activeFloors', Icons.check_circle_outline_rounded, const Color(0xFF16A34A)),
          ('Total Rooms', '$totalRooms', Icons.bed_outlined, const Color(0xFFD97706)),
        ];
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: kpis.map((k) {
            return SizedBox(
              width: itemWidth,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: k.$4.withValues(alpha: isDark ? 0.22 : 0.12),
                      child: Icon(k.$3, color: k.$4, size: 19),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(k.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textPrimary)),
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

  Widget _buildSearchAndFilter(Color cardBg, Color borderColor, Color textPrimary, Color textSecondary) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 640;
        final searchField = TextField(
          onChanged: (v) => setState(() => _searchQuery = v),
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
        final chips = Wrap(
          spacing: 8,
          children: ['All', 'Active', 'Inactive'].map((f) {
            final sel = _statusFilter == f;
            return ChoiceChip(
              label: Text(f),
              selected: sel,
              onSelected: (_) => setState(() => _statusFilter = f),
              selectedColor: const Color(0xFF1E3A8A).withValues(alpha: 0.16),
              labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? const Color(0xFF1E3A8A) : textSecondary),
              backgroundColor: cardBg,
              side: BorderSide(color: sel ? const Color(0xFF1E3A8A) : borderColor),
            );
          }).toList(),
        );
        if (narrow) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [searchField, const SizedBox(height: 10), chips]);
        }
        return Row(children: [SizedBox(width: 300, child: searchField), const SizedBox(width: 14), Expanded(child: Align(alignment: Alignment.centerRight, child: chips))]);
      },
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
            OutlinedButton.icon(onPressed: _loadInitial, icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Retry')),
          ],
        ],
      ),
    );
  }
}
