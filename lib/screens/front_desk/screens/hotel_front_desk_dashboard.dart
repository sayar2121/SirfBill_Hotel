/// Front Desk Dashboard Screen
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/index.dart';
import '../services/index.dart';
import '../widgets/index.dart';
import '../../admin/services/hotel_building_service.dart'
    show HotelBuildingService;

class HotelFrontDeskDashboard extends ConsumerStatefulWidget {
  const HotelFrontDeskDashboard({super.key});

  @override
  ConsumerState<HotelFrontDeskDashboard> createState() =>
      _HotelFrontDeskDashboardState();
}

class _HotelFrontDeskDashboardState
    extends ConsumerState<HotelFrontDeskDashboard> {
  bool _isLoading = true;
  String? _error;
  FrontDeskAuthUser? _currentUser;
  BuildingDetails? _building;
  List<HotelFloorItem> _floors = [];
  List<RoomCategoryResponse> _categories = [];
  List<RoomResponse> _rooms = [];
  List<PricingPlanResponse> _ratePlans = [];
  List<HotelReservation> _todayReservations = [];
  Map<String, dynamic> _summary = {};

  @override
  void initState() {
    super.initState();
    _initializeDashboard();
  }

  Future<void> _initializeDashboard() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      _currentUser = await FrontDeskAuthService.getCurrentUser();
      if (_currentUser == null || _currentUser!.outletId.isEmpty) {
        throw Exception(
            'Unable to determine building context. Please log in again.');
      }

      _building = await FrontDeskBuildingService.getBuildingDetails(
          _currentUser!.outletId);

      final propertyId = _building?.propertyId ?? '';
      final buildingId = _currentUser!.outletId;

      final results = await Future.wait([
        FrontDeskRoomInventoryService.getFloors(buildingId: buildingId),
        FrontDeskRoomInventoryService.getRoomCategories(
            propertyId: propertyId, buildingId: buildingId),
        FrontDeskRoomInventoryService.getRooms(buildingId: buildingId),
        FrontDeskRoomInventoryService.getActiveRatePlans(),
        FrontDeskReservationService.listReservations(
          propertyId: propertyId,
          checkInFrom: DateFormat('yyyy-MM-dd').format(DateTime.now()),
          checkInTo: DateFormat('yyyy-MM-dd').format(DateTime.now()),
          status: 'Confirmed',
        ),
        FrontDeskReportsService.getHotelSummary(propertyId),
      ]);

      _floors = results[0] as List<HotelFloorItem>;
      _categories = results[1] as List<RoomCategoryResponse>;
      _rooms = results[2] as List<RoomResponse>;
      _ratePlans = results[3] as List<PricingPlanResponse>;
      _todayReservations = (results[4] as ReservationListResponse).reservations;
      _summary = results[5] as Map<String, dynamic>;

      if (!mounted) return;
      setState(() => _isLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = HotelBuildingService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? Colors.white70 : const Color(0xFF64748B);

    if (_isLoading) {
      return _LoadingView(textSecondary: textSecondary);
    }

    if (_error != null) {
      return _ErrorView(
        error: _error!,
        onRetry: _initializeDashboard,
        cardBg: cardBg,
        borderColor: borderColor,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
      );
    }

    // Room stats
    final availableRooms =
        _rooms.where((r) => r.status.toLowerCase() == 'available').length;
    final occupiedRooms =
        _rooms.where((r) => r.status.toLowerCase() == 'occupied').length;
    final dirtyRooms =
        _rooms.where((r) => r.status.toLowerCase() == 'dirty').length;
    final cleaningRooms =
        _rooms.where((r) => r.status.toLowerCase() == 'cleaning').length;
    final inspectedRooms =
        _rooms.where((r) => r.status.toLowerCase() == 'inspected').length;
    final oooRooms = _rooms
        .where((r) =>
            r.status.toLowerCase() == 'outoforder' ||
            r.status.toLowerCase() == 'maintenance')
        .length;
    final totalRooms = _rooms.length;
    final occupancyRate = totalRooms > 0
        ? (occupiedRooms / totalRooms * 100).toStringAsFixed(1)
        : '0.0';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(textPrimary, textSecondary, cardBg, borderColor),
          const SizedBox(height: 20),
          RoomKpiStrip(
            totalRooms: totalRooms,
            availableRooms: availableRooms,
            occupiedRooms: occupiedRooms,
            dirtyRooms: dirtyRooms,
            cleaningRooms: cleaningRooms,
            inspectedRooms: inspectedRooms,
            oooRooms: oooRooms,
            occupancyRate: occupancyRate,
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: OccupancyChart(
                  rooms: _rooms,
                  floors: _floors,
                  cardBg: cardBg,
                  borderColor: borderColor,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: UpcomingArrivals(
                  reservations: _todayReservations,
                  rooms: _rooms,
                  cardBg: cardBg,
                  borderColor: borderColor,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          QuickActionsPanel(
            building: _building,
            rooms: _rooms,
            categories: _categories,
            ratePlans: _ratePlans,
            onCompleted: _initializeDashboard,
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          ),
          const SizedBox(height: 20),
          if (_summary.isNotEmpty) ...[
            _buildRevenueSection(
                cardBg, borderColor, textPrimary, textSecondary),
            const SizedBox(height: 20),
          ],
          RoomGridView(
            rooms: _rooms,
            floors: _floors,
            categories: _categories,
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
      Color textPrimary, Color textSecondary, Color cardBg, Color borderColor) {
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
              child: const Icon(Icons.dashboard_rounded,
                  size: 22, color: Color(0xFF1D4ED8)),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Front Desk Dashboard',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: textPrimary)),
                Text(
                  _building != null
                      ? '${_building!.name} (${_building!.code}) • ${_floors.length} Floors • ${_rooms.length} Rooms'
                      : 'Loading...',
                  style: TextStyle(fontSize: 12, color: textSecondary),
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: _initializeDashboard,
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRevenueSection(
      Color cardBg, Color borderColor, Color textPrimary, Color textSecondary) {
    final roomRevenue = _summary['room_revenue']?.toString() ?? '0';
    final restaurantRevenue = _summary['restaurant_revenue']?.toString() ?? '0';
    final banquetRevenue = _summary['banquet_revenue']?.toString() ?? '0';
    final adr = _summary['adr']?.toString() ?? '0';
    final revpar = _summary['revpar']?.toString() ?? '0';

    return Row(
      children: [
        Expanded(
          child: _RevenueCard(
            title: 'Room Revenue',
            amount: '₹$roomRevenue',
            icon: Icons.meeting_room_rounded,
            color: const Color(0xFF1E3A8A),
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _RevenueCard(
            title: 'Restaurant',
            amount: '₹$restaurantRevenue',
            icon: Icons.restaurant_rounded,
            color: const Color(0xFF16A34A),
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _RevenueCard(
            title: 'Banquet',
            amount: '₹$banquetRevenue',
            icon: Icons.celebration_rounded,
            color: const Color(0xFF7C3AED),
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _RevenueCard(
            title: 'ADR / RevPAR',
            amount: '₹$adr / ₹$revpar',
            icon: Icons.trending_up_rounded,
            color: const Color(0xFF6366F1),
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          ),
        ),
      ],
    );
  }
}

class _RevenueCard extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;
  final Color color;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _RevenueCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 18, color: color),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 12),
          Text(amount,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 12, color: textSecondary)),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  final Color textSecondary;

  const _LoadingView({required this.textSecondary});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text('Loading Front Desk Dashboard...',
              style: TextStyle(color: textSecondary)),
        ],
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
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 48, color: Color(0xFFEF4444)),
            const SizedBox(height: 12),
            Text('Error',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: textPrimary)),
            const SizedBox(height: 8),
            Text(error,
                style: TextStyle(color: textSecondary),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
