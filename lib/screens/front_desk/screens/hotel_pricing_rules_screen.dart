import 'package:material_ui/material_ui.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/hotel_pricing_models.dart';
import '../services/hotel_pricing_service.dart';
import '../widgets/pricing_rule_dialogs.dart';

class HotelPricingRulesScreen extends StatefulWidget {
  const HotelPricingRulesScreen({super.key});

  @override
  State<HotelPricingRulesScreen> createState() => _HotelPricingRulesScreenState();
}

class _HotelPricingRulesScreenState extends State<HotelPricingRulesScreen> {
  int _activeTab = 0;
  bool _loading = true;
  String? _error;
  String _propertyId = '';
  List<HotelPricingRule> _rules = const [];
  List<Map<String, dynamic>> _categories = const [];
  List<Map<String, dynamic>> _buildings = const [];
  List<HotelPricingHistoryItem> _history = const [];

  String? _previewCategoryId;
  DateTime _previewDate = DateTime.now();
  PricingCalculationPreview? _previewResult;
  bool _loadingPreview = false;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_propertyId.isEmpty) {
        final propId = await HotelBuildingService.resolveDefaultPropertyId();
        final full = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propId);
        _propertyId = full?.propertyId ?? propId;
        final rawBlds = full?.data['buildings'];
        if (rawBlds is List) {
          _buildings = rawBlds.whereType<Map>().map((b) => Map<String, dynamic>.from(b)).toList();
        }
      }
      if (_propertyId.isEmpty) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final bldIds = _buildings
          .map((b) => b['id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toList();
      final results = await Future.wait([
        HotelPricingService.fetchPricingRules(propertyId: _propertyId),
        HotelPricingService.fetchRoomCategories(propertyId: _propertyId),
        HotelPricingService.fetchPricingHistory(propertyId: _propertyId),
        ...bldIds.map((bId) => HotelPricingService.fetchRoomCategories(propertyId: _propertyId, buildingId: bId)),
      ]);
      if (!mounted) return;
      final seenCatIds = <String>{};
      final mergedCats = <Map<String, dynamic>>[];
      for (final list in [
        results[1] as List<Map<String, dynamic>>,
        for (var i = 3; i < results.length; i++) results[i] as List<Map<String, dynamic>>,
      ]) {
        for (final c in list) {
          final id = c['id']?.toString() ?? '';
          if (id.isNotEmpty && seenCatIds.add(id)) {
            mergedCats.add(c);
          }
        }
      }
      setState(() {
        _rules = results[0] as List<HotelPricingRule>;
        _categories = mergedCats;
        _history = results[2] as List<HotelPricingHistoryItem>;
        _previewCategoryId ??= mergedCats.isNotEmpty ? mergedCats.first['id']?.toString() : null;
        _loading = false;
      });
      if (_previewCategoryId != null) _runPreview();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = HotelPricingService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _runPreview() async {
    if (_propertyId.isEmpty || _previewCategoryId == null) return;
    setState(() => _loadingPreview = true);
    try {
      final res = await HotelPricingService.calculateEffectiveRate(
        propertyId: _propertyId,
        categoryId: _previewCategoryId!,
        checkInDate: _fmt(_previewDate),
        checkOutDate: _fmt(_previewDate.add(const Duration(days: 1))),
      );
      if (!mounted) return;
      setState(() {
        _previewResult = res;
        _loadingPreview = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingPreview = false);
    }
  }

  String _categoryName(String? id) {
    if (id == null || id.isEmpty) return 'All Categories';
    final match = _categories.where((c) => c['id']?.toString() == id).firstOrNull;
    return (match?['name'] ?? 'Category').toString();
  }

  String _buildingName(String? id) {
    if (id == null || id.isEmpty) return 'All Buildings';
    final match = _buildings.where((b) => b['id']?.toString() == id).firstOrNull;
    return (match?['name'] ?? 'Building').toString();
  }

  @override
  Widget build(BuildContext context) {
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
                      OutlinedButton.icon(onPressed: _loading ? null : _loadAll, icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Refresh')),
                      ElevatedButton.icon(
                        onPressed: _propertyId.isEmpty
                            ? null
                            : () => showDialog<bool>(
                                  context: context,
                                  builder: (_) => PricingRuleFormDialog(
                                    propertyId: _propertyId,
                                    categories: _categories,
                                    buildings: _buildings,
                                    onSaved: _loadAll,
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
                    'Pricing Rules (${_rules.length})',
                    'Default Prices & Preview (${_categories.length})',
                    'Pricing History (${_history.length})',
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
              if (_loading)
                const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: Center(child: CircularProgressIndicator()))
              else if (_error != null)
                Text(_error!, style: const TextStyle(color: Color(0xFFDC2626)))
              else if (_activeTab == 0)
                _buildRulesTab(borderColor, textPrimary, textSecondary)
              else if (_activeTab == 1)
                _buildDefaultPricesTab(borderColor, textPrimary, textSecondary)
              else
                _buildHistoryTab(borderColor, textPrimary, textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRulesTab(Color borderColor, Color textPrimary, Color textSecondary) {
    if (_rules.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: Text('No pricing rules configured yet. Click "Add Pricing Rule" to create one.')),
      );
    }
    return Column(
      children: _rules.map((r) {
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
                    Text(
                      '${_categoryName(r.roomCategoryId)} • ${_buildingName(r.buildingId)} • $dateRange • $daysTxt',
                      style: TextStyle(fontSize: 12, color: textSecondary),
                    ),
                    if (r.reason.isNotEmpty) Text('Reason: ${r.reason}', style: TextStyle(fontSize: 11.5, color: textSecondary)),
                  ],
                ),
              ),
              Switch(
                value: r.isActive,
                onChanged: (_) async {
                  await HotelPricingService.togglePricingRule(r.id);
                  _loadAll();
                },
              ),
              IconButton(
                tooltip: 'Edit Rule',
                onPressed: () => showDialog<bool>(
                  context: context,
                  builder: (_) => PricingRuleFormDialog(
                    propertyId: _propertyId,
                    categories: _categories,
                    buildings: _buildings,
                    existing: r,
                    onSaved: _loadAll,
                  ),
                ),
                icon: const Icon(Icons.edit_outlined, size: 19),
              ),
              IconButton(
                tooltip: 'Delete Rule',
                onPressed: () async {
                  await HotelPricingService.deletePricingRule(r.id);
                  _loadAll();
                },
                icon: const Icon(Icons.delete_outline_rounded, size: 19, color: Color(0xFFDC2626)),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDefaultPricesTab(Color borderColor, Color textPrimary, Color textSecondary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Room Category Default Prices', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: textPrimary)),
        const SizedBox(height: 10),
        if (_categories.isEmpty)
          Text('No room categories found.', style: TextStyle(color: textSecondary))
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _categories.map((c) {
              final id = c['id']?.toString() ?? '';
              final name = (c['name'] ?? 'Category').toString();
              final bldName = _buildingName(c['building_id']?.toString());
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
                        builder: (_) => EditDefaultBasePriceDialog(
                          categoryId: id,
                          categoryName: name,
                          currentBasePrice: price,
                          onSaved: _loadAll,
                        ),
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
        if (_categories.isNotEmpty)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _categories.any((c) => c['id']?.toString() == _previewCategoryId)
                      ? _previewCategoryId
                      : _categories.first['id']?.toString(),
                  decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                  items: _categories
                      .map((c) => DropdownMenuItem<String>(value: c['id']?.toString(), child: Text((c['name'] ?? '').toString())))
                      .toList(),
                  onChanged: (v) {
                    setState(() => _previewCategoryId = v);
                    _runPreview();
                  },
                ),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _previewDate,
                    firstDate: DateTime.now().subtract(const Duration(days: 7)),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    setState(() => _previewDate = picked);
                    _runPreview();
                  }
                },
                icon: const Icon(Icons.calendar_today_rounded, size: 15),
                label: Text('Stay Date: ${_fmt(_previewDate)}'),
              ),
              if (_loadingPreview) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
            ],
          ),
        if (_previewResult != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1D4ED8).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Wrap(
              spacing: 18,
              runSpacing: 8,
              children: [
                Text('Default: ₹${_previewResult!.defaultBasePrice.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.w700, color: textSecondary)),
                Text('Effective Rate: ₹${_previewResult!.effectiveRate.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF16A34A))),
                Text('Adjustment: ${_previewResult!.adjustmentAmount >= 0 ? '+' : ''}₹${_previewResult!.adjustmentAmount.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.w700, color: textPrimary)),
                if (_previewResult!.appliedRule != null)
                  Text('Rule: ${_previewResult!.appliedRule!['name']}', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8))),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildHistoryTab(Color borderColor, Color textPrimary, Color textSecondary) {
    if (_history.isEmpty) {
      return const Padding(padding: EdgeInsets.symmetric(vertical: 32), child: Center(child: Text('No pricing history recorded yet.')));
    }
    return Column(
      children: _history.map((h) {
        final pctTxt = h.percentage != null ? ' • ${h.percentage!.toStringAsFixed(1)}% (${h.adjustmentType ?? ''})' : '';
        final priceChange = (h.previousBasePrice != null && h.newBasePrice != null)
            ? ' • ₹${h.previousBasePrice!.toStringAsFixed(0)} → ₹${h.newBasePrice!.toStringAsFixed(0)}'
            : '';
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
