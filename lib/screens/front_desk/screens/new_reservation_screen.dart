import 'package:material_ui/material_ui.dart';
import '../widgets/reservation/index.dart';

class NewReservationScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const NewReservationScreen({super.key, this.onBack});

  @override
  State<NewReservationScreen> createState() => _NewReservationScreenState();
}

class _NewReservationScreenState extends State<NewReservationScreen>
    with TickerProviderStateMixin {
  // Controllers
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _idNumCtrl = TextEditingController();
  final _requestCtrl = TextEditingController();
  final _advanceCtrl = TextEditingController();
  final _guestSearchCtrl = TextEditingController();

  // Form state
  final _formKey = GlobalKey<FormState>();
  String _guestType = 'Individual';
  String _idProof = 'Aadhaar Card';
  String _roomFilter = 'All Rooms';
  String _paymentMode = 'Credit Card';
  bool _sendConfirmation = true;
  bool _isSearchingGuest = false;
  bool _guestFound = false;

  // Date state
  DateTime _checkIn = DateTime.now().add(const Duration(days: 1));
  DateTime _checkOut = DateTime.now().add(const Duration(days: 3));

  // Multi-room selection
  final Set<int> _selectedRoomIndices = {};

  // Animation controllers
  late AnimationController _calendarAnimController;
  late AnimationController _guestSearchAnimController;
  late AnimationController _roomCardAnimController;
  late AnimationController _counterController;

  @override
  void initState() {
    super.initState();
    _calendarAnimController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _guestSearchAnimController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _roomCardAnimController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _counterController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _calendarAnimController.forward();
    _roomCardAnimController.forward();
    _counterController.forward();
    _advanceCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _idNumCtrl.dispose();
    _requestCtrl.dispose();
    _advanceCtrl.dispose();
    _guestSearchCtrl.dispose();
    _calendarAnimController.dispose();
    _guestSearchAnimController.dispose();
    _roomCardAnimController.dispose();
    _counterController.dispose();
    super.dispose();
  }

  // Computed values
  int get _nights => _checkOut.difference(_checkIn).inDays.clamp(1, 365);
  List<Room> get _selectedRooms =>
      _selectedRoomIndices.map((i) => getDefaultRooms()[i]).toList();
  int get _totalRent => _selectedRooms.fold(0, (sum, r) => sum + r.rate * _nights);
  int get _totalTax => (_totalRent * 0.18).round();
  int get _totalAmount => _totalRent + _totalTax;
  int get _advanceAmount =>
      int.tryParse(_advanceCtrl.text.replaceAll(',', '').trim()) ?? 0;
  int get _balanceAmount => (_totalAmount - _advanceAmount).clamp(0, _totalAmount);
  bool get _isFormValid =>
      _nameCtrl.text.trim().isNotEmpty &&
      _phoneCtrl.text.trim().isNotEmpty &&
      _selectedRoomIndices.isNotEmpty;

  Future<void> _searchGuest() async {
    final phone = _guestSearchCtrl.text.trim().replaceAll(' ', '');
    if (phone.length < 10) return;

    setState(() => _isSearchingGuest = true);
    _guestSearchAnimController.forward(from: 0);

    await Future.delayed(const Duration(milliseconds: 800));

    final guest = getDefaultGuestDB()[phone];
    if (guest != null) {
      _nameCtrl.text = guest.name;
      _phoneCtrl.text = guest.phone;
      _emailCtrl.text = guest.email;
      _idProof = guest.idProof;
      _idNumCtrl.text = guest.idNumber;
      _guestType = guest.guestType;
      setState(() {
        _guestFound = true;
        _isSearchingGuest = false;
      });
      _guestSearchAnimController.reverse();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text('Guest found: ${guest.name}${guest.isVip ? ' (VIP)' : ''}'),
              ],
            ),
            backgroundColor: const Color(0xFF16A34A),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } else {
      setState(() {
        _guestFound = false;
        _isSearchingGuest = false;
      });
      _guestSearchAnimController.reverse();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('Guest not found. Creating new guest profile.'),
              ],
            ),
            backgroundColor: const Color(0xFFD97706),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  void _toggleRoomSelection(int index) {
    setState(() {
      if (_selectedRoomIndices.contains(index)) {
        _selectedRoomIndices.remove(index);
      } else {
        _selectedRoomIndices.add(index);
      }
    });
  }

  void _clearForm() {
    _nameCtrl.clear();
    _phoneCtrl.clear();
    _emailCtrl.clear();
    _idNumCtrl.clear();
    _requestCtrl.clear();
    _advanceCtrl.clear();
    _guestSearchCtrl.clear();
    _selectedRoomIndices.clear();
    _guestFound = false;
    setState(() {});
  }

  void _confirmBooking() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRoomIndices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text('Please select at least one room'),
            ],
          ),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final roomNos = _selectedRooms.map((r) => r.no).join(', ');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text('Confirmed ${_selectedRooms.length} room(s): $roomNos for ${_nameCtrl.text}'),
          ],
        ),
        backgroundColor: const Color(0xFF16A34A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
    widget.onBack?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? Colors.white70 : const Color(0xFF64748B);
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);

    return Scaffold(
      backgroundColor: bgColor,
      body: Form(
        key: _formKey,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 1000;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ReservationHeader(
                    onBack: widget.onBack,
                    onClearForm: _clearForm,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                    cardBg: cardBg,
                    borderColor: borderColor,
                  ),
                  const SizedBox(height: 16),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: _buildLeftColumn(
                            cardBg,
                            borderColor,
                            isDark,
                            textPrimary,
                            textSecondary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 7,
                          child: _buildRightColumn(
                            cardBg,
                            borderColor,
                            isDark,
                            textPrimary,
                            textSecondary,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _buildLeftColumn(
                      cardBg,
                      borderColor,
                      isDark,
                      textPrimary,
                      textSecondary,
                    ),
                    const SizedBox(height: 16),
                    _buildRightColumn(
                      cardBg,
                      borderColor,
                      isDark,
                      textPrimary,
                      textSecondary,
                    ),
                  ],
                  const SizedBox(height: 16),
                  FooterInfoSection(
                    cardBg: cardBg,
                    borderColor: borderColor,
                    textSecondary: textSecondary,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLeftColumn(
    Color cardBg,
    Color borderColor,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Column(
      children: [
        ReservationDetailsSection(
          checkIn: _checkIn,
          checkOut: _checkOut,
          guestType: _guestType,
          onCheckInChanged: (date) => setState(() => _checkIn = date),
          onCheckOutChanged: (date) => setState(() => _checkOut = date),
          onGuestTypeChanged: (type) => setState(() => _guestType = type),
          cardBg: cardBg,
          borderColor: borderColor,
          isDark: isDark,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        GuestInformationSection(
          nameCtrl: _nameCtrl,
          phoneCtrl: _phoneCtrl,
          emailCtrl: _emailCtrl,
          idNumCtrl: _idNumCtrl,
          guestSearchCtrl: _guestSearchCtrl,
          idProof: _idProof,
          guestType: _guestType,
          onIdProofChanged: (v) => setState(() => _idProof = v),
          onGuestTypeChanged: (v) => setState(() => _guestType = v),
          onGuestSearch: _searchGuest,
          isSearchingGuest: _isSearchingGuest,
          guestFound: _guestFound,
          cardBg: cardBg,
          borderColor: borderColor,
          isDark: isDark,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        SpecialRequestsSection(
          requestCtrl: _requestCtrl,
          cardBg: cardBg,
          borderColor: borderColor,
          isDark: isDark,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
      ],
    );
  }

  Widget _buildRightColumn(
    Color cardBg,
    Color borderColor,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Column(
      children: [
        RoomSelectionSection(
          rooms: getDefaultRooms(),
          roomFilter: _roomFilter,
          selectedRoomIndices: _selectedRoomIndices,
          onRoomFilterChanged: (f) => setState(() => _roomFilter = f),
          onRoomSelectionChanged: _toggleRoomSelection,
          animationController: _roomCardAnimController,
          cardBg: cardBg,
          borderColor: borderColor,
          isDark: isDark,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        AvailabilityCalendarSection(
          checkIn: _checkIn,
          checkOut: _checkOut,
          onDateTap: (date) {
            if (date.isBefore(DateTime.now())) return;
            if (date.isBefore(_checkIn) || date.isAtSameMomentAs(_checkIn)) {
              setState(() => _checkIn = date);
            } else {
              setState(() => _checkOut = date);
            }
          },
          cardBg: cardBg,
          borderColor: borderColor,
          isDark: isDark,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: BookingSummarySection(
                selectedRooms: _selectedRooms,
                checkIn: _checkIn,
                checkOut: _checkOut,
                nights: _nights,
                totalRent: _totalRent,
                totalTax: _totalTax,
                totalAmount: _totalAmount,
                cardBg: cardBg,
                borderColor: borderColor,
                isDark: isDark,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: PaymentDetailsSection(
                paymentMode: _paymentMode,
                onPaymentModeChanged: (v) => setState(() => _paymentMode = v),
                advanceCtrl: _advanceCtrl,
                balanceAmount: _balanceAmount,
                totalAmount: _totalAmount,
                sendConfirmation: _sendConfirmation,
                onSendConfirmationChanged: (v) => setState(() => _sendConfirmation = v),
                isFormValid: _isFormValid,
                onPrintBooking: () {},
                onConfirmBooking: _confirmBooking,
                selectedRooms: _selectedRooms,
                guestName: _nameCtrl.text,
                cardBg: cardBg,
                borderColor: borderColor,
                isDark: isDark,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}