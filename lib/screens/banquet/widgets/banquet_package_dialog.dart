import 'package:material_ui/material_ui.dart';
import '../models/banquet_models.dart';
import '../services/banquet_service.dart';

class BanquetPackageDialog extends StatefulWidget {
  final String propertyId;
  final BanquetPackage? existing;
  final VoidCallback onSaved;

  const BanquetPackageDialog({
    super.key,
    required this.propertyId,
    this.existing,
    required this.onSaved,
  });

  @override
  State<BanquetPackageDialog> createState() => _BanquetPackageDialogState();
}

class _BanquetPackageDialogState extends State<BanquetPackageDialog> {
  static const _categories = ['Catering', 'Decoration', 'Rental', 'AV', 'Additional'];
  static const _units = ['flat', 'per_plate', 'per_day', 'per_hour'];

  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _eventTypeCtrl;
  late String _category;
  late String _unit;
  bool _isActive = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _priceCtrl = TextEditingController(text: (e?.price ?? 0).toStringAsFixed(0));
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _eventTypeCtrl = TextEditingController(text: e?.eventType ?? '');
    _category = _categories.contains(e?.category) ? e!.category : 'Catering';
    _unit = _units.contains(e?.unit) ? e!.unit : 'flat';
    _isActive = e?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    _eventTypeCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Package name is required.');
      return;
    }
    setState(() { _saving = true; _error = null; });
    try {
      final payload = <String, dynamic>{
        if (widget.existing == null) 'property_id': widget.propertyId,
        'name': _nameCtrl.text.trim(),
        'category': _category,
        'event_type': _eventTypeCtrl.text.trim().isEmpty ? null : _eventTypeCtrl.text.trim(),
        'price': _priceCtrl.text.trim().isEmpty ? '0.00' : _priceCtrl.text.trim(),
        'unit': _unit,
        'description': _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        'is_active': _isActive,
      };
      if (widget.existing == null) {
        await BanquetService.createPackage(payload);
      } else {
        await BanquetService.updatePackage(widget.existing!.id, payload);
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
      title: Text(widget.existing == null ? 'Add Package / Rental' : 'Edit ${widget.existing!.name}'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_error != null)
                Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5))),
              TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Package Name *', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                      items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _category = v); },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _unit,
                      decoration: const InputDecoration(labelText: 'Unit', border: OutlineInputBorder()),
                      items: _units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _unit = v); },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: _priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price (₹) *', border: OutlineInputBorder()))),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(controller: _eventTypeCtrl, decoration: const InputDecoration(labelText: 'Event Type (Optional)', border: OutlineInputBorder()))),
                ],
              ),
              const SizedBox(height: 10),
              TextField(controller: _descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder())),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Active'), value: _isActive, onChanged: (v) => setState(() => _isActive = v)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving...' : 'Save Package')),
      ],
    );
  }
}
