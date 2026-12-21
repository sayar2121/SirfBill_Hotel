part of 'quick_actions_panel.dart';

/// ============================================================
/// WALK-IN CHECK-IN DIALOG
/// ============================================================

class _WalkInCheckInDialog extends StatefulWidget {
  final BuildingDetails building;
  final List<RoomResponse> rooms;
  final List<RoomCategoryResponse> categories;
  final List<PricingPlanResponse> ratePlans;
  final VoidCallback onCompleted;

  const _WalkInCheckInDialog({
    required this.building,
    required this.rooms,
    required this.categories,
    required this.ratePlans,
    required this.onCompleted,
  });

  @override
  State<_WalkInCheckInDialog> createState() => _WalkInCheckInDialogState();
}

class _WalkInCheckInDialogState extends State<_WalkInCheckInDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _idNumberCtrl = TextEditingController();
  final _idTypeCtrl = TextEditingController(text: 'Aadhaar');
  final _depositCtrl = TextEditingController();
  String _paymentMode = 'Cash';
  String? _selectedCategoryId;
  String? _selectedRoomId;
  String? _selectedRatePlanId;
  int _nights = 1;
  int _adults = 1;
  int _children = 0;
  bool _isLoading = false;

  List<RoomResponse> get _availableRooms {
    return widget.rooms
        .where((r) => r.status.toLowerCase() == 'available')
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    return Dialog(
      child: Container(
        width: 560,
        constraints: const BoxConstraints(maxHeight: 700),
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
                    Text('Walk-in Check-in',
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
                Text(
                    '${widget.building.name} • ${_availableRooms.length} rooms available',
                    style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 20),
                Text('Guest Information',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textPrimary)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _field('Full Name *', _nameCtrl,
                            validator: (v) =>
                                v?.isEmpty == true ? 'Required' : null)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _field('Phone *', _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            validator: (v) =>
                                v?.isEmpty == true ? 'Required' : null)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _field('Email', _emailCtrl,
                            keyboardType: TextInputType.emailAddress)),
                    const SizedBox(width: 12),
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
                        decoration: _inputDecoration('ID Type *'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _field('ID Number *', _idNumberCtrl,
                    validator: (v) => v?.isEmpty == true ? 'Required' : null),
                const SizedBox(height: 20),
                Text('Stay Details',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textPrimary)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedCategoryId,
                        hint: const Text('Room Category *'),
                        items: widget.categories
                            .map((c) => DropdownMenuItem(
                                value: c.id,
                                child:
                                    Text('${c.name} (₹${c.basePrice}/night)')))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedCategoryId = v),
                        decoration: _inputDecoration('Category'),
                        validator: (v) => v == null ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedRoomId,
                        hint: const Text('Room *'),
                        items: _availableRooms
                            .map((r) => DropdownMenuItem(
                                value: r.id,
                                child: Text(
                                    'Room ${r.roomNumber} (${r.bedConfig})')))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedRoomId = v),
                        decoration: _inputDecoration('Room'),
                        validator: (v) => v == null ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedRatePlanId,
                        hint: const Text('Rate Plan'),
                        items: widget.ratePlans
                            .map((p) => DropdownMenuItem(
                                value: p.id,
                                child: Text(
                                    '${p.name} (₹${p.price.toStringAsFixed(0)})')))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedRatePlanId = v),
                        decoration: _inputDecoration('Rate Plan'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _numberField(
                            'Nights *',
                            _nights,
                            (v) =>
                                setState(() => _nights = int.tryParse(v) ?? 1),
                            min: 1)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _numberField(
                            'Adults *',
                            _adults,
                            (v) =>
                                setState(() => _adults = int.tryParse(v) ?? 1),
                            min: 1)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _numberField(
                            'Children',
                            _children,
                            (v) => setState(
                                () => _children = int.tryParse(v) ?? 0),
                            min: 0)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _field('Deposit Amount', _depositCtrl,
                            keyboardType: TextInputType.number, hint: '0')),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _paymentMode,
                        items: ['Cash', 'Card', 'UPI']
                            .map((e) =>
                                DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (v) => setState(() => _paymentMode = v!),
                        decoration: _inputDecoration('Payment Mode'),
                      ),
                    ),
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
                      label: Text(
                          _isLoading ? 'Checking in...' : 'Check-in Guest'),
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
      {String? hint,
      TextInputType? keyboardType,
      String? Function(String?)? validator}) {
    return Expanded(
      child: TextFormField(
        controller: ctrl,
        keyboardType: keyboardType,
        validator: validator,
        decoration: _inputDecoration(label).copyWith(hintText: hint),
      ),
    );
  }

  Widget _numberField(String label, int value, void Function(String) onChanged,
      {int min = 0}) {
    return Expanded(
      child: TextFormField(
        initialValue: value.toString(),
        keyboardType: TextInputType.number,
        onChanged: onChanged,
        validator: (v) {
          final n = int.tryParse(v ?? '');
          if (n == null || n < min) return 'Invalid';
          return null;
        },
        decoration: _inputDecoration(label),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null || _selectedRoomId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select category and room')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final category =
          widget.categories.firstWhere((c) => c.id == _selectedCategoryId);
      final room = widget.rooms.firstWhere((r) => r.id == _selectedRoomId);
      if (room.categoryId != category.id) {
        throw StateError('The selected room does not match the category.');
      }

      final deposit = _depositCtrl.text.trim();
      final depositAmount = deposit.isEmpty ? '0' : deposit;
      final parsedDeposit = double.tryParse(depositAmount);
      if (parsedDeposit == null || parsedDeposit < 0) {
        throw const FormatException('Enter a valid non-negative deposit.');
      }

      final guest = await FrontDeskGuestService.createGuest(
        GuestCreateRequest(
          propertyId: widget.building.propertyId,
          fullName: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
          country: 'India',
          category: 'Regular',
        ),
      );
      if (!mounted) return;
      if (guest.id.isEmpty) {
        throw StateError('The guest record was created without an ID.');
      }

      final today = DateTime.now();
      final reservation =
          await FrontDeskReservationService.createWalkInReservation(
        WalkInReservationCreate(
          propertyId: widget.building.propertyId,
          guestId: guest.id,
          checkInDate: DateFormat('yyyy-MM-dd').format(today),
          checkOutDate: DateFormat('yyyy-MM-dd')
              .format(today.add(Duration(days: _nights))),
          adults: _adults,
          children: _children,
          advanceAmount: '0',
          rooms: [
            {
              'room_category_id': category.id,
              'room_id': room.id,
              if (_selectedRatePlanId != null)
                'rate_plan_id': _selectedRatePlanId,
              'nightly_rate': category.basePrice,
              'accompanying_guests': [],
              'is_complimentary': false,
              'discount_amount': '0',
            },
          ],
        ),
      );
      if (!mounted) return;
      if (reservation.id.isEmpty) {
        throw StateError('The reservation was created without an ID.');
      }

      await FrontDeskReservationService.checkIn(
        reservation.id,
        CheckInRequest(
          roomId: room.id,
          idDocument: CheckInIdDocument(
            idType: _idTypeCtrl.text,
            idNumber: _idNumberCtrl.text.trim(),
            cformData: {},
          ),
          accompanyingGuests: [],
          depositAmount: depositAmount,
          paymentMode: _paymentMode,
        ),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Check-in complete for ${_nameCtrl.text} in Room ${room.roomNumber}')),
      );
      Navigator.pop(context);
      widget.onCompleted();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(HotelBuildingService.extractErrorMessage(e))),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
