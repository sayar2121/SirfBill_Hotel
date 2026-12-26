import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../inventory/screens/hotel_inventory_dashboard_screen.dart';
import '../../inventory/screens/hotel_inventory_screen.dart';
import '../../inventory/screens/hotel_purchase_screen.dart';
import '../../counter/widgets/about/about_us_dialog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/hotel_role.dart';
import '../../../providers/banquet_provider.dart';
import '../../../providers/guest_crm_provider.dart';
import '../../../providers/hotel_dashboard_provider.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/pricing_rules_provider.dart';
import '../../../providers/staff_hr_provider.dart';
import '../../../widgets/hotel_footer.dart';
import '../../../providers/theme_provider.dart';
import '../../../utils/responsive.dart';
import '../../counter/widgets/dashboard/counter_dashboard_header.dart';
import '../../front_desk/screens/hotel_front_office_screen.dart';
import '../../front_desk/screens/hotel_floors_screen.dart';
import '../../front_desk/screens/hotel_guest_crm_screen.dart';
import '../../housekeeping/screens/hotel_housekeeping_screen.dart';
import '../../housekeeping/screens/hotel_housekeeping_banquet_screen.dart';
import '../../housekeeping/screens/hotel_housekeeping_hall_management_screen.dart';
import '../../housekeeping/screens/hotel_housekeeping_staff_screen.dart';
import '../../housekeeping/screens/hotel_maintenance_screen.dart';
import '../../restaurant_pos/screens/hotel_pos_integration_screen.dart';
import '../../front_desk/screens/hotel_pricing_rules_screen.dart';
import '../screens/admin_staff_hr_screen.dart';
import '../screens/hotel_property_details_screen.dart';
import '../../accounts/screens/hotel_accounts_screen.dart';
import '../../banquet/screens/hotel_banquet_screen.dart';
import '../widgets/hotel_exit_dialog.dart';
import '../widgets/hotel_module_config.dart';
import '../widgets/hotel_sidebar_tiles.dart';
import 'hotel_remaining_modules.dart';
import 'hotel_buildings_screen.dart';
import 'admin_banquet_halls_screen.dart';
import 'admin_inventory_management_screen.dart';
import 'hotel_room_categories_screen.dart';
import '../widgets/admin_hardware_store_tab.dart';
import '../widgets/admin_attendance_tab.dart';
import '../widgets/admin_subscription_tab.dart';
import '../../front_desk/screens/hotel_reservation_dashboard_screen.dart';
import '../../front_desk/screens/hotel_reservation_screen.dart';
import '../../front_desk/screens/hotel_room_amenities_screen.dart';
import '../../front_desk/screens/hotel_room_calendar_screen.dart';
import '../../front_desk/screens/hotel_room_config_screen.dart';
import '../../front_desk/screens/hotel_room_service_screen.dart';
import '../../front_desk/screens/hotel_rooms_screen.dart';
import '../../front_desk/screens/new_reservation_screen.dart';
import '../widgets/hotel_dashboard_overview.dart';

part 'hotel_dashboard_sidebar.dart';

class HotelDashboardScreen extends ConsumerStatefulWidget {
  final HotelRole initialRole;
  final String? initialTab;

  const HotelDashboardScreen({
    super.key,
    this.initialRole = HotelRole.admin,
    this.initialTab,
  });

  @override
  ConsumerState<HotelDashboardScreen> createState() =>
      _HotelDashboardScreenState();
}

