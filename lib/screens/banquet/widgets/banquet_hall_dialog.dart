import 'dart:math' as math;
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../front_desk/models/hotel_floor_model.dart';
import '../../front_desk/services/hotel_floor_service.dart';
import '../models/banquet_models.dart';
import '../services/banquet_service.dart';
import 'banquet_amenities_selector.dart';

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
  late final TextEditingController _capacityCtrl;
  late final TextEditingController _baseRentCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _dimCtrl;
  late final TextEditingController _theaterCtrl;
  late final TextEditingController _banquetCtrl;
  late final TextEditingController _parkingCtrl;
  late final TextEditingController _descCtrl;

  late String _hallType;
  String? _buildingId;
  int? _floorNumber;
  List<HotelFloorItem> _buildingFloors = [];
  bool _loadingFloors = false;

  late List<String> _selectedAmenities;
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
    _capacityCtrl = TextEditingController(text: '${e?.capacity ?? 100}');
    _baseRentCtrl = TextEditingController(text: (e?.baseRent ?? 0).toStringAsFixed(0));
    _areaCtrl = TextEditingController(text: e?.areaSqft?.toString() ?? '');
    _dimCtrl = TextEditingController(text: e?.dimensions ?? '');
    _theaterCtrl = TextEditingController(text: e?.theaterCapacity?.toString() ?? '');
    _banquetCtrl = TextEditingController(text: e?.banquetCapacity?.toString() ?? '');
    _parkingCtrl = TextEditingController(text: e?.parkingSlots?.toString() ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');

    _hallType = _hallTypes.contains(e?.hallType) ? e!.hallType : 'Banquet Hall';
    _buildingId = e?.buildingId;
    _floorNumber = e?.floorNumber;
    _selectedAmenities = [...(e?.amenities ?? const [])];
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
    if (_buildingId != null && _buildingId!.isNotEmpty) {
      _loadFloorsForBuilding(_buildingId!);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _capacityCtrl, _baseRentCtrl, _areaCtrl, _dimCtrl,
      _theaterCtrl, _banquetCtrl, _parkingCtrl, _descCtrl,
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

  Future<void> _loadFloorsForBuilding(String buildingId) async {
    setState(() => _loadingFloors = true);
    try {
      final res = await HotelFloorService.fetchFloorsWithRooms(buildingId: buildingId);
      if (!mounted || _buildingId != buildingId) return;
      final floors = [...res.floors]..sort((a, b) => a.floorNumber.compareTo(b.floorNumber));
      setState(() {
        _buildingFloors = floors;
        _loadingFloors = false;
        if (_floorNumber != null && !floors.any((f) => f.floorNumber == _floorNumber)) {
          _floorNumber = null;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _buildingFloors = [];
        _loadingFloors = false;
      });
    }
  }

  void _onBuildingChanged(String? value) {
    setState(() {
      _buildingId = value;
      _floorNumber = null;
      _buildingFloors = [];
    });
    if (value != null && value.isNotEmpty) {
      _loadFloorsForBuilding(value);
    }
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
        'floor_number': _floorNumber,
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
        'amenities': _selectedAmenities,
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

  InputDecoration _dec(String label, String? hint, String info, {bool dense = false}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      isDense: dense,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      border: const OutlineInputBorder(),
      suffixIcon: Tooltip(
        message: info,
        child: const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF64748B)),
      ),
    );
  }

  List<DropdownMenuItem<int?>> _floorItems() {
    final items = <DropdownMenuItem<int?>>[
      const DropdownMenuItem<int?>(value: null, child: Text('Property-Wide / Any Floor')),
    ];
    for (final f in _buildingFloors) {
      final label = f.name.isNotEmpty ? 'Floor ${f.floorNumber} • ${f.name}' : 'Floor ${f.floorNumber}';
      items.add(DropdownMenuItem<int?>(value: f.floorNumber, child: Text(label)));
    }
    if (_floorNumber != null && !_buildingFloors.any((f) => f.floorNumber == _floorNumber)) {
      items.add(DropdownMenuItem<int?>(value: _floorNumber, child: Text('Floor $_floorNumber')));
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final dialogWidth = math.min(880.0, MediaQuery.sizeOf(context).width * 0.92);
    return AlertDialog(
      title: Row(
        children: [
          Expanded(
            child: Text(
              widget.existing == null ? 'Add Banquet Hall / Conference Room' : 'Edit ${widget.existing!.name}',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const Tooltip(
            message: 'Configure hall specs, building/floor placement, 40+ amenities, photos, and event pricing',
            child: Icon(Icons.info_outline_rounded, size: 19, color: Color(0xFF64748B)),
          ),
        ],
      ),
      content: SizedBox(
        width: dialogWidth,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cols2 = constraints.maxWidth >= 560 ? 2 : 1;
              final cols3 = constraints.maxWidth >= 680 ? 3 : (constraints.maxWidth >= 460 ? 2 : 1);
              final w2 = (constraints.maxWidth - (cols2 - 1) * 12) / cols2;
              final w3 = (constraints.maxWidth - (cols3 - 1) * 12) / cols3;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
                    ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 14,
                    children: [
                      SizedBox(width: w2, child: TextField(controller: _nameCtrl, decoration: _dec('Hall Name *', 'e.g. Grand Maharaja Hall', 'Official display name shown to Front Desk and on receipts'))),
                      SizedBox(
                        width: w2,
                        child: DropdownButtonFormField<String?>(
                          isExpanded: true,
                          initialValue: widget.buildings.any((b) => b['id']?.toString() == _buildingId) ? _buildingId : null,
                          decoration: _dec('Building / Level', 'Select building or Property-Wide', 'Choose Property-Wide / Any or a specific building to load its floors'),
                          items: [
                            const DropdownMenuItem<String?>(value: null, child: Text('Property-Wide / Any')),
                            ...widget.buildings.map((b) => DropdownMenuItem<String?>(value: b['id']?.toString(), child: Text((b['name'] ?? 'Building').toString()))),
                          ],
                          onChanged: _onBuildingChanged,
                        ),
                      ),
                      SizedBox(
                        width: w3,
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: _hallType,
                          decoration: _dec('Hall Type', 'Select hall category', 'Categorizes the venue in filters and availability cards'),
                          items: _hallTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                          onChanged: (v) { if (v != null) setState(() => _hallType = v); },
                        ),
                      ),
                      SizedBox(
                        width: w3,
                        child: DropdownButtonFormField<int?>(
                          isExpanded: true,
                          initialValue: _floorNumber,
                          decoration: _dec(
                            _loadingFloors ? 'Floor (Loading...)' : 'Floor Selection',
                            'Select floor or Property-Wide',
                            _buildingId == null ? 'Property-Wide selected. Pick a Building first to choose a specific building floor.' : 'Floors loaded from the selected building',
                          ),
                          items: _floorItems(),
                          onChanged: _loadingFloors ? null : (v) => setState(() => _floorNumber = v),
                        ),
                      ),
                      SizedBox(width: w3, child: TextField(controller: _capacityCtrl, keyboardType: TextInputType.number, decoration: _dec('Max Guest Capacity', 'e.g. 350', 'Maximum total guests allowed in this venue'))),
                      SizedBox(width: w3, child: TextField(controller: _baseRentCtrl, keyboardType: TextInputType.number, decoration: _dec('Base Rent (₹ / day)', null, 'Default daily hall rent when no event-specific rate is set'))),
                      SizedBox(width: w3, child: TextField(controller: _areaCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: _dec('Area (sq.ft)', 'e.g. 4500', 'Total usable floor area in square feet'))),
                      SizedBox(width: w3, child: TextField(controller: _dimCtrl, decoration: _dec('Dimensions (ft)', 'e.g. 90 x 50 ft', 'Length x Width measurements of the hall'))),
                      SizedBox(width: w3, child: TextField(controller: _theaterCtrl, keyboardType: TextInputType.number, decoration: _dec('Theater Capacity', 'e.g. 400', 'Maximum seating capacity in theater style'))),
                      SizedBox(width: w3, child: TextField(controller: _banquetCtrl, keyboardType: TextInputType.number, decoration: _dec('Banquet Capacity', 'e.g. 250', 'Maximum round-table dining capacity'))),
                      SizedBox(width: w3, child: TextField(controller: _parkingCtrl, keyboardType: TextInputType.number, decoration: _dec('Parking Slots', 'e.g. 40', 'Dedicated vehicle parking capacity for guests'))),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _descCtrl,
                    maxLines: 2,
                    decoration: _dec(
                      'Description',
                      'e.g. Pillar-free grand ballroom with pre-function lobby and bridal suite',
                      'Additional venue highlights visible to Front Desk officers',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      FilterChip(label: const Text('Catering Included'), selected: _cateringIncluded, onSelected: (v) => setState(() => _cateringIncluded = v)),
                      FilterChip(label: const Text('Outdoor / Lawn'), selected: _isOutdoor, onSelected: (v) => setState(() => _isOutdoor = v)),
                      FilterChip(label: const Text('Active'), selected: _isActive, onSelected: (v) => setState(() => _isActive = v)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  BanquetAmenitiesSelector(
                    selectedAmenities: _selectedAmenities,
                    onChanged: (next) => setState(() => _selectedAmenities = next),
                  ),
                  const SizedBox(height: 14),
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
                                  child: Image.network(BanquetHall.fullPhotoUrl(url), width: 96, height: 68, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox(width: 96, height: 68, child: Icon(Icons.broken_image_outlined))),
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
                  const SizedBox(height: 14),
                  const Row(
                    children: [
                      Text('Pricing by Event Type (₹)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      SizedBox(width: 6),
                      Tooltip(
                        message: 'Auto-populates Front Desk quotation rates when an event type is selected',
                        child: Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ..._eventTypes.map((et) {
                    final c = _eventPricingCtrls[et]!;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          SizedBox(width: 96, child: Text(et, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5))),
                          Expanded(child: TextField(controller: c.rent, keyboardType: TextInputType.number, decoration: _dec('Hall Rent (₹)', null, 'Daily hall rent for $et events', dense: true))),
                          const SizedBox(width: 8),
                          Expanded(child: TextField(controller: c.plate, keyboardType: TextInputType.number, decoration: _dec('Per Plate (₹)', null, 'Per-guest catering plate rate for $et', dense: true))),
                          const SizedBox(width: 8),
                          Expanded(child: TextField(controller: c.decor, keyboardType: TextInputType.number, decoration: _dec('Decor Base (₹)', null, 'Base decoration package rate for $et', dense: true))),
                        ],
                      ),
                    );
                  }),
                ],
              );
            },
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
