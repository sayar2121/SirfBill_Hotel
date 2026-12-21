import 'dart:async';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../models/front_desk_booking_models.dart';
import '../services/front_desk_booking_service.dart';

typedef PendingGuestDoc = ({
  Uint8List bytes,
  String fileName,
  String idType,
  String idNumber,
});

class GuestAutocompleteCard extends StatefulWidget {
  final String propertyId;
  final GuestProfileItem? selectedGuest;
  final TextEditingController fullNameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController addressCtrl;
  final TextEditingController countryCtrl;
  final String guestCategory;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<GuestProfileItem?> onGuestSelected;
  final List<PendingGuestDoc> pendingDocs;
  final VoidCallback onDocsChanged;
  final Color cardBg;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;

  const GuestAutocompleteCard({
    super.key,
    required this.propertyId,
    required this.selectedGuest,
    required this.fullNameCtrl,
    required this.phoneCtrl,
    required this.emailCtrl,
    required this.addressCtrl,
    required this.countryCtrl,
    required this.guestCategory,
    required this.onCategoryChanged,
    required this.onGuestSelected,
    required this.pendingDocs,
    required this.onDocsChanged,
    required this.cardBg,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  State<GuestAutocompleteCard> createState() => _GuestAutocompleteCardState();
}

class _GuestAutocompleteCardState extends State<GuestAutocompleteCard> {
  final _searchCtrl = TextEditingController();
  final _docTypeCtrl = TextEditingController(text: 'Aadhaar');
  final _docNumCtrl = TextEditingController();
  Timer? _debounce;
  List<GuestProfileItem> _suggestions = const [];
  bool _searching = false;
  bool _loadingProfile = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _docTypeCtrl.dispose();
    _docNumCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String q) {
    _debounce?.cancel();
    final trimmed = q.trim();
    if (trimmed.isEmpty || widget.propertyId.isEmpty) {
      setState(() => _suggestions = const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      setState(() => _searching = true);
      try {
        final list = await FrontDeskBookingService.searchGuests(
          propertyId: widget.propertyId,
          query: trimmed,
        );
        if (!mounted) return;
        setState(() {
          _suggestions = list;
          _searching = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() => _searching = false);
      }
    });
  }

  Future<void> _selectReturningGuest(GuestProfileItem item) async {
    setState(() {
      _loadingProfile = true;
      _suggestions = const [];
      _searchCtrl.clear();
    });
    try {
      final full = await FrontDeskBookingService.getGuestProfile(item.id);
      if (!mounted) return;
      widget.fullNameCtrl.text = full.fullName;
      widget.phoneCtrl.text = full.phone;
      widget.emailCtrl.text = full.email;
      widget.addressCtrl.text = full.address;
      widget.countryCtrl.text = full.country;
      widget.onCategoryChanged(full.category);
      widget.onGuestSelected(full);
    } catch (_) {
      if (!mounted) return;
      widget.fullNameCtrl.text = item.fullName;
      widget.phoneCtrl.text = item.phone;
      widget.onGuestSelected(item);
    } finally {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  Future<void> _pickDoc() async {
    if (_docNumCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter ID Number before attaching a document.')),
      );
      return;
    }
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'tiff', 'tif', 'webp'],
      withData: true,
    );
    if (res == null || res.files.isEmpty) return;
    final file = res.files.first;
    if (file.bytes == null) return;
    widget.pendingDocs.add((
      bytes: file.bytes!,
      fileName: file.name,
      idType: _docTypeCtrl.text.trim().isEmpty ? 'ID' : _docTypeCtrl.text.trim(),
      idNumber: _docNumCtrl.text.trim(),
    ));
    _docNumCtrl.clear();
    widget.onDocsChanged();
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.selectedGuest;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: widget.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: widget.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: const Color(0xFF1E3A8A).withValues(alpha: 0.14),
                child: const Text('1', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF1E3A8A))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Guest Details', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: widget.textPrimary)),
              ),
              if (g != null)
                TextButton.icon(
                  onPressed: () {
                    widget.fullNameCtrl.clear();
                    widget.phoneCtrl.clear();
                    widget.emailCtrl.clear();
                    widget.addressCtrl.clear();
                    widget.countryCtrl.text = 'India';
                    widget.onGuestSelected(null);
                  },
                  icon: const Icon(Icons.person_off_outlined, size: 15),
                  label: const Text('Clear / Switch to New Guest', style: TextStyle(fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (g == null) ...[
            TextField(
              controller: _searchCtrl,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search returning guest by name or phone, or enter new guest...',
                prefixIcon: const Icon(Icons.search_rounded, size: 19),
                suffixIcon: _searching
                    ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            if (_suggestions.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 6),
                constraints: const BoxConstraints(maxHeight: 200),
                decoration: BoxDecoration(
                  color: widget.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF1E3A8A).withValues(alpha: 0.4)),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _suggestions.length,
                  separatorBuilder: (_, __) => Divider(height: 1, color: widget.border),
                  itemBuilder: (_, i) {
                    final s = _suggestions[i];
                    return ListTile(
                      dense: true,
                      onTap: () => _selectReturningGuest(s),
                      title: Text('${s.fullName}  •  ${s.phone}', style: TextStyle(fontWeight: FontWeight.w700, color: widget.textPrimary)),
                      subtitle: Text('${s.guestCode.isNotEmpty ? '${s.guestCode} • ' : ''}${s.category} • ${s.loyaltyPoints} pts', style: TextStyle(fontSize: 11.5, color: widget.textSecondary)),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
          ],
          if (_loadingProfile) const Padding(padding: EdgeInsets.only(bottom: 10), child: LinearProgressIndicator(minHeight: 2)),
          if (g != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF16A34A).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF16A34A).withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_rounded, size: 17, color: Color(0xFF16A34A)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          g.idDocuments.isNotEmpty
                              ? 'Returning Guest — Saved ID Documents Loaded'
                              : 'Returning Guest Selected (${g.guestCode.isNotEmpty ? g.guestCode : g.category})',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF16A34A)),
                        ),
                      ),
                    ],
                  ),
                  if (g.idDocuments.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: g.idDocuments
                          .map((d) => Chip(
                                avatar: const Icon(Icons.check_circle, size: 15, color: Color(0xFF16A34A)),
                                label: Text('${d.idType} ${d.maskedNumber}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                              ))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _input(widget.fullNameCtrl, 'Full Name *', enabled: g == null, width: 240),
              _input(widget.phoneCtrl, 'Phone *', enabled: g == null, width: 200),
              _input(widget.emailCtrl, 'Email', enabled: g == null, width: 220),
              _input(widget.countryCtrl, 'Country', enabled: g == null, width: 140),
              SizedBox(
                width: 150,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: widget.guestCategory,
                  decoration: InputDecoration(labelText: 'Category', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  items: const ['Regular', 'VIP'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: g != null ? null : (v) { if (v != null) widget.onCategoryChanged(v); },
                ),
              ),
              _input(widget.addressCtrl, 'Address', enabled: g == null, width: 320),
            ],
          ),
          if (g == null) ...[
            const SizedBox(height: 14),
            Text('ID Documents (optional)', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: widget.textSecondary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _input(_docTypeCtrl, 'ID Type', width: 130),
                _input(_docNumCtrl, 'ID Number', width: 170),
                OutlinedButton.icon(onPressed: _pickDoc, icon: const Icon(Icons.upload_file_rounded, size: 16), label: const Text('Attach ID')),
              ],
            ),
            if (widget.pendingDocs.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List.generate(widget.pendingDocs.length, (i) {
                  final d = widget.pendingDocs[i];
                  return Chip(
                    label: Text('${d.idType}: ${d.idNumber} (${d.fileName})', style: const TextStyle(fontSize: 11.5)),
                    onDeleted: () {
                      widget.pendingDocs.removeAt(i);
                      widget.onDocsChanged();
                    },
                  );
                }),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _input(TextEditingController ctrl, String label, {bool enabled = true, double width = 220}) {
    return SizedBox(
      width: width,
      child: TextFormField(
        controller: ctrl,
        enabled: enabled,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        ),
      ),
    );
  }
}