class _HotelDashboardScreenState extends ConsumerState<HotelDashboardScreen>
    with _HotelDashboardSidebarMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  late HotelRole _activeRole;
  String _hotelName = 'SirfBill Hotel';
  @override
  int _selectedModuleIndex = 0;
  @override
  int _reservationSubIndex = 3;
  @override
  bool _reservationsExpanded = true;
  @override
  bool _roomsExpanded = true;

  @override
  int _roomsSubIndex = 0;

  bool _initializedFromUrl = false;
  @override
  bool _isSidebarExpanded = true;
  DateTime _currentTime = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _activeRole = widget.initialRole;
    _selectedModuleIndex = hotelIndexForTab(widget.initialTab) ??
        hotelDefaultModuleIndexForRole(_activeRole);
    _restoreSavedRole();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _currentTime = DateTime.now());
    });
    // Initialize sub-tabs from URL after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _initializeSubTabsFromUrl();
    });
  }

  void _initializeSubTabsFromUrl() {
    if (_initializedFromUrl) return;
    final uri = GoRouterState.of(context).uri;
    final tab = uri.queryParameters['tab'];
    final subTab = uri.queryParameters['subTab'];

    if (tab != null && subTab != null) {
      setState(() {
        switch (tab) {
          case 'reservations':
            _reservationSubIndex = _reservationSubIndexFromString(subTab);
            _reservationsExpanded = true;
            break;
          case 'rooms':
            _roomsSubIndex = _roomsSubIndexFromString(subTab);
            _roomsExpanded = true;
            break;
        }
      });
    }
    _initializedFromUrl = true;
  }

  int _reservationSubIndexFromString(String subTab) {
    return switch (subTab) {
      'all-bookings' => 0,
      'new-reservation' => 1,
      'room-calendar' => 2,
      'dashboard' => 3,
      _ => 3,
    };
  }

  int _roomsSubIndexFromString(String subTab) {
    return switch (subTab) {
      'all-rooms' => 0,
      'room-calendar' => 1,
      'room-amenities' => 2,
      'room-configuration' => 3,
      'pricing-rules' => 4,
      'building-management' => 5,
      'floor-management' => 6,
      _ => 0,
    };
  }

  Future<void> _restoreSavedRole() async {
    final prefs = await SharedPreferences.getInstance();
    final outletName = prefs.getString('assigned_outlet_name');
    if (outletName != null && outletName.trim().isNotEmpty && mounted) {
      setState(() => _hotelName = outletName.trim());
    }
    final savedId = prefs.getString('selected_hotel_role');
    if (savedId != null && mounted) {
      final matched =
          HotelRole.values.where((r) => r.id == savedId).firstOrNull;
      if (matched != null && matched != _activeRole) {
        setState(() {
          _activeRole = matched;
          _selectedModuleIndex = hotelDefaultModuleIndexForRole(matched);
        });
      }
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _timer?.cancel();
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final allowed = hotelAllowedModuleIndicesForRole(_activeRole);
    final pos = switch (event.logicalKey) {
      LogicalKeyboardKey.f1 => 0,
      LogicalKeyboardKey.f2 => 1,
      LogicalKeyboardKey.f3 => 2,
      LogicalKeyboardKey.f4 => 3,
      LogicalKeyboardKey.f5 => 4,
      LogicalKeyboardKey.f6 => 5,
      LogicalKeyboardKey.f7 => 6,
      LogicalKeyboardKey.f8 => 7,
      LogicalKeyboardKey.f9 => 8,
      LogicalKeyboardKey.f10 => 9,
      _ => -1,
    };
    if (pos >= 0 && pos < allowed.length && mounted) {
      setState(() => _selectedModuleIndex = allowed[pos]);
      return true;
    }
    return false;
  }

  void _globalRefresh() {
    ref.read(hotelPropertyContextProvider.notifier).refresh();
    ref.read(hotelDashboardProvider.notifier).loadOverview();
    ref.read(banquetProvider.notifier).loadAll();
    ref.read(staffHrProvider.notifier).loadAll();
    ref.read(guestCrmProvider.notifier).loadAll();
    ref.read(pricingRulesProvider.notifier).loadAll();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(duration: Duration(seconds: 1), content: Text('Refreshing module data...')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg =
        isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: scaffoldBg,
      drawer: isDesktop
          ? null
          : Drawer(child: _buildSidebar(isDesktop: false, isDark: isDark)),
      body: Column(
        children: [
          CounterDashboardHeader(
            isDesktop: isDesktop,
            currentTime: _currentTime,
            shopName: _hotelName,
            onRefresh: _globalRefresh,
            onBuyHardware: () {
              setState(() => _selectedModuleIndex = 22);
              final base = GoRouterState.of(context).matchedLocation;
              context.go('$base?tab=hardware-store');
            },
            shortcutItems: [
              for (int i = 0; i < hotelAllowedModuleIndicesForRole(_activeRole).length && i < 8; i++)
                HeaderShortcutItem(
                  keyLabel: 'F${i + 1}',
                  title: hotelModuleNavItems[hotelAllowedModuleIndicesForRole(_activeRole)[i]].title,
                  moduleIndex: hotelAllowedModuleIndicesForRole(_activeRole)[i],
                ),
            ],
            onShortcutModule: (index) =>
                setState(() => _selectedModuleIndex = index),
            onMenuPressed: () {
              if (isDesktop) {
                setState(() => _isSidebarExpanded = !_isSidebarExpanded);
              } else {
                _scaffoldKey.currentState?.openDrawer();
              }
            },
            onLogout: () => context.go('/dashboard'),
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isDesktop)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: _isSidebarExpanded ? 240 : 72,
                    child: _buildSidebar(isDesktop: true, isDark: isDark),
                  ),
                Expanded(
                  child: Material(
                    type: MaterialType.transparency,
                    child: switch (_selectedModuleIndex) {
                    0 => const HotelDashboardOverview(),
                    1 => switch (_reservationSubIndex) {
                        1 => NewReservationScreen(
                            onBack: () =>
                                setState(() => _reservationSubIndex = 0)),
                        2 => const HotelRoomCalendarScreen(),
                        3 => const HotelReservationDashboardScreen(),
                        _ => const HotelReservationScreen(),
                      },
                    2 => const HotelFrontOfficeScreen(),
                    3 => switch (_roomsSubIndex) {
                        1 => const HotelRoomCalendarScreen(),
                        2 => const HotelRoomAmenitiesScreen(),
                        3 => const HotelRoomConfigScreen(),
                        4 => const HotelPricingRulesScreen(),
                        5 => const HotelBuildingsScreen(key: ValueKey('bldg')),
                        6 => const HotelFloorsScreen(key: ValueKey('floor')),
                        _ => const HotelRoomsScreen(),
                      },
                    4 =>
                      const HotelPropertyDetailsScreen(key: ValueKey('prop')),
                    5 => const HotelGuestCrmScreen(),
                    6 => const HotelHousekeepingScreen(),
                    7 => const HotelPosIntegrationScreen(),
                    8 => const HotelRoomServiceScreen(),
                    9 => const HotelBanquetScreen(),
                    10 => const HotelInventoryScreen(),
                    11 => const HotelPurchaseScreen(),
                    12 => const HotelAccountsScreen(),
                    13 => const AdminStaffHrScreen(),
                    14 => const HotelChannelManagerScreen(),
                    15 => const HotelDirectBookingScreen(),
                    16 => const HotelMaintenanceScreen(),
                    17 => const HotelReportsScreen(),
                    18 => const HotelBuildingsScreen(),
                    19 => const HotelFloorsScreen(),
                    20 => const HotelRoomCategoriesScreen(),
                    21 => const HotelRoomsScreen(),
                    22 => AdminHardwareStoreTab(
                        isDark: isDark,
                        cardBg: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderColor:
                            isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                        textColor:
                            isDark ? Colors.white : const Color(0xFF0F172A),
                        subtitleColor: const Color(0xFF64748B),
                      ),
                    23 => AdminAttendanceTab(
                        isDark: isDark,
                        cardBg: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderColor:
                            isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                        textColor:
                            isDark ? Colors.white : const Color(0xFF0F172A),
                        subtitleColor: const Color(0xFF64748B),
                      ),
                    24 => const AdminBanquetHallsScreen(),
                    25 => const HotelHousekeepingStaffScreen(),
                    26 => AdminSubscriptionTab(
                        isDark: isDark,
                        cardBg: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderColor:
                            isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                        textColor:
                            isDark ? Colors.white : const Color(0xFF0F172A),
                        subtitleColor: const Color(0xFF64748B),
                      ),
                    27 => const HotelHousekeepingBanquetScreen(),
                    28 => const HotelHousekeepingHallManagementScreen(),
                    29 => const HotelReservationDashboardScreen(),
                    30 => const HotelInventoryDashboardScreen(),
                    31 => const AdminInventoryManagementScreen(),
                    _ => const HotelDashboardOverview(),
                  },
                  ),
                ),
              ],
            ),
          ),
          const HotelFooter(),
        ],
      ),
    );
  }
}
