part of 'guest_dialogs.dart';

/// ============================================================
/// GUEST DETAIL DIALOG
/// ============================================================

class GuestDetailDialog extends StatefulWidget {
  final HotelGuest guest;
  final String propertyId;
  final VoidCallback onUpdated;

  const GuestDetailDialog({
    super.key,
    required this.guest,
    required this.propertyId,
    required this.onUpdated,
  });

  @override
  State<GuestDetailDialog> createState() => _GuestDetailDialogState();
}

class _GuestDetailDialogState extends State<GuestDetailDialog> {
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _addressCtrl;
  late String _category;
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.guest.fullName);
    _phoneCtrl = TextEditingController(text: widget.guest.phone);
    _emailCtrl = TextEditingController(text: widget.guest.email ?? '');
    _addressCtrl = TextEditingController(text: widget.guest.address ?? '');
    _category = widget.guest.category;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? Colors.white70 : const Color(0xFF64748B);

    return Dialog(
      child: Container(
        width: 560,
        constraints: const BoxConstraints(maxHeight: 720),
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor:
                            const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                        child: Text(
                          widget.guest.fullName.isNotEmpty
                              ? widget.guest.fullName[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1D4ED8)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.guest.fullName,
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary)),
                          Text(widget.guest.guestCode,
                              style: TextStyle(
                                  fontSize: 12, color: textSecondary)),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      if (!_isEditing)
                        TextButton.icon(
                          onPressed: () => setState(() => _isEditing = true),
                          icon: const Icon(Icons.edit_rounded, size: 16),
                          label: const Text('Edit'),
                        ),
                      IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_isEditing)
                _buildEditForm(cardBg, borderColor, textPrimary)
              else
                _buildViewMode(textPrimary, textSecondary, cardBg, borderColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildViewMode(
      Color textPrimary, Color textSecondary, Color cardBg, Color borderColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _detailRow('Phone', widget.guest.phone, textPrimary, textSecondary),
        if (widget.guest.email != null)
          _detailRow('Email', widget.guest.email!, textPrimary, textSecondary),
        if (widget.guest.address != null)
          _detailRow(
              'Address', widget.guest.address!, textPrimary, textSecondary),
        _detailRow('Country', widget.guest.country, textPrimary, textSecondary),
        _detailRow(
            'Category', widget.guest.category, textPrimary, textSecondary),
        if (widget.guest.dob != null)
          _detailRow(
              'Date of Birth', widget.guest.dob!, textPrimary, textSecondary),
        if (widget.guest.anniversary != null)
          _detailRow('Anniversary', widget.guest.anniversary!, textPrimary,
              textSecondary),
        _detailRow('Loyalty Points', '${widget.guest.loyaltyPoints}',
            textPrimary, textSecondary),
        _detailRow(
            'Total Spending',
            '₹${widget.guest.totalSpending.toStringAsFixed(0)}',
            textPrimary,
            textSecondary),
        _detailRow(
            'Outstanding Balance',
            '₹${widget.guest.outstandingBalance.toStringAsFixed(0)}',
            textPrimary,
            textSecondary),
        _detailRow(
            'Created', widget.guest.createdAt, textPrimary, textSecondary),
        const SizedBox(height: 16),
        const Divider(),
        const SizedBox(height: 12),
        Text('ID Documents',
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary)),
        const SizedBox(height: 8),
        if (widget.guest.idDocuments.isEmpty)
          Text('No documents', style: TextStyle(color: textSecondary))
        else
          ...widget.guest.idDocuments.map((doc) => Card(
                color: cardBg,
                child: ListTile(
                  leading: const Icon(Icons.credit_card_rounded),
                  title: Text(doc.idType,
                      style: TextStyle(
                          fontWeight: FontWeight.w600, color: textPrimary)),
                  subtitle: Text(
                      '${doc.idNumber} • ${doc.cformData.isNotEmpty ? 'C-form: Yes' : 'C-form: No'}',
                      style: TextStyle(color: textSecondary)),
                  trailing: doc.documentUrl != null
                      ? IconButton(
                          icon: const Icon(Icons.visibility_rounded),
                          onPressed: () {
                            // TODO: Open document
                          },
                        )
                      : null,
                ),
              )),
      ],
    );
  }

  Widget _buildEditForm(Color cardBg, Color borderColor, Color textPrimary) {
    return Form(
      child: Column(
        children: [
          TextFormField(
            controller: _nameCtrl,
            decoration: _inputDecoration('Full Name *'),
            validator: (v) => v?.isEmpty == true ? 'Required' : null,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration('Phone *').copyWith(hintText: 'e.g. 9876543210'),
                      validator: FormValidators.phone)),
              const SizedBox(width: 12),
              Expanded(
                  child: TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration('Email').copyWith(hintText: 'e.g. guest@example.com'),
                      validator: FormValidators.email)),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
              controller: _addressCtrl,
              maxLines: 2,
              decoration: _inputDecoration('Address')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _category,
            items: ['Regular', 'VIP', 'Corporate', 'OTA']
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) => setState(() => _category = v!),
            decoration: _inputDecoration('Category'),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                  onPressed: _isLoading
                      ? null
                      : () => setState(() => _isEditing = false),
                  child: const Text('Cancel')),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white),
                child: Text(_isLoading ? 'Saving...' : 'Save'),
              ),
            ],
          ),
        ],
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

  Widget _detailRow(
      String label, String value, Color textPrimary, Color textSecondary) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 130,
              child: Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      color: textSecondary,
                      fontWeight: FontWeight.w600))),
          Expanded(
              child: Text(value,
                  style: TextStyle(fontSize: 12, color: textPrimary))),
        ],
      ),
    );
  }

  Future<void> _save() async {
    setState(() {
      _isEditing = false;
      _isLoading = false;
    });
    widget.onUpdated();
    if (mounted) Navigator.pop(context);
  }
}
