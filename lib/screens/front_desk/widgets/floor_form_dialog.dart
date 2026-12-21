import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../admin/models/hotel_building_model.dart';
import '../models/hotel_floor_model.dart';
import '../services/hotel_floor_service.dart';

class FloorFormDialog extends StatefulWidget {
  final HotelBuilding building;
  final String propertyName;
  final String tenantId;
  final int suggestedFloorNumber;
  final HotelFloorItem? existing;
  final ValueChanged<HotelFloorItem> onSaved;

  const FloorFormDialog({
    super.key,
    required this.building,
    this.propertyName = '',
    this.tenantId = '',
    this.suggestedFloorNumber = 0,
    this.existing,
    required this.onSaved,
  });

  @override
  State<FloorFormDialog> createState() => _FloorFormDialogState();
}

class _FloorFormDialogState extends State<FloorFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _floorNumberCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late bool _isActive;
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    final f = widget.existing;
    _floorNumberCtrl = TextEditingController(
      text: '${f?.floorNumber ?? widget.suggestedFloorNumber}',
    );
    _nameCtrl = TextEditingController(text: f?.name ?? '');
    _descCtrl = TextEditingController(text: f?.description ?? '');
    _isActive = f?.isActive ?? true;
  }

  @override
  void dispose() {
    _floorNumberCtrl.dispose();
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      final HotelFloorItem saved;
      if (widget.existing == null) {
        final floorNumber = int.parse(_floorNumberCtrl.text.trim());
        saved = await HotelFloorService.createFloor(
          tenantId: widget.tenantId.isNotEmpty ? widget.tenantId : (widget.building.tenantId ?? ''),
          propertyId: widget.building.propertyId,
          buildingId: widget.building.id,
          buildingName: widget.building.name,
          floorNumber: floorNumber,
          name: _nameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
        );
      } else {
        final updated = await HotelFloorService.updateFloor(
          floorId: widget.existing!.id,
          name: _nameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          isActive: _isActive,
        );
        saved = widget.existing!.mergeFromFloorResponse(updated);
      }

      if (!mounted) return;
      widget.onSaved(saved);
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = HotelFloorService.extractErrorMessage(e);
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
    final isEdit = widget.existing != null;

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: borderColor)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 640),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
              child: Row(
                children: [
                  Icon(isEdit ? Icons.edit_rounded : Icons.layers_rounded, color: const Color(0xFF1E3A8A)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isEdit ? 'Edit Floor' : 'Add New Floor',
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
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.domain_rounded, size: 16, color: textSecondary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Building: ${widget.building.name} (${widget.building.code})',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textPrimary),
                                  ),
                                ),
                              ],
                            ),
                            if (widget.propertyName.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Property: ${widget.propertyName.trim()}',
                                style: TextStyle(fontSize: 12, color: textSecondary),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_submitError != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC2626).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFDC2626).withValues(alpha: 0.35)),
                          ),
                          child: Text(_submitError!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _floorNumberCtrl,
                        enabled: !isEdit,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        style: TextStyle(fontSize: 13.5, color: textPrimary),
                        validator: (v) {
                          if (isEdit) return null;
                          final n = int.tryParse(v?.trim() ?? '');
                          if (n == null || n < 0) return 'Enter a valid floor number (0 or higher)';
                          return null;
                        },
                        decoration: InputDecoration(
                          labelText: isEdit ? 'Floor Number (read-only)' : 'Floor Number *',
                          hintText: '0 = Ground Floor, 1 = 1st Floor, ...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameCtrl,
                        maxLength: 100,
                        style: TextStyle(fontSize: 13.5, color: textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Floor Name',
                          hintText: 'e.g. Ground Floor, 1st Floor, Executive Floor',
                          counterText: '',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 2,
                        style: TextStyle(fontSize: 13.5, color: textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Description',
                          hintText: 'Optional notes about this floor',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                      if (isEdit) ...[
                        const SizedBox(height: 10),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Floor Active', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: textPrimary)),
                          value: _isActive,
                          onChanged: (v) => setState(() => _isActive = v),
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
                  TextButton(
                    onPressed: _isSubmitting ? null : () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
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
                        : Icon(isEdit ? Icons.save_rounded : Icons.add_rounded, size: 17),
                    label: Text(_isSubmitting ? 'Saving...' : (isEdit ? 'Save Changes' : 'Add Floor')),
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
