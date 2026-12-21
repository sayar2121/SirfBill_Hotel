/// Reservations Screen
library;

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../models/index.dart';
import '../services/index.dart';
import '../../../widgets/app_toast.dart';
import '../../../shared/widgets/app_card.dart';
import '../../admin/services/hotel_building_service.dart'
    show HotelBuildingService;

part 'hotel_reservations_screen_widgets.dart';

class HotelReservationsScreen extends StatefulWidget {
  const HotelReservationsScreen({super.key});

  @override
  State<HotelReservationsScreen> createState() =>
      _HotelReservationsScreenState();
}

class _HotelReservationsScreenState extends State<HotelReservationsScreen> {
  bool _isLoading = true;
  String? _error;
  String _propertyId = '';
  List<HotelReservation> _reservations = [];
  int _total = 0;
  final int _limit = 50;
  int _offset = 0;
  String _searchQuery = '';
  String _statusFilter = 'All';
  String _sourceFilter = 'All';
  DateTime? _checkInFrom;
  DateTime? _checkInTo;
  String? _guestId;

  final _searchCtrl = TextEditingController();
  final _scrollController = ScrollController();

  List<HotelReservation> get _filteredReservations {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _reservations;

    return _reservations.where((reservation) {
      return reservation.bookingCode.toLowerCase().contains(query) ||
          (reservation.guest?.fullName.toLowerCase().contains(query) ??
              false) ||
          (reservation.guest?.phone.toLowerCase().contains(query) ?? false);
    }).toList();
  }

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
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _initialize() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final user = await FrontDeskAuthService.getCurrentUser();
      if (user == null || user.outletId.isEmpty) {
        throw Exception('Unable to determine building context');
      }
      final building =
          await FrontDeskBuildingService.getBuildingDetails(user.outletId);
      _propertyId = building?.propertyId ?? '';
      await _loadReservations(reset: true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = HotelBuildingService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _loadReservations({bool reset = false}) async {
    if (!mounted) return;
    if (reset) {
      _offset = 0;
      _reservations = [];
    }
    final requestOffset = _offset;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await FrontDeskReservationService.listReservations(
        propertyId: _propertyId,
        source: _sourceFilter == 'All' ? null : _sourceFilter,
        status: _statusFilter == 'All' ? null : _statusFilter,
        checkInFrom: _checkInFrom != null
            ? DateFormat('yyyy-MM-dd').format(_checkInFrom!)
            : null,
        checkInTo: _checkInTo != null
            ? DateFormat('yyyy-MM-dd').format(_checkInTo!)
            : null,
        guestId: _guestId,
        limit: _limit,
        offset: _offset,
      );
      if (!mounted) return;
      setState(() {
        _reservations.addAll(response.reservations);
        _total = response.total;
        _offset = requestOffset + response.reservations.length;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = HotelBuildingService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading || _offset >= _total) return;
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
      controller: _scrollController,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(textPrimary, textSecondary, inputBg, borderColor),
          const SizedBox(height: 20),
          _buildFilters(textPrimary, textSecondary, inputBg, borderColor),
          const SizedBox(height: 16),
          _buildResults(
              cardBg, borderColor, textPrimary, textSecondary, inputBg),
        ],
      ),
    );
  }

  Widget _buildHeader(Color textPrimary, Color textSecondary, Color inputBg,
      Color borderColor) {
    return Row(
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
              child: const Icon(Icons.calendar_month_rounded,
                  size: 22, color: Color(0xFF1D4ED8)),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reservations',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: textPrimary)),
                Text('Manage all reservation types',
                    style: TextStyle(fontSize: 12, color: textSecondary)),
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
              onPressed:
                  _isLoading ? null : () => _loadReservations(reset: true),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Refresh'),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () => _showNewReservationDialog(context),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D4ED8),
                  foregroundColor: Colors.white),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('New Reservation'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilters(Color textPrimary, Color textSecondary, Color inputBg,
      Color borderColor) {
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Search booking code, guest name, phone...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    isDense: true,
                    filled: true,
                    fillColor: inputBg,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: borderColor)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: borderColor)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _FilterChip(
                label: _sourceFilter,
                options: const [
                  'All',
                  'WalkIn',
                  'Phone',
                  'Website',
                  'OTA',
                  'Corporate',
                  'TravelAgent',
                  'Group',
                  'RepeatGuest'
                ],
                onChanged: (v) => setState(() => _sourceFilter = v!),
              ),
              const SizedBox(width: 12),
              _FilterChip(
                label: _statusFilter,
                options: const [
                  'All',
                  'Pending',
                  'Confirmed',
                  'CheckedIn',
                  'CheckedOut',
                  'Cancelled',
                  'NoShow'
                ],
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
    );
  }

  Widget _buildResults(Color cardBg, Color borderColor, Color textPrimary,
      Color textSecondary, Color inputBg) {
    final reservations = _filteredReservations;
    final hasMore = _offset < _total;

    if (_isLoading && _reservations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Loading reservations...',
                style: TextStyle(color: textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null && _reservations.isEmpty) {
      return _ErrorView(
        error: _error!,
        onRetry: () => _loadReservations(reset: true),
        cardBg: cardBg,
        borderColor: borderColor,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
      );
    }

    if (reservations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(Icons.event_busy_rounded,
                  size: 48, color: textSecondary.withValues(alpha: 0.5)),
              const SizedBox(height: 16),
              Text(
                  _reservations.isEmpty
                      ? 'No reservations found'
                      : 'No matching reservations found',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textSecondary)),
              const SizedBox(height: 8),
              Text(
                  _reservations.isEmpty
                      ? 'Try adjusting filters or create a new reservation'
                      : 'Try a different search, or load more reservations',
                  style: TextStyle(color: textSecondary)),
              if (hasMore) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _isLoading ? null : _loadMore,
                  child: const Text('Load more reservations'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: reservations.length + (hasMore ? 1 : 0),
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index >= reservations.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return _ReservationCard(
              reservation: reservations[index],
              cardBg: cardBg,
              borderColor: borderColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              onTap: () => _showReservationDetails(reservations[index]),
            );
          },
        ),
        if (hasMore)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Loaded $_offset of $_total reservations',
                style: TextStyle(color: textSecondary)),
          ),
      ],
    );
  }

  void _showNewReservationDialog(BuildContext context) {
    AppToast.show(
      context,
      'New Reservation dialog - Coming Soon',
      type: AppNotificationType.info,
    );
  }

  void _showReservationDetails(HotelReservation reservation) {
    AppToast.show(
      context,
      'Reservation ${reservation.bookingCode} - Detail view coming soon',
      type: AppNotificationType.info,
    );
  }
}
