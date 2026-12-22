import 'package:material_ui/material_ui.dart';
import '../models/banquet_models.dart';
import '../services/banquet_service.dart';

class BanquetHallDialog extends StatefulWidget {
  final String propertyId;
  final List<Map<String, dynamic>> buildings;
  final BanquetHall? existing;
  final VoidCallback onSaved;

  const BanquetHallDialog({
    super.key,
    required this.propertyId,
    required this.buildings,
    this.existing,
    required this.onSaved,
  });

  @override
  State<BanquetHallDialog> createState() => _BanquetHallDialogState();
}

class _BanquetHallDialogState extends State<BanquetHallDialog> {
  static const _hallTypes = ['Banquet Hall', 'Conference Room', 'Lawn & Hall', 'Boardroom'];
  static const _eventTypes = ['Wedding', 'Corporate', 'Birthday', 'Anniversary'];

  late final TextEditingController _nameCtrl;
  late final TextEditingController _floorCtrl;
  late final TextEditingController _capacityCtrl;
  late final TextEditingController _baseRentCtrl;
  late final TextEditingController _amenitiesCtrl;
  late final TextEditingController _descCtrl;
  late String _hallType;
  String? _buildingId;
  bool _isActive = true;
  bool _saving = false;
  String? _error;

  final Map<String, ({TextEditingController rent, TextEditingController plate, TextEditingController decor})> _eventPricingCtrls = {};

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _floorCtrl = TextEditingController(text: e?.floorNumber?.toString() ?? '');
    _capacityCtrl = TextEditingController(text: '${e?.capacity ?? 100}');
    _baseRentCtrl = TextEditingController(text: (e?.baseRent ?? 0).toStringAsFixed(0));
    _amenitiesCtrl = TextEditingController(text: e?.amenities.join(', ') ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _hallType = _hallTypes.contains(e?.hallType) ? e!.hallType : 'Banquet Hall';
    _buildingId = e?.buildingId;
    _isActive = e?.isActive ?? true;

    for (final et in _eventTypes) {
      final p = e?.pricingByEventType[et];
      _eventPricingCtrls[et] = (
        rent: TextEditingController(text: p?['hall_rent']?.toStringAsFixed(0) ?? ''),
        plate: TextEditingController(text: p?['per_plate']?.toStringAsFixed(0) ?? ''),
        decor: TextEditingController(text: p?['decoration_base']?.toStringAsFixed(0) ?? ''),
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _floorCtrl.dispose();
    _capacityCtrl.dispose();
    _baseRentCtrl.dispose();
    _amenitiesCtrl.dispose();
    _descCtrl.dispose();
    for (final c in _eventPricingCtrls.values) {
      c.rent.dispose();
      c.plate.dispose();
      c.decor.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Hall name is required.');
      return;
    }
    setState(() { _saving = true; _error = null; });
    try {
      final pricing = <String, Map<String, num>>{};
      _eventPricingCtrls.forEach((et, ctrls) {
        final r = double.tryParse(ctrls.rent.text.trim());
        final p = double.tryParse(ctrls.plate.text.trim());
        final d = double.tryParse(ctrls.decor.text.trim());
        if (r != null || p != null || d != null) {
          pricing[et] = {
            if (r != null) 'hall_rent': r,
            if (p != null) 'per_plate': p,
            if (d != null) 'decoration_base': d,
          };
        }
      });

      final payload = <String, dynamic>{
        if (widget.existing == null) 'property_id': widget.propertyId,
        'building_id': _buildingId,
        'name': _nameCtrl.text.trim(),
        'hall_type': _hallType,
        'floor_number': int.tryParse(_floorCtrl.text.trim()),
        'capacity': int.tryParse(_capacityCtrl.text.trim()) ?? 100,
        'base_rent': _baseRentCtrl.text.trim().isEmpty ? '0.00' : _baseRentCtrl.text.trim(),
        'pricing_by_event_type': pricing,
        'amenities': _amenitiesCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
        'description': _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        'is_active': _isActive,
      };
      if (widget.existing == null) {
        await BanquetService.createHall(payload);
      } else {
        await BanquetService.updateHall(widget.existing!.id, payload);
      }
      if (!mounted) return;
      Navigator.pop(context);
      widget.onSaved();
    } catch (e) {
      if (!mounted) return;
      setState(() { _saving = false; _error = BanquetService.extractErrorMessage(e); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add Hall / Conference Room' : 'Edit ${widget.existing!.name}'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null)
                Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5))),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(width: 270, child: TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Hall Name *', border: OutlineInputBorder()))),
                  SizedBox(
                    width: 270,
                    child: DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: widget.buildings.any((b) => b['id']?.toString() == _buildingId) ? _buildingId : null,
                      decoration: const InputDecoration(labelText: 'Building', border: OutlineInputBorder()),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('Property-Wide / Any')),
                        ...widget.buildings.map((b) => DropdownMenuItem<String?>(value: b['id']?.toString(), child: Text((b['name'] ?? 'Building').toString()))),
                      ],
                      onChanged: (v) => setState(() => _buildingId = v),
                    ),
                  ),
                  SizedBox(
                    width: 185,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _hallType,
                      decoration: const InputDecoration(labelText: 'Hall Type', border: OutlineInputBorder()),
                      items: _hallTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _hallType = v); },
                    ),
                  ),
                  SizedBox(width: 110, child: TextField(controller: _floorCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Floor #', border: OutlineInputBorder()))),
                  SizedBox(width: 115, child: TextField(controller: _capacityCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Capacity', border: OutlineInputBorder()))),
                  SizedBox(width: 120, child: TextField(controller: _baseRentCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Base Rent (₹)', border: OutlineInputBorder()))),
                ],
              ),
              const SizedBox(height: 10),
              TextField(controller: _amenitiesCtrl, decoration: const InputDecoration(labelText: 'Amenities (comma separated)', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: _descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              const Text('Pricing by Event Type (₹)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              const SizedBox(height: 6),
              ..._eventTypes.map((et) {
                final c = _eventPricingCtrls[et]!;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(width: 92, child: Text(et, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5))),
                      Expanded(child: TextField(controller: c.rent, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Hall Rent', isDense: true, border: OutlineInputBorder()))),
                      const SizedBox(width: 6),
                      Expanded(child: TextField(controller: c.plate, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Per Plate', isDense: true, border: OutlineInputBorder()))),
                      const SizedBox(width: 6),
                      Expanded(child: TextField(controller: c.decor, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Decor Base', isDense: true, border: OutlineInputBorder()))),
                    ],
                  ),
                );
              }),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Active'), value: _isActive, onChanged: (v) => setState(() => _isActive = v)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving...' : 'Save Hall')),
      ],
    );
  }
}
