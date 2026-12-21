import 'package:material_ui/material_ui.dart';
import '../../admin/models/room_category_model.dart';
import '../../admin/services/room_category_service.dart';
import '../models/hotel_room_model.dart';
import '../models/pms_reservation_models.dart';
import '../services/hotel_rooms_service.dart';
import '../services/pms_partner_service.dart';
import '../services/pms_reservation_service.dart';
import '../widgets/new_reservation_rooms_card.dart';
import '../widgets/new_reservation_source_fields.dart';

class NewReservationScreen extends StatefulWidget {
  final VoidCallback? onBack;
  const NewReservationScreen({super.key, this.onBack});

  @override
  State<NewReservationScreen> createState() => _NewReservationScreenState();
}

class _NewReservationScreenState extends State<NewReservationScreen> {
  bool _loading = true;
  bool _submitting = false;
  String? _errorText;
  String _propertyId = '';
  String _propertyName = '';

  List<PmsGuestOption> _guests = const [];
  List<RoomCategoryItem> _categories = const [];
  List<HotelRoomItem> _rooms = const [];
  List<PmsPartnerOption> _corporates = const [];
  List<PmsPartnerOption> _agents = const [];
  List<PmsPartnerOption> _otas = const [];
  List<PmsPartnerOption> _groups = const [];

  String _source = 'WalkIn';
  String _status = 'Confirmed';
  String? _selectedGuestId;
  String? _selectedCorpId;
  String? _selectedAgentId;
  String? _selectedOtaId;
  String? _selectedGroupId;

  DateTime _checkIn = DateTime.now();
  DateTime _checkOut = DateTime.now().add(const Duration(days: 1));
  int _adults = 1;
  int _children = 0;

  final _advanceCtrl = TextEditingController(text: '0.00');
  final _requestsCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _callerNameCtrl = TextEditingController();
  final _callerPhoneCtrl = TextEditingController();
  final _callRefCtrl = TextEditingController();
  final _webBookingIdCtrl = TextEditingController();
  final _utmSourceCtrl = TextEditingController();
  final _otaBookingIdCtrl = TextEditingController();
  final _otaConfirmCtrl = TextEditingController();
  final _corpRateCtrl = TextEditingController();
  final _corpVoucherCtrl = TextEditingController();
  final _agentVoucherCtrl = TextEditingController();
  final _groupRateCtrl = TextEditingController();
  final _loyaltyCtrl = TextEditingController(text: '0.00');

