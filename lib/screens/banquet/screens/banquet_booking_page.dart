import 'package:material_ui/material_ui.dart';
import '../../../utils/form_validators.dart';
import '../../front_desk/widgets/guest_identity_documents_section.dart';
import '../models/banquet_models.dart';
import '../services/banquet_service.dart';
import '../widgets/banquet_hall_booking_preview_card.dart';
import '../widgets/banquet_hall_picker_section.dart';
import '../widgets/banquet_settlement_dialog.dart';

/// Full-page Hall & Event Booking screen (replaces the modal dialog, showing live hall details alongside the form).
class BanquetBookingPage extends StatefulWidget {
  final String propertyId;
  final String? buildingId;
  final List<BanquetPackage> packages;
  final VoidCallback onBack;
  final VoidCallback onCreated;

  const BanquetBookingPage({
    super.key,
    required this.propertyId,
    this.buildingId,
    required this.packages,
    required this.onBack,
    required this.onCreated,
  });

  @override
  State<BanquetBookingPage> createState() => _BanquetBookingPageState();
}

class _BanquetBookingPageState extends State<BanquetBookingPage> {
  static const _eventTypes = ['Wedding', 'Corporate', 'Birthday', 'Anniversary'];
  static const _statuses = ['Confirmed', 'Quoted', 'Enquiry'];
  static const _modes = ['Cash', 'UPI', 'Card', 'BankTransfer', 'Online'];

  final _formKey = GlobalKey<FormState>();
  DateTime _eventDate = DateUtils.dateOnly(DateTime.now().add(const Duration(days: 1)));
  late DateTime _eventEndDate = _eventDate;
  String _eventType = 'Wedding';
  String _status = 'Confirmed';
  String _paymentMode = 'UPI';

