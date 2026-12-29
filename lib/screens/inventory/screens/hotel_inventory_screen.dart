import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../../../providers/hotel_inventory_provider.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../../../widgets/building_scope_filter.dart';
import '../widgets/hotel_inventory_dialogs.dart';
import '../widgets/hotel_inventory_tab_views.dart';
import '../widgets/inventory_kpi_strip.dart';

class HotelInventoryScreen extends ConsumerStatefulWidget {
  const HotelInventoryScreen({super.key});

  @override
  ConsumerState<HotelInventoryScreen> createState() => _HotelInventoryScreenState();
}

class _HotelInventoryScreenState extends ConsumerState<HotelInventoryScreen> {
  int _activeFeature = 0;

  static const _features = [
    'Item Master',
    'Unit Management',
    'Store Management',
    'Stock In/Out',
    'Stock Transfer',
    'Stock Adjustment',
    'Batch & Expiry',
    'Min Stock Alerts',
    'Wastage Tracking',
    'Physical Audit',
    'Stock Valuation',
    'Dept Consumption',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(hotelInventoryProvider.notifier).ensureLoaded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final propCtx = ref.watch(hotelPropertyContextProvider);
    final invState = ref.watch(hotelInventoryProvider);
    final notifier = ref.read(hotelInventoryProvider.notifier);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final fieldFill = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);

    final catNames = <String>{'All', ...invState.categories.map((c) => c.name.trim()).where((n) => n.isNotEmpty)}.toList();
    final selectedCat = catNames.contains(invState.selectedCategory) ? invState.selectedCategory : 'All';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(propCtx.propertyId, invState, notifier.loadAll),
          const SizedBox(height: 16),
          InventoryKpiStrip(stats: invState.stats, cardBg: cardBg, isDark: isDark),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        onChanged: notifier.setSearch,
                        decoration: InputDecoration(
                          hintText: 'Search items by code, name, or batch...',
                          prefixIcon: const Icon(Icons.search_rounded, size: 18),
                          isDense: true,
                          filled: true,
                          fillColor: fieldFill,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    BuildingScopeFilter(
                      propCtx: propCtx,
                      selectedBuildingId: invState.selectedBuildingId,
                      onChanged: notifier.setBuilding,
                      fillColor: fieldFill,
                      width: 185,
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 200,
                      child: DropdownButtonFormField<String?>(
                        isExpanded: true,
                        initialValue: invState.stores.any((s) => s.id == invState.selectedStoreId) ? invState.selectedStoreId : null,
                        decoration: InputDecoration(
                          labelText: 'Store / Department',
                          isDense: true,
                          filled: true,
                          fillColor: fieldFill,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        items: [
                          const DropdownMenuItem<String?>(value: null, child: Text('All Stores')),
                          ...invState.stores.map((s) {
                            final bName = s.buildingId != null
                                ? (propCtx.buildings.where((b) => b['id']?.toString() == s.buildingId).firstOrNull?['name']?.toString() ?? '')
                                : '';
                            return DropdownMenuItem<String?>(
                              value: s.id,
                              child: Text(bName.isNotEmpty ? '$bName • ${s.name}' : s.name, overflow: TextOverflow.ellipsis),
                            );
                          }),
                        ],
                        onChanged: notifier.setStore,
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 190,
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: selectedCat,
                        decoration: InputDecoration(
                          labelText: 'Category',
                          isDense: true,
                          filled: true,
                          fillColor: fieldFill,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        items: catNames.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (v) { if (v != null) notifier.setCategory(v); },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List.generate(_features.length, (i) {
                    final sel = _activeFeature == i;
                    return ChoiceChip(
                      label: Text(_features[i], style: TextStyle(fontSize: 11.5, color: sel ? Colors.white : null)),
                      selected: sel,
                      selectedColor: const Color(0xFF0F172A),
                      onSelected: (_) => setState(() => _activeFeature = i),
                    );
                  }),
                ),
              ],
            ),
          ),
          if (invState.error != null) ...[
            const SizedBox(height: 12),
            Text(invState.error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 13)),
          ],
          const SizedBox(height: 16),
          if (invState.loading && !invState.initialized)
            const AppTableSkeleton(rows: 6, columns: 7)
          else
            HotelInventoryTabViews(
              activeTab: _activeFeature,
              propertyId: propCtx.propertyId,
              state: invState,
              isDark: isDark,
              cardBg: cardBg,
              borderColor: borderColor,
              onRefresh: notifier.loadAll,
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(String propertyId, HotelInventoryState invState, VoidCallback onRefresh) {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.inventory_2_rounded, size: 22, color: Color(0xFF1D4ED8)),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Inventory Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                Text('Multi-store stock, batch tracking, audits & department consumption', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ],
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton.icon(
              onPressed: invState.loading ? null : onRefresh,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Refresh'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: invState.items.isEmpty ? null : () => HotelInventoryDialogs.showTransferDialog(context, propertyId: propertyId, state: invState, onSaved: onRefresh),
              icon: const Icon(Icons.swap_horiz_rounded, size: 16),
              label: const Text('Stock Transfer'),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: invState.items.isEmpty ? null : () => HotelInventoryDialogs.showMovementDialog(context, propertyId: propertyId, state: invState, onSaved: onRefresh),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('Stock In / Out'),
            ),
          ],
        ),
      ],
    );
  }
}
