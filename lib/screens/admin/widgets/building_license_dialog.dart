import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../models/hotel_building_model.dart';
import '../services/hotel_building_service.dart';

class BuildingLicenseDialog extends StatefulWidget {
  final HotelBuilding building;
  final ValueChanged<HotelBuilding> onUpdated;

  const BuildingLicenseDialog({
    super.key,
    required this.building,
    required this.onUpdated,
  });

  @override
  State<BuildingLicenseDialog> createState() => _BuildingLicenseDialogState();
}

class _BuildingLicenseDialogState extends State<BuildingLicenseDialog> {
  static const _allowedExts = ['pdf', 'jpg', 'jpeg', 'png', 'tiff', 'tif'];

  late final TextEditingController _tradeNoCtrl;
  late final TextEditingController _gstNoCtrl;
  late final TextEditingController _fireNoCtrl;

  Uint8List? _tradeBytes;
  String? _tradeFileName;
  Uint8List? _gstBytes;
  String? _gstFileName;
  Uint8List? _fireBytes;
  String? _fireFileName;

  bool _isSubmitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _tradeNoCtrl = TextEditingController(text: widget.building.tradeLicenceNo);
    _gstNoCtrl = TextEditingController(text: widget.building.gstNo);
    _fireNoCtrl = TextEditingController(text: widget.building.fireLicenceNo);
  }

  @override
  void dispose() {
    _tradeNoCtrl.dispose();
    _gstNoCtrl.dispose();
    _fireNoCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile(void Function(Uint8List bytes, String name) onPicked) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: _allowedExts,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.bytes == null) return;
    setState(() => onPicked(file.bytes!, file.name));
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    try {
      final res = await HotelBuildingService.uploadBuildingLicenses(
        buildingId: widget.building.id,
        tradeLicenceBytes: _tradeBytes,
        tradeLicenceFileName: _tradeFileName,
        gstCertificateBytes: _gstBytes,
        gstCertificateFileName: _gstFileName,
        fireLicenceBytes: _fireBytes,
        fireLicenceFileName: _fireFileName,
        tradeLicenceNo: _tradeNoCtrl.text,
        gstNo: _gstNoCtrl.text,
        fireLicenceNo: _fireNoCtrl.text,
      );

      final updated = widget.building.copyWithLicenses(
        tradeLicenceFile: res['trade_licence_file']?.toString(),
        gstCertificateFile: res['gst_certificate_file']?.toString(),
        fireLicenceFile: res['fire_licence_file']?.toString(),
        tradeLicenceNo: res['trade_licence_no']?.toString(),
        gstNo: res['gst_no']?.toString(),
        fireLicenceNo: res['fire_licence_no']?.toString(),
      );
      widget.onUpdated(updated);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorText = HotelBuildingService.extractErrorMessage(e);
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

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: borderColor),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 680),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
              child: Row(
                children: [
                  const Icon(Icons.verified_user_outlined, color: Color(0xFF0F766E)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Upload / Edit Licenses',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: textPrimary),
                        ),
                        Text(
                          widget.building.name,
                          style: TextStyle(fontSize: 12, color: textSecondary),
                        ),
                      ],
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_errorText != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDC2626).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFDC2626).withValues(alpha: 0.35)),
                        ),
                        child: Text(
                          _errorText!,
                          style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    Text(
                      'Allowed file types: .pdf, .jpg, .jpeg, .png, .tiff, .tif',
                      style: TextStyle(fontSize: 11.5, color: textSecondary),
                    ),
                    const SizedBox(height: 14),
                    _licenseBlock(
                      label: 'Trade Licence No (max 100)',
                      controller: _tradeNoCtrl,
                      maxLength: 100,
                      pickedFileName: _tradeFileName,
                      existingFile: widget.building.tradeLicenceFile,
                      onPick: () => _pickFile((b, n) {
                        _tradeBytes = b;
                        _tradeFileName = n;
                      }),
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                    ),
                    const SizedBox(height: 14),
                    _licenseBlock(
                      label: 'GST No (max 20)',
                      controller: _gstNoCtrl,
                      maxLength: 20,
                      pickedFileName: _gstFileName,
                      existingFile: widget.building.gstCertificateFile,
                      onPick: () => _pickFile((b, n) {
                        _gstBytes = b;
                        _gstFileName = n;
                      }),
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                    ),
                    const SizedBox(height: 14),
                    _licenseBlock(
                      label: 'Fire Licence No (max 100)',
                      controller: _fireNoCtrl,
                      maxLength: 100,
                      pickedFileName: _fireFileName,
                      existingFile: widget.building.fireLicenceFile,
                      onPick: () => _pickFile((b, n) {
                        _fireBytes = b;
                        _fireFileName = n;
                      }),
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                    ),
                  ],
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
                        backgroundColor: const Color(0xFF0F766E),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                      ),
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.cloud_upload_outlined, size: 17),
                      label: const Text('Save Licenses'),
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

  Widget _licenseBlock({
    required String label,
    required TextEditingController controller,
    required int maxLength,
    required String? pickedFileName,
    required String? existingFile,
    required VoidCallback onPick,
    required Color borderColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final fileText = pickedFileName ?? (existingFile != null && existingFile.isNotEmpty ? existingFile.split('/').last : 'No file selected');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: controller,
            maxLength: maxLength,
            decoration: InputDecoration(
              labelText: label,
              isDense: true,
              counterText: '',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  fileText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: pickedFileName != null ? textPrimary : textSecondary),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: _isSubmitting ? null : onPick,
                icon: const Icon(Icons.attach_file_rounded, size: 15),
                label: Text(pickedFileName != null ? 'Change File' : 'Upload File'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
