import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/pricing_rules_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../models/front_desk_booking_models.dart';
import '../models/hotel_pricing_models.dart';
import '../services/front_desk_booking_service.dart';
import '../services/pms_reservation_service.dart';
import '../widgets/available_room_picker_card.dart';
import '../widgets/booking_live_summary_card.dart';
import '../widgets/booking_payment_card.dart';
import '../widgets/booking_receipt_modal.dart';
import '../widgets/guest_autocomplete_card.dart';

class NewReservationScreen extends ConsumerStatefulWidget {
  final VoidCallback? onBack;
  const NewReservationScreen({super.key, this.onBack});

  @override
  ConsumerState<NewReservationScreen> createState() => _NewReservationScreenState();
}

class _NewReservationScreenState extends ConsumerState<NewReservationScreen> {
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
  bool _assignRoomLater = false;
  String? _selectedCategoryId;
  final _nightlyRateCtrl = TextEditingController(text: '0.00');
  final _discountCtrl = TextEditingController(text: '0.00');

  // Step 3: Payment & Check-In
  List<HotelPricingRule> _pricingRules = const [];
  String _selectedRuleChoice = 'auto';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _initProperty();
    });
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

  bool get _isFutureCheckIn => _checkIn.isAfter(DateUtils.dateOnly(DateTime.now()));

  Future<void> _initProperty() async {
    try {
      final ctx = await ref.read(hotelPropertyContextProvider.notifier).ensureLoaded();
      if (!mounted) return;
      _propertyId = ctx.propertyId;
      _propertyName = ctx.propertyName;
      setState(() => _loadingInit = false);
      if (_propertyId.isNotEmpty) {
        _loadAvailableRooms();
        ref.read(pricingRulesProvider.notifier).ensureLoaded().then((_) {
          if (!mounted) return;
          setState(() {
            _pricingRules = ref.read(pricingRulesProvider).rules.where((r) => r.isActive).toList();
          });
        }).catchError((_) {});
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
          _applySelectedPricingRule();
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

  void _applySelectedPricingRule() {
    final room = _selectedRoom;
    if (room == null) return;
    final base = room.defaultBasePrice ?? room.basePrice;
    double rate;
    if (_selectedRuleChoice == 'auto') {
      rate = room.basePrice;
    } else if (_selectedRuleChoice == 'none') {
      rate = base;
    } else {
      final rule = _pricingRules.where((r) => r.id == _selectedRuleChoice).firstOrNull;
      if (rule == null) {
        rate = room.basePrice;
      } else if (rule.adjustmentType == 'flat_override' && rule.flatOverride != null) {
        rate = rule.flatOverride!;
      } else if (rule.adjustmentType == 'markup') {
        rate = base * (1 + rule.percentage / 100);
      } else {
        rate = (base * (1 - rule.percentage / 100)).clamp(0, double.infinity);
      }
    }
    _nightlyRateCtrl.text = rate.toStringAsFixed(2);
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
    if (!_assignRoomLater && _selectedRoom == null) {
      setState(() => _errorText = 'Please select an available room or enable Assign Room Later.');
      return;
    }
    final catId = _assignRoomLater
        ? (_selectedCategoryId ?? (_availableRooms.isNotEmpty ? _availableRooms.first.categoryId : ''))
        : _selectedRoom!.categoryId;
    if (catId.isEmpty) {
      setState(() => _errorText = 'Please select a room category.');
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
        'check_in_now': !_isFutureCheckIn && _checkInNow,
        if (_requestsCtrl.text.trim().isNotEmpty) 'special_requests': _requestsCtrl.text.trim(),
        'rooms': [
          {
            'room_category_id': catId,
            'room_id': _assignRoomLater ? null : _selectedRoom!.id,
            'nightly_rate': _nightlyRateCtrl.text.trim().isEmpty ? '0.00' : _nightlyRateCtrl.text.trim(),
            'discount_amount': _discountCtrl.text.trim().isEmpty ? '0.00' : _discountCtrl.text.trim(),
            if (_selectedRuleChoice != 'auto' && _selectedRuleChoice != 'none')
              'pricing_rule_id': _selectedRuleChoice,
            'is_complimentary': false,
            'accompanying_guests': [],
          },
        ],
      });

      if (!mounted) return;
      setState(() => _submitting = false);
      ref.read(hotelPropertyContextProvider.notifier).refresh();
      await showDialog<void>(
        context: context,
        builder: (_) => BookingReceiptModal(initialResult: result),
      );
      if (!mounted) return;
      if (widget.onBack != null) {
        widget.onBack!();
        return;
      }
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

    if (_loadingInit) {
      return const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: AppDashboardSectionsSkeleton(),
      );
    }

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
            final isFuture = day.isAfter(DateUtils.dateOnly(DateTime.now()));
            setState(() {
              _checkIn = day;
              if (isFuture) _checkInNow = false;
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
            _selectedCategoryId = r.categoryId;
            _applySelectedPricingRule();
          }),
          assignRoomLater: _assignRoomLater,
          onAssignRoomLaterChanged: (v) => setState(() {
            _assignRoomLater = v;
            if (v && _selectedCategoryId == null && _availableRooms.isNotEmpty) {
              _selectedCategoryId = _availableRooms.first.categoryId;
              _nightlyRateCtrl.text = _availableRooms.first.basePrice.toStringAsFixed(2);
            }
          }),
          selectedCategoryId: _selectedCategoryId,
          onCategorySelected: (catId) => setState(() {
            _selectedCategoryId = catId;
            final match = _availableRooms.where((r) => r.categoryId == catId).firstOrNull;
            if (match != null) _nightlyRateCtrl.text = match.basePrice.toStringAsFixed(2);
          }),
          nightlyRateCtrl: _nightlyRateCtrl,
          discountCtrl: _discountCtrl,
          cardBg: cardBg,
          border: border,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        BookingPaymentCard(
          pricingRules: _pricingRules,
          selectedRuleChoice: _selectedRuleChoice,
          onRuleChoiceChanged: (v) => setState(() {
            _selectedRuleChoice = v;
            _applySelectedPricingRule();
          }),
          advanceCtrl: _advanceCtrl,
          requestsCtrl: _requestsCtrl,
          paymentMode: _paymentMode,
          onPaymentModeChanged: (v) => setState(() => _paymentMode = v),
          adults: _adults,
          onAdultsChanged: (v) => _adults = v,
          children: _children,
          onChildrenChanged: (v) => _children = v,
          checkInNow: _checkInNow,
          isFutureCheckIn: _isFutureCheckIn,
          onCheckInNowChanged: (v) => setState(() => _checkInNow = v),
          cardBg: cardBg,
          border: border,
          textPrimary: textPrimary,
        ),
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
      checkInNow: !_isFutureCheckIn && _checkInNow,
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
}
