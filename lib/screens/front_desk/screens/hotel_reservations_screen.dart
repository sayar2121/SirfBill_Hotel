import 'package:flutter/material.dart';
import 'package:intl/intl.dart'
    show DateFormat;
import '../../models/hotel_front_desk_models.dart';
import '../../services/hotel_front_desk_service.dart';
import '../../widgets/app_toast.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';

class HotelReservationsScreen extends StatefulWidget {
  const HotelReservationsScreen({super.key});

  @override
  State<HotelReservationsScreen> createState() => _HotelReservationsScreenState();
}

class _HotelReservationsScreenState extends State<HotelReservationsScreen> {
  bool _isLoading = true;
  String? _error;
  String _propertyId = '';
  List<HotelReservation> _reservations = [];
  int _total = 0;
  int _limit = 50;
  int _offset = 0;
  String _searchQuery = '';
  String _statusFilter = 'All';
  String _sourceFilter = 'All';
  DateTime? _checkInFrom;
  DateTime? _checkInTo;
  String? _guestId;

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
      await _loadReservations(reset: true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = HotelFrontDeskService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _loadReservations({bool reset = false}) async {
    if (reset) {
      _offset = 0;
      _reservations = [];
    }
    try {
      final response = await HotelFrontDeskService.listReservations(
        propertyId: _propertyId,
        source: _sourceFilter == 'All' ? null : _sourceFilter,
        status: _statusFilter == 'All' ? null : _statusFilter,
        checkInFrom: _checkInFrom != null ? DateFormat('yyyy-MM-dd').format(_checkInFrom!) : null,
        checkInTo: _checkInTo != null ? DateFormat('yyyy-MM-dd').format(_checkInTo!) : null,
        guestId: _guestId,
        limit: _limit,
        offset: _offset,
      );
      if (!mounted) return;
      setState(() {
        _reservations.addAll(response.reservations);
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
    if (_isLoading || _reservations.length >= _total) return;
    _offset += _limit;
    await _loadReservations();
  }

  void _onFilterChanged() {
    _loadReservations(reset: true);
  }

  Future<void> _showDateRangePicker() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _checkInFrom != null && _checkInTo != null
          ? DateTimeRange(start: _checkInFrom!, end: _checkInTo!)
          : null,
    );
    if (picked != null && mounted) {
      setState(() {
        _checkInFrom = picked.start;
        _checkInTo = picked.end;
      });
      _onFilterChanged();
    }
  }

  void _clearDateFilter() {
    setState(() {
      _checkInFrom = null;
      _checkInTo = null;
    });
    _onFilterChanged();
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
                    child: const Icon(Icons.calendar_month_rounded, size: 22, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Reservations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: textPrimary)),
                      Text('Manage all reservation types', style: TextStyle(fontSize: 12, color: textSecondary)),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  if (_checkInFrom != null || _checkInTo != null)
                    TextButton.icon(
                      onPressed: _clearDateFilter,
                      icon: const Icon(Icons.clear_rounded, size: 16),
                      label: const Text('Clear Date'),
                    ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : () => _loadReservations(reset: true),
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: const Text('Refresh'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () => _showNewReservationDialog(context),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D4ED8), foregroundColor: Colors.white),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text('New Reservation'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Filters
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (v) {
                          _searchQuery = v;
                          // Debounce would be better in production
                        },
                        decoration: InputDecoration(
                          hintText: 'Search booking code, guest name, phone...',
                          prefixIcon: const Icon(Icons.search_rounded, size: 18),
                          isDense: true,
                          filled: true,
                          fillColor: inputBg,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: borderColor)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: borderColor)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _FilterChip(
                      label: _sourceFilter,
                      options: ['All', 'WalkIn', 'Phone', 'Website', 'OTA', 'Corporate', 'TravelAgent', 'Group', 'RepeatGuest'],
                      onChanged: (v) => setState(() => _sourceFilter = v!),
                    ),
                    const SizedBox(width: 12),
                    _FilterChip(
                      label: _statusFilter,
                      options: ['All', 'Pending', 'Confirmed', 'CheckedIn', 'CheckedOut', 'Cancelled', 'NoShow'],
                      onChanged: (v) => setState(() => _statusFilter = v!),
                    ),
                    const SizedBox(width: 12),
                    _DateRangeButton(
                      hasRange: _checkInFrom != null,
                      label: _checkInFrom != null
                          ? '${DateFormat('MMM d').format(_checkInFrom!)} - ${DateFormat('MMM d, y').format(_checkInTo!)}'
                          : 'Check-in Date',
                      onTap: _showDateRangePicker,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Results
          if (_isLoading && _reservations.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text('Loading reservations...', style: TextStyle(color: textSecondary)),
                  ],
                ),
              ),
            )
          else if (_error != null && _reservations.isEmpty)
            _ErrorView(
              error: _error!,
              onRetry: () => _loadReservations(reset: true),
              cardBg: cardBg,
              borderColor: borderColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            )
          else if (_reservations.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(Icons.event_busy_rounded, size: 48, color: textSecondary.withValues(alpha: 0.5)),
                    const SizedBox(height: 16),
                    Text('No reservations found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: textSecondary)),
                    const SizedBox(height: 8),
                    Text('Try adjusting filters or create a new reservation', style: TextStyle(color: textSecondary)),
                  ],
                ),
              ),
            )
          else
            Column(
              children: [
                // Reservation Cards
                ListView.separated(
                  controller: _scrollController,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _reservations.length + (_reservations.length < _total ? 1 : 0),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index >= _reservations.length) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return _ReservationCard(
                      reservation: _reservations[index],
                      cardBg: cardBg,
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      onTap: () => _showReservationDetails(_reservations[index]),
                    );
                  },
                ),
                if (_reservations.length < _total)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Showing ${_reservations.length} of $_total reservations', style: TextStyle(color: textSecondary)),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  void _showNewReservationDialog(BuildContext context) {
    // TODO: Show reservation type selection dialog
    AppToast.show(context, message: 'New Reservation dialog - Coming Soon', type: AppNotificationType.info);
  }

  void _showReservationDetails(HotelReservation reservation) {
    // TODO: Navigate to detail screen
    AppToast.show(context, message: 'Reservation ${reservation.bookingCode} - Detail view coming soon', type: AppNotificationType.info);
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  const _FilterChip({required this.label, required this.options, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      initialValue: label,
      onSelected: onChanged,
      itemBuilder: (_) => options.map((o) => PopupMenuItem(value: o, child: Text(o))).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).dividerColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_drop_down_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}

class _DateRangeButton extends StatelessWidget {
  final bool hasRange;
  final String label;
  final VoidCallback onTap;

  const _DateRangeButton({required this.hasRange, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: hasRange ? const Color(0xFF1D4ED8) : Theme.of(context).dividerColor),
          borderRadius: BorderRadius.circular(8),
          color: hasRange ? const Color(0xFF1D4ED8).withValues(alpha: 0.08) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_today_rounded, size: 16, color: hasRange ? const Color(0xFF1D4ED8) : null),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: hasRange ? const Color(0xFF1D4ED8) : null)),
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

