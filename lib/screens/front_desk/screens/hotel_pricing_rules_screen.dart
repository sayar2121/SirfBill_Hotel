import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../notifiers/pricing_rules_notifier.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/pricing_rules_provider.dart';
import '../widgets/pricing_rule_dialogs.dart';

class HotelPricingRulesScreen extends ConsumerStatefulWidget {
  const HotelPricingRulesScreen({super.key});

  @override
  ConsumerState<HotelPricingRulesScreen> createState() => _HotelPricingRulesScreenState();
}

class _HotelPricingRulesScreenState extends ConsumerState<HotelPricingRulesScreen> {
  int _activeTab = 0;
  DateTime _previewDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(pricingRulesProvider.notifier).ensureLoaded();
    });
  }

  String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _categoryName(List<Map<String, dynamic>> categories, String? id) {
    if (id == null || id.isEmpty) return 'All Categories';
    final match = categories.where((c) => c['id']?.toString() == id).firstOrNull;
    return (match?['name'] ?? 'Category').toString();
  }

  String _buildingName(List<Map<String, dynamic>> buildings, String? id) {
    if (id == null || id.isEmpty) return 'All Buildings';
    final match = buildings.where((b) => b['id']?.toString() == id).firstOrNull;
    return (match?['name'] ?? 'Building').toString();
  }

  @override
  Widget build(BuildContext context) {
    final ctx = ref.watch(hotelPropertyContextProvider);
    final pState = ref.watch(pricingRulesProvider);
    final notifier = ref.read(pricingRulesProvider.notifier);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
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
                        decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.sell_rounded, size: 22, color: Color(0xFF1D4ED8)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pricing Rules & Default Rates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: textPrimary)),
                          Text('Rules apply automatically to room bookings & rate previews', style: TextStyle(fontSize: 12, color: textSecondary)),
                        ],
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(onPressed: pState.loading ? null : () => notifier.loadAll(previewDate: _previewDate), icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Refresh')),
                      ElevatedButton.icon(
                        onPressed: ctx.propertyId.isEmpty
                            ? null
                            : () => showDialog<bool>(
                                  context: context,
                                  builder: (_) => PricingRuleFormDialog(
                                    propertyId: ctx.propertyId,
                                    categories: pState.categories,
                                    buildings: ctx.buildings,
                                    onSaved: () => notifier.loadAll(previewDate: _previewDate),
                                  ),
                                ),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D4ED8), foregroundColor: Colors.white),
                        icon: const Icon(Icons.add_rounded, size: 17),
                        label: const Text('Add Pricing Rule'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List.generate(3, (i) {
                  final labels = [
                    'Pricing Rules (${pState.rules.length})',
                    'Default Prices & Preview (${pState.categories.length})',
                    'Pricing History (${pState.history.length})',
                  ];
                  final sel = _activeTab == i;
                  return ChoiceChip(
                    label: Text(labels[i], style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: sel ? Colors.white : textPrimary)),
                    selected: sel,
                    selectedColor: const Color(0xFF0F172A),
                    onSelected: (_) => setState(() => _activeTab = i),
                  );
                }),
              ),
              const Divider(height: 24),
              if (pState.loading && !pState.initialized)
                const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: Center(child: CircularProgressIndicator()))
              else if (pState.error != null)
                Text(pState.error!, style: const TextStyle(color: Color(0xFFDC2626)))
              else if (_activeTab == 0)
                _buildRulesTab(ctx.propertyId, ctx.buildings, pState, notifier, borderColor, textPrimary, textSecondary)
              else if (_activeTab == 1)
                _buildDefaultPricesTab(ctx.buildings, pState, notifier, borderColor, textPrimary, textSecondary)
              else
                _buildHistoryTab(pState, borderColor, textPrimary, textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRulesTab(String propertyId, List<Map<String, dynamic>> buildings, PricingRulesState pState, PricingRulesNotifier notifier, Color borderColor, Color textPrimary, Color textSecondary) {
    if (pState.rules.isEmpty) {
      return const Padding(padding: EdgeInsets.symmetric(vertical: 32), child: Center(child: Text('No pricing rules configured yet. Click "Add Pricing Rule" to create one.')));
    }
    return Column(
      children: pState.rules.map((r) {
        final badgeColor = r.adjustmentType == 'markup'
            ? const Color(0xFFD97706)
            : (r.adjustmentType == 'flat_override' ? const Color(0xFF7C3AED) : const Color(0xFF16A34A));
        final dateRange = (r.startDate != null || r.endDate != null) ? '${r.startDate ?? '...'} → ${r.endDate ?? '...'}' : 'All Dates';
        final daysTxt = r.daysOfWeek.isEmpty ? 'Every Day' : r.daysOfWeek.join(', ');
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(r.name, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: textPrimary)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: badgeColor.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(6)),
                          child: Text(r.badgeText, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: badgeColor)),
                        ),
                        Text('Priority ${r.priority}', style: TextStyle(fontSize: 11, color: textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('${_categoryName(pState.categories, r.roomCategoryId)} • ${_buildingName(buildings, r.buildingId)} • $dateRange • $daysTxt', style: TextStyle(fontSize: 12, color: textSecondary)),
                    if (r.reason.isNotEmpty) Text('Reason: ${r.reason}', style: TextStyle(fontSize: 11.5, color: textSecondary)),
                  ],
                ),
              ),
              Switch(value: r.isActive, onChanged: (_) => notifier.toggleRule(r.id)),
              IconButton(
                tooltip: 'Edit Rule',
                onPressed: () => showDialog<bool>(
                  context: context,
                  builder: (_) => PricingRuleFormDialog(propertyId: propertyId, categories: pState.categories, buildings: buildings, existing: r, onSaved: () => notifier.loadAll(previewDate: _previewDate)),
                ),
                icon: const Icon(Icons.edit_outlined, size: 19),
              ),
              IconButton(tooltip: 'Delete Rule', onPressed: () => notifier.deleteRule(r.id), icon: const Icon(Icons.delete_outline_rounded, size: 19, color: Color(0xFFDC2626))),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDefaultPricesTab(List<Map<String, dynamic>> buildings, PricingRulesState pState, PricingRulesNotifier notifier, Color borderColor, Color textPrimary, Color textSecondary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Room Category Default Prices', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: textPrimary)),
        const SizedBox(height: 10),
        if (pState.categories.isEmpty)
          Text('No room categories found.', style: TextStyle(color: textSecondary))
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: pState.categories.map((c) {
              final id = c['id']?.toString() ?? '';
              final name = (c['name'] ?? 'Category').toString();
              final bldName = _buildingName(buildings, c['building_id']?.toString());
              final price = double.tryParse((c['base_price'] ?? '0').toString()) ?? 0;
              return Container(
                width: 245,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: textPrimary)),
                    Text(bldName, style: TextStyle(fontSize: 11, color: textSecondary)),
                    const SizedBox(height: 4),
                    Text('₹${price.toStringAsFixed(2)} / night', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1D4ED8))),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => showDialog<bool>(
                        context: context,
                        builder: (_) => EditDefaultBasePriceDialog(categoryId: id, categoryName: name, currentBasePrice: price, onSaved: () => notifier.loadAll(previewDate: _previewDate)),
                      ),
                      icon: const Icon(Icons.edit_rounded, size: 15),
                      label: const Text('Change Default Price', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        const Divider(height: 28),
        Text('Live Effective Rate Preview', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: textPrimary)),
        const SizedBox(height: 10),
        if (pState.categories.isNotEmpty)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: pState.categories.any((c) => c['id']?.toString() == pState.previewCategoryId) ? pState.previewCategoryId : pState.categories.first['id']?.toString(),
                  decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                  items: pState.categories.map((c) => DropdownMenuItem<String>(value: c['id']?.toString(), child: Text((c['name'] ?? '').toString()))).toList(),
                  onChanged: (v) => notifier.runPreview(categoryId: v, date: _previewDate),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(context: context, initialDate: _previewDate, firstDate: DateTime.now().subtract(const Duration(days: 7)), lastDate: DateTime.now().add(const Duration(days: 365)));
                  if (picked != null) {
                    setState(() => _previewDate = picked);
                    notifier.runPreview(date: picked);
                  }
                },
                icon: const Icon(Icons.calendar_today_rounded, size: 15),
                label: Text('Stay Date: ${_fmt(_previewDate)}'),
              ),
              if (pState.loadingPreview) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
            ],
          ),
        if (pState.previewResult != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
            child: Wrap(
              spacing: 18,
              runSpacing: 8,
              children: [
                Text('Default: ₹${pState.previewResult!.defaultBasePrice.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.w700, color: textSecondary)),
                Text('Effective Rate: ₹${pState.previewResult!.effectiveRate.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF16A34A))),
                Text('Adjustment: ${pState.previewResult!.adjustmentAmount >= 0 ? '+' : ''}₹${pState.previewResult!.adjustmentAmount.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.w700, color: textPrimary)),
                if (pState.previewResult!.appliedRule != null)
                  Text('Rule: ${pState.previewResult!.appliedRule!['name']}', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8))),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildHistoryTab(PricingRulesState pState, Color borderColor, Color textPrimary, Color textSecondary) {
    if (pState.history.isEmpty) {
      return const Padding(padding: EdgeInsets.symmetric(vertical: 32), child: Center(child: Text('No pricing history recorded yet.')));
    }
    return Column(
      children: pState.history.map((h) {
        final pctTxt = h.percentage != null ? ' • ${h.percentage!.toStringAsFixed(1)}% (${h.adjustmentType ?? ''})' : '';
        final priceChange = (h.previousBasePrice != null && h.newBasePrice != null) ? ' • ₹${h.previousBasePrice!.toStringAsFixed(0)} → ₹${h.newBasePrice!.toStringAsFixed(0)}' : '';
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: borderColor)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${h.action}${h.ruleName.isNotEmpty ? ' — ${h.ruleName}' : ''}$pctTxt$priceChange', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                    if (h.notes.isNotEmpty) Text(h.notes, style: TextStyle(fontSize: 12, color: textSecondary)),
                    Text('By ${h.changedByName.isNotEmpty ? h.changedByName : 'Admin'} • ${h.createdAt.split('.').first.replaceAll('T', ' ')}', style: TextStyle(fontSize: 11, color: textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
