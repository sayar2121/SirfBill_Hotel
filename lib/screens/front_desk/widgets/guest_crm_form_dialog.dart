import 'package:material_ui/material_ui.dart';
import '../models/guest_crm_models.dart';
import '../services/guest_crm_service.dart';
import 'guest_identity_documents_section.dart';

class GuestCrmFormDialog extends StatefulWidget {
  final String propertyId;
  final GuestCrmProfile? existing;
  final ValueChanged<GuestCrmProfile> onSaved;

  const GuestCrmFormDialog({
    super.key,
    required this.propertyId,
    this.existing,
    required this.onSaved,
  });

  @override
  State<GuestCrmFormDialog> createState() => _GuestCrmFormDialogState();
}

class _GuestCrmFormDialogState extends State<GuestCrmFormDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _countryCtrl;
  late final TextEditingController _dobCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _pointsCtrl;
  late String _category;
  late String _gender;
  final List<PendingGuestDoc> _pendingDocs = [];
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.fullName ?? '');
    _phoneCtrl = TextEditingController(text: e?.phone ?? '');
    _emailCtrl = TextEditingController(text: e?.email ?? '');
    _addressCtrl = TextEditingController(text: e?.address ?? '');
    _countryCtrl = TextEditingController(text: e?.country ?? 'India');
    _dobCtrl = TextEditingController(text: e?.dob ?? '');
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _pointsCtrl = TextEditingController(text: '${e?.loyaltyPoints ?? 0}');
    _category = ['Regular', 'VIP', 'Corporate', 'Loyal'].contains(e?.category) ? e!.category : 'Regular';
    _gender = ['Male', 'Female', 'Other'].contains(e?.gender) ? e!.gender : '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _countryCtrl.dispose();
    _dobCtrl.dispose();
    _notesCtrl.dispose();
    _pointsCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Full Name and Phone are required.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      GuestCrmProfile saved;
      if (widget.existing == null) {
        saved = await GuestCrmService.createGuest(
          propertyId: widget.propertyId,
          fullName: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
          country: _countryCtrl.text.trim(),
          category: _category,
          dob: _dobCtrl.text.trim(),
          gender: _gender,
          notes: _notesCtrl.text.trim(),
          documents: _pendingDocs
              .where((d) => d.bytes != null)
              .map((d) => (
                    bytes: d.bytes!,
                    fileName: d.fileName,
                    idType: d.idType,
                    idNumber: d.idNumber,
                    customDetails: d.customDetails,
                  ))
              .toList(),
        );
      } else {
        saved = await GuestCrmService.updateGuest(widget.existing!.id, {
          'full_name': _nameCtrl.text.trim(),
          'phone': _phoneCtrl.text.trim(),
          'email': _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
          'address': _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
          'country': _countryCtrl.text.trim().isEmpty ? 'India' : _countryCtrl.text.trim(),
          'category': _category,
          if (_dobCtrl.text.trim().isNotEmpty) 'dob': _dobCtrl.text.trim(),
          if (_gender.isNotEmpty) 'gender': _gender,
          'notes': _notesCtrl.text.trim(),
          'loyalty_points': int.tryParse(_pointsCtrl.text.trim()) ?? widget.existing!.loyaltyPoints,
        });
      }
      if (!mounted) return;
      Navigator.pop(context);
      widget.onSaved(saved);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = GuestCrmService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return AlertDialog(
      title: Text(widget.existing == null ? 'Add New Guest' : 'Edit Guest Profile'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
                ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(width: 245, child: TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name *', border: OutlineInputBorder()))),
                  SizedBox(width: 245, child: TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone *', border: OutlineInputBorder()))),
                  SizedBox(width: 245, child: TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()))),
                  SizedBox(
                    width: 245,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                      items: const ['Regular', 'VIP', 'Corporate', 'Loyal']
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) { if (v != null) setState(() => _category = v); },
                    ),
                  ),
                  SizedBox(
                    width: 160,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _gender.isEmpty ? null : _gender,
                      decoration: const InputDecoration(labelText: 'Gender', border: OutlineInputBorder()),
                      items: const ['Male', 'Female', 'Other']
                          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                          .toList(),
                      onChanged: (v) => setState(() => _gender = v ?? ''),
                    ),
                  ),
                  SizedBox(width: 165, child: TextField(controller: _dobCtrl, decoration: const InputDecoration(labelText: 'DOB (YYYY-MM-DD)', border: OutlineInputBorder()))),
                  SizedBox(width: 155, child: TextField(controller: _countryCtrl, decoration: const InputDecoration(labelText: 'Country', border: OutlineInputBorder()))),
                  if (widget.existing != null)
                    SizedBox(width: 155, child: TextField(controller: _pointsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Loyalty Points', border: OutlineInputBorder()))),
                ],
              ),
              const SizedBox(height: 10),
              TextField(controller: _addressCtrl, decoration: const InputDecoration(labelText: 'Address', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: _notesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Notes / Preferences', border: OutlineInputBorder())),
              if (widget.existing == null) ...[
                const SizedBox(height: 12),
                GuestIdentityDocumentsSection(
                  rows: _pendingDocs,
                  onChanged: () => setState(() {}),
                  border: border,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving...' : (widget.existing == null ? 'Add Guest' : 'Save Changes'))),
      ],
    );
  }
}
