import 'package:material_ui/material_ui.dart';
import '../../../utils/form_validators.dart';
import '../../front_desk/widgets/guest_identity_documents_section.dart';
import '../models/banquet_models.dart';
import '../services/banquet_service.dart';
import 'banquet_settlement_dialog.dart';

class BanquetQuotationDialog extends StatefulWidget {
  final String propertyId;
  final String? buildingId;
  final List<BanquetPackage> packages;
  final VoidCallback onCreated;

  const BanquetQuotationDialog({
    super.key,
    required this.propertyId,
    this.buildingId,
    required this.packages,
    required this.onCreated,
  });

  static Future<void> show(
    BuildContext context, {
    required String propertyId,
    String? buildingId,
    required List<BanquetPackage> packages,
    required VoidCallback onCreated,
  }) =>
      showDialog<void>(
        context: context,
        builder: (_) => BanquetQuotationDialog(propertyId: propertyId, buildingId: buildingId, packages: packages, onCreated: onCreated),
      );

  @override
  State<BanquetQuotationDialog> createState() => _BanquetQuotationDialogState();
}

class _BanquetQuotationDialogState extends State<BanquetQuotationDialog> {
  static const _eventTypes = ['Wedding', 'Corporate', 'Birthday', 'Anniversary', 'Conference'];
  static const _statuses = ['Confirmed', 'Quoted', 'Enquiry'];
  static const _modes = ['Cash', 'UPI', 'Card', 'BankTransfer', 'Online'];

  DateTime _eventDate = DateUtils.dateOnly(DateTime.now().add(const Duration(days: 1)));
  late DateTime _eventEndDate = _eventDate;
  String _eventType = 'Wedding';
  String _status = 'Confirmed';
  String _paymentMode = 'UPI';

  bool _loadingHalls = false;
  List<BanquetHall> _availableHalls = const [];
  BanquetHall? _selectedHall;
  final Set<String> _selectedPkgIds = {};
  final List<PendingGuestDoc> _clientDocs = [];