  bool _loadingHalls = false;
  List<BanquetHall> _allHalls = const [];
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
      final results = await Future.wait([
        BanquetService.fetchHalls(propertyId: widget.propertyId, buildingId: widget.buildingId),
        BanquetService.fetchAvailableHalls(
          propertyId: widget.propertyId,
          eventDate: _fmt(_eventDate),
          eventEndDate: _fmt(_eventEndDate),
          eventType: _eventType,
          buildingId: widget.buildingId,
        ),
      ]);
      final allList = results[0];
      final availList = results[1];
      final isToday = !_eventDate.isAfter(DateUtils.dateOnly(DateTime.now()));
      const blocked = {'dirty', 'assigned', 'cleaning', 'inspection', 'maintenance', 'inactive'};
      final bookableList = isToday ? availList.where((h) => !blocked.contains(h.status.toLowerCase())).toList() : availList;
      if (!mounted) return;
      setState(() {
        _allHalls = allList;
        _availableHalls = availList;
        final matched = _selectedHall != null ? bookableList.where((h) => h.id == _selectedHall!.id).firstOrNull : null;
        if (matched != null) {
          _selectHall(matched);
        } else if (bookableList.isNotEmpty) {
          _selectHall(bookableList.first);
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
    _cateringCtrl.text = ((p?['per_plate'] ?? 0) * guests).toStringAsFixed(0);
    _decorCtrl.text = (p?['decoration_base'] ?? 0).toStringAsFixed(0);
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
    if (!(_formKey.currentState?.validate() ?? false)) return;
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
        'discount_percentage': _num(_discountPctCtrl).toStringAsFixed(2),
        'discount_amount': _num(_discountAmtCtrl).toStringAsFixed(2),
        'tax_amount': _num(_taxCtrl).toStringAsFixed(2),
        'advance_paid': _num(_advanceCtrl).toStringAsFixed(2),
        'payment_mode': _paymentMode,
        'packages': widget.packages.where((p) => _selectedPkgIds.contains(p.id)).map((p) => {
              'id': p.id, 'name': p.name, 'category': p.category, 'unit': p.unit, 'price': p.price, 'quantity': 1,
            }).toList(),
        if (_notesCtrl.text.trim().isNotEmpty) 'notes': _notesCtrl.text.trim(),
        'status': _status,
      });

      final readyDocs = _clientDocs.where((d) => d.bytes != null).toList();
      if (readyDocs.isNotEmpty) {
        await BanquetService.uploadBookingDocuments(
          bookingId: created.id,
          documents: readyDocs.map((d) => (bytes: d.bytes!, fileName: d.fileName, idType: d.idType, idNumber: d.idNumber, customDetails: d.customDetails)).toList(),
        );
      }

      if (!mounted) return;
      widget.onCreated();
      await showDialog<void>(
        context: context,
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
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final dateRangeText = _daysCount > 1 ? '${_fmt(_eventDate)} → ${_fmt(_eventEndDate)}' : _fmt(_eventDate);

    final preview = BanquetHallBookingPreviewCard(
      hall: _selectedHall,
      eventType: _eventType,
      dateRangeText: dateRangeText,
      daysCount: _daysCount,
      hallRent: _num(_hallRentCtrl),
      catering: _num(_cateringCtrl),
      decor: _num(_decorCtrl),
      addOns: _num(_addServicesCtrl),
      discount: _effectiveDiscount,
      tax: _num(_taxCtrl),
      totalQuotation: _totalQuotation,
      advancePaid: _num(_advanceCtrl),
    );

    final formCard = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(8)),
                child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 12),
            ],
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final today = DateUtils.dateOnly(DateTime.now());
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _eventDate.isBefore(today) ? today : _eventDate,
                      firstDate: today,
                      lastDate: today.add(const Duration(days: 730)),
                    );
                    if (d != null) {
                      setState(() { _eventDate = d; if (_eventEndDate.isBefore(d)) _eventEndDate = d; });
                      _recalcFromPackages();
                      _loadAvailableHalls();
                    }
                  },
                  icon: const Icon(Icons.calendar_today_rounded, size: 15),
                  label: Text('From: ${_fmt(_eventDate)}'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final d = await showDatePicker(context: context, initialDate: _eventEndDate.isBefore(_eventDate) ? _eventDate : _eventEndDate, firstDate: _eventDate, lastDate: DateTime.now().add(const Duration(days: 730)));
                    if (d != null) {
                      setState(() => _eventEndDate = d);
                      _recalcFromPackages();
                      _loadAvailableHalls();
                    }
                  },
                  icon: const Icon(Icons.event_rounded, size: 15),
                  label: Text('To: ${_fmt(_eventEndDate)} ($_daysCount ${_daysCount == 1 ? 'day' : 'days'})'),
                ),
                SizedBox(
                  width: 165,
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _eventType,
                    decoration: const InputDecoration(labelText: 'Event Type', isDense: true, border: OutlineInputBorder()),
                    items: _eventTypes.map((e) => DropdownMenuItem(value: e, child: Text(e, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) { if (v != null) { setState(() => _eventType = v); _loadAvailableHalls(); } },
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Status', isDense: true, border: OutlineInputBorder()),
                    items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) { if (v != null) setState(() => _status = v); },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            BanquetHallPickerSection(
              allHalls: _allHalls,
              availableHallIds: _availableHalls.map((h) => h.id).toSet(),
              availableById: {for (final h in _availableHalls) h.id: h},
              selectedHall: _selectedHall,
              eventType: _eventType,
              isTodayBooking: !_eventDate.isAfter(DateUtils.dateOnly(DateTime.now())),
              loading: _loadingHalls,
              onSelectHall: (h) => setState(() => _selectHall(h)),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 220,
                  child: TextFormField(
                    controller: _clientNameCtrl,
                    decoration: const InputDecoration(labelText: 'Client Name *', hintText: 'e.g. Rajesh Sharma', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Client Name is required' : null,
                  ),
                ),
                SizedBox(
                  width: 200,
                  child: TextFormField(
                    controller: _clientPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Client Phone *', hintText: 'e.g. 9876543210', border: OutlineInputBorder()),
                    validator: FormValidators.phone,
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: TextFormField(
                    controller: _clientEmailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Client Email', hintText: 'e.g. client@example.com', border: OutlineInputBorder()),
                    validator: FormValidators.email,
                  ),
                ),
                SizedBox(width: 260, child: TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Event Title', hintText: 'e.g. Sharma Wedding Reception', border: OutlineInputBorder()))),
                SizedBox(width: 110, child: TextField(controller: _guestsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Guests', border: OutlineInputBorder()))),
                SizedBox(width: 110, child: TextField(controller: _startTimeCtrl, decoration: const InputDecoration(labelText: 'Start Time', border: OutlineInputBorder()))),
                SizedBox(width: 110, child: TextField(controller: _endTimeCtrl, decoration: const InputDecoration(labelText: 'End Time', border: OutlineInputBorder()))),
                SizedBox(width: 145, child: TextField(controller: _hallRentCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Hall Rent (₹)', border: OutlineInputBorder()))),
                SizedBox(width: 145, child: TextField(controller: _cateringCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Catering (₹)', border: OutlineInputBorder()))),
                SizedBox(width: 145, child: TextField(controller: _decorCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Decor (₹)', border: OutlineInputBorder()))),
                SizedBox(width: 145, child: TextField(controller: _addServicesCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Add-ons (₹)', border: OutlineInputBorder()))),
                SizedBox(width: 145, child: TextField(controller: _discountPctCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Discount (%)', border: OutlineInputBorder()))),
                SizedBox(width: 145, child: TextField(controller: _discountAmtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Discount Amt (₹)', border: OutlineInputBorder()))),
                SizedBox(width: 145, child: TextField(controller: _taxCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Tax (₹)', border: OutlineInputBorder()))),
                SizedBox(width: 145, child: TextField(controller: _advanceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Advance Paid (₹)', border: OutlineInputBorder()))),
                SizedBox(
                  width: 170,
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _paymentMode,
                    decoration: const InputDecoration(labelText: 'Payment Mode', border: OutlineInputBorder()),
                    items: _modes.map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) { if (v != null) setState(() => _paymentMode = v); },
                  ),
                ),
              ],
            ),
            if (widget.packages.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text('Packages & Rentals', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: widget.packages.map((p) => FilterChip(
                      label: Text('${p.name} (₹${p.price.toStringAsFixed(0)}/${p.unit})', style: const TextStyle(fontSize: 11.5)),
                      selected: _selectedPkgIds.contains(p.id),
                      onSelected: (v) {
                        setState(() => v ? _selectedPkgIds.add(p.id) : _selectedPkgIds.remove(p.id));
                        _recalcFromPackages();
                      },
                    )).toList(),
              ),
            ],
            const SizedBox(height: 14),
            GuestIdentityDocumentsSection(
              title: 'Client Identity Documents (optional)',
              rows: _clientDocs,
              onChanged: () => setState(() {}),
              border: borderColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
            const SizedBox(height: 12),
            TextField(controller: _notesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Notes / Special Requests', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(onPressed: _saving ? null : widget.onBack, child: const Text('Cancel')),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _saving ? null : _submit,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14)),
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                  label: Text(_saving ? 'Creating...' : 'Create Booking & Receipt'),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 14 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(onPressed: widget.onBack, icon: const Icon(Icons.arrow_back_rounded), tooltip: 'Back to Banquet & Events'),
                const SizedBox(width: 6),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('New Hall & Event Booking', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      Text('Select dates & venue, view full hall specifications, and generate quotation/receipt', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, c) {
                if (c.maxWidth < 960) {
                  return Column(children: [preview, const SizedBox(height: 16), formCard]);
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: formCard),
                    const SizedBox(width: 18),
                    Expanded(flex: 4, child: preview),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
