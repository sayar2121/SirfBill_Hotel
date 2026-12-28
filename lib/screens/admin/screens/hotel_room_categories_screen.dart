import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../widgets/app_skeletons.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../models/hotel_building_model.dart';
import '../models/room_category_model.dart';
import '../services/hotel_building_service.dart';
import '../services/room_category_service.dart';
import '../widgets/room_category_card.dart';
import '../widgets/room_category_form_dialog.dart';
import '../widgets/room_category_sections.dart';

class HotelRoomCategoriesScreen extends StatefulWidget {
  const HotelRoomCategoriesScreen({super.key});

  @override
  State<HotelRoomCategoriesScreen> createState() => _HotelRoomCategoriesScreenState();
}

class _HotelRoomCategoriesScreenState extends State<HotelRoomCategoriesScreen> {
  final List<HotelBuilding> _buildings = [];
  final List<RoomCategoryItem> _categories = [];

  bool _isLoading = true;
  bool _isLoadingCategories = false;
  String? _errorMessage;
  String _propertyId = '';
  String _propertyName = '';
  String _tenantId = '';

  /// `null` = Property-level (omit `building_id` param); non-null = specific building UUID.
  String? _selectedScopeBuildingId;
  bool _isBuildingRestricted = false;
  String? _lockedBuildingId;
  String _searchQuery = '';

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
      final prefs = await SharedPreferences.getInstance();
      final assignedBld = (prefs.getString('assigned_building_id') ?? prefs.getString('assigned_outlet_id') ?? '').trim();
      final role = (prefs.getString('user_role') ?? '').trim().toLowerCase();
      final restricted = assignedBld.isNotEmpty && !{'admin', 'owner', 'hotel_admin', 'super_admin', 'manager'}.contains(role);

      final initialId = await HotelBuildingService.resolveDefaultPropertyId();
      final fetched = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(initialId);
      if (!mounted) return;
      if (fetched == null) {
        setState(() {
          _propertyId = '';
          _propertyName = '';
          _tenantId = '';
          _buildings.clear();
          _categories.clear();
          _isLoading = false;
        });
        return;
      }

      final propMap = fetched.data['property'] is Map ? fetched.data['property'] as Map : const {};
      final rawBuildings = fetched.data['buildings'];
      final buildings = rawBuildings is List
          ? rawBuildings
              .whereType<Map<String, dynamic>>()
              .map((e) => HotelBuilding.fromJson(e, fallbackPropertyId: fetched.propertyId))
              .toList()
          : <HotelBuilding>[];

      _propertyId = fetched.propertyId;
      _propertyName = propMap['name']?.toString() ?? '';
      _tenantId = propMap['tenant_id']?.toString() ?? '';
      _isBuildingRestricted = restricted;
      _lockedBuildingId = restricted ? assignedBld : null;
      final visibleBuildings = restricted
          ? buildings.where((b) => b.id == assignedBld).toList()
          : buildings;
      _buildings
        ..clear()
        ..addAll(visibleBuildings.isNotEmpty ? visibleBuildings : buildings);

      if (_selectedScopeBuildingId != null &&
          !_buildings.any((b) => b.id == _selectedScopeBuildingId)) {
        _selectedScopeBuildingId = null;
      }
      if (_isBuildingRestricted && _selectedScopeBuildingId != null && _selectedScopeBuildingId != _lockedBuildingId) {
        _selectedScopeBuildingId = _lockedBuildingId;
      }

      await _loadCategories();
      if (!mounted) return;
      setState(() => _isLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = RoomCategoryService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _loadCategories() async {
    if (_propertyId.isEmpty) return;
    setState(() {
      _isLoadingCategories = true;
      _errorMessage = null;
    });
    try {
      final items = await RoomCategoryService.fetchRoomCategories(
        propertyId: _propertyId,
        buildingId: _selectedScopeBuildingId,
      );
      if (!mounted) return;
      setState(() {
        _categories
          ..clear()
          ..addAll(items);
        _isLoadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingCategories = false;
        _errorMessage = RoomCategoryService.extractErrorMessage(e);
      });
    }
  }

  String _scopeLabelFor(String? buildingId) {
    if (buildingId == null || buildingId.isEmpty) return 'Property-level';
    final match = _buildings.where((b) => b.id == buildingId).firstOrNull;
    return match != null ? '${match.name} (${match.code})' : 'Building';
  }

  List<RoomCategoryItem> get _filteredCategories {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _categories;
    return _categories.where((c) {
      return c.name.toLowerCase().contains(q) ||
          c.amenities.any((a) => a.toLowerCase().contains(q));
    }).toList();
  }

  Future<void> _openCreateDialog() async {
    if (_propertyId.isEmpty) return;
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RoomCategoryFormDialog(
        tenantId: _tenantId,
        propertyId: _propertyId,
        propertyName: _propertyName,
        buildings: _buildings,
        initialBuildingId: _selectedScopeBuildingId,
        onCreated: (created) {
          if (created.buildingId == _selectedScopeBuildingId) {
            setState(() {
              _categories.add(created);
              _categories.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
            });
          } else {
            setState(() => _selectedScopeBuildingId = created.buildingId);
            _loadCategories();
          }
        },
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room category created successfully.')),
      );
    }
  }

