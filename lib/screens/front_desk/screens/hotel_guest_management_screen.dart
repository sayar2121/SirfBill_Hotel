/// Guest Management Screen
library;

import 'package:material_ui/material_ui.dart';
import '../models/index.dart';
import '../services/index.dart';
import '../../../widgets/app_toast.dart';
import '../../../shared/widgets/app_card.dart';
import '../../admin/services/hotel_building_service.dart'
    show HotelBuildingService;
import 'guest_dialogs.dart';

part 'hotel_guest_management_screen_widgets.dart';

class HotelGuestManagementScreen extends StatefulWidget {
  const HotelGuestManagementScreen({super.key});

  @override
  State<HotelGuestManagementScreen> createState() =>
      _HotelGuestManagementScreenState();
}

class _HotelGuestManagementScreenState
    extends State<HotelGuestManagementScreen> {
  bool _isLoading = true;
  String? _error;
  String _propertyId = '';
  List<HotelGuest> _guests = [];
  int _total = 0;
  final int _limit = 50;
  int _offset = 0;
  final String _searchQuery = '';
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
      await _loadGuests(reset: true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = HotelBuildingService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _loadGuests({bool reset = false}) async {
    if (!mounted) return;
    if (reset) {
      _offset = 0;
      _guests = [];
    }
    final requestOffset = _offset;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await FrontDeskReservationService.listReservations(
        propertyId: _propertyId,
        limit: _limit,
        offset: requestOffset,
      );
      final knownGuestIds = _guests.map((guest) => guest.id).toSet();
      final newGuests = <HotelGuest>[];
      for (final r in response.reservations) {
        final guest = r.guest;
        if (guest != null && knownGuestIds.add(guest.id)) {
          newGuests.add(guest);
        }
      }
      if (!mounted) return;
      setState(() {
        _guests.addAll(newGuests);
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
    await _loadGuests();
  }

  Future<void> _searchGuestByPhone() async {
    if (_searchQuery.trim().isEmpty) return;
    try {
      final guest = await FrontDeskGuestService.findGuestByPhone(
          _propertyId, _searchQuery.trim());
      if (guest != null && mounted) {
        _showGuestDialog(guest);
      } else if (mounted) {
        AppToast.show(
          context,
          'Guest not found. Create new?',
          type: AppNotificationType.info,
        );
        _showNewGuestDialog(phone: _searchQuery.trim());
      }
    } catch (e) {
      if (!mounted) return;
      AppToast.show(
        // ignore: use_build_context_synchronously
        context,
        HotelBuildingService.extractErrorMessage(e),
        type: AppNotificationType.error,
      );
    }
  }

  void _showNewGuestDialog({String? phone}) {
    showDialog(
      context: context,
      builder: (_) => NewGuestDialog(
        propertyId: _propertyId,
        initialPhone: phone,
        onCreated: () => _loadGuests(reset: true),
      ),
    );
  }

  void _showGuestDialog(HotelGuest guest) {
    showDialog(
      context: context,
      builder: (_) => GuestDetailDialog(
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
      controller: _scrollController,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(textPrimary, textSecondary),
          const SizedBox(height: 20),
          _buildSearchBar(textPrimary, textSecondary, inputBg, borderColor),
          const SizedBox(height: 16),
          _buildGuestList(cardBg, borderColor, textPrimary, textSecondary),
        ],
      ),
    );
  }

  Widget _buildHeader(Color textPrimary, Color textSecondary) {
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
              child: const Icon(Icons.people_alt_rounded,
                  size: 22, color: Color(0xFF1D4ED8)),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Guest Management',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: textPrimary)),
                Text('Profiles, documents & loyalty',
                    style: TextStyle(fontSize: 12, color: textSecondary)),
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
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D4ED8),
                  foregroundColor: Colors.white),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('New Guest'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchBar(Color textPrimary, Color textSecondary, Color inputBg,
      Color borderColor) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search by phone...',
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
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
    );
  }

  Widget _buildGuestList(
      Color cardBg, Color borderColor, Color textPrimary, Color textSecondary) {
    if (_isLoading && _guests.isEmpty) {
      return Center(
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
      );
    }

    if (_error != null && _guests.isEmpty) {
      return _ErrorView(
        error: _error!,
        onRetry: () => _loadGuests(reset: true),
        cardBg: cardBg,
        borderColor: borderColor,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
      );
    }

    if (_guests.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(Icons.person_off_rounded,
                  size: 48, color: textSecondary.withValues(alpha: 0.5)),
              const SizedBox(height: 16),
              Text('No guests found',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textSecondary)),
              const SizedBox(height: 8),
              Text('Search by phone or create a new guest',
                  style: TextStyle(color: textSecondary)),
              if (_offset < _total) ...[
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
          itemCount: _guests.length + (_offset < _total ? 1 : 0),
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
        if (_offset < _total)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
                'Found ${_guests.length} unique guests in $_offset of $_total reservations',
                style: TextStyle(color: textSecondary)),
          ),
      ],
    );
  }
}
