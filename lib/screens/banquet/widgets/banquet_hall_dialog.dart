import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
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
  late final TextEditingController _areaCtrl;
  late final TextEditingController _dimCtrl;
  late final TextEditingController _theaterCtrl;
  late final TextEditingController _banquetCtrl;
  late final TextEditingController _parkingCtrl;
  late final TextEditingController _amenitiesCtrl;
  late final TextEditingController _descCtrl;
  late String _hallType;
  String? _buildingId;
  bool _isActive = true;
  bool _cateringIncluded = false;
  bool _isOutdoor = false;
  bool _saving = false;
  String? _error;

  late List<String> _existingPhotos;
  final List<({Uint8List bytes, String fileName})> _newPhotos = [];
  final Map<String, ({TextEditingController rent, TextEditingController plate, TextEditingController decor})> _eventPricingCtrls = {};

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _floorCtrl = TextEditingController(text: e?.floorNumber?.toString() ?? '');
    _capacityCtrl = TextEditingController(text: '${e?.capacity ?? 100}');
    _baseRentCtrl = TextEditingController(text: (e?.baseRent ?? 0).toStringAsFixed(0));
    _areaCtrl = TextEditingController(text: e?.areaSqft?.toString() ?? '');
    _dimCtrl = TextEditingController(text: e?.dimensions ?? '');
    _theaterCtrl = TextEditingController(text: e?.theaterCapacity?.toString() ?? '');
    _banquetCtrl = TextEditingController(text: e?.banquetCapacity?.toString() ?? '');
    _parkingCtrl = TextEditingController(text: e?.parkingSlots?.toString() ?? '');
    _amenitiesCtrl = TextEditingController(text: e?.amenities.join(', ') ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _hallType = _hallTypes.contains(e?.hallType) ? e!.hallType : 'Banquet Hall';
    _buildingId = e?.buildingId;
    _isActive = e?.isActive ?? true;
    _cateringIncluded = e?.cateringIncluded ?? false;
    _isOutdoor = e?.isOutdoor ?? false;
    _existingPhotos = [...(e?.photos ?? const [])];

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
    for (final c in [
      _nameCtrl, _floorCtrl, _capacityCtrl, _baseRentCtrl, _areaCtrl, _dimCtrl,
      _theaterCtrl, _banquetCtrl, _parkingCtrl, _amenitiesCtrl, _descCtrl,
    ]) {
      c.dispose();
    }
    for (final c in _eventPricingCtrls.values) {
      c.rent.dispose();
      c.plate.dispose();
      c.decor.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
      allowMultiple: true,
      withData: true,
    );
    if (res == null) return;
    setState(() {
      for (final f in res.files) {
        if (f.bytes != null) _newPhotos.add((bytes: f.bytes!, fileName: f.name));
      }
    });
  }

  Future<void> _deleteExistingPhoto(String url) async {
    if (widget.existing == null) return;
    setState(() => _saving = true);
    try {
      final updated = await BanquetService.deleteHallPhoto(widget.existing!.id, url);
      if (!mounted) return;
      setState(() {
        _existingPhotos = updated.photos;
        _saving = false;
      });
      widget.onSaved();
    } catch (e) {
      if (!mounted) return;
      setState(() { _saving = false; _error = BanquetService.extractErrorMessage(e); });
    }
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
        'area_sqft': _areaCtrl.text.trim().isEmpty ? null : double.tryParse(_areaCtrl.text.trim()),
        'dimensions': _dimCtrl.text.trim().isEmpty ? null : _dimCtrl.text.trim(),
        'theater_capacity': int.tryParse(_theaterCtrl.text.trim()),
        'banquet_capacity': int.tryParse(_banquetCtrl.text.trim()),
        'parking_slots': int.tryParse(_parkingCtrl.text.trim()),
        'catering_included': _cateringIncluded,
        'is_outdoor': _isOutdoor,
        'pricing_by_event_type': pricing,
        'amenities': _amenitiesCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
        'description': _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        'is_active': _isActive,
      };
      final saved = widget.existing == null
          ? await BanquetService.createHall(payload)
          : await BanquetService.updateHall(widget.existing!.id, payload);
      if (_newPhotos.isNotEmpty) {
        await BanquetService.uploadHallPhotos(saved.id, _newPhotos);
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
      title: Text(widget.existing == null ? 'Add Banquet Hall / Conference Room' : 'Edit ${widget.existing!.name}'),
      content: SizedBox(
        width: 590,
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
                  SizedBox(width: 285, child: TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Hall Name *', border: OutlineInputBorder()))),
                  SizedBox(
                    width: 285,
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
                    width: 190,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _hallType,
                      decoration: const InputDecoration(labelText: 'Hall Type', border: OutlineInputBorder()),
                      items: _hallTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _hallType = v); },
                    ),
                  ),
                  SizedBox(width: 90, child: TextField(controller: _floorCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Floor #', border: OutlineInputBorder()))),
                  SizedBox(width: 120, child: TextField(controller: _capacityCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Max Capacity', border: OutlineInputBorder()))),
                  SizedBox(width: 150, child: TextField(controller: _baseRentCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Base Rent (₹)', border: OutlineInputBorder()))),
                  SizedBox(width: 135, child: TextField(controller: _areaCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Area (sq.ft)', border: OutlineInputBorder()))),
                  SizedBox(width: 145, child: TextField(controller: _dimCtrl, decoration: const InputDecoration(labelText: 'Dimensions (ft)', border: OutlineInputBorder()))),
                  SizedBox(width: 100, child: TextField(controller: _theaterCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Theater Cap', border: OutlineInputBorder()))),
                  SizedBox(width: 100, child: TextField(controller: _banquetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Banquet Cap', border: OutlineInputBorder()))),
                  SizedBox(width: 70, child: TextField(controller: _parkingCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Parking', border: OutlineInputBorder()))),
                ],
              ),
              const SizedBox(height: 10),
              TextField(controller: _amenitiesCtrl, decoration: const InputDecoration(labelText: 'Amenities (comma separated, e.g. AC, Stage, Projector)', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: _descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                children: [
                  FilterChip(label: const Text('Catering Included'), selected: _cateringIncluded, onSelected: (v) => setState(() => _cateringIncluded = v)),
                  FilterChip(label: const Text('Outdoor / Lawn'), selected: _isOutdoor, onSelected: (v) => setState(() => _isOutdoor = v)),
                  FilterChip(label: const Text('Active'), selected: _isActive, onSelected: (v) => setState(() => _isActive = v)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(child: Text('Hall Photos (.jpg, .png, .webp)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13))),
                  OutlinedButton.icon(onPressed: _saving ? null : _pickPhotos, icon: const Icon(Icons.add_a_photo_outlined, size: 16), label: const Text('Upload Photos')),
                ],
              ),
              if (_existingPhotos.isNotEmpty || _newPhotos.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ..._existingPhotos.map((url) => Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(BanquetHall.fullPhotoUrl(url), width: 88, height: 64, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox(width: 88, height: 64, child: Icon(Icons.broken_image_outlined))),
                            ),
                            Positioned(
                              top: 2,
                              right: 2,
                              child: InkWell(
                                onTap: _saving ? null : () => _deleteExistingPhoto(url),
                                child: const CircleAvatar(radius: 10, backgroundColor: Color(0xFFDC2626), child: Icon(Icons.close, size: 12, color: Colors.white)),
                              ),
                            ),
                          ],
                        )),
                    ...List.generate(_newPhotos.length, (i) => InputChip(
                          label: Text(_newPhotos[i].fileName, style: const TextStyle(fontSize: 11.5)),
                          onDeleted: () => setState(() => _newPhotos.removeAt(i)),
                        )),
                  ],
                ),
              ],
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
