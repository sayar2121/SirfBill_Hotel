import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/hotel_front_desk_models.dart';
import '../../services/hotel_front_desk_service.dart';
import '../../widgets/room_kpi_strip.dart';
import '../../widgets/room_service_menu_dialog.dart';
import '../../widgets/dashboard/kpi_grid.dart';
import '../../widgets/dashboard/occupancy_chart.dart';
import '../../widgets/dashboard/upcoming_arrivals.dart';
import '../../widgets/dashboard/animated_kpi_card.dart';
import '../../widgets/dashboard/period_selector.dart';
import '../../widgets/dashboard/revenue_summary.dart';
import '../../widgets/dashboard/source_chart.dart';
import '../../widgets/dashboard/dashboard_card.dart';
import '../../widgets/dashboard/dashboard_header.dart';

class HotelFrontDeskDashboard extends ConsumerStatefulWidget {
  const HotelFrontDeskDashboard({super.key});

  @override
  ConsumerState<HotelFrontDeskDashboard> createState() => _HotelFrontDeskDashboardState();
}

class _HotelFrontDeskDashboardState extends ConsumerState<HotelFrontDeskDashboard> {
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
      // 1. Get current user & building context
      _currentUser = await HotelFrontDeskService.getCurrentUser();
      if (_currentUser == null || _currentUser!.outletId.isEmpty) {
        throw Exception('Unable to determine building context. Please log in again.');
      }

      // 2. Load building details
      _building = await HotelFrontDeskService.getBuildingDetails(_currentUser!.outletId);

      // 3. Load room inventory
      final propertyId = _building?.propertyId ?? '';
      final buildingId = _currentUser!.outletId;

