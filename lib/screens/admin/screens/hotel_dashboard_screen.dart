import 'dart:async';
import 'package:flutter/material.dart';
import '../../inventory/screens/hotel_inventory_screen.dart';
import '../../counter/widgets/about/about_us_dialog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/hotel_role.dart';
import '../../../widgets/hotel_footer.dart';
import '../../../providers/theme_provider.dart';
import '../../../utils/responsive.dart';
import '../../counter/widgets/dashboard/counter_dashboard_header.dart';
import '../../front_desk/screens/hotel_front_office_screen.dart';
import '../../front_desk/screens/hotel_floors_screen.dart';
import '../../front_desk/screens/hotel_guest_crm_screen.dart';
import '../../housekeeping/screens/hotel_housekeeping_screen.dart';
import '../../restaurant_pos/screens/hotel_pos_integration_screen.dart';
import '../../front_desk/screens/hotel_pricing_rules_screen.dart';
import '../../front_desk/screens/hotel_property_setup_screen.dart';
import '../../accounts/screens/hotel_accounts_screen.dart';
import '../../banquet/screens/hotel_banquet_screen.dart';
import '../widgets/admin_subscription_tab.dart';
import '../widgets/hotel_exit_dialog.dart';
import '../widgets/hotel_module_config.dart';
import '../widgets/hotel_sidebar_tiles.dart';
import 'hotel_remaining_modules.dart';
import 'hotel_buildings_screen.dart';
import 'hotel_room_categories_screen.dart';
import 'hotel_room_management_screen.dart';
import '../widgets/admin_hardware_store_tab.dart';
import '../widgets/admin_attendance_tab.dart';
import 'hotel_settings_screen.dart';
import '../../front_desk/screens/hotel_reservation_dashboard_screen.dart';
import '../../front_desk/screens/hotel_reservation_screen.dart';
import '../../front_desk/screens/hotel_room_amenities_screen.dart';
import '../../front_desk/screens/hotel_room_calendar_screen.dart';
import '../../front_desk/screens/hotel_room_config_screen.dart';
import '../../front_desk/screens/hotel_room_service_screen.dart';
import '../../front_desk/screens/hotel_rooms_screen.dart';
import '../../front_desk/screens/new_reservation_screen.dart';
import '../widgets/hotel_dashboard_overview.dart';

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