  Future<void> _openEditDialog(RoomCategoryItem category) async {
    if (_propertyId.isEmpty) return;
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RoomCategoryFormDialog(
        tenantId: _tenantId,
        propertyId: _propertyId,
        propertyName: _propertyName,
        buildings: _buildings,
        existing: category,
        onCreated: (updated) {
          setState(() {
            final idx = _categories.indexWhere((c) => c.id == updated.id);
            if (idx >= 0) {
              _categories[idx] = updated;
            } else {
              _categories.add(updated);
            }
            _categories.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
          });
        },
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room category updated successfully.')),
      );
    }
  }

  Future<void> _confirmDelete(RoomCategoryItem category) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Room Category'),
        content: Text('Are you sure you want to delete "${category.name}"?'),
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
    if (confirm != true) return;
    try {
      await RoomCategoryService.deleteRoomCategory(category.id);
      if (!mounted) return;
      setState(() => _categories.removeWhere((c) => c.id == category.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted "${category.name}".')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(RoomCategoryService.extractErrorMessage(e))),
      );
    }
  }

  void _openDetails(RoomCategoryItem item) {
    showResponsiveDetailPanel(
      context: context,
      barrierLabel: 'Room Category Details',
      desktopWidth: 480,
      dialogMaxWidth: 620,
      child: RoomCategoryDetailsDialog(
        initial: item,
        scopeLabel: _scopeLabelFor(item.buildingId),
        propertyName: _propertyName,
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

    final filtered = _filteredCategories;
    final avgRate = _categories.isEmpty
        ? 0.0
        : _categories.fold<double>(0.0, (s, c) => s + c.basePrice) / _categories.length;
    final withPhotos = _categories.where((c) => c.photos.isNotEmpty).length;
    final scopeLabel = _scopeLabelFor(_selectedScopeBuildingId);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 14 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(isDark, borderColor, textPrimary, textSecondary),
          const SizedBox(height: 16),
          _buildScopeBar(cardBg, borderColor, textPrimary, textSecondary),
          const SizedBox(height: 14),
          RoomCategoryKpiStrip(
            totalCategories: _categories.length,
            scopeLabel: scopeLabel,
            avgRate: avgRate,
            withPhotos: withPhotos,
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            isDark: isDark,
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            style: TextStyle(fontSize: 13.5, color: textPrimary),
            decoration: InputDecoration(
              hintText: 'Search room category or amenity...',
              hintStyle: TextStyle(color: textSecondary, fontSize: 13),
              prefixIcon: Icon(Icons.search_rounded, size: 18, color: textSecondary),
              filled: true,
              fillColor: cardBg,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
            ),
          ),
          const SizedBox(height: 16),
          if (_isLoading || _isLoadingCategories)
            const AppCardGridSkeleton(count: 6, cardHeight: 240, hasImage: true)
          else if (_errorMessage != null && _categories.isEmpty)
            RoomCategoryStatusBox(icon: Icons.cloud_off_rounded, iconColor: const Color(0xFFDC2626), title: 'Could not load room categories', subtitle: _errorMessage!, cardBg: cardBg, borderColor: const Color(0xFFDC2626).withValues(alpha: 0.4), textPrimary: textPrimary, textSecondary: textSecondary, onRetry: _loadInitial)
          else if (filtered.isEmpty)
            RoomCategoryStatusBox(icon: Icons.category_outlined, iconColor: textSecondary, title: 'No room categories found', subtitle: 'No categories under "$scopeLabel". Click "Add Category" to create one.', cardBg: cardBg, borderColor: borderColor, textPrimary: textPrimary, textSecondary: textSecondary)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final cols = width >= 1100 ? 3 : (width >= 650 ? 2 : 1);
                final cardWidth = (width - 14 * (cols - 1)) / cols;
                return Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: filtered.map((c) {
                    return SizedBox(
                      width: cardWidth,
                      child: RoomCategoryCard(
                        category: c,
                        scopeLabel: _scopeLabelFor(c.buildingId),
                        cardBg: cardBg,
                        borderColor: borderColor,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                        isDark: isDark,
                        onViewDetails: () => _openDetails(c),
                        onEdit: () => _openEditDialog(c),
                        onDelete: () => _confirmDelete(c),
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
        ? '$_propertyName • Manage property-level and building-specific room categories'
        : 'Manage property-level and building-specific room categories';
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
                child: Icon(Icons.category_rounded, size: 22, color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E3A8A)),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Room Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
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
                onPressed: _propertyId.isEmpty ? null : _openCreateDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Category'),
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

  Widget _buildScopeBar(Color cardBg, Color borderColor, Color textPrimary, Color textSecondary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('Scope:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textPrimary)),
          ChoiceChip(
            label: const Text('Property-level'),
            selected: _selectedScopeBuildingId == null,
            onSelected: (_) {
              if (_selectedScopeBuildingId != null) {
                setState(() => _selectedScopeBuildingId = null);
                _loadCategories();
              }
            },
          ),
          ..._buildings.map((b) {
            final sel = _selectedScopeBuildingId == b.id;
            return ChoiceChip(
              label: Text('${b.name} (${b.code})'),
              selected: sel,
              onSelected: (_) {
                if (_selectedScopeBuildingId != b.id) {
                  setState(() => _selectedScopeBuildingId = b.id);
                  _loadCategories();
                }
              },
            );
          }),
        ],
      ),
    );
  }

}
