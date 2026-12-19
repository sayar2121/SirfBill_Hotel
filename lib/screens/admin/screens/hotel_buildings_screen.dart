import 'package:flutter/material.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../models/hotel_building_model.dart';
import '../services/hotel_building_service.dart';
import '../widgets/building_department_users_dialog.dart';
import '../widgets/building_details_dialogs.dart';
import '../widgets/building_form_dialog.dart';
import '../widgets/building_license_dialog.dart';
import '../widgets/building_screen_states.dart';
import '../widgets/hotel_building_card.dart';

class HotelBuildingsScreen extends StatefulWidget {
  const HotelBuildingsScreen({super.key});

  @override
  State<HotelBuildingsScreen> createState() => _HotelBuildingsScreenState();
}

class _HotelBuildingsScreenState extends State<HotelBuildingsScreen> {
  final List<HotelBuilding> _buildings = [];
  final Map<String, List<BuildingRoleLogin>> _sessionLogins = {};

  bool _isLoading = true;
  String? _errorMessage;
  String _defaultPropertyId = '';
  String _defaultPropertyName = '';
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

    final propId = await HotelBuildingService.resolveDefaultPropertyId();
    if (!mounted) return;
    _defaultPropertyId = propId;

    try {
      final result = await HotelBuildingService.fetchBuildingsWithProperty(propertyId: propId);
      if (!mounted) return;
      setState(() {
        _defaultPropertyId = result.propertyId;
        _defaultPropertyName = result.propertyName;
        _buildings
          ..clear()
          ..addAll(result.buildings);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = HotelBuildingService.extractErrorMessage(e);
      });
    }
  }

  List<HotelBuilding> get _filteredBuildings {
    final q = _searchQuery.trim().toLowerCase();
    return _buildings.where((b) {
      final matchesFilter = switch (_statusFilter) {
        'Active' => b.isActive,
        'Inactive' => !b.isActive,
        'Main' => b.isMain,
        _ => true,
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return b.name.toLowerCase().contains(q) ||
          b.code.toLowerCase().contains(q) ||
          b.address.toLowerCase().contains(q) ||
          b.gstNo.toLowerCase().contains(q) ||
          b.tradeLicenceNo.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _openCreateBuilding() async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => BuildingFormDialog(
        defaultPropertyId: _defaultPropertyId,
        defaultPropertyName: _defaultPropertyName,
        onCreated: (result) {
          setState(() {
            _buildings.insert(0, result.building);
            if (result.logins.isNotEmpty) {
              _sessionLogins[result.building.id] = result.logins;
            }
          });
          if (result.logins.isNotEmpty && mounted) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              showDialog(
                context: context,
                builder: (_) => BuildingLoginsDialog(
                  building: result.building,
                  logins: result.logins,
                ),
              );
            });
          }
        },
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Building created successfully.')),
      );
      _refreshBuildingsQuietly();
    }
  }

  Future<void> _refreshBuildingsQuietly() async {
    try {
      final result = await HotelBuildingService.fetchBuildingsWithProperty(propertyId: _defaultPropertyId);
      if (!mounted) return;
      setState(() {
        if (result.propertyId.isNotEmpty) _defaultPropertyId = result.propertyId;
        if (result.propertyName.isNotEmpty) _defaultPropertyName = result.propertyName;
        _buildings
          ..clear()
          ..addAll(result.buildings);
      });
    } catch (_) {}
  }

  Future<void> _openEditBuilding(HotelBuilding building) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => BuildingFormDialog(
        existing: building,
        defaultPropertyId: _defaultPropertyId,
        defaultPropertyName: _defaultPropertyName,
        onUpdated: (updated) {
          setState(() {
            for (var i = 0; i < _buildings.length; i++) {
              if (_buildings[i].id == updated.id) {
                _buildings[i] = updated;
              } else if (updated.isMain && _buildings[i].isMain) {
                _buildings[i] = _buildings[i].copyWithMain(false);
              }
            }
          });
        },
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Building updated successfully.')),
      );
    }
  }

  Future<void> _openDepartmentUsers(HotelBuilding building) async {
    await showDialog<void>(
      context: context,
      builder: (_) => BuildingDepartmentUsersDialog(building: building),
    );
  }

  Future<void> _openLicensesDialog(HotelBuilding building) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => BuildingLicenseDialog(
        building: building,
        onUpdated: (updated) {
          setState(() {
            final idx = _buildings.indexWhere((b) => b.id == updated.id);
            if (idx >= 0) _buildings[idx] = updated;
          });
        },
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Building licenses updated.')));
    }
  }

  Future<void> _confirmDeleteBuilding(HotelBuilding building) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${building.name}?'),
        content: const Text('This will fail (400) if the building still has floors, rooms, room categories, or assigned staff/logins.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await HotelBuildingService.deleteBuilding(building.id);
      if (!mounted) return;
      setState(() {
        _buildings.removeWhere((b) => b.id == building.id);
        _sessionLogins.remove(building.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted ${building.name}.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC2626),
          content: Text(HotelBuildingService.extractErrorMessage(e)),
        ),
      );
    }
  }

  void _showBuildingDetails(HotelBuilding building) {
    showResponsiveDetailPanel(
      context: context,
      barrierLabel: 'Building Details',
      desktopWidth: 520,
      dialogMaxWidth: 660,
      child: BuildingDetailsDialog(
        building: building,
        propertyName: _defaultPropertyName,
        logins: _sessionLogins[building.id] ?? const <BuildingRoleLogin>[],
        onEdit: () => _openEditBuilding(building),
        onEditLicenses: () => _openLicensesDialog(building),
        onManageDepartmentUsers: () => _openDepartmentUsers(building),
        onDelete: () => _confirmDeleteBuilding(building),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final activeCount = _buildings.where((b) => b.isActive).length;
    final mainCount = _buildings.where((b) => b.isMain).length;
    final totalFloors = _buildings.fold<int>(0, (sum, b) => sum + b.totalFloors);
    final filtered = _filteredBuildings;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 14 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(isDark, borderColor, textPrimary, textSecondary),
          const SizedBox(height: 16),
          _buildKpiStrip(activeCount, mainCount, totalFloors, cardBg, borderColor, textPrimary, textSecondary, isDark),
          const SizedBox(height: 16),
          _buildSearchAndFilter(cardBg, borderColor, textPrimary, textSecondary),
          const SizedBox(height: 16),
          if (_isLoading)
            const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: Center(child: CircularProgressIndicator()))
          else if (_errorMessage != null && _buildings.isEmpty)
            BuildingErrorState(errorMessage: _errorMessage!, cardBg: cardBg, textPrimary: textPrimary, textSecondary: textSecondary, onRetry: _loadInitial, onCreate: _openCreateBuilding)
          else if (filtered.isEmpty)
            BuildingEmptyState(hasAnyBuildings: _buildings.isNotEmpty, cardBg: cardBg, borderColor: borderColor, textPrimary: textPrimary, textSecondary: textSecondary)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final cols = width >= 1100 ? 3 : (width >= 650 ? 2 : 1);
                final cardWidth = (width - 14 * (cols - 1)) / cols;
                return Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: filtered.map((b) {
                    return SizedBox(
                      width: cardWidth,
                      child: HotelBuildingCard(
                        building: b,
                        cardBg: cardBg,
                        borderColor: borderColor,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                        isDark: isDark,
                        onViewDetails: () => _showBuildingDetails(b),
                        onEdit: () => _openEditBuilding(b),
                        onEditLicenses: () => _openLicensesDialog(b),
                        onManageDepartmentUsers: () => _openDepartmentUsers(b),
                        onDelete: () => _confirmDeleteBuilding(b),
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
                child: Icon(
                  Icons.domain_rounded,
                  size: 22,
                  color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E3A8A),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Buildings Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
                    Text('Add, inspect, and edit property buildings & role credentials', style: TextStyle(fontSize: 12, color: textSecondary)),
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
                onPressed: _openCreateBuilding,
                icon: const Icon(Icons.add_business_rounded, size: 18),
                label: const Text('Add Building'),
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

  Widget _buildKpiStrip(
    int activeCount,
    int mainCount,
    int totalFloors,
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
          ('Total Buildings', '${_buildings.length}', Icons.apartment_rounded, const Color(0xFF1E3A8A)),
          ('Active Buildings', '$activeCount', Icons.check_circle_outline_rounded, const Color(0xFF16A34A)),
          ('Main Buildings', '$mainCount', Icons.star_outline_rounded, const Color(0xFFD97706)),
          ('Total Floors', '$totalFloors', Icons.layers_outlined, const Color(0xFF0284C7)),
        ];
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: kpis.map((k) {
            return SizedBox(
              width: itemWidth,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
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
                          Text(k.$2, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
                          Text(k.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: textSecondary)),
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
        final narrow = constraints.maxWidth < 600;
        final searchField = TextField(
          onChanged: (v) => setState(() => _searchQuery = v),
          style: TextStyle(color: textPrimary, fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Search by name, code, GST, address...',
            hintStyle: TextStyle(color: textSecondary),
            prefixIcon: Icon(Icons.search_rounded, size: 20, color: textSecondary),
            filled: true,
            fillColor: cardBg,
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
          ),
        );

        final filterChips = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['All', 'Active', 'Inactive', 'Main'].map((f) {
            final sel = _statusFilter == f;
            return ChoiceChip(
              label: Text(f),
              selected: sel,
              onSelected: (_) => setState(() => _statusFilter = f),
              selectedColor: const Color(0xFF1E3A8A),
              labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? Colors.white : textPrimary),
              backgroundColor: cardBg,
              side: BorderSide(color: sel ? const Color(0xFF1E3A8A) : borderColor),
            );
          }).toList(),
        );

        if (narrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [searchField, const SizedBox(height: 10), filterChips],
          );
        }
        return Row(
          children: [
            SizedBox(width: 320, child: searchField),
            const SizedBox(width: 14),
            Expanded(child: Align(alignment: Alignment.centerRight, child: filterChips)),
          ],
        );
      },
    );
  }

}