class _HotelDashboardScreenState extends ConsumerState<HotelDashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late HotelRole _activeRole;
  String _hotelName = 'SirfBill Hotel';
  int _selectedModuleIndex = 0;
  int _reservationSubIndex = 3;
  bool _reservationsExpanded = true;
  bool _roomsExpanded = true;
  int _settingsSubIndex = 0;
  bool _settingsExpanded = true;

  int _roomsSubIndex = 0;

  bool _initializedFromUrl = false;
  bool _isSidebarExpanded = true;
  DateTime _currentTime = DateTime.now();
  Timer? _timer;


  @override
  void initState() {
    super.initState();
    _activeRole = widget.initialRole;
    _selectedModuleIndex = hotelIndexForTab(widget.initialTab) ?? hotelDefaultModuleIndexForRole(_activeRole);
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
          case 'settings':
            _settingsSubIndex = _settingsSubIndexFromString(subTab);
            _settingsExpanded = true;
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
      'property-details' => 5,
      'building-management' => 6,
      'floor-management' => 7,
      _ => 0,
    };
  }

  int _settingsSubIndexFromString(String subTab) {
    final index = hotelSettingsSubLabels.indexWhere(
      (label) =>
          label.toLowerCase().replaceAll(' ', '-').replaceAll('/', '-') == subTab,
    );
    return index >= 0 ? index : 0;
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
    final int? target = switch (event.logicalKey) {
      LogicalKeyboardKey.f1 => 2,
      LogicalKeyboardKey.f2 => 1,
      LogicalKeyboardKey.f3 => 3,
      LogicalKeyboardKey.f4 => 4,
      LogicalKeyboardKey.f5 => 7,
      _ => null,
    };
    if (target != null && mounted) {
      setState(() => _selectedModuleIndex = target);
      return true;
    }
    return false;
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
                        5 => const HotelPropertySetupScreen(
                            key: ValueKey('prop'), initialSection: 0),
                        6 => const HotelPropertySetupScreen(
                            key: ValueKey('bldg'), initialSection: 1),
                        7 => const HotelPropertySetupScreen(
                            key: ValueKey('floor'), initialSection: 2),
                        _ => const HotelRoomsScreen(),
                      },
                    4 => const HotelGuestCrmScreen(),
                    5 => const HotelHousekeepingScreen(),
                    6 => const HotelPosIntegrationScreen(),
                    7 => const HotelRoomServiceScreen(),
                    8 => const HotelBanquetScreen(),
                    9 => const HotelInventoryScreen(),
                    10 => const HotelPurchaseScreen(),
                    11 => const HotelAccountsScreen(),
                    12 => const HotelStaffHrScreen(),
                    13 => const HotelChannelManagerScreen(),
                    14 => const HotelDirectBookingScreen(),
                    15 => const HotelMaintenanceScreen(),
                    16 => const HotelReportsScreen(),
                    17 => HotelSettingsScreen(
                        key: ValueKey(_settingsSubIndex),
                        initialSection: _settingsSubIndex),
                    18 => AdminSubscriptionTab(
                        isDark: isDark,
                        cardBg: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderColor:
                            isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                        textColor:
                            isDark ? Colors.white : const Color(0xFF0F172A),
                        subtitleColor: const Color(0xFF64748B),
                      ),
                    19 => const HotelBuildingsScreen(),
                    20 => const HotelFloorsScreen(),
                    21 => const HotelRoomCategoriesScreen(),
                    22 => const HotelRoomManagementScreen(),
                    23 => AdminHardwareStoreTab(
                        isDark: isDark,
                        cardBg: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderColor: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                        textColor: isDark ? Colors.white : const Color(0xFF0F172A),
                        subtitleColor: const Color(0xFF64748B),
                      ),
                    24 => AdminAttendanceTab(
                        isDark: isDark,
                        cardBg: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderColor: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                        textColor: isDark ? Colors.white : const Color(0xFF0F172A),
                        subtitleColor: const Color(0xFF64748B),
                      ),
                    _ => const HotelDashboardOverview(),
                  },
                ),
              ],
            ),
          ),
          const HotelFooter(),
        ],
      ),
    );
  }

  Widget _buildSidebar({required bool isDesktop, required bool isDark}) {
    final bg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textColor = isDark ? Colors.white70 : const Color(0xFF475569);
    final showText = !isDesktop || _isSidebarExpanded;
    final allowedIndices = hotelAllowedModuleIndicesForRole(_activeRole);

    return Material(
      color: bg,
      child: Container(
        decoration: BoxDecoration(
            border: Border(right: BorderSide(color: borderColor))),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                itemCount: allowedIndices.length,
                itemBuilder: (context, pos) {
                  final index = allowedIndices[pos];
                  final item = hotelModuleNavItems[index];
                  final isSelected = _selectedModuleIndex == index;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Column(
                      children: [
                        _sidebarTile(
                          icon: item.icon,
                          label: item.title,
                          isSelected: isSelected,
                          showText: showText,
                          color: isSelected ? _activeRole.color : textColor,
                          selectedBg: _activeRole.color.withValues(alpha: 0.12),
                          trailing: (index == 1 || index == 3 || index == 17)
                              ? Icon(
                                  (index == 1
                                          ? _reservationsExpanded
                                          : index == 3
                                              ? _roomsExpanded
                                              : _settingsExpanded)
                                      ? Icons.keyboard_arrow_down_rounded
                                      : Icons.keyboard_arrow_right_rounded,
                                  size: 18,
                                  color: isSelected ? _activeRole.color : textColor,
                                )
                              : null,
                          onTap: () {
                            setState(() {
                              if (index == 1 && _selectedModuleIndex == 1) {
                                _reservationsExpanded = !_reservationsExpanded;
                              } else if (index == 3 && _selectedModuleIndex == 3) {
                                _roomsExpanded = !_roomsExpanded;
                              } else if (index == 17 && _selectedModuleIndex == 17) {
                                _settingsExpanded = !_settingsExpanded;
                              } else {
                                _selectedModuleIndex = index;
                                if (index == 1) {
                                  _reservationSubIndex = 3;
                                  _reservationsExpanded = true;
                                } else if (index == 3) {
                                  _roomsExpanded = true;
                                } else if (index == 17) {
                                  _settingsExpanded = true;
                                } else if (isDesktop) {
                                  _isSidebarExpanded = false;
                                }
                              }
                            });
                            final base = GoRouterState.of(context).matchedLocation;
                            String url = '$base?tab=${hotelTabForIndex(index)}';
                            // Include current sub-tab for modules that have them
                            if (index == 1) {
                              url += '&subTab=${hotelSubTabForReservation(_reservationSubIndex)}';
                            } else if (index == 3) {
                              url += '&subTab=${hotelSubTabForRooms(_roomsSubIndex)}';
                            } else if (index == 17) {
                              url += '&subTab=${hotelSubTabForSettings(_settingsSubIndex)}';
                            }
                            context.go(url);
                            if (!isDesktop) Navigator.of(context).pop();
                          },
                        ),
                        if (index == 1 && isSelected && showText && _reservationsExpanded)
                          Padding(
                            padding: const EdgeInsets.only(
                                left: 24, top: 2, bottom: 4),
                            child: Column(
                              children: [
                                _subMenuTile(
                                  label: 'Dashboard',
                                  active: _reservationSubIndex == 3,
                                  onTap: () => setState(() => _reservationSubIndex = 3),
                                  subTab: hotelSubTabForReservation(3),
                                ),
                                _subMenuTile(
                                  label: 'All Bookings',
                                  active: _reservationSubIndex == 0,
                                  onTap: () => setState(() => _reservationSubIndex = 0),
                                  subTab: hotelSubTabForReservation(0),
                                ),
                                _subMenuTile(
                                  label: 'New Reservation',
                                  active: _reservationSubIndex == 1,
                                  onTap: () => setState(() => _reservationSubIndex = 1),
                                  subTab: hotelSubTabForReservation(1),
                                ),
                                _subMenuTile(
                                  label: 'Room Calendar',
                                  active: _reservationSubIndex == 2,
                                  onTap: () => setState(() => _reservationSubIndex = 2),
                                  subTab: hotelSubTabForReservation(2),
                                ),
                              ],
                            ),
                          ),
                        if (index == 3 && isSelected && showText && _roomsExpanded)
                          Padding(
                            padding: const EdgeInsets.only(
                                left: 24, top: 2, bottom: 4),
                            child: Column(
                              children: [
                                _subMenuTile(
                                  label: 'Property Details',
                                  active: _roomsSubIndex == 5,
                                  onTap: () => setState(() => _roomsSubIndex = 5),
                                  subTab: hotelSubTabForRooms(5),
                                ),
                                _subMenuTile(
                                  label: 'Building Management',
                                  active: _roomsSubIndex == 6,
                                  onTap: () => setState(() => _roomsSubIndex = 6),
                                  subTab: hotelSubTabForRooms(6),
                                ),
                                _subMenuTile(
                                  label: 'Floor Management',
                                  active: _roomsSubIndex == 7,
                                  onTap: () => setState(() => _roomsSubIndex = 7),
                                  subTab: hotelSubTabForRooms(7),
                                ),
                                _subMenuTile(
                                  label: 'All Rooms',
                                  active: _roomsSubIndex == 0,
                                  onTap: () => setState(() => _roomsSubIndex = 0),
                                  subTab: hotelSubTabForRooms(0),
                                ),
                                _subMenuTile(
                                  label: 'Room Calendar',
                                  active: _roomsSubIndex == 1,
                                  onTap: () => setState(() => _roomsSubIndex = 1),
                                  subTab: hotelSubTabForRooms(1),
                                ),
                                _subMenuTile(
                                  label: 'Room Amenities',
                                  active: _roomsSubIndex == 2,
                                  onTap: () => setState(() => _roomsSubIndex = 2),
                                  subTab: hotelSubTabForRooms(2),
                                ),
                                _subMenuTile(
                                  label: 'Room Configuration',
                                  active: _roomsSubIndex == 3,
                                  onTap: () => setState(() => _roomsSubIndex = 3),
                                  subTab: hotelSubTabForRooms(3),
                                ),
                                _subMenuTile(
                                  label: 'Pricing Rules',
                                  active: _roomsSubIndex == 4,
                                  onTap: () => setState(() => _roomsSubIndex = 4),
                                  subTab: hotelSubTabForRooms(4),
                                ),
                              ],
                            ),
                          ),
                        if (index == 17 && isSelected && showText && _settingsExpanded)
                          Padding(
                            padding: const EdgeInsets.only(
                                left: 24, top: 2, bottom: 4),
                            child: Column(
                              children: List.generate(
                                hotelSettingsSubLabels.length,
                                (i) => _subMenuTile(
                                  label: hotelSettingsSubLabels[i],
                                  active: _settingsSubIndex == i,
                                  onTap: () => setState(() => _settingsSubIndex = i),
                                  subTab: hotelSubTabForSettings(i),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Divider(color: borderColor, height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              child: _sidebarTile(
                icon: Icons.info_outline_rounded,
                label: 'About SirfBill',
                isSelected: false,
                showText: showText,
                color: textColor,
                selectedBg: Colors.transparent,
                onTap: () => AboutUsDialog.show(context),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: _sidebarTile(
                icon:
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                label: isDark ? 'Light Mode' : 'Dark Mode',
                isSelected: false,
                showText: showText,
                color: textColor,
                selectedBg: Colors.transparent,
                onTap: () => ref.read(themeProvider.notifier).toggleTheme(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: _sidebarTile(
                icon: Icons.logout_rounded,
                label: 'Switch Role / Exit',
                isSelected: false,
                showText: showText,
                color: const Color(0xFFEF4444),
                selectedBg: Colors.transparent,
                onTap: () => showHotelExitDialog(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _subMenuTile({
    required String label,
    required bool active,
    required VoidCallback onTap,
    String? subTab,
  }) {
    return HotelSubMenuTile(
      label: label,
      active: active,
      onTap: () {
        onTap();
        if (subTab != null) {
          final base = GoRouterState.of(context).matchedLocation;
          final tab = GoRouterState.of(context).uri.queryParameters['tab'];
          if (tab != null) {
            context.go('$base?tab=$tab&subTab=$subTab');
          }
        }
      },
    );
  }

  Widget _sidebarTile({
    required IconData icon,
    required String label,
    required bool isSelected,
    required bool showText,
    required Color color,
    required Color selectedBg,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return HotelSidebarTile(
      icon: icon,
      label: label,
      isSelected: isSelected,
      showText: showText,
      color: color,
      selectedBg: selectedBg,
      trailing: trailing,
      onTap: onTap,
    );
  }
}