  final List<ReservationRoomLine> _roomLines = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _advanceCtrl.dispose();
    _requestsCtrl.dispose();
    _notesCtrl.dispose();
    _callerNameCtrl.dispose();
    _callerPhoneCtrl.dispose();
    _callRefCtrl.dispose();
    _webBookingIdCtrl.dispose();
    _utmSourceCtrl.dispose();
    _otaBookingIdCtrl.dispose();
    _otaConfirmCtrl.dispose();
    _corpRateCtrl.dispose();
    _corpVoucherCtrl.dispose();
    _agentVoucherCtrl.dispose();
    _groupRateCtrl.dispose();
    _loyaltyCtrl.dispose();
    for (final l in _roomLines) {
      l.dispose();
    }
    super.dispose();
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _errorText = null;
    });
    try {
      final ws = await HotelRoomsService.loadWorkspace();
      if (!mounted) return;
      _propertyId = ws.propertyId;
      _propertyName = ws.propertyName;
      _rooms = ws.rooms;

      if (_propertyId.isNotEmpty) {
        final results = await Future.wait([
          PmsPartnerService.fetchGuests(propertyId: _propertyId),
          RoomCategoryService.fetchRoomCategories(propertyId: _propertyId),
          PmsPartnerService.fetchCorporates(_propertyId),
          PmsPartnerService.fetchTravelAgents(_propertyId),
          PmsPartnerService.fetchOtas(_propertyId),
          PmsPartnerService.fetchGroupBookings(_propertyId),
        ]);
        if (!mounted) return;
        _guests = results[0] as List<PmsGuestOption>;
        _categories = results[1] as List<RoomCategoryItem>;
        _corporates = results[2] as List<PmsPartnerOption>;
        _agents = results[3] as List<PmsPartnerOption>;
        _otas = results[4] as List<PmsPartnerOption>;
        _groups = results[5] as List<PmsPartnerOption>;
      }

      if (_guests.isNotEmpty && _selectedGuestId == null) {
        _selectedGuestId = _guests.first.id;
      }
      if (_roomLines.isEmpty && _categories.isNotEmpty) {
        _roomLines.add(ReservationRoomLine(
          categoryId: _categories.first.id,
          rate: _categories.first.basePrice.toStringAsFixed(2),
        ));
      }
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorText = PmsReservationService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _quickCreateGuest() async {
    if (_propertyId.isEmpty) return;
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    String? err;

    final created = await showDialog<PmsGuestOption>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Quick Create Guest'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (err != null) Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12)),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name *')),
                const SizedBox(height: 8),
                TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone *')),
                const SizedBox(height: 8),
                TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email (optional)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) {
                  setLocal(() => err = 'Name and phone are required.');
                  return;
                }
                try {
                  final g = await PmsPartnerService.createGuest(
                    propertyId: _propertyId,
                    fullName: nameCtrl.text.trim(),
                    phone: phoneCtrl.text.trim(),
                    email: emailCtrl.text.trim(),
                  );
                  if (ctx.mounted) Navigator.pop(ctx, g);
                } catch (e) {
                  setLocal(() => err = PmsPartnerService.extractErrorMessage(e));
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
    if (created != null && mounted) {
      setState(() {
        _guests = [created, ..._guests];
        _selectedGuestId = created.id;
      });
    }
  }

  Future<void> _submit() async {
    setState(() => _errorText = null);
    if (_propertyId.isEmpty) {
      setState(() => _errorText = 'No property found for current session.');
      return;
    }
    if (_selectedGuestId == null || _selectedGuestId!.isEmpty) {
      setState(() => _errorText = 'Please select or create a guest.');
      return;
    }
    if (!_checkOut.isAfter(_checkIn)) {
      setState(() => _errorText = 'Check-out date must be after check-in date.');
      return;
    }
    if (_roomLines.isEmpty) {
      setState(() => _errorText = 'At least 1 room is required.');
      return;
    }
    if (_source == 'OTA' && (_selectedOtaId == null || _otaBookingIdCtrl.text.trim().isEmpty)) {
      setState(() => _errorText = 'OTA partner and OTA Booking ID are required.');
      return;
    }
    if (_source == 'Corporate' && _selectedCorpId == null) {
      setState(() => _errorText = 'Corporate account is required.');
      return;
    }
    if (_source == 'TravelAgent' && _selectedAgentId == null) {
      setState(() => _errorText = 'Travel Agent is required.');
      return;
    }
    if (_source == 'Group' && _selectedGroupId == null) {
      setState(() => _errorText = 'Group Booking is required.');
      return;
    }

    final payload = <String, dynamic>{
      'property_id': _propertyId,
      'guest_id': _selectedGuestId,
      'check_in_date': _fmtDate(_checkIn),
      'check_out_date': _fmtDate(_checkOut),
      'status': _status,
      'adults': _adults,
      'children': _children,
      'advance_amount': _advanceCtrl.text.trim().isEmpty ? '0.00' : _advanceCtrl.text.trim(),
      if (_requestsCtrl.text.trim().isNotEmpty) 'special_requests': _requestsCtrl.text.trim(),
      if (_notesCtrl.text.trim().isNotEmpty) 'internal_notes': _notesCtrl.text.trim(),
      'rooms': _roomLines.map((l) => {
        'room_category_id': l.categoryId,
        if (l.roomId != null) 'room_id': l.roomId,
        'nightly_rate': l.rateCtrl.text.trim().isEmpty ? '0.00' : l.rateCtrl.text.trim(),
        'discount_amount': l.discountCtrl.text.trim().isEmpty ? '0.00' : l.discountCtrl.text.trim(),
        'is_complimentary': l.isComplimentary,
      }).toList(),
    };

    if (_source == 'Phone') {
      if (_callerNameCtrl.text.trim().isNotEmpty) payload['caller_name'] = _callerNameCtrl.text.trim();
      if (_callerPhoneCtrl.text.trim().isNotEmpty) payload['caller_phone'] = _callerPhoneCtrl.text.trim();
      if (_callRefCtrl.text.trim().isNotEmpty) payload['call_reference'] = _callRefCtrl.text.trim();
    } else if (_source == 'Website') {
      if (_webBookingIdCtrl.text.trim().isNotEmpty) payload['website_booking_id'] = _webBookingIdCtrl.text.trim();
      if (_utmSourceCtrl.text.trim().isNotEmpty) payload['utm_source'] = _utmSourceCtrl.text.trim();
    } else if (_source == 'OTA') {
      payload['ota_id'] = _selectedOtaId;
      payload['ota_booking_id'] = _otaBookingIdCtrl.text.trim();
      if (_otaConfirmCtrl.text.trim().isNotEmpty) payload['ota_confirmation_number'] = _otaConfirmCtrl.text.trim();
    } else if (_source == 'Corporate') {
      payload['corporate_id'] = _selectedCorpId;
      if (_corpRateCtrl.text.trim().isNotEmpty) payload['corporate_contract_rate'] = _corpRateCtrl.text.trim();
      if (_corpVoucherCtrl.text.trim().isNotEmpty) payload['corporate_voucher_number'] = _corpVoucherCtrl.text.trim();
    } else if (_source == 'TravelAgent') {
      payload['travel_agent_id'] = _selectedAgentId;
      if (_agentVoucherCtrl.text.trim().isNotEmpty) payload['travel_agent_voucher_number'] = _agentVoucherCtrl.text.trim();
    } else if (_source == 'Group') {
      payload['group_booking_id'] = _selectedGroupId;
      if (_groupRateCtrl.text.trim().isNotEmpty) payload['group_rate_override'] = _groupRateCtrl.text.trim();
    } else if (_source == 'RepeatGuest') {
      payload['loyalty_discount'] = _loyaltyCtrl.text.trim().isEmpty ? '0.00' : _loyaltyCtrl.text.trim();
    }

    setState(() => _submitting = true);
    try {
      final res = await PmsReservationService.createBySource(source: _source, payload: payload);
      if (!mounted) return;
      final code = res['reservation'] is Map ? (res['reservation']['booking_code'] ?? '') : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reservation created${code.toString().isNotEmpty ? ': $code' : ''}')),
      );
      widget.onBack?.call();
      setState(() => _submitting = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorText = PmsReservationService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final nights = _checkOut.difference(_checkIn).inDays;

    if (_loading) return const Center(child: CircularProgressIndicator());

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (widget.onBack != null)
                IconButton(onPressed: widget.onBack, icon: const Icon(Icons.arrow_back_rounded)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('New Reservation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
                    if (_propertyName.isNotEmpty) Text(_propertyName, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                icon: _submitting
                    ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.check_rounded, size: 17),
                label: Text(_submitting ? 'Creating...' : 'Create Booking'),
              ),
            ],
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFDC2626).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
              child: Text(_errorText!, style: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w600)),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Booking Source', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: textPrimary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: pmsBookingSources.map((s) {
                    return ChoiceChip(
                      label: Text(s),
                      selected: _source == s,
                      onSelected: (_) => setState(() => _source = s),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                NewReservationSourceFields(
                  source: _source,
                  corporates: _corporates,
                  agents: _agents,
                  otas: _otas,
                  groups: _groups,
                  selectedCorporateId: _selectedCorpId,
                  selectedAgentId: _selectedAgentId,
                  selectedOtaId: _selectedOtaId,
                  selectedGroupId: _selectedGroupId,
                  onCorporateChanged: (v) => setState(() => _selectedCorpId = v),
                  onAgentChanged: (v) => setState(() => _selectedAgentId = v),
                  onOtaChanged: (v) => setState(() => _selectedOtaId = v),
                  onGroupChanged: (v) => setState(() => _selectedGroupId = v),
                  callerNameCtrl: _callerNameCtrl,
                  callerPhoneCtrl: _callerPhoneCtrl,
                  callRefCtrl: _callRefCtrl,
                  webBookingIdCtrl: _webBookingIdCtrl,
                  utmSourceCtrl: _utmSourceCtrl,
                  otaBookingIdCtrl: _otaBookingIdCtrl,
                  otaConfirmCtrl: _otaConfirmCtrl,
                  corpRateCtrl: _corpRateCtrl,
                  corpVoucherCtrl: _corpVoucherCtrl,
                  agentVoucherCtrl: _agentVoucherCtrl,
                  groupRateCtrl: _groupRateCtrl,
                  loyaltyDiscountCtrl: _loyaltyCtrl,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 280,
                      child: DropdownButtonFormField<String>(
                        initialValue: _guests.any((g) => g.id == _selectedGuestId) ? _selectedGuestId : null,
                        decoration: const InputDecoration(labelText: 'Guest *', border: OutlineInputBorder()),
                        items: _guests.map((g) => DropdownMenuItem(value: g.id, child: Text('${g.name} (${g.phone})'))).toList(),
                        onChanged: (v) => setState(() => _selectedGuestId = v),
                      ),
                    ),
                    OutlinedButton.icon(onPressed: _quickCreateGuest, icon: const Icon(Icons.person_add_alt_1_rounded, size: 17), label: const Text('New Guest')),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: _checkIn, firstDate: DateTime.now().subtract(const Duration(days: 7)), lastDate: DateTime.now().add(const Duration(days: 365)));
                        if (picked != null) setState(() => _checkIn = picked);
                      },
                      icon: const Icon(Icons.login_rounded, size: 16),
                      label: Text('In: ${_fmtDate(_checkIn)}'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: _checkOut.isAfter(_checkIn) ? _checkOut : _checkIn.add(const Duration(days: 1)), firstDate: _checkIn.add(const Duration(days: 1)), lastDate: DateTime.now().add(const Duration(days: 366)));
                        if (picked != null) setState(() => _checkOut = picked);
                      },
                      icon: const Icon(Icons.logout_rounded, size: 16),
                      label: Text('Out: ${_fmtDate(_checkOut)} (${nights > 0 ? nights : 0}N)'),
                    ),
                    DropdownButton<String>(
                      value: _status,
                      items: const ['Confirmed', 'Tentative'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _status = v);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    SizedBox(width: 120, child: TextFormField(initialValue: '$_adults', decoration: const InputDecoration(labelText: 'Adults', border: OutlineInputBorder()), onChanged: (v) => _adults = int.tryParse(v) ?? 1)),
                    SizedBox(width: 120, child: TextFormField(initialValue: '$_children', decoration: const InputDecoration(labelText: 'Children', border: OutlineInputBorder()), onChanged: (v) => _children = int.tryParse(v) ?? 0)),
                    SizedBox(width: 160, child: TextFormField(controller: _advanceCtrl, decoration: const InputDecoration(labelText: 'Advance (₹)', border: OutlineInputBorder()))),
                    SizedBox(width: 240, child: TextFormField(controller: _requestsCtrl, decoration: const InputDecoration(labelText: 'Special Requests', border: OutlineInputBorder()))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          NewReservationRoomsCard(
            roomLines: _roomLines,
            categories: _categories,
            rooms: _rooms,
            cardBg: cardBg,
            border: border,
            textPrimary: textPrimary,
            onChanged: () => setState(() {}),
          ),
        ],
      ),
      ),
    );
  }
}
