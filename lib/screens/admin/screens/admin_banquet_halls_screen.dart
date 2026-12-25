import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/banquet_provider.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../../../widgets/search_and_filter_bar.dart';
import '../../banquet/models/banquet_models.dart';
import '../../banquet/services/banquet_service.dart';
import '../../banquet/widgets/banquet_hall_card.dart';
import '../../banquet/widgets/banquet_hall_detail_panel.dart';
import '../../banquet/widgets/banquet_hall_dialog.dart';
import '../../banquet/widgets/banquet_package_detail_panel.dart';
import '../../banquet/widgets/banquet_package_dialog.dart';

class AdminBanquetHallsScreen extends ConsumerStatefulWidget {
  const AdminBanquetHallsScreen({super.key});

  @override
  ConsumerState<AdminBanquetHallsScreen> createState() => _AdminBanquetHallsScreenState();
}

class _AdminBanquetHallsScreenState extends ConsumerState<AdminBanquetHallsScreen> {
  int _tab = 0;
  String _search = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(banquetProvider.notifier).ensureLoaded();
    });
  }

  Future<void> _deletePackage(BanquetPackage p) async {
    try {
      await BanquetService.deletePackage(p.id);
      if (mounted) ref.read(banquetProvider.notifier).loadAll();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(BanquetService.extractErrorMessage(e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctx = ref.watch(hotelPropertyContextProvider);
    final bState = ref.watch(banquetProvider);
    final notifier = ref.read(banquetProvider.notifier);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final subBg = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);

    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final q = _search.trim().toLowerCase();
    final filteredHalls = bState.halls.where((h) => q.isEmpty || h.name.toLowerCase().contains(q) || h.hallType.toLowerCase().contains(q) || h.buildingName.toLowerCase().contains(q)).toList();
    final filteredPackages = bState.packages.where((p) => q.isEmpty || p.name.toLowerCase().contains(q) || p.category.toLowerCase().contains(q)).toList();
    final tabLabels = ['Halls & Conference Rooms (${bState.halls.length})', 'Packages & Rentals (${bState.packages.length})'];

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 14 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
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
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: const Color(0xFF1E3A8A).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.villa_rounded, size: 22, color: Color(0xFF1E3A8A)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Banquet Halls & Packages', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textPrimary)),
                          Text('Manage halls, photos, pricing & packages/rentals', style: TextStyle(fontSize: 12.5, color: textSecondary)),
                        ],
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (_tab == 0 && ctx.buildings.isNotEmpty)
                        SizedBox(
                          width: 180,
                          child: DropdownButtonFormField<String?>(
                            isExpanded: true,
                            initialValue: ctx.buildings.any((b) => b['id']?.toString() == bState.selectedBuildingId) ? bState.selectedBuildingId : null,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: cardBg,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                            ),
                            items: [
                              const DropdownMenuItem<String?>(value: null, child: Text('All Buildings', overflow: TextOverflow.ellipsis)),
                              ...ctx.buildings.map((b) => DropdownMenuItem<String?>(value: b['id']?.toString(), child: Text((b['name'] ?? 'Building').toString(), overflow: TextOverflow.ellipsis))),
                            ],
                            onChanged: notifier.setBuilding,
                          ),
                        ),
                      OutlinedButton.icon(onPressed: notifier.loadAll, icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Refresh')),
                      ElevatedButton.icon(
                        onPressed: ctx.propertyId.isEmpty
                            ? null
                            : () => showDialog<void>(
                                  context: context,
                                  builder: (_) => _tab == 0
                                      ? BanquetHallDialog(propertyId: ctx.propertyId, buildings: ctx.buildings, onSaved: notifier.loadAll)
                                      : BanquetPackageDialog(propertyId: ctx.propertyId, onSaved: notifier.loadAll),
                                ),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
                        icon: const Icon(Icons.add_rounded, size: 17),
                        label: Text(_tab == 0 ? 'Add Banquet Hall' : 'Add Package / Rental'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SearchAndFilterBar(
              searchHint: _tab == 0 ? 'Search halls by name, type, building...' : 'Search packages by name, category...',
              onSearchChanged: (v) => setState(() => _search = v),
              filters: tabLabels,
              selectedFilter: tabLabels[_tab],
              onFilterChanged: (f) => setState(() => _tab = f == tabLabels[0] ? 0 : 1),
              cardBg: cardBg,
              borderColor: borderColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
            const SizedBox(height: 16),
            if (bState.loading && bState.halls.isEmpty && bState.packages.isEmpty)
              const AppCardGridSkeleton(count: 6, cardHeight: 320, hasImage: true)
            else if (bState.error != null)
              Text(bState.error!, style: const TextStyle(color: Color(0xFFDC2626)))
            else if (_tab == 0)
              _buildHallsGrid(filteredHalls, ctx.propertyId, ctx.buildings, notifier.loadAll, cardBg, borderColor, subBg)
            else
              _buildPackagesGrid(filteredPackages, ctx.propertyId, notifier.loadAll, cardBg, borderColor),
          ],
        ),
      ),
    );
  }

  Widget _buildHallsGrid(List<BanquetHall> items, String propertyId, List<Map<String, dynamic>> buildings, VoidCallback onMutated, Color cardBg, Color borderColor, Color subBg) {
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(36),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
        child: const Center(child: Text('No banquet halls configured yet. Click "Add Banquet Hall" to create one.')),
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final cols = w >= 1120 ? 3 : (w >= 700 ? 2 : 1);
        final cardW = (w - 14 * (cols - 1)) / cols;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: items.map((h) => SizedBox(
                width: cardW,
                child: BanquetHallCard(
                  hall: h,
                  cardBg: cardBg,
                  borderColor: borderColor,
                  subBg: subBg,
                  onTap: () => showBanquetHallDetailPanel(
                    context: context,
                    hall: h,
                    propertyId: propertyId,
                    buildings: buildings,
                    canEdit: true,
                    onMutated: onMutated,
                  ),
                ),
              )).toList(),
        );
      },
    );
  }

  Widget _buildPackagesGrid(List<BanquetPackage> items, String propertyId, VoidCallback onMutated, Color cardBg, Color borderColor) {
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(36),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
        child: const Center(child: Text('No packages or rentals configured yet.')),
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final cols = w >= 1120 ? 3 : (w >= 700 ? 2 : 1);
        final cardW = (w - 14 * (cols - 1)) / cols;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: items.map((p) => SizedBox(
                width: cardW,
                height: 152,
                child: InkWell(
                  onTap: () => showBanquetPackageDetailPanel(
                    context: context,
                    package: p,
                    propertyId: propertyId,
                    canEdit: true,
                    onMutated: onMutated,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5))),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              onPressed: () => showDialog<void>(context: context, builder: (_) => BanquetPackageDialog(propertyId: propertyId, existing: p, onSaved: onMutated)),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFDC2626)),
                              onPressed: () => _deletePackage(p),
                            ),
                          ],
                        ),
                        Text(
                          '${p.category}${p.eventType != null && p.eventType!.isNotEmpty ? ' • ${p.eventType}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 4),
                        Text('₹${p.price.toStringAsFixed(0)} / ${p.unit}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF16A34A))),
                        const Spacer(),
                        Text(
                          p.description.isNotEmpty ? p.description : 'No description provided',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.5, color: p.description.isNotEmpty ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ),
                ),
              )).toList(),
        );
      },
    );
  }
}