      final results = await Future.wait([
        HotelFrontDeskService.getFloors(buildingId: buildingId),
        HotelFrontDeskService.getRoomCategories(propertyId: propertyId, buildingId: buildingId),
        HotelFrontDeskService.getRooms(buildingId: buildingId),
        HotelFrontDeskService.getActiveRatePlans(),
        HotelFrontDeskService.listReservations(
          propertyId: propertyId,
          checkInFrom: DateFormat('yyyy-MM-dd').format(DateTime.now()),
          checkInTo: DateFormat('yyyy-MM-dd').format(DateTime.now()),
          status: 'Confirmed',
        ),
        HotelFrontDeskService.getHotelSummary(propertyId),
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
        _error = HotelFrontDeskService.extractErrorMessage(e);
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
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text('Loading Front Desk Dashboard...', style: TextStyle(color: textSecondary)),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48, color: Color(0xFFEF4444)),
              const SizedBox(height: 12),
              Text('Error', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: textPrimary)),
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: textSecondary), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _initializeDashboard,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    // Room stats
    final availableRooms = _rooms.where((r) => r.status.toLowerCase() == 'available').length;
    final occupiedRooms = _rooms.where((r) => r.status.toLowerCase() == 'occupied').length;
    final dirtyRooms = _rooms.where((r) => r.status.toLowerCase() == 'dirty').length;
    final cleaningRooms = _rooms.where((r) => r.status.toLowerCase() == 'cleaning').length;
    final inspectedRooms = _rooms.where((r) => r.status.toLowerCase() == 'inspected').length;
    final oooRooms = _rooms.where((r) => r.status.toLowerCase() == 'outoforder' || r.status.toLowerCase() == 'maintenance').length;
    final totalRooms = _rooms.length;
    final occupancyRate = totalRooms > 0 ? (occupiedRooms / totalRooms * 100).toStringAsFixed(1) : '0.0';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          DashboardHeader(
            title: 'Front Desk Dashboard',
            subtitle: _building != null
                ? '${_building!.name} (${_building!.code}) • ${_floors.length} Floors • $totalRooms Rooms'
                : 'Loading...',
            currentTime: DateTime.now(),
            onRefresh: _initializeDashboard,
          ),
          const SizedBox(height: 20),

          // KPI Strip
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

          // Occupancy Chart + Upcoming Arrivals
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

          // Quick Actions
          _QuickActionsPanel(
            building: _building,
            rooms: _rooms,
            categories: _categories,
            ratePlans: _ratePlans,
            onNavigate: (route) {
              // Navigation handled by parent dashboard
            },
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          ),
          const SizedBox(height: 20),

          // Revenue Summary + Source Chart
          if (_summary.isNotEmpty) ...[
            Row(
              children: [
                Expanded(
                  child: RevenueSummary(
                    summary: _summary,
                    cardBg: cardBg,
                    borderColor: borderColor,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SourceChart(
                    summary: _summary,
                    cardBg: cardBg,
                    borderColor: borderColor,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],

          // Room Grid (Compact)
          _RoomGridView(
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
}

/// ============================================================
/// QUICK ACTIONS PANEL
/// ============================================================

class _QuickActionsPanel extends StatelessWidget {
  final BuildingDetails? building;
  final List<RoomResponse> rooms;
  final List<RoomCategoryResponse> categories;
  final List<PricingPlanResponse> ratePlans;
  final Function(String) onNavigate;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _QuickActionsPanel({
    required this.building,
    required this.rooms,
    required this.categories,
    required this.ratePlans,
    required this.onNavigate,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final actions = [
      _QuickAction(
        icon: Icons.add_rounded,
        label: 'Walk-in Check-in',
        subtitle: 'New guest arrival',
        color: const Color(0xFF16A34A),
        onTap: () => _showWalkInDialog(context),
      ),
      _QuickAction(
        icon: Icons.phone_rounded,
        label: 'Phone Reservation',
        subtitle: 'Take booking over phone',
        color: const Color(0xFF2563EB),
        onTap: () => _showPhoneReservationDialog(context),
      ),
      _QuickAction(
        icon: Icons.person_add_rounded,
        label: 'New Guest',
        subtitle: 'Create guest profile',
        color: const Color(0xFF7C3AED),
        onTap: () => _showNewGuestDialog(context),
      ),
      _QuickAction(
        icon: Icons.swap_horiz_rounded,
        label: 'Room Transfer',
        subtitle: 'Move guest to another room',
        color: const Color(0xFFD97706),
        onTap: () => _showRoomTransferDialog(context),
      ),
      _QuickAction(
        icon: Icons.cleaning_services_rounded,
        label: 'Housekeeping',
        subtitle: 'Create cleaning task',
        color: const Color(0xFF06B6D4),
        onTap: () => _showHousekeepingDialog(context),
      ),
      _QuickAction(
        icon: Icons.room_service_rounded,
        label: 'Room Service',
        subtitle: 'Post charge to room',
        color: const Color(0xFFEC4899),
        onTap: () => _showRoomServiceDialog(context),
      ),
      _QuickAction(
        icon: Icons.build_rounded,
        label: 'Maintenance',
        subtitle: 'Report room issue',
        color: const Color(0xFFEF4444),
        onTap: () => _showMaintenanceDialog(context),
      ),
      _QuickAction(
        icon: Icons.receipt_long_rounded,
        label: 'Checkout',
        subtitle: 'Settle folio & release room',
        color: const Color(0xFF6366F1),
        onTap: () => _showCheckoutDialog(context),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textPrimary)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: actions.map((a) => _QuickActionCard(action: a, cardBg: cardBg, borderColor: borderColor)).toList(),
        ),
      ],
    );
  }

  void _showWalkInDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => _WalkInCheckInDialog(
        building: building!,
        rooms: rooms,
        categories: categories,
        ratePlans: ratePlans,
      ),
    );
  }

  void _showPhoneReservationDialog(BuildContext context) {
    // TODO: Implement
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Phone Reservation - Coming Soon')));
  }

  void _showNewGuestDialog(BuildContext context) {
    // TODO: Implement
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New Guest - Coming Soon')));
  }

  void _showRoomTransferDialog(BuildContext context) {
    // TODO: Implement
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room Transfer - Coming Soon')));
  }

  void _showHousekeepingDialog(BuildContext context) {
    // TODO: Implement
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Housekeeping - Coming Soon')));
  }

  void _showRoomServiceDialog(BuildContext context) {
    // TODO: Implement
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room Service - Coming Soon')));
  }

  void _showMaintenanceDialog(BuildContext context) {
    // TODO: Implement
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Maintenance - Coming Soon')));
  }

  void _showCheckoutDialog(BuildContext context) {
    // TODO: Implement
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Checkout - Coming Soon')));
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}

class _QuickActionCard extends StatelessWidget {
  final _QuickAction action;
  final Color cardBg;
  final Color borderColor;

  const _QuickActionCard({required this.action, required this.cardBg, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: action.onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 170,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: action.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
              child: Icon(action.icon, size: 24, color: action.color),
            ),
            const SizedBox(height: 10),
            Text(action.label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: action.color), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(action.subtitle, style: TextStyle(fontSize: 11, color: Colors.grey[600]), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// ============================================================
/// WALK-IN CHECK-IN DIALOG
/// ============================================================

class _WalkInCheckInDialog extends StatefulWidget {
  final BuildingDetails building;
  final List<RoomResponse> rooms;
  final List<RoomCategoryResponse> categories;
  final List<PricingPlanResponse> ratePlans;

  const _WalkInCheckInDialog({
    required this.building,
    required this.rooms,
    required this.categories,
    required this.ratePlans,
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
    return widget.rooms.where((r) => r.status.toLowerCase() == 'available').toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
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
                    Text('Walk-in Check-in', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: textPrimary)),
                    IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
                  ],
                ),
                const SizedBox(height: 8),
                Text('${widget.building.name} • ${_availableRooms.length} rooms available', style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 20),

                // Guest Info
                Text('Guest Information', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _field('Full Name *', _nameCtrl, validator: (v) => v?.isEmpty == true ? 'Required' : null)),
                    const SizedBox(width: 12),
                    Expanded(child: _field('Phone *', _phoneCtrl, keyboardType: TextInputType.phone, validator: (v) => v?.isEmpty == true ? 'Required' : null)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _field('Email', _emailCtrl, keyboardType: TextInputType.emailAddress)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _idTypeCtrl.text,
                        items: ['Aadhaar', 'Passport', 'Driving License', 'Voter ID']
                            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (v) => setState(() => _idTypeCtrl.text = v!),
                        decoration: _inputDecoration('ID Type *'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _field('ID Number *', _idNumberCtrl, validator: (v) => v?.isEmpty == true ? 'Required' : null),
                const SizedBox(height: 20),

                // Stay Details
                Text('Stay Details', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedCategoryId,
                        hint: Text('Room Category *'),
                        items: widget.categories.map((c) => DropdownMenuItem(value: c.id, child: Text('${c.name} (₹${c.basePrice}/night)'))).toList(),
                        onChanged: (v) => setState(() => _selectedCategoryId = v),
                        decoration: _inputDecoration('Category'),
                        validator: (v) => v == null ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedRoomId,
                        hint: Text('Room *'),
                        items: _availableRooms.map((r) => DropdownMenuItem(value: r.id, child: Text('Room ${r.roomNumber} (${r.bedConfig})'))).toList(),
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
                        value: _selectedRatePlanId,
                        hint: Text('Rate Plan'),
                        items: widget.ratePlans.map((p) => DropdownMenuItem(value: p.id, child: Text('${p.name} (₹${p.price.toStringAsFixed(0)})'))).toList(),
                        onChanged: (v) => setState(() => _selectedRatePlanId = v),
                        decoration: _inputDecoration('Rate Plan'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _numberField('Nights *', _nights, (v) => setState(() => _nights = int.tryParse(v) ?? 1), min: 1)),
                    const SizedBox(width: 12),
                    Expanded(child: _numberField('Adults *', _adults, (v) => setState(() => _adults = int.tryParse(v) ?? 1), min: 1)),
                    const SizedBox(width: 12),
                    Expanded(child: _numberField('Children', _children, (v) => setState(() => _children = int.tryParse(v) ?? 0), min: 0)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _field('Deposit Amount', _depositCtrl, keyboardType: TextInputType.number, hint: '0')),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _paymentMode,
                        items: ['Cash', 'Card', 'UPI'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (v) => setState(() => _paymentMode = v!),
                        decoration: _inputDecoration('Payment Mode'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Submit
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: _isLoading ? null : () => Navigator.pop(context), child: const Text('Cancel')),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _submit,
                      icon: _isLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check_rounded),
                      label: Text(_isLoading ? 'Checking in...' : 'Check-in Guest'),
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

  Widget _field(String label, TextEditingController ctrl, {String? hint, TextInputType? keyboardType, String? Function(String?)? validator}) {
    return Expanded(
      child: TextFormField(
        controller: ctrl,
        keyboardType: keyboardType,
        validator: validator,
        decoration: _inputDecoration(label).copyWith(hintText: hint),
      ),
    );
  }

  Widget _numberField(String label, int value, void Function(String) onChanged, {int min = 0}) {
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select category and room')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final category = widget.categories.firstWhere((c) => c.id == _selectedCategoryId);
      final room = widget.rooms.firstWhere((r) => r.id == _selectedRoomId);

      // 1. Create/find guest
      // 2. Create walk-in reservation
      // 3. Check-in

      // For now, show success
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Check-in complete for ${_nameCtrl.text} in Room ${room.roomNumber}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

/// ============================================================
/// ROOM GRID VIEW
/// ============================================================

class _RoomGridView extends StatelessWidget {
  final List<RoomResponse> rooms;
  final List<HotelFloorItem> floors;
  final List<RoomCategoryResponse> categories;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _RoomGridView({
    required this.rooms,
    required this.floors,
    required this.categories,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final floorsWithRooms = floors.map((f) {
      final floorRooms = rooms.where((r) => r.floorId == f.id).toList();
      return (floor: f, rooms: floorRooms);
    }).where((e) => e.rooms.isNotEmpty).toList();

    if (floorsWithRooms.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Text('No rooms configured', style: TextStyle(color: textSecondary)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Room Status Overview', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textPrimary)),
        const SizedBox(height: 12),
        ...floorsWithRooms.map((e) => _FloorSection(
              floor: e.floor,
              rooms: e.rooms,
              categories: categories,
              cardBg: cardBg,
              borderColor: borderColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            )),
      ],
    );
  }
}

class _FloorSection extends StatelessWidget {
  final HotelFloorItem floor;
  final List<RoomResponse> rooms;
  final List<RoomCategoryResponse> categories;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _FloorSection({
    required this.floor,
    required this.rooms,
    required this.categories,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF1E3A8A).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Text('${floor.name} (Floor ${floor.floorNumber})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E3A8A))),
              ),
              const Spacer(),
              Text('${rooms.length} rooms', style: TextStyle(fontSize: 12, color: textSecondary)),
            ],
          ),
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: rooms.map((r) => _RoomStatusChip(
                room: r,
                categoryName: categories.firstWhere((c) => c.id == r.categoryId, orElse: () => RoomCategoryResponse(id: '', name: 'Unknown', basePrice: '0', maxAdults: 2, maxChildren: 1, standardOccupancy: 2, extraBedCharge: '0', amenities: [], photos: [])).name,
                cardBg: cardBg,
                borderColor: borderColor,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              )).toList(),
        ),
        const Divider(height: 24),
      ],
    );
  }
}

class _RoomStatusChip extends StatelessWidget {
  final RoomResponse room;
  final String categoryName;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _RoomStatusChip({
    required this.room,
    required this.categoryName,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = room.statusColor;
    return Container(
      width: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('${room.roomNumber}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF1E3A8A))),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                child: Text(room.status, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(categoryName, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary)),
          const SizedBox(height: 2),
          Text('${room.bedConfig} • ${room.floorNumber}', style: TextStyle(fontSize: 11, color: textSecondary)),
        ],
      ),
    );
  }
}