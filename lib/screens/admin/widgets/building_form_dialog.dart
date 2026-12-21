import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'building_image_picker.dart';
import '../models/hotel_amenities_catalog.dart';
import '../models/hotel_building_model.dart';
import '../services/hotel_building_service.dart';
import 'building_amenities_picker.dart';

class BuildingFormDialog extends StatefulWidget {
  final HotelBuilding? existing;
  final String defaultPropertyId;
  final String defaultPropertyName;
  final ValueChanged<CreateBuildingResult>? onCreated;
  final ValueChanged<HotelBuilding>? onUpdated;

  const BuildingFormDialog({
    super.key,
    this.existing,
    required this.defaultPropertyId,
    this.defaultPropertyName = '',
    this.onCreated,
    this.onUpdated,
  });

  @override
  State<BuildingFormDialog> createState() => _BuildingFormDialogState();
}

class _BuildingFormDialogState extends State<BuildingFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final String _effectivePropertyId;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _codeCtrl;
  late final TextEditingController _floorsCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _tradeCtrl;
  late final TextEditingController _gstCtrl;
  late final TextEditingController _fireCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _customAmenitiesCtrl;

  late Set<String> _selectedAmenities;
  late bool _hasElevator;
  late bool _hasParking;
  late bool _isActive;
  late bool _isMain;
  Uint8List? _profileBytes;
  String? _profileName;
  final List<(String name, Uint8List bytes)> _galleryImages = [];

  Uint8List? _tradeBytes;
  String? _tradeFileName;
  Uint8List? _gstBytes;
  String? _gstFileName;
  Uint8List? _fireBytes;
  String? _fireFileName;

  bool _isSubmitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    final b = widget.existing;
    _effectivePropertyId = b?.propertyId.isNotEmpty == true ? b!.propertyId : widget.defaultPropertyId;
    _nameCtrl = TextEditingController(text: b?.name ?? '');
    _codeCtrl = TextEditingController(text: b?.code ?? '');
    _floorsCtrl = TextEditingController(text: '${b?.totalFloors ?? 1}');
    _addressCtrl = TextEditingController(text: b?.address ?? '');
    _tradeCtrl = TextEditingController(text: b?.tradeLicenceNo ?? '');
    _gstCtrl = TextEditingController(text: b?.gstNo ?? '');
    _fireCtrl = TextEditingController(text: b?.fireLicenceNo ?? '');
    _descCtrl = TextEditingController(text: b?.description ?? '');

    final existingAmenities = b?.amenities ?? const <String>[];
    _selectedAmenities = existingAmenities.where(allPresetAmenityNames.contains).toSet();
    final customList = existingAmenities.where((a) => !allPresetAmenityNames.contains(a)).toList();
    _customAmenitiesCtrl = TextEditingController(text: customList.join(', '));

    _hasElevator = b?.hasElevator ?? true;
    _hasParking = b?.hasParking ?? false;
    _isActive = b?.isActive ?? true;
    _isMain = b?.isMain ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _floorsCtrl.dispose();
    _addressCtrl.dispose();
    _tradeCtrl.dispose();
    _gstCtrl.dispose();
    _fireCtrl.dispose();
    _descCtrl.dispose();
    _customAmenitiesCtrl.dispose();
    super.dispose();
  }

  String? _nullIfEmpty(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  List<String> _buildMergedAmenities() {
    final custom = _customAmenitiesCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty);
    return <String>{..._selectedAmenities, ...custom}.toList();
  }

  Future<void> _pickFile(void Function(Uint8List bytes, String name) onPicked) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'tiff', 'tif'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final f = result.files.first;
    if (f.bytes == null) return;
    setState(() => onPicked(f.bytes!, f.name));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final amenities = _buildMergedAmenities();
    final totalFloors = int.tryParse(_floorsCtrl.text.trim()) ?? 1;

    try {
      if (widget.existing == null) {
        final payload = <String, dynamic>{
          'name': _nameCtrl.text.trim(),
          'property_id': _nullIfEmpty(_effectivePropertyId),
          'total_floors': totalFloors,
          'address': _nullIfEmpty(_addressCtrl.text),
          'description': _nullIfEmpty(_descCtrl.text),
          'amenities': amenities,
          'has_elevator': _hasElevator,
          'has_parking': _hasParking,
          'is_active': _isActive,
          'is_main': _isMain,
          'trade_licence_no': _nullIfEmpty(_tradeCtrl.text),
          'gst_no': _nullIfEmpty(_gstCtrl.text),
          'fire_licence_no': _nullIfEmpty(_fireCtrl.text),
        };
        final result = await HotelBuildingService.createBuilding(
          payload,
          profileImageBytes: _profileBytes,
          profileImageFileName: _profileName,
          photoFiles: _galleryImages
              .map((g) => (bytes: g.$2, fileName: g.$1))
              .toList(),
        );
        widget.onCreated?.call(result);
      } else {
        final updated = await HotelBuildingService.updateBuildingPatch(
          buildingId: widget.existing!.id,
          name: _nameCtrl.text.trim(),
          code: _codeCtrl.text.trim(),
          totalFloors: totalFloors,
          address: _addressCtrl.text,
          description: _descCtrl.text,
          amenities: amenities,
          hasElevator: _hasElevator,
          hasParking: _hasParking,
          isActive: _isActive,
          isMain: _isMain,
          tradeLicenceNo: _tradeCtrl.text,
          gstNo: _gstCtrl.text,
          fireLicenceNo: _fireCtrl.text,
          tradeLicenceBytes: _tradeBytes,
          tradeLicenceFileName: _tradeFileName,
          gstCertificateBytes: _gstBytes,
          gstCertificateFileName: _gstFileName,
          fireLicenceBytes: _fireBytes,
          fireLicenceFileName: _fireFileName,
          profileImageBytes: _profileBytes,
          profileImageFileName: _profileName,
          photoFiles: _galleryImages
              .map((g) => (bytes: g.$2, fileName: g.$1))
              .toList(),
        );
        widget.onUpdated?.call(updated);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _submitError = HotelBuildingService.extractErrorMessage(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final isEdit = widget.existing != null;

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: borderColor)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 740, maxHeight: 780),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
              child: Row(
                children: [
                  Icon(isEdit ? Icons.edit_location_alt_rounded : Icons.add_business_rounded, color: const Color(0xFF1E3A8A)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isEdit ? 'Edit Building' : 'Add New Building',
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_submitError != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC2626).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFDC2626).withValues(alpha: 0.35)),
                          ),
                          child: Text(_submitError!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5, fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (widget.defaultPropertyName.trim().isNotEmpty) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: borderColor),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.apartment_rounded, size: 17, color: textSecondary),
                              const SizedBox(width: 8),
                              Text('Property: ', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: textSecondary)),
                              Expanded(
                                child: Text(
                                  widget.defaultPropertyName.trim(),
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textPrimary),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      LayoutBuilder(
                        builder: (context, c) {
                          final nameField = _field(
                            controller: _nameCtrl,
                            label: 'Building Name *',
                            hint: 'e.g. Main Tower',
                            maxLength: 120,
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Building name is required' : null,
                          );
                          if (!isEdit) return nameField;
                          final codeField = _field(controller: _codeCtrl, label: 'Building Code', maxLength: 30);
                          if (c.maxWidth < 480) {
                            return Column(children: [nameField, const SizedBox(height: 12), codeField]);
                          }
                          return Row(
                            children: [
                              Expanded(flex: 2, child: nameField),
                              const SizedBox(width: 12),
                              Expanded(child: codeField),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, c) {
                          final floorsField = _field(
                            controller: _floorsCtrl,
                            label: 'Total Floors',
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              final n = int.tryParse(v?.trim() ?? '');
                              return (n == null || n < 1) ? 'Enter >= 1' : null;
                            },
                          );
                          final addressField = _field(controller: _addressCtrl, label: 'Address', hint: 'Street, Wing, Landmark');
                          if (c.maxWidth < 480) {
                            return Column(children: [floorsField, const SizedBox(height: 12), addressField]);
                          }
                          return Row(
                            children: [
                              Expanded(child: floorsField),
                              const SizedBox(width: 12),
                              Expanded(flex: 2, child: addressField),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, c) {
                          final tradeField = _field(controller: _tradeCtrl, label: 'Trade Licence No', maxLength: 100);
                          final gstField = _field(controller: _gstCtrl, label: 'GST No', maxLength: 20);
                          final fireField = _field(controller: _fireCtrl, label: 'Fire Licence No', maxLength: 100);
                          if (c.maxWidth < 540) {
                            return Column(children: [tradeField, const SizedBox(height: 12), gstField, const SizedBox(height: 12), fireField]);
                          }
                          return Row(
                            children: [
                              Expanded(child: tradeField),
                              const SizedBox(width: 10),
                              Expanded(child: gstField),
                              const SizedBox(width: 10),
                              Expanded(child: fireField),
                            ],
                          );
                        },
                      ),
                      if (isEdit) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => _pickFile((b, n) {
                                _tradeBytes = b;
                                _tradeFileName = n;
                              }),
                              icon: const Icon(Icons.attach_file_rounded, size: 15),
                              label: Text(_tradeFileName ?? 'Trade Licence File'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _pickFile((b, n) {
                                _gstBytes = b;
                                _gstFileName = n;
                              }),
                              icon: const Icon(Icons.attach_file_rounded, size: 15),
                              label: Text(_gstFileName ?? 'GST Cert File'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _pickFile((b, n) {
                                _fireBytes = b;
                                _fireFileName = n;
                              }),
                              icon: const Icon(Icons.attach_file_rounded, size: 15),
                              label: Text(_fireFileName ?? 'Fire Licence File'),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      _field(controller: _descCtrl, label: 'Description', maxLines: 2),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          _toggle('Is Active', _isActive, textPrimary, (v) => setState(() => _isActive = v)),
                          _toggle('Main Building', _isMain, textPrimary, (v) => setState(() => _isMain = v)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      BuildingImagePicker(
                        profileBytes: _profileBytes,
                        profileName: _profileName,
                        galleryImages: _galleryImages,
                        onPickProfile: (name, bytes) => setState(() {
                          _profileName = name;
                          _profileBytes = bytes;
                        }),
                        onAddGallery: (added) => setState(() => _galleryImages.addAll(added)),
                        onRemoveGallery: (idx) => setState(() => _galleryImages.removeAt(idx)),
                      ),
                      const SizedBox(height: 16),
                      BuildingAmenitiesPicker(
                        selectedAmenities: _selectedAmenities,
                        customAmenitiesController: _customAmenitiesCtrl,
                        onChanged: (next) => setState(() => _selectedAmenities = next),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Divider(height: 1, color: borderColor),
            Padding(
              padding: const EdgeInsets.all(14),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    TextButton(
                      onPressed: _isSubmitting ? null : () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E3A8A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                      ),
                      icon: _isSubmitting
                          ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Icon(isEdit ? Icons.save_rounded : Icons.add_rounded, size: 17),
                      label: Text(isEdit ? 'Save Changes' : 'Create Building'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toggle(String label, bool value, Color textColor, ValueChanged<bool> onChanged) {
    return SizedBox(
      width: 185,
      child: SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        title: Text(label, style: TextStyle(fontSize: 13, color: textColor)),
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        isDense: true,
        counterText: '',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
