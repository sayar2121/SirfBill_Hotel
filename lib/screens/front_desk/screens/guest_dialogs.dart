/// Guest Dialogs - Extracted from Guest Management Screen
library;

import 'package:material_ui/material_ui.dart';
import '../../../utils/form_validators.dart';
import '../models/index.dart';
import '../services/index.dart';
import '../../../widgets/app_toast.dart';
import '../../admin/services/hotel_building_service.dart'
    show HotelBuildingService;

/// ============================================================
/// NEW GUEST DIALOG
/// ============================================================

part 'guest_detail_dialog.dart';

class NewGuestDialog extends StatefulWidget {
  final String propertyId;
  final String? initialPhone;
  final VoidCallback onCreated;

  const NewGuestDialog({
    super.key,
    required this.propertyId,
    this.initialPhone,
    required this.onCreated,
  });

  @override
  State<NewGuestDialog> createState() => _NewGuestDialogState();
}

class _NewGuestDialogState extends State<NewGuestDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _countryCtrl = TextEditingController(text: 'India');
  String _category = 'Regular';
  final _idTypeCtrl = TextEditingController(text: 'Aadhaar');
  final _idNumberCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPhone != null) _phoneCtrl.text = widget.initialPhone!;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _countryCtrl.dispose();
    _idTypeCtrl.dispose();
    _idNumberCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    return Dialog(
      child: Container(
        width: 520,
        constraints: const BoxConstraints(maxHeight: 680),
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('New Guest',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: textPrimary)),
                    IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded)),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Create a new guest profile',
                    style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 20),
                _field('Full Name *', _nameCtrl,
                    validator: (v) => v?.isEmpty == true ? 'Required' : null),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _field('Phone *', _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            validator: FormValidators.phone)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _field('Email', _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            validator: FormValidators.email)),
                  ],
                ),
                const SizedBox(height: 12),
                _field('Address', _addressCtrl, maxLines: 2),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _field('Country', _countryCtrl)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _category,
                        items: ['Regular', 'VIP', 'Corporate', 'OTA']
                            .map((e) =>
                                DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (v) => setState(() => _category = v!),
                        decoration: _inputDecoration('Category'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 12),
                Text('ID Document (Optional)',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textPrimary)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _idTypeCtrl.text,
                        items: [
                          'Aadhaar',
                          'Passport',
                          'Driving License',
                          'Voter ID'
                        ]
                            .map((e) =>
                                DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (v) => setState(() => _idTypeCtrl.text = v!),
                        decoration: _inputDecoration('ID Type'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _field('ID Number', _idNumberCtrl)),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                        onPressed:
                            _isLoading ? null : () => Navigator.pop(context),
                        child: const Text('Cancel')),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _submit,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.check_rounded),
                      label: Text(_isLoading ? 'Creating...' : 'Create Guest'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) => InputDecoration(
        labelText: label,
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      );

  Widget _field(String label, TextEditingController ctrl,
      {int maxLines = 1,
      TextInputType? keyboardType,
      String? Function(String?)? validator}) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: _inputDecoration(label),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await FrontDeskGuestService.createGuest(GuestCreateRequest(
        propertyId: widget.propertyId,
        fullName: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
        address:
            _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
        country: _countryCtrl.text.trim(),
        category: _category,
        idDocuments: _idNumberCtrl.text.isEmpty
            ? null
            : [
                GuestDocument(
                  idType: _idTypeCtrl.text,
                  idNumber: _idNumberCtrl.text.trim(),
                  cformData: {},
                ),
              ],
      ));

      if (!mounted) return;
      Navigator.pop(context);
      widget.onCreated();
      AppToast.show(
        context,
        'Guest created successfully',
        type: AppNotificationType.success,
      );
    } catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        HotelBuildingService.extractErrorMessage(e),
        type: AppNotificationType.error,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
