import 'package:flutter/material.dart';
import 'package:intl/intl.dart'
    show DateFormat;
import '../../models/hotel_front_desk_models.dart';
import '../../services/hotel_front_desk_service.dart';
import '../../widgets/app_toast.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';

class HotelGuestManagementScreen extends StatefulWidget {
  const HotelGuestManagementScreen({super.key});

  @override
  State<HotelGuestManagementScreen> createState() => _HotelGuestManagementScreenState();
}

class _HotelGuestManagementScreenState extends State<HotelGuestManagementScreen> {
  bool _isLoading = true;
  String? _error;
  String _propertyId = '';
  List<HotelGuest> _guests = [];
  int _total = 0;
  int _limit = 50;
  int _offset = 0;
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initialize();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _initialize() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final user = await HotelFrontDeskService.getCurrentUser();
      if (user == null || user.outletId.isEmpty) {
        throw Exception('Unable to determine building context');
      }
      final building = await HotelFrontDeskService.getBuildingDetails(user.outletId);
      _propertyId = building?.propertyId ?? '';
      await _loadGuests(reset: true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = HotelFrontDeskService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _loadGuests({bool reset = false}) async {
    if (reset) {
      _offset = 0;
      _guests = [];
    }
    try {
      // Use the list endpoint with search
      final response = await HotelFrontDeskService.listReservations(
        propertyId: _propertyId,
        limit: _limit,
        offset: _offset,
      );
      // Extract unique guests from reservations
      // In production, use a proper guest search endpoint
      final uniqueGuests = <String, HotelGuest>{};
      for (final r in response.reservations) {
        if (r.guest != null) uniqueGuests[r.guest!.id] = r.guest!;
      }
      if (!mounted) return;
      setState(() {
        _guests.addAll(uniqueGuests.values);
        _total = response.total;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = HotelFrontDeskService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading || _guests.length >= _total) return;
    _offset += _limit;
    await _loadGuests();
  }

  Future<void> _searchGuestByPhone() async {
    if (_searchQuery.trim().isEmpty) return;
    try {
      final guest = await HotelFrontDeskService.findGuestByPhone(_propertyId, _searchQuery.trim());
      if (guest != null && mounted) {
        _showGuestDialog(guest);
      } else if (mounted) {
        AppToast.show(context, message: 'Guest not found. Create new?', type: AppNotificationType.info);
        _showNewGuestDialog(phone: _searchQuery.trim());
      }
    } catch (e) {
      AppToast.show(context, message: HotelFrontDeskService.extractErrorMessage(e), type: AppNotificationType.error);
    }
  }

  void _showNewGuestDialog({String? phone}) {
    showDialog(
      context: context,
      builder: (_) => _NewGuestDialog(
        propertyId: _propertyId,
        initialPhone: phone,
        onCreated: () => _loadGuests(reset: true),
      ),
    );
  }

  void _showGuestDialog(HotelGuest guest) {
    showDialog(
      context: context,
      builder: (_) => _GuestDetailDialog(
        guest: guest,
        propertyId: _propertyId,
        onUpdated: () => _loadGuests(reset: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? Colors.white70 : const Color(0xFF64748B);
    final inputBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.people_alt_rounded, size: 22, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Guest Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: textPrimary)),
                      Text('Profiles, documents & loyalty', style: TextStyle(fontSize: 12, color: textSecondary)),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : () => _loadGuests(reset: true),
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: const Text('Refresh'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () => _showNewGuestDialog(),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D4ED8), foregroundColor: Colors.white),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text('New Guest'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Search Bar
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: 'Search by phone, name, or guest code...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 18),
                      isDense: true,
                      filled: true,
                      fillColor: inputBg,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: borderColor)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: borderColor)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    onSubmitted: (_) => _searchGuestByPhone(),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _searchGuestByPhone,
                  icon: const Icon(Icons.search_rounded, size: 17),
                  label: const Text('Search'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Guest List
          if (_isLoading && _guests.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text('Loading guests...', style: TextStyle(color: textSecondary)),
                  ],
                ),
              ),
            )
          else if (_error != null && _guests.isEmpty)
            _ErrorView(
              error: _error!,
              onRetry: () => _loadGuests(reset: true),
              cardBg: cardBg,
              borderColor: borderColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            )
          else if (_guests.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(Icons.person_off_rounded, size: 48, color: textSecondary.withValues(alpha: 0.5)),
                    const SizedBox(height: 16),
                    Text('No guests found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: textSecondary)),
                    const SizedBox(height: 8),
                    Text('Search by phone or create a new guest', style: TextStyle(color: textSecondary)),
                  ],
                ),
              ),
            )
          else
            Column(
              children: [
                ListView.separated(
                  controller: _scrollController,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _guests.length + (_guests.length < _total ? 1 : 0),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index >= _guests.length) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return _GuestCard(
                      guest: _guests[index],
                      cardBg: cardBg,
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      onTap: () => _showGuestDialog(_guests[index]),
                    );
                  },
                ),
                if (_guests.length < _total)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Showing ${_guests.length} of $_total guests', style: TextStyle(color: textSecondary)),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _GuestCard extends StatelessWidget {
  final HotelGuest guest;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onTap;

  const _GuestCard({
    required this.guest,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
              child: Text(
                guest.fullName.isNotEmpty ? guest.fullName[0].toUpperCase() : '?',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(guest.fullName, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary)),
                      const SizedBox(width: 8),
                      if (guest.category != 'Regular')
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: guest.category == 'VIP' ? const Color(0xFF7C3AED) : const Color(0xFF16A34A),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(guest.category, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(guest.phone, style: TextStyle(fontSize: 12, color: textSecondary)),
                  if (guest.email != null) Text(guest.email!, style: TextStyle(fontSize: 12, color: textSecondary)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('Code: ${guest.guestCode}', style: TextStyle(fontSize: 11, color: textSecondary)),
                      const SizedBox(width: 12),
                      Text('₹${guest.totalSpending.toStringAsFixed(0)} spent', style: TextStyle(fontSize: 11, color: textSecondary)),
                      if (guest.loyaltyPoints > 0) ...[
                        const SizedBox(width: 12),
                        Row(
                          children: [
                            Icon(Icons.stars_rounded, size: 12, color: Colors.amber[700]),
                            const SizedBox(width: 4),
                            Text('${guest.loyaltyPoints} pts', style: TextStyle(fontSize: 11, color: Colors.amber[700])),
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _ErrorView({
    required this.error,
    required this.onRetry,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 48, color: Color(0xFFEF4444)),
            const SizedBox(height: 12),
            Text('Error', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: textPrimary)),
            const SizedBox(height: 8),
            Text(error, style: TextStyle(color: textSecondary), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded), label: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

/// ============================================================
/// NEW GUEST DIALOG
/// ============================================================

class _NewGuestDialog extends StatefulWidget {
  final String propertyId;
  final String? initialPhone;
  final VoidCallback onCreated;

  const _NewGuestDialog({
    required this.propertyId,
    this.initialPhone,
    required this.onCreated,
  });

  @override
  State<_NewGuestDialog> createState() => _NewGuestDialogState();
}

class _NewGuestDialogState extends State<_NewGuestDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _countryCtrl = TextEditingController(text: 'India');
  String _category = 'Regular';
  final _idTypeCtrl = TextEditingController(text: 'Aadhaar');
  final _idNumberCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPhone != null) _phoneCtrl.text = widget.initialPhone!;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    return Dialog(
      child: Container(
        width: 520,
        constraints: const BoxConstraints(maxHeight: 680),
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
                    Text('New Guest', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: textPrimary)),
                    IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Create a new guest profile', style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 20),

                _field('Full Name *', _nameCtrl, validator: (v) => v?.isEmpty == true ? 'Required' : null),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _field('Phone *', _phoneCtrl, keyboardType: TextInputType.phone, validator: (v) => v?.isEmpty == true ? 'Required' : null)),
                    const SizedBox(width: 12),
                    Expanded(child: _field('Email', _emailCtrl, keyboardType: TextInputType.emailAddress)),
                  ],
                ),
                const SizedBox(height: 12),
                _field('Address', _addressCtrl, maxLines: 2),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _field('Country', _countryCtrl)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _category,
                        items: ['Regular', 'VIP', 'Corporate', 'OTA'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (v) => setState(() => _category = v!),
                        decoration: _inputDecoration('Category'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 12),
                Text('ID Document (Optional)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _idTypeCtrl.text,
                        items: ['Aadhaar', 'Passport', 'Driving License', 'Voter ID'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (v) => setState(() => _idTypeCtrl.text = v!),
                        decoration: _inputDecoration('ID Type'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _field('ID Number', _idNumberCtrl)),
                  ],
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: _isLoading ? null : () => Navigator.pop(context), child: const Text('Cancel')),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _submit,
                      icon: _isLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check_rounded),
                      label: Text(_isLoading ? 'Creating...' : 'Create Guest'),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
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
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  );

  Widget _field(String label, TextEditingController ctrl, {int maxLines = 1, TextInputType? keyboardType, String? Function(String?)? validator}) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: _inputDecoration(label),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await HotelFrontDeskService.createGuest(GuestCreateRequest(
        propertyId: widget.propertyId,
        fullName: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
        address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
        country: _countryCtrl.text.trim(),
        category: _category,
        idDocuments: _idNumberCtrl.text.isEmpty
            ? null
            : [
                GuestDocument(
                  idType: _idTypeCtrl.text,
                  idNumber: _idNumberCtrl.text.trim(),
                  cformData: {},
                ),
              ],
      ));

      if (!mounted) return;
      Navigator.pop(context);
      widget.onCreated();
      AppToast.show(context, message: 'Guest created successfully', type: AppNotificationType.success);
    } catch (e) {
      AppToast.show(context, message: HotelFrontDeskService.extractErrorMessage(e), type: AppNotificationType.error);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

/// ============================================================
/// GUEST DETAIL DIALOG
/// ============================================================

class _GuestDetailDialog extends StatefulWidget {
  final HotelGuest guest;
  final String propertyId;
  final VoidCallback onUpdated;

  const _GuestDetailDialog({
    required this.guest,
    required this.propertyId,
    required this.onUpdated,
  });

  @override
  State<_GuestDetailDialog> createState() => _GuestDetailDialogState();
}

class _GuestDetailDialogState extends State<_GuestDetailDialog> {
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
                        backgroundColor: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                        child: Text(
                          widget.guest.fullName.isNotEmpty ? widget.guest.fullName[0].toUpperCase() : '?',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.guest.fullName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: textPrimary)),
                          Text(widget.guest.guestCode, style: TextStyle(fontSize: 12, color: textSecondary)),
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
                      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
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

  Widget _buildViewMode(Color textPrimary, Color textSecondary, Color cardBg, Color borderColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _detailRow('Phone', widget.guest.phone, textPrimary, textSecondary),
        if (widget.guest.email != null) _detailRow('Email', widget.guest.email!, textPrimary, textSecondary),
        if (widget.guest.address != null) _detailRow('Address', widget.guest.address!, textPrimary, textSecondary),
        _detailRow('Country', widget.guest.country, textPrimary, textSecondary),
        _detailRow('Category', widget.guest.category, textPrimary, textSecondary),
        if (widget.guest.dob != null) _detailRow('Date of Birth', widget.guest.dob!, textPrimary, textSecondary),
        if (widget.guest.anniversary != null) _detailRow('Anniversary', widget.guest.anniversary!, textPrimary, textSecondary),
        _detailRow('Loyalty Points', '${widget.guest.loyaltyPoints}', textPrimary, textSecondary),
        _detailRow('Total Spending', '₹${widget.guest.totalSpending.toStringAsFixed(0)}', textPrimary, textSecondary),
        _detailRow('Outstanding Balance', '₹${widget.guest.outstandingBalance.toStringAsFixed(0)}', textPrimary, textSecondary),
        _detailRow('Created', widget.guest.createdAt, textPrimary, textSecondary),
        const SizedBox(height: 16),
        const Divider(),
        const SizedBox(height: 12),
        Text('ID Documents', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary)),
        const SizedBox(height: 8),
        if (widget.guest.idDocuments.isEmpty)
          Text('No documents', style: TextStyle(color: textSecondary))
        else
          ...widget.guest.idDocuments.map((doc) => Card(
                color: cardBg,
                child: ListTile(
                  leading: const Icon(Icons.credit_card_rounded),
                  title: Text(doc.idType, style: TextStyle(fontWeight: FontWeight.w600, color: textPrimary)),
                  subtitle: Text('${doc.idNumber} • ${doc.cformData.isNotEmpty ? 'C-form: Yes' : 'C-form: No'}', style: TextStyle(color: textSecondary)),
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
              Expanded(child: TextFormField(controller: _phoneCtrl, keyboardType: TextInputType.phone, decoration: _inputDecoration('Phone *'), validator: (v) => v?.isEmpty == true ? 'Required' : null)),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(controller: _emailCtrl, keyboardType: TextInputType.emailAddress, decoration: _inputDecoration('Email'))),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(controller: _addressCtrl, maxLines: 2, decoration: _inputDecoration('Address')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _category,
            items: ['Regular', 'VIP', 'Corporate', 'OTA'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => _category = v!),
            decoration: _inputDecoration('Category'),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: _isLoading ? null : () => setState(() => _isEditing = false), child: const Text('Cancel')),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                child: Text(_isLoading ? 'Saving...' : 'Save'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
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
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  );

  Widget _detailRow(String label, String value, Color textPrimary, Color textSecondary) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text(label, style: TextStyle(fontSize: 12, color: textSecondary, fontWeight: FontWeight.w600))),
          Expanded(child: Text(value, style: TextStyle(fontSize: 12, color: textPrimary))),
        ],
      ),
    );
  }

  Future<void> _save() async {
    // TODO: Implement guest update API call
    setState(() {
      _isEditing = false;
      _isLoading = false;
    });
    widget.onUpdated();
    if (mounted) Navigator.pop(context);
  }
}