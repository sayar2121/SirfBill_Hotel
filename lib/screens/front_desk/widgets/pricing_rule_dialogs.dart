import 'package:material_ui/material_ui.dart';
import '../models/hotel_pricing_models.dart';
import '../services/hotel_pricing_service.dart';

class PricingRuleFormDialog extends StatefulWidget {
  final String propertyId;
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> buildings;
  final HotelPricingRule? existing;
  final VoidCallback onSaved;

  const PricingRuleFormDialog({
    super.key,
    required this.propertyId,
    required this.categories,
    required this.buildings,
    this.existing,
    required this.onSaved,
  });

  @override
  State<PricingRuleFormDialog> createState() => _PricingRuleFormDialogState();
}

class _PricingRuleFormDialogState extends State<PricingRuleFormDialog> {
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  late TextEditingController _nameCtrl;
  late TextEditingController _reasonCtrl;
  late TextEditingController _pctCtrl;
  late TextEditingController _flatCtrl;
  late TextEditingController _priorityCtrl;
  String _adjustmentType = 'discount';
  String? _categoryId;
  String? _buildingId;
  DateTime? _startDate;
  DateTime? _endDate;
  final Set<String> _days = {};
  bool _isActive = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _reasonCtrl = TextEditingController(text: e?.reason ?? '');
    _pctCtrl = TextEditingController(text: e != null ? e.percentage.toString() : '10');
    _flatCtrl = TextEditingController(text: e?.flatOverride?.toString() ?? '');
    _priorityCtrl = TextEditingController(text: '${e?.priority ?? 10}');
    _adjustmentType = e?.adjustmentType ?? 'discount';
    _categoryId = e?.roomCategoryId;
    _buildingId = e?.buildingId;
    _startDate = e?.startDate != null ? DateTime.tryParse(e!.startDate!) : null;
    _endDate = e?.endDate != null ? DateTime.tryParse(e!.endDate!) : null;
    if (e != null) _days.addAll(e.daysOfWeek);
    _isActive = e?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _reasonCtrl.dispose();
    _pctCtrl.dispose();
    _flatCtrl.dispose();
    _priorityCtrl.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Rule name is required.');
      return;
    }
    if (_adjustmentType == 'flat_override' && _flatCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Flat override amount is required.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final payload = <String, dynamic>{
        'property_id': widget.propertyId,
        'name': _nameCtrl.text.trim(),
        'reason': _reasonCtrl.text.trim().isEmpty ? null : _reasonCtrl.text.trim(),
        'building_id': _buildingId,
        'room_category_id': _categoryId,
        'adjustment_type': _adjustmentType,
        'percentage': _adjustmentType == 'flat_override' ? '0.00' : (_pctCtrl.text.trim().isEmpty ? '0.00' : _pctCtrl.text.trim()),
        'flat_override': _adjustmentType == 'flat_override' ? _flatCtrl.text.trim() : null,
        'start_date': _startDate != null ? _fmt(_startDate!) : null,
        'end_date': _endDate != null ? _fmt(_endDate!) : null,
        'days_of_week': _days.toList(),
        'priority': int.tryParse(_priorityCtrl.text.trim()) ?? 10,
        'is_active': _isActive,
      };
      if (widget.existing == null) {
        await HotelPricingService.createPricingRule(payload);
      } else {
        await HotelPricingService.updatePricingRule(widget.existing!.id, payload);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
      widget.onSaved();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = HotelPricingService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add Pricing Rule' : 'Edit Pricing Rule'),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
                ),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Rule Name * (e.g. Winter 15% Off)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _reasonCtrl,
                decoration: const InputDecoration(labelText: 'Reason / Notes', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: widget.categories.any((c) => c['id']?.toString() == _categoryId) ? _categoryId : null,
                      decoration: const InputDecoration(labelText: 'Room Category', border: OutlineInputBorder()),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('All Categories')),
                        ...widget.categories.map((c) => DropdownMenuItem<String?>(
                              value: c['id']?.toString(),
                              child: Text((c['name'] ?? 'Category').toString()),
                            )),
                      ],
                      onChanged: (v) => setState(() => _categoryId = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: widget.buildings.any((b) => b['id']?.toString() == _buildingId) ? _buildingId : null,
                      decoration: const InputDecoration(labelText: 'Building', border: OutlineInputBorder()),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('All Buildings')),
                        ...widget.buildings.map((b) => DropdownMenuItem<String?>(
                              value: b['id']?.toString(),
                              child: Text((b['name'] ?? 'Building').toString()),
                            )),
                      ],
                      onChanged: (v) => setState(() => _buildingId = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _adjustmentType,
                      decoration: const InputDecoration(labelText: 'Adjustment Type', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'discount', child: Text('Discount (%)')),
                        DropdownMenuItem(value: 'markup', child: Text('Markup (%)')),
                        DropdownMenuItem(value: 'flat_override', child: Text('Flat Override (₹)')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _adjustmentType = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _adjustmentType == 'flat_override'
                        ? TextField(
                            controller: _flatCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'Flat Rate (₹) *', border: OutlineInputBorder()),
                          )
                        : TextField(
                            controller: _pctCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'Percentage (%) *', border: OutlineInputBorder()),
                          ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 85,
                    child: TextField(
                      controller: _priorityCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Priority', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _startDate ?? DateTime.now(),
                        firstDate: DateTime.now().subtract(const Duration(days: 30)),
                        lastDate: DateTime.now().add(const Duration(days: 730)),
                      );
                      if (picked != null) setState(() => _startDate = picked);
                    },
                    icon: const Icon(Icons.date_range_rounded, size: 16),
                    label: Text(_startDate == null ? 'Start Date (Optional)' : 'From: ${_fmt(_startDate!)}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _endDate ?? (_startDate ?? DateTime.now()),
                        firstDate: _startDate ?? DateTime.now().subtract(const Duration(days: 30)),
                        lastDate: DateTime.now().add(const Duration(days: 730)),
                      );
                      if (picked != null) setState(() => _endDate = picked);
                    },
                    icon: const Icon(Icons.event_rounded, size: 16),
                    label: Text(_endDate == null ? 'End Date (Optional)' : 'To: ${_fmt(_endDate!)}'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text('Days of Week (empty = every day)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _weekdays.map((d) {
                  final sel = _days.contains(d);
                  return FilterChip(
                    label: Text(d, style: const TextStyle(fontSize: 11.5)),
                    selected: sel,
                    onSelected: (v) => setState(() => v ? _days.add(d) : _days.remove(d)),
                  );
                }).toList(),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Rule Active', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context, false), child: const Text('Cancel')),
        ElevatedButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving...' : 'Save Rule')),
      ],
    );
  }
}

