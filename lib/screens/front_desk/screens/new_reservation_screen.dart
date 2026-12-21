import 'package:material_ui/material_ui.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/front_desk_booking_models.dart';
import '../services/front_desk_booking_service.dart';
import '../services/pms_reservation_service.dart';
import '../widgets/available_room_picker_card.dart';
import '../widgets/booking_live_summary_card.dart';
import '../widgets/booking_receipt_modal.dart';
import '../widgets/guest_autocomplete_card.dart';

class NewReservationScreen extends StatefulWidget {
  final VoidCallback? onBack;
  const NewReservationScreen({super.key, this.onBack});

  @override
  State<NewReservationScreen> createState() => _NewReservationScreenState();
}

class _NewReservationScreenState extends State<NewReservationScreen> {
  String _propertyId = '';
  String _propertyName = '';
  bool _loadingInit = true;
  bool _loadingRooms = false;
  bool _submitting = false;
  String? _errorText;
  String? _roomsError;

  // Step 1: Guest
  GuestProfileItem? _selectedGuest;
  final _fullNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _countryCtrl = TextEditingController(text: 'India');
  String _guestCategory = 'Regular';
  final List<PendingGuestDoc> _pendingDocs = [];

  // Step 2: Room & Dates
  DateTime _checkIn = DateUtils.dateOnly(DateTime.now());
  DateTime _checkOut = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1));
  List<AvailableRoomOption> _availableRooms = const [];
  AvailableRoomOption? _selectedRoom;
  final _nightlyRateCtrl = TextEditingController(text: '0.00');
  final _discountCtrl = TextEditingController(text: '0.00');

  // Step 3: Payment & Check-In
  final _advanceCtrl = TextEditingController(text: '0.00');
  final _requestsCtrl = TextEditingController();
  String _paymentMode = 'UPI';
  bool _checkInNow = true;
  int _adults = 2;
  int _children = 0;

  @override
  void initState() {
    super.initState();
    _nightlyRateCtrl.addListener(() => setState(() {}));
    _discountCtrl.addListener(() => setState(() {}));
    _advanceCtrl.addListener(() => setState(() {}));
    _initProperty();
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _countryCtrl.dispose();
    _nightlyRateCtrl.dispose();
    _discountCtrl.dispose();
    _advanceCtrl.dispose();
    _requestsCtrl.dispose();
    super.dispose();
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _initProperty() async {
    try {
      final propId = await HotelBuildingService.resolveDefaultPropertyId();
      final full = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propId);
      if (!mounted) return;
      _propertyId = full?.propertyId ?? propId;
      final propMap = full?.data['property'];
      _propertyName = propMap is Map ? (propMap['name']?.toString() ?? '') : '';
      setState(() => _loadingInit = false);
      if (_propertyId.isNotEmpty) {
        _loadAvailableRooms();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingInit = false;
        _errorText = FrontDeskBookingService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _loadAvailableRooms() async {
    if (_propertyId.isEmpty || !_checkOut.isAfter(_checkIn)) return;
    setState(() {
      _loadingRooms = true;
      _roomsError = null;
    });
    try {
      final list = await FrontDeskBookingService.fetchAvailableRooms(
        propertyId: _propertyId,
        checkInDate: _fmtDate(_checkIn),
        checkOutDate: _fmtDate(_checkOut),
      );
      final merged = <AvailableRoomOption>[...list];
      try {
        final cal = await PmsReservationService.fetchCalendar(
          propertyId: _propertyId,
          startDate: _fmtDate(_checkIn),
          endDate: _fmtDate(_checkOut.add(const Duration(days: 30))),
        );
        final availableIds = list.map((r) => r.id).toSet();
        for (final rm in cal.rooms) {
          final id = rm['id']?.toString() ?? '';
          if (id.isEmpty || availableIds.contains(id)) continue;
          final rNo = rm['room_number']?.toString() ?? '';
          final matchingRes = cal.reservations.where((res) {
            final matchRoom = res.roomId == id || (rNo.isNotEmpty && res.roomNumber == rNo);
            return matchRoom && ['checkedin', 'checked_in', 'confirmed', 'tentative'].contains(res.status.toLowerCase());
          }).toList();
          matchingRes.sort((a, b) => b.checkOutDate.compareTo(a.checkOutDate));
          final tillDate = matchingRes.isNotEmpty ? matchingRes.first.checkOutDate : null;
          merged.add(AvailableRoomOption.fromJson(rm).copyWith(reservedUntil: tillDate));
        }
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _availableRooms = merged;
        if (_selectedRoom != null && !list.any((r) => r.id == _selectedRoom!.id)) {
          _selectedRoom = null;
        }
        if (_selectedRoom == null && list.isNotEmpty) {
          _selectedRoom = list.first;
          _nightlyRateCtrl.text = list.first.basePrice.toStringAsFixed(2);
        }
        _loadingRooms = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingRooms = false;
        _roomsError = FrontDeskBookingService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _submitBooking() async {
    setState(() => _errorText = null);
    if (_propertyId.isEmpty) {
      setState(() => _errorText = 'No property found for current session.');
      return;
    }
    if (_selectedGuest == null &&
        (_fullNameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty)) {
      setState(() => _errorText = 'Select a returning guest or enter Full Name and Phone.');
      return;
    }
    if (!_checkOut.isAfter(_checkIn)) {
      setState(() => _errorText = 'Check-out date must be after check-in date.');
      return;
    }
    if (_selectedRoom == null) {
      setState(() => _errorText = 'Please select an available room.');
      return;
    }

    setState(() => _submitting = true);
    try {
      String guestId;
      if (_selectedGuest != null) {
        guestId = _selectedGuest!.id;
      } else {
        final createdGuest = await FrontDeskBookingService.createGuest(
          propertyId: _propertyId,
          fullName: _fullNameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
          country: _countryCtrl.text.trim(),
          category: _guestCategory,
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
        guestId = createdGuest.id;
      }

      final result = await FrontDeskBookingService.createFrontDeskBooking({
        'property_id': _propertyId,
        'guest_id': guestId,
        'source': 'WalkIn',
        'status': 'Confirmed',
        'check_in_date': _fmtDate(_checkIn),
        'check_out_date': _fmtDate(_checkOut),
        'adults': _adults,
        'children': _children,
        'advance_amount': _advanceCtrl.text.trim().isEmpty ? '0.00' : _advanceCtrl.text.trim(),
        'payment_mode': _paymentMode,
        'check_in_now': _checkInNow,
        if (_requestsCtrl.text.trim().isNotEmpty) 'special_requests': _requestsCtrl.text.trim(),
        'rooms': [
          {
            'room_category_id': _selectedRoom!.categoryId,
            'room_id': _selectedRoom!.id,
            'nightly_rate': _nightlyRateCtrl.text.trim().isEmpty ? '0.00' : _nightlyRateCtrl.text.trim(),
            'discount_amount': _discountCtrl.text.trim().isEmpty ? '0.00' : _discountCtrl.text.trim(),
            'is_complimentary': false,
            'accompanying_guests': [],
          },
        ],
      });

      if (!mounted) return;
      setState(() => _submitting = false);
      await showDialog<void>(
        context: context,
        builder: (_) => BookingReceiptModal(initialResult: result),
      );
      _loadAvailableRooms();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorText = FrontDeskBookingService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    if (_loadingInit) return const Center(child: CircularProgressIndicator());

    final nights = _checkOut.difference(_checkIn).inDays;
    final rate = double.tryParse(_nightlyRateCtrl.text.trim()) ?? 0.0;
    final discount = double.tryParse(_discountCtrl.text.trim()) ?? 0.0;
    final advance = double.tryParse(_advanceCtrl.text.trim()) ?? 0.0;

    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GuestAutocompleteCard(
          propertyId: _propertyId,
          selectedGuest: _selectedGuest,
          fullNameCtrl: _fullNameCtrl,
          phoneCtrl: _phoneCtrl,
          emailCtrl: _emailCtrl,
          addressCtrl: _addressCtrl,
          countryCtrl: _countryCtrl,
          guestCategory: _guestCategory,
          onCategoryChanged: (c) => setState(() => _guestCategory = c),
          onGuestSelected: (g) => setState(() => _selectedGuest = g),
          pendingDocs: _pendingDocs,
          onDocsChanged: () => setState(() {}),
          cardBg: cardBg,
          border: border,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        AvailableRoomPickerCard(
          checkIn: _checkIn,
          checkOut: _checkOut,
          onCheckInChanged: (d) {
            final day = DateUtils.dateOnly(d);
            setState(() {
              _checkIn = day;
              if (!_checkOut.isAfter(_checkIn)) {
                _checkOut = _checkIn.add(const Duration(days: 1));
              }
            });
            _loadAvailableRooms();
          },
          onCheckOutChanged: (d) {
            setState(() => _checkOut = DateUtils.dateOnly(d));
            _loadAvailableRooms();
          },
          availableRooms: _availableRooms,
          loadingRooms: _loadingRooms,
          roomsError: _roomsError,
          selectedRoom: _selectedRoom,
          onRoomSelected: (r) => setState(() {
            _selectedRoom = r;
            _nightlyRateCtrl.text = r.basePrice.toStringAsFixed(2);
          }),
          nightlyRateCtrl: _nightlyRateCtrl,
          discountCtrl: _discountCtrl,
          cardBg: cardBg,
          border: border,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _buildPaymentCard(cardBg, border, textPrimary),
      ],
    );

    final summaryCard = BookingLiveSummaryCard(
      isReturningGuest: _selectedGuest != null,
      guestName: _selectedGuest?.fullName ?? _fullNameCtrl.text,
      selectedRoom: _selectedRoom,
      nights: nights,
      nightlyRate: rate,
      discountAmount: discount,
      advancePaid: advance,
      checkInNow: _checkInNow,
      submitting: _submitting,
      onSubmit: _submitBooking,
      cardBg: cardBg,
      border: border,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
    );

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
                      Text('Front Desk Reservation & Check-In', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
                      if (_propertyName.isNotEmpty)
                        Text(_propertyName, style: TextStyle(fontSize: 12, color: textSecondary)),
                    ],
                  ),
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
            LayoutBuilder(
              builder: (context, c) {
                if (c.maxWidth < 960) {
                  return Column(children: [leftColumn, const SizedBox(height: 16), summaryCard]);
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: leftColumn),
                    const SizedBox(width: 18),
                    Expanded(flex: 4, child: summaryCard),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentCard(Color cardBg, Color border, Color textPrimary) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: const Color(0xFF1E3A8A).withValues(alpha: 0.14),
                child: const Text('3', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF1E3A8A))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Payment & Check-In', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: textPrimary)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 170,
                child: TextFormField(
                  controller: _advanceCtrl,
                  decoration: InputDecoration(labelText: 'Advance Paid (₹)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                ),
              ),
              SizedBox(
                width: 170,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _paymentMode,
                  decoration: InputDecoration(labelText: 'Payment Mode', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  items: const ['Cash', 'UPI', 'Card', 'BankTransfer', 'Online']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) { if (v != null) setState(() => _paymentMode = v); },
                ),
              ),
              SizedBox(
                width: 100,
                child: TextFormField(
                  initialValue: '$_adults',
                  decoration: InputDecoration(labelText: 'Adults', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  onChanged: (v) => _adults = int.tryParse(v) ?? 1,
                ),
              ),
              SizedBox(
                width: 100,
                child: TextFormField(
                  initialValue: '$_children',
                  decoration: InputDecoration(labelText: 'Children', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  onChanged: (v) => _children = int.tryParse(v) ?? 0,
                ),
              ),
              SizedBox(
                width: 260,
                child: TextFormField(
                  controller: _requestsCtrl,
                  decoration: InputDecoration(labelText: 'Special Requests', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Check-in Immediately', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: textPrimary)),
                    const Text('On = CheckedIn & Room Occupied • Off = Reserve for Later', style: TextStyle(fontSize: 11.5)),
                  ],
                ),
              ),
              Switch(value: _checkInNow, onChanged: (v) => setState(() => _checkInNow = v)),
            ],
          ),
        ],
      ),
    );
  }
}