class _ReservationCard extends StatelessWidget {
  final HotelReservation reservation;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onTap;

  const _ReservationCard({
    required this.reservation,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.onTap,
  });

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return const Color(0xFF16A34A);
      case 'checkedin':
        return const Color(0xFF2563EB);
      case 'checkedout':
        return const Color(0xFF6366F1);
      case 'cancelled':
        return const Color(0xFFEF4444);
      case 'noshow':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFFD97706);
    }
  }

  String _formatDate(String iso) {
    try {
      return DateFormat('MMM d, yyyy').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(reservation.status.value);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text(reservation.bookingCode, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF1D4ED8))),
                ),
                const SizedBox(width: 8),
                Text(reservation.source.value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textSecondary)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                  child: Text(reservation.status.value, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor)),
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
                      Text(reservation.guest?.fullName ?? 'Guest', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary)),
                      if (reservation.guest?.phone != null)
                        Text(reservation.guest!.phone, style: TextStyle(fontSize: 12, color: textSecondary)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Check-in', style: TextStyle(fontSize: 11, color: textSecondary)),
                      Text(_formatDate(reservation.checkInDate), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Check-out', style: TextStyle(fontSize: 11, color: textSecondary)),
                      Text(_formatDate(reservation.checkOutDate), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Nights', style: TextStyle(fontSize: 11, color: textSecondary)),
                      Text('${reservation.nights}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary)),
                    ],
                  ),
                ),
              ],
            ),
            if (reservation.folio != null) ...[
              const SizedBox(height: 12),
              Divider(color: borderColor),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('Folio: ${reservation.folio!.folioNumber}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary)),
                  const Spacer(),
                  Text('Balance: ₹${reservation.folio!.balanceDue}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: statusColor)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}