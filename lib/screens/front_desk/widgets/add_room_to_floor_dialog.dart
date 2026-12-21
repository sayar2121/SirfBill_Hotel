import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../models/hotel_floor_model.dart';
import '../services/hotel_floor_room_service.dart';

class AddRoomToFloorDialog extends StatefulWidget {
  final HotelFloorItem floor;
  final String buildingLabel;
  final VoidCallback onRoomCreated;

  const AddRoomToFloorDialog({
    super.key,
    required this.floor,
    required this.buildingLabel,
    required this.onRoomCreated,
  });

  @override
  State<AddRoomToFloorDialog> createState() => _AddRoomToFloorDialogState();
}

class _AddRoomToFloorDialogState extends State<AddRoomToFloorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _roomNumberCtrl = TextEditingController();
  final _bedConfigCtrl = TextEditingController(text: 'Queen');
  final _amenitiesCtrl = TextEditingController();

  List<RoomCategoryOption> _categories = const [];
  String? _selectedCategoryId;
  bool _loadingCategories = true;
  bool _isSubmitting = false;
  String? _errorText;
  final List<({Uint8List bytes, String fileName})> _photos = [];

  @override
  void initState() {
    super.initState();
    _roomNumberCtrl.text = _suggestNextRoomNumber(widget.floor);
    _loadCategories();
  }

  static String _suggestNextRoomNumber(HotelFloorItem floor) {
    int? maxNum;
    int padWidth = 0;
    for (final room in floor.rooms) {
      final raw = room.roomNumber.trim();
      final parsed = int.tryParse(raw);
      if (parsed != null) {
        if (maxNum == null || parsed > maxNum) {
          maxNum = parsed;
          padWidth = raw.startsWith('0') ? raw.length : 0;
        }
      }
    }
    if (maxNum != null) {
      final next = (maxNum + 1).toString();
      return padWidth > 0 ? next.padLeft(padWidth, '0') : next;
    }
    if (floor.floorNumber == 0) return '001';
    return '${floor.floorNumber}01';
  }

  @override
  void dispose() {
    _roomNumberCtrl.dispose();
    _bedConfigCtrl.dispose();
    _amenitiesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _loadingCategories = true;
      _errorText = null;
    });
    try {
      final list = await HotelFloorRoomService.fetchRoomCategories(
        propertyId: widget.floor.propertyId,
        buildingId: widget.floor.buildingId,
      );
      if (!mounted) return;
      setState(() {
        _categories = list;
        if (list.isNotEmpty) _selectedCategoryId = list.first.id;
        _loadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingCategories = false;
        _errorText = HotelFloorRoomService.extractErrorMessage(e);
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
    if (_selectedCategoryId == null || _selectedCategoryId!.isEmpty) {
      setState(() => _errorText = 'Please select a room category.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    final amenities = _amenitiesCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    try {
      await HotelFloorRoomService.createRoomOnFloor(
        floor: widget.floor,
        categoryId: _selectedCategoryId!,
        roomNumber: _roomNumberCtrl.text.trim(),
        bedConfig: _bedConfigCtrl.text.trim(),
        amenities: amenities,
        photos: _photos,
      );
      if (!mounted) return;
      widget.onRoomCreated();
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorText = HotelFloorRoomService.extractErrorMessage(e);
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
    final floorName = widget.floor.name.trim().isNotEmpty
        ? widget.floor.name
        : (widget.floor.floorNumber == 0 ? 'Ground Floor' : 'Floor ${widget.floor.floorNumber}');

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: borderColor)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
              child: Row(
                children: [
                  const Icon(Icons.meeting_room_outlined, color: Color(0xFF0F766E)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Add Room to Floor', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: textPrimary)),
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
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: borderColor),
                        ),
                        child: Text(
                          '${widget.buildingLabel}  •  $floorName (Floor #${widget.floor.floorNumber})',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textPrimary),
                        ),
                      ),
                      const SizedBox(height: 14),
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
                      if (_loadingCategories)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                              SizedBox(width: 10),
                              Text('Loading room categories...'),
                            ],
                          ),
                        )
                      else if (_categories.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD97706).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFD97706).withValues(alpha: 0.4)),
                          ),
                          child: const Text(
                            'No room categories found for this building or property. Create a room category first.',
                            style: TextStyle(color: Color(0xFFD97706), fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                        )
                      else
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategoryId,
                          dropdownColor: cardBg,
                          style: TextStyle(fontSize: 13.5, color: textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Room Category *',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          items: _categories
                              .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                              .toList(),
                          onChanged: (v) => setState(() => _selectedCategoryId = v),
                          validator: (v) => (v == null || v.isEmpty) ? 'Select a room category' : null,
                        ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _roomNumberCtrl,
                        maxLength: 30,
                        style: TextStyle(fontSize: 13.5, color: textPrimary),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Room number is required' : null,
                        decoration: InputDecoration(
                          labelText: 'Room Number *',
                          hintText: 'e.g. 101, 204A',
                          counterText: '',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _bedConfigCtrl,
                        style: TextStyle(fontSize: 13.5, color: textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Bed Configuration',
                          hintText: 'Queen, King, Twin...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _amenitiesCtrl,
                        style: TextStyle(fontSize: 13.5, color: textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Amenities (comma separated)',
                          hintText: 'TV, AC, Wi-Fi, Balcony',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _isSubmitting ? null : _pickPhotos,
                            icon: const Icon(Icons.add_photo_alternate_outlined, size: 17),
                            label: const Text('Add Photos (.jpg, .png, .webp)'),
                          ),
                          if (_photos.isNotEmpty)
                            Text('${_photos.length} selected', style: TextStyle(fontSize: 12, color: textSecondary)),
                        ],
                      ),
                      if (_photos.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: List.generate(_photos.length, (i) {
                            return Chip(
                              label: Text(_photos[i].fileName, style: const TextStyle(fontSize: 11.5)),
                              onDeleted: _isSubmitting ? null : () => setState(() => _photos.removeAt(i)),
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
                      backgroundColor: const Color(0xFF0F766E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: _isSubmitting
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.add_rounded, size: 17),
                    label: Text(_isSubmitting ? 'Adding...' : 'Create Room'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