  final _titleCtrl = TextEditingController();
  final _clientNameCtrl = TextEditingController();
  final _clientPhoneCtrl = TextEditingController();
  final _clientEmailCtrl = TextEditingController();
  final _guestsCtrl = TextEditingController(text: '100');
  final _startTimeCtrl = TextEditingController(text: '18:00');
  final _endTimeCtrl = TextEditingController(text: '23:00');
  final _hallRentCtrl = TextEditingController(text: '0');
  final _cateringCtrl = TextEditingController(text: '0');
  final _decorCtrl = TextEditingController(text: '0');
  final _addServicesCtrl = TextEditingController(text: '0');
  final _discountPctCtrl = TextEditingController(text: '0');
  final _discountAmtCtrl = TextEditingController(text: '0');
  final _taxCtrl = TextEditingController(text: '0');
  final _advanceCtrl = TextEditingController(text: '0');
  final _notesCtrl = TextEditingController();

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final c in [_hallRentCtrl, _cateringCtrl, _decorCtrl, _addServicesCtrl, _discountPctCtrl, _discountAmtCtrl, _taxCtrl, _advanceCtrl]) {
      c.addListener(() => setState(() {}));
    }
    _guestsCtrl.addListener(() {
      if (_selectedHall != null) {
        final p = _selectedHall!.suggestedPricing ?? _selectedHall!.pricingByEventType[_eventType];
        final plate = p?['per_plate'] ?? 0;
        if (plate > 0) {
          final guests = int.tryParse(_guestsCtrl.text.trim()) ?? 100;
          _cateringCtrl.text = (plate * guests).toStringAsFixed(0);
        }
      }
      _recalcFromPackages();
      setState(() {});
    });
    _loadAvailableHalls();
  }

  @override
  void dispose() {
    for (final c in [
      _titleCtrl, _clientNameCtrl, _clientPhoneCtrl, _clientEmailCtrl, _guestsCtrl,
      _startTimeCtrl, _endTimeCtrl, _hallRentCtrl, _cateringCtrl, _decorCtrl,
      _addServicesCtrl, _discountPctCtrl, _discountAmtCtrl, _taxCtrl, _advanceCtrl, _notesCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  int get _daysCount => (_eventEndDate.difference(_eventDate).inDays + 1).clamp(1, 365);
  double _num(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  double get _subtotal => _num(_hallRentCtrl) + _num(_cateringCtrl) + _num(_decorCtrl) + _num(_addServicesCtrl);
  double get _effectiveDiscount {
    final amt = _num(_discountAmtCtrl);
    final pct = _num(_discountPctCtrl);
    if (amt > 0) return amt;
    if (pct > 0) return _subtotal * pct / 100;
    return 0;
  }

  double get _totalQuotation => (_subtotal + _num(_taxCtrl) - _effectiveDiscount).clamp(0, double.infinity);

  Future<void> _loadAvailableHalls() async {
    setState(() { _loadingHalls = true; _error = null; });
    try {
      final list = await BanquetService.fetchAvailableHalls(
        propertyId: widget.propertyId,
        eventDate: _fmt(_eventDate),
        eventEndDate: _fmt(_eventEndDate),
        eventType: _eventType,
        buildingId: widget.buildingId,
      );
      if (!mounted) return;
      setState(() {
        _availableHalls = list;
        final matched = _selectedHall != null
            ? list.where((h) => h.id == _selectedHall!.id).firstOrNull
            : null;
        if (matched != null) {
          _selectHall(matched);
        } else if (list.isNotEmpty) {
          _selectHall(list.first);
        } else {
          _selectedHall = null;
        }
        _loadingHalls = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loadingHalls = false; _error = BanquetService.extractErrorMessage(e); });
    }
  }

  void _selectHall(BanquetHall h) {
    _selectedHall = h;
    final p = h.suggestedPricing ?? h.pricingByEventType[_eventType];
    final guests = int.tryParse(_guestsCtrl.text.trim()) ?? 100;
    final perDayRent = p?['hall_rent'] ?? h.baseRent;
    _hallRentCtrl.text = (perDayRent * _daysCount).toStringAsFixed(0);
    final plate = p?['per_plate'] ?? 0;
    _cateringCtrl.text = (plate * guests).toStringAsFixed(0);
    final decor = p?['decoration_base'] ?? 0;
    _decorCtrl.text = decor.toStringAsFixed(0);
  }

  void _recalcFromPackages() {
    final guests = int.tryParse(_guestsCtrl.text.trim()) ?? 100;
    double add = 0;
    for (final pkg in widget.packages.where((p) => _selectedPkgIds.contains(p.id))) {
      if (pkg.unit == 'per_plate') {
        add += pkg.price * guests;
      } else if (pkg.unit == 'per_day') {
        add += pkg.price * _daysCount;
      } else {
        add += pkg.price;
      }
    }
    _addServicesCtrl.text = add.toStringAsFixed(0);
  }

  Future<void> _submit() async {
    if (_selectedHall == null) {
      setState(() => _error = 'Please select an available hall.');
      return;
    }
    final phoneErr = FormValidators.phone(_clientPhoneCtrl.text);
    final emailErr = FormValidators.email(_clientEmailCtrl.text);
    if (_clientNameCtrl.text.trim().isEmpty || phoneErr != null || emailErr != null) {
      setState(() => _error = _clientNameCtrl.text.trim().isEmpty ? 'Client Name is required.' : (phoneErr ?? emailErr));
      return;
    }
    setState(() { _saving = true; _error = null; });
    try {
      final created = await BanquetService.createBooking({
        'property_id': widget.propertyId,
        if (_selectedHall!.buildingId != null) 'building_id': _selectedHall!.buildingId,
        'hall_id': _selectedHall!.id,
        'event_title': _titleCtrl.text.trim().isEmpty ? '${_clientNameCtrl.text.trim()} $_eventType' : _titleCtrl.text.trim(),
        'event_type': _eventType,
        'client_name': _clientNameCtrl.text.trim(),
        'client_phone': _clientPhoneCtrl.text.trim(),
        if (_clientEmailCtrl.text.trim().isNotEmpty) 'client_email': _clientEmailCtrl.text.trim(),
        'event_date': _fmt(_eventDate),
        'event_end_date': _fmt(_eventEndDate),
        'start_time': _startTimeCtrl.text.trim(),
        'end_time': _endTimeCtrl.text.trim(),
        'expected_guests': int.tryParse(_guestsCtrl.text.trim()) ?? 50,
        'hall_rent': _num(_hallRentCtrl).toStringAsFixed(2),
        'catering_amount': _num(_cateringCtrl).toStringAsFixed(2),
        'decoration_amount': _num(_decorCtrl).toStringAsFixed(2),
        'additional_services': _num(_addServicesCtrl).toStringAsFixed(2),
        'discount_amount': _num(_discountAmtCtrl).toStringAsFixed(2),
        'discount_percentage': _num(_discountPctCtrl).toStringAsFixed(2),
        'tax_amount': _num(_taxCtrl).toStringAsFixed(2),
        'advance_paid': _num(_advanceCtrl).toStringAsFixed(2),
        'payment_mode': _paymentMode,
        'packages': widget.packages
            .where((p) => _selectedPkgIds.contains(p.id))
            .map((p) => {
                  'id': p.id,
                  'name': p.name,
                  'category': p.category,
                  'price': p.price,
                  'unit': p.unit,
                  'quantity': p.unit == 'per_plate' ? (int.tryParse(_guestsCtrl.text.trim()) ?? 100) : 1,
                })
            .toList(),
        'notes': _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        'status': _status,
      });

      final readyDocs = _clientDocs.where((d) => d.bytes != null).toList();
      if (readyDocs.isNotEmpty) {
        await BanquetService.uploadBookingDocuments(
          bookingId: created.id,
          documents: readyDocs
              .map((d) => (bytes: d.bytes!, fileName: d.fileName, idType: d.idType, idNumber: d.idNumber, customDetails: d.customDetails))
              .toList(),
        );
      }

      if (!mounted) return;
      final nav = Navigator.of(context);
      nav.pop();
      widget.onCreated();
      await showDialog<void>(
        context: nav.context,
        builder: (_) => BanquetSettlementDialog(bookingId: created.id, initialReceiptUrl: created.receiptUrl, onMutated: widget.onCreated),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() { _saving = false; _error = BanquetService.extractErrorMessage(e); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final balance = (_totalQuotation - _num(_advanceCtrl)).clamp(0, double.infinity);

    return AlertDialog(
      title: const Text('New Event Quotation & Booking'),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null)
                Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5))),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _eventDate,
                        firstDate: DateUtils.dateOnly(DateTime.now()),
                        lastDate: DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 730)),
                      );
                      if (picked != null) {
                        setState(() {
                          _eventDate = DateUtils.dateOnly(picked);
                          if (_eventEndDate.isBefore(_eventDate)) _eventEndDate = _eventDate;
                        });
                        _recalcFromPackages();
                        _loadAvailableHalls();
                      }
                    },
                    icon: const Icon(Icons.calendar_today_rounded, size: 16),
                    label: Text('Start: ${_fmt(_eventDate)}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _eventEndDate.isBefore(_eventDate) ? _eventDate : _eventEndDate,
                        firstDate: _eventDate,
                        lastDate: _eventDate.add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setState(() => _eventEndDate = DateUtils.dateOnly(picked));
                        _recalcFromPackages();
                        _loadAvailableHalls();
                      }
                    },
                    icon: const Icon(Icons.event_rounded, size: 16),
                    label: Text('End: ${_fmt(_eventEndDate)}'),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFF7C3AED).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                    child: Text('$_daysCount Day(s)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF7C3AED))),
                  ),
                  SizedBox(
                    width: 170,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _eventType,
                      decoration: const InputDecoration(labelText: 'Event Type', isDense: true, border: OutlineInputBorder()),
                      items: _eventTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                      onChanged: (v) { if (v != null) { setState(() => _eventType = v); _loadAvailableHalls(); } },
                    ),
                  ),
                  SizedBox(
                    width: 150,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _status,
                      decoration: const InputDecoration(labelText: 'Status', isDense: true, border: OutlineInputBorder()),
                      items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _status = v); },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_loadingHalls)
                const LinearProgressIndicator(minHeight: 2)
              else
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _availableHalls.any((h) => h.id == _selectedHall?.id) ? _selectedHall!.id : null,
                  decoration: InputDecoration(
                    labelText: _availableHalls.isEmpty ? 'No free halls on ${_fmt(_eventDate)}' : 'Available Hall *',
                    border: const OutlineInputBorder(),
                  ),
                  items: _availableHalls.map((h) {
                    final area = h.areaSqft != null ? ' • ${h.areaSqft!.toStringAsFixed(0)} sq.ft' : '';
                    return DropdownMenuItem(
                      value: h.id,
                      child: Text('${h.name} (${h.capacity} guests$area • ₹${(h.suggestedPricing?['hall_rent'] ?? h.baseRent).toStringAsFixed(0)})'),
                    );
                  }).toList(),
                  onChanged: (id) {
                    final h = _availableHalls.where((x) => x.id == id).firstOrNull;
                    if (h != null) setState(() => _selectHall(h));
                  },
                ),
              if (_selectedHall != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Specs: ${_selectedHall!.hallType} • ${_selectedHall!.capacity} Guests'
                  '${_selectedHall!.areaSqft != null ? ' • ${_selectedHall!.areaSqft!.toStringAsFixed(0)} sq.ft' : ''}'
                  '${_selectedHall!.dimensions.isNotEmpty ? ' (${_selectedHall!.dimensions})' : ''}'
                  '${_selectedHall!.cateringIncluded ? ' • Catering Incl.' : ''}',
                  style: TextStyle(fontSize: 11.5, color: textSecondary, fontWeight: FontWeight.w600),
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(width: 205, child: TextField(controller: _clientNameCtrl, decoration: const InputDecoration(labelText: 'Client Name *', hintText: 'e.g. Rajesh Sharma', border: OutlineInputBorder()))),
                  SizedBox(width: 205, child: TextField(controller: _clientPhoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Client Phone *', hintText: 'e.g. 9876543210', border: OutlineInputBorder()))),
                  SizedBox(width: 205, child: TextField(controller: _clientEmailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Client Email', hintText: 'e.g. client@example.com', border: OutlineInputBorder()))),
                  SizedBox(width: 295, child: TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Event Title', border: OutlineInputBorder()))),
                  SizedBox(width: 100, child: TextField(controller: _guestsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Guests', border: OutlineInputBorder()))),
                  SizedBox(width: 100, child: TextField(controller: _startTimeCtrl, decoration: const InputDecoration(labelText: 'Start', border: OutlineInputBorder()))),
                  SizedBox(width: 100, child: TextField(controller: _endTimeCtrl, decoration: const InputDecoration(labelText: 'End', border: OutlineInputBorder()))),
                  SizedBox(width: 145, child: TextField(controller: _hallRentCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Hall Rent (₹)', border: OutlineInputBorder()))),
                  SizedBox(width: 145, child: TextField(controller: _cateringCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Catering (₹)', border: OutlineInputBorder()))),
                  SizedBox(width: 145, child: TextField(controller: _decorCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Decor (₹)', border: OutlineInputBorder()))),
                  SizedBox(width: 145, child: TextField(controller: _addServicesCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Add-ons (₹)', border: OutlineInputBorder()))),
                  SizedBox(width: 145, child: TextField(controller: _discountPctCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Discount (%)', border: OutlineInputBorder()))),
                  SizedBox(width: 145, child: TextField(controller: _discountAmtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Discount Amt (₹)', border: OutlineInputBorder()))),
                  SizedBox(width: 145, child: TextField(controller: _taxCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Tax (₹)', border: OutlineInputBorder()))),
                  SizedBox(width: 145, child: TextField(controller: _advanceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Advance Paid (₹)', border: OutlineInputBorder()))),
                  SizedBox(
                    width: 160,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _paymentMode,
                      decoration: const InputDecoration(labelText: 'Mode', border: OutlineInputBorder()),
                      items: _modes.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _paymentMode = v); },
                    ),
                  ),
                ],
              ),
              if (widget.packages.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Text('Packages & Rentals', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: widget.packages.where((p) => p.isActive).map((p) {
                    final sel = _selectedPkgIds.contains(p.id);
                    return FilterChip(
                      label: Text('${p.name} (₹${p.price.toStringAsFixed(0)}/${p.unit})', style: const TextStyle(fontSize: 11.5)),
                      selected: sel,
                      onSelected: (v) => setState(() {
                        if (v) { _selectedPkgIds.add(p.id); } else { _selectedPkgIds.remove(p.id); }
                        _recalcFromPackages();
                      }),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 12),
              GuestIdentityDocumentsSection(
                title: 'Client Identity Documents (optional)',
                rows: _clientDocs,
                onChanged: () => setState(() {}),
                border: border,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.25)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Detailed Pricing Breakdown', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                    const SizedBox(height: 8),
                    _priceRow('Hall Rent (${_selectedHall?.name ?? 'Hall'} • $_daysCount day(s))', _num(_hallRentCtrl)),
                    if (_num(_cateringCtrl) > 0) _priceRow('Catering (${_guestsCtrl.text} guests)', _num(_cateringCtrl)),
                    if (_num(_decorCtrl) > 0) _priceRow('Decoration', _num(_decorCtrl)),
                    if (_num(_addServicesCtrl) > 0) _priceRow('Packages & Add-ons (${_selectedPkgIds.length})', _num(_addServicesCtrl)),
                    const Divider(height: 14),
                    _priceRow('Subtotal', _subtotal, bold: true),
                    if (_effectiveDiscount > 0)
                      _priceRow('Discount', -_effectiveDiscount, color: const Color(0xFF16A34A)),
                    if (_num(_taxCtrl) > 0) _priceRow('Tax', _num(_taxCtrl)),
                    const Divider(height: 14),
                    _priceRow('Total Quotation', _totalQuotation, bold: true),
                    _priceRow('Advance Paid', _num(_advanceCtrl), color: const Color(0xFF1D4ED8)),
                    _priceRow('Balance Due', balance.toDouble(), bold: true, color: const Color(0xFFD97706)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _saving ? null : _submit,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
          child: Text(_saving ? 'Saving...' : 'Create Quotation & Receipt'),
        ),
      ],
    );
  }

  Widget _priceRow(String label, double amount, {bool bold = false, Color? color}) {
    final sign = amount < 0 ? '-' : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, fontWeight: bold ? FontWeight.w800 : FontWeight.w500)),
          Text(
            '$sign₹${amount.abs().toStringAsFixed(0)}',
            style: TextStyle(fontSize: 12.5, fontWeight: bold ? FontWeight.w800 : FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}