class EditDefaultBasePriceDialog extends StatefulWidget {
  final String categoryId;
  final String categoryName;
  final double currentBasePrice;
  final VoidCallback onSaved;

  const EditDefaultBasePriceDialog({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.currentBasePrice,
    required this.onSaved,
  });

  @override
  State<EditDefaultBasePriceDialog> createState() => _EditDefaultBasePriceDialogState();
}

class _EditDefaultBasePriceDialogState extends State<EditDefaultBasePriceDialog> {
  late TextEditingController _priceCtrl;
  final _reasonCtrl = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _priceCtrl = TextEditingController(text: widget.currentBasePrice.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _priceCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final val = double.tryParse(_priceCtrl.text.trim());
    if (val == null || val < 0) {
      setState(() => _error = 'Enter a valid non-negative price.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await HotelPricingService.updateCategoryBasePrice(
        categoryId: widget.categoryId,
        basePrice: val.toStringAsFixed(2),
        reason: _reasonCtrl.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
      widget.onSaved();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = HotelPricingService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Default Price — ${widget.categoryName}'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
              ),
            TextField(
              controller: _priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Default Base Price (₹) *', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _reasonCtrl,
              decoration: const InputDecoration(labelText: 'Reason (e.g. Seasonal base rate revision)', border: OutlineInputBorder()),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context, false), child: const Text('Cancel')),
        ElevatedButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Updating...' : 'Update Price')),
      ],
    );
  }
}
