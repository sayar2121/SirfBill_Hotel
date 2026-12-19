import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/hotel_building_model.dart';
import '../models/room_category_model.dart';
import '../services/room_category_service.dart';

class RoomCategoryFormDialog extends StatefulWidget {
  final String tenantId;
  final String propertyId;
  final String propertyName;
  final List<HotelBuilding> buildings;
  final String? initialBuildingId;
  final RoomCategoryItem? existing;
  final ValueChanged<RoomCategoryItem> onCreated;

  const RoomCategoryFormDialog({
    super.key,
    required this.tenantId,
    required this.propertyId,
    required this.propertyName,
    required this.buildings,
    this.initialBuildingId,
    this.existing,
    required this.onCreated,
  });

  @override
  State<RoomCategoryFormDialog> createState() => _RoomCategoryFormDialogState();
}

class _RoomCategoryFormDialogState extends State<RoomCategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _basePriceCtrl = TextEditingController();
  final _maxAdultsCtrl = TextEditingController(text: '2');
  final _maxChildrenCtrl = TextEditingController(text: '1');
  final _stdOccCtrl = TextEditingController(text: '2');
  final _extraBedCtrl = TextEditingController(text: '0.00');
  final _quickAmenityCtrl = TextEditingController();

  static const List<String> _defaultRoomAmenities = [
    'Bed',
    'Mattress',
    'Pillow',
    'Bedsheet',
    'Blanket',
    'Bedside Table',
    'Wardrobe',
    'Clothes Hangers',
    'Dressing Mirror',
    'Chair',
    'Table',
    'Curtains',
    'Dustbin',
    'Air Conditioner',
    'Ceiling Fan',
    'Television',
    'TV Remote',
    'Wi-Fi',
    'Telephone',
    'Electric Kettle',
    'Tea Cups',
    'Drinking Glasses',
    'Bottled Water',
    'Attached Bathroom',
    'Western Toilet',
    'Wash Basin',
    'Shower',
    'Hot Water',
    'Bath Soap',
    'Shampoo',
    'Hand Wash',
    'Toilet Paper',
    'Bath Towel',
    'Hand Towel',
    'Bathroom Mirror',
    'Toilet Brush',
    'Room Slippers',
    'Laundry Bag',
    'Luggage Rack',
    'Reading Light',
  ];

  String? _selectedBuildingId;
  List<HotelAmenityItem> _availableAmenities = const [];
  final Set<String> _selectedAmenities = <String>{};
  final List<({Uint8List bytes, String fileName})> _photos = [];

  bool _loadingAmenities = false;
  bool _addingAmenity = false;
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _selectedBuildingId = widget.existing?.buildingId ?? widget.initialBuildingId;
    final ex = widget.existing;
    if (ex != null) {
      _nameCtrl.text = ex.name;
      _basePriceCtrl.text = ex.basePrice.toStringAsFixed(0);
      _stdOccCtrl.text = ex.standardOccupancy.toString();
      _extraBedCtrl.text = ex.extraBedCharge.toStringAsFixed(0);
      _selectedAmenities.addAll(ex.amenities);
    }
    if (widget.propertyId.trim().isNotEmpty) {
      _loadAmenities();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _basePriceCtrl.dispose();
    _maxAdultsCtrl.dispose();
    _maxChildrenCtrl.dispose();
    _stdOccCtrl.dispose();
    _extraBedCtrl.dispose();
    _quickAmenityCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAmenities() async {
    setState(() => _loadingAmenities = true);
    try {
      final list = await RoomCategoryService.fetchAmenities(propertyId: widget.propertyId);
      if (!mounted) return;
      final existingNames = list.map((e) => e.name.toLowerCase()).toSet();
      final merged = [
        ...list,
        for (final name in _defaultRoomAmenities)
          if (!existingNames.contains(name.toLowerCase()))
            HotelAmenityItem(id: name, name: name, category: 'Room'),
      ];
      setState(() {
        _availableAmenities = merged;
        _loadingAmenities = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _availableAmenities = _defaultRoomAmenities
            .map((name) => HotelAmenityItem(id: name, name: name, category: 'Room'))
            .toList();
        _loadingAmenities = false;
      });
    }
  }

  Future<void> _quickAddAmenity() async {
    final name = _quickAmenityCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _addingAmenity = true;
      _errorText = null;
    });
    try {
      final created = await RoomCategoryService.createAmenity(
        propertyId: widget.propertyId,
        name: name,
      );
      if (!mounted) return;
      setState(() {
        _availableAmenities = [..._availableAmenities, created];
        _selectedAmenities.add(created.name);
        _quickAmenityCtrl.clear();
        _addingAmenity = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _addingAmenity = false;
        _errorText = RoomCategoryService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _pickPhotos() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
      withData: true,
    );
    if (result == null) return;
    setState(() {
      for (final f in result.files) {
        if (f.bytes != null) {
          _photos.add((bytes: f.bytes!, fileName: f.name));
        }
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    final mergedAmenities = _selectedAmenities.toList();

    try {
      final ex = widget.existing;
      final saved = ex != null
          ? await RoomCategoryService.updateRoomCategory(
              categoryId: ex.id,
              name: _nameCtrl.text.trim(),
              buildingId: _selectedBuildingId,
              basePrice: _basePriceCtrl.text.trim(),
              maxOccupancy: (int.tryParse(_maxAdultsCtrl.text.trim()) ?? 2) +
                  (int.tryParse(_maxChildrenCtrl.text.trim()) ?? 1),
              standardOccupancy: int.tryParse(_stdOccCtrl.text.trim()) ?? 2,
              extraBedCharge: _extraBedCtrl.text.trim(),
              amenities: mergedAmenities,
              photos: _photos,
            )
          : await RoomCategoryService.createRoomCategory(
              tenantId: widget.tenantId,
              propertyId: widget.propertyId,
              buildingId: _selectedBuildingId,
              name: _nameCtrl.text.trim(),
              basePrice: _basePriceCtrl.text.trim(),
              maxAdults: int.tryParse(_maxAdultsCtrl.text.trim()) ?? 2,
              maxChildren: int.tryParse(_maxChildrenCtrl.text.trim()) ?? 1,
              standardOccupancy: int.tryParse(_stdOccCtrl.text.trim()) ?? 2,
              extraBedCharge: _extraBedCtrl.text.trim(),
              amenities: mergedAmenities,
              photos: _photos,
            );
      if (!mounted) return;
      widget.onCreated(saved);
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorText = RoomCategoryService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: borderColor)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 760),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
              child: Row(
                children: [
                  const Icon(Icons.category_rounded, color: Color(0xFF1E3A8A)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.existing != null ? 'Edit Room Category' : 'Add Room Category',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: textPrimary),
                    ),
                  ),
                  IconButton(
                    onPressed: _isSubmitting ? null : () => Navigator.pop(context, false),
                    icon: Icon(Icons.close_rounded, color: textSecondary),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: borderColor),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_errorText != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC2626).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFDC2626).withValues(alpha: 0.35)),
                          ),
                          child: Text(_errorText!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (widget.propertyName.trim().isNotEmpty) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: borderColor),
                          ),
                          child: Text(
                            'Property: ${widget.propertyName.trim()}',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textPrimary),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      DropdownButtonFormField<String?>(
                        initialValue: _selectedBuildingId,
                        dropdownColor: cardBg,
                        style: TextStyle(fontSize: 13.5, color: textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Category Scope',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                        items: [
                          const DropdownMenuItem<String?>(value: null, child: Text('Property-level (all buildings)')),
                          ...widget.buildings.map(
                            (b) => DropdownMenuItem<String?>(value: b.id, child: Text('Building: ${b.name} (${b.code})')),
                          ),
                        ],
                        onChanged: (v) => setState(() => _selectedBuildingId = v),
                      ),
                      const SizedBox(height: 12),
                      _twoCol(
                        _field(_nameCtrl, 'Category Name *', hint: 'e.g. Deluxe King', maxLength: 100, textPrimary: textPrimary, validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null),
                        _field(_basePriceCtrl, 'Base Price (per night) *', hint: '3500.00', decimal: true, textPrimary: textPrimary, validator: (v) {
                          final n = double.tryParse(v?.trim() ?? '');
                          return (n == null || n < 0) ? 'Enter a valid price' : null;
                        }),
                      ),
                      const SizedBox(height: 12),
                      _twoCol(
                        _field(_maxAdultsCtrl, 'Max Adults', digitsOnly: true, textPrimary: textPrimary),
                        _field(_maxChildrenCtrl, 'Max Children', digitsOnly: true, textPrimary: textPrimary),
                      ),
                      const SizedBox(height: 12),
                      _twoCol(
                        _field(_stdOccCtrl, 'Standard Occupancy', digitsOnly: true, textPrimary: textPrimary),
                        _field(_extraBedCtrl, 'Extra Bed Charge', hint: '0.00', decimal: true, textPrimary: textPrimary),
                      ),
                      const SizedBox(height: 14),
                      Text('Room Amenities', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textPrimary)),
                      const SizedBox(height: 8),
                      if (_loadingAmenities)
                        const Padding(padding: EdgeInsets.symmetric(vertical: 6), child: LinearProgressIndicator(minHeight: 2))
                      else if (_availableAmenities.isNotEmpty) ...[
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _availableAmenities.map((a) {
                            final sel = _selectedAmenities.contains(a.name);
                            return FilterChip(
                              label: Text(a.name, style: const TextStyle(fontSize: 12)),
                              selected: sel,
                              onSelected: (checked) => setState(() {
                                if (checked) {
                                  _selectedAmenities.add(a.name);
                                } else {
                                  _selectedAmenities.remove(a.name);
                                }
                              }),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 10),
                      ],
                      Row(
                        children: [
                          Expanded(child: _field(_quickAmenityCtrl, 'Quick-add Room Amenity', hint: 'e.g. Jacuzzi', textPrimary: textPrimary)),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: _addingAmenity ? null : _quickAddAmenity,
                            icon: _addingAmenity
                                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Icon(Icons.add_rounded, size: 16),
                            label: const Text('Add'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text('Category Photos (.jpg, .jpeg, .png, .webp)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textPrimary)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _isSubmitting ? null : _pickPhotos,
                            icon: const Icon(Icons.add_photo_alternate_outlined, size: 17),
                            label: const Text('Select Photos'),
                          ),
                          if (_photos.isNotEmpty)
                            Text('${_photos.length} selected', style: TextStyle(fontSize: 12, color: textSecondary)),
                        ],
                      ),
                      if (_photos.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(_photos.length, (i) {
                            return Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.memory(_photos[i].bytes, width: 64, height: 64, fit: BoxFit.cover),
                                ),
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: InkWell(
                                    onTap: _isSubmitting ? null : () => setState(() => _photos.removeAt(i)),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                      child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Divider(height: 1, color: borderColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: _isSubmitting ? null : () => Navigator.pop(context, false), child: const Text('Cancel')),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: _isSubmitting
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.add_rounded, size: 17),
                    label: Text(_isSubmitting ? 'Creating...' : 'Create Category'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _twoCol(Widget left, Widget right) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 460) {
          return Column(children: [left, const SizedBox(height: 12), right]);
        }
        return Row(children: [Expanded(child: left), const SizedBox(width: 12), Expanded(child: right)]);
      },
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label, {
    String? hint,
    int? maxLength,
    bool digitsOnly = false,
    bool decimal = false,
    required Color textPrimary,
    FormFieldValidator<String>? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      maxLength: maxLength,
      validator: validator,
      keyboardType: decimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : (digitsOnly ? TextInputType.number : TextInputType.text),
      inputFormatters: digitsOnly
          ? [FilteringTextInputFormatter.digitsOnly]
          : (decimal ? [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))] : null),
      style: TextStyle(fontSize: 13.5, color: textPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        counterText: '',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}
