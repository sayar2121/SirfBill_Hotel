import 'package:material_ui/material_ui.dart';
import '../../../models/hotel_role.dart';

class ModuleNavItem {
  final String code, title;
  final IconData icon;
  const ModuleNavItem(this.code, this.title, this.icon);
}

const List<ModuleNavItem> hotelModuleNavItems = [
  ModuleNavItem('01', 'Hotel Dashboard', Icons.dashboard_rounded),
  ModuleNavItem('02', 'Reservations', Icons.calendar_month_rounded),
  ModuleNavItem('03', 'Front Office', Icons.support_agent_rounded),
  ModuleNavItem('04', 'Rooms & Property', Icons.bed_rounded),
  ModuleNavItem('05', 'Property Details', Icons.apartment_rounded),
  ModuleNavItem('06', 'Guest CRM', Icons.people_alt_rounded),
  ModuleNavItem('07', 'Housekeeping', Icons.cleaning_services_rounded),
  ModuleNavItem('08', 'Restaurant POS', Icons.restaurant_rounded),
  ModuleNavItem('09', 'Room Service', Icons.room_service_rounded),
  ModuleNavItem('10', 'Banquet & Events', Icons.celebration_rounded),
  ModuleNavItem('11', 'Inventory', Icons.inventory_2_rounded),
  ModuleNavItem('12', 'Purchase & Vendors', Icons.local_shipping_rounded),
  ModuleNavItem('13', 'Accounts & Finance', Icons.account_balance_rounded),
  ModuleNavItem('14', 'Staff & HR', Icons.badge_rounded),
  ModuleNavItem('15', 'Channel Manager', Icons.sync_alt_rounded),
  ModuleNavItem('16', 'Direct Booking', Icons.language_rounded),
  ModuleNavItem('17', 'Maintenance', Icons.build_rounded),
  ModuleNavItem('18', 'Reports & Analytics', Icons.bar_chart_rounded),
  ModuleNavItem('19', 'Buildings', Icons.domain_rounded),
  ModuleNavItem('20', 'Floor Management', Icons.layers_rounded),
  ModuleNavItem('21', 'Room Categories', Icons.category_rounded),
  ModuleNavItem('22', 'Room Management', Icons.meeting_room_rounded),
  ModuleNavItem('23', 'Hardware Store', Icons.devices_other_rounded),
  ModuleNavItem('24', 'Attendance', Icons.fingerprint_rounded),
  ModuleNavItem('25', 'Banquet Halls', Icons.villa_rounded),
  ModuleNavItem('26', 'Staff Directory', Icons.badge_rounded),
  ModuleNavItem('27', 'Subscription', Icons.workspace_premium_rounded),
  ModuleNavItem('28', 'Hall & Banquet Cleaning', Icons.celebration_rounded),
  ModuleNavItem('29', 'Hall Management', Icons.villa_rounded),
  ModuleNavItem('30', 'Dashboard', Icons.dashboard_rounded),
  ModuleNavItem('31', 'Dashboard', Icons.dashboard_rounded),
  ModuleNavItem('32', 'Inventory Management', Icons.inventory_2_rounded),
];

const List<String> hotelSettingsSubLabels = [
  'Hotel Profile',
  'Property Configuration',
  'Multiple Branches',
  'Multiple Buildings',
  'Multiple Floors',
  'Room Types',
  'Tax Configuration',
  'Invoice Templates',
  'Payment Modes',
  'Cancellation Policies',
  'Check-In / Check-Out',
  'User Roles',
  'Permissions',
  'Audit Logs',
  'Notification Settings',
  'Backup Settings',
  'Integration Settings',
];

int? hotelIndexForTab(String? tab) {
  return switch (tab) {
    'overview' => 0,
    'reservations' => 1,
    'front-office' => 2,
    'rooms' => 3,
    'property-details' => 4,
    'guests' => 5,
    'housekeeping' => 6,
    'pos' => 7,
    'room-service' => 8,
    'banquet' => 9,
    'inventory' => 10,
    'purchase' => 11,
    'accounts' => 12,
    'hr' => 13,
    'channel' => 14,
    'booking-engine' => 15,
    'maintenance' => 16,
    'reports' => 17,
    'buildings' => 18,
    'floors' => 19,
    'room-categories' => 20,
    'room-management' => 21,
    'hardware-store' => 22,
    'attendance' => 23,
    'banquet-halls' => 24,
    'housekeeping-staff' => 25,
    'subscription' => 26,
    'banquet-cleaning' => 27,
    'hall-management' => 28,
    'front-desk-dashboard' => 29,
    'inventory-dashboard' => 30,
    'admin-inventory' => 31,
    _ => null,
  };
}

String hotelTabForIndex(int index) {
  return switch (index) {
    0 => 'overview',
    1 => 'reservations',
    2 => 'front-office',
    3 => 'rooms',
    4 => 'property-details',
    5 => 'guests',
    6 => 'housekeeping',
    7 => 'pos',
    8 => 'room-service',
    9 => 'banquet',
    10 => 'inventory',
    11 => 'purchase',
    12 => 'accounts',
    13 => 'hr',
    14 => 'channel',
    15 => 'booking-engine',
    16 => 'maintenance',
    17 => 'reports',
    18 => 'buildings',
    19 => 'floors',
    20 => 'room-categories',
    21 => 'room-management',
    22 => 'hardware-store',
    23 => 'attendance',
    24 => 'banquet-halls',
    25 => 'housekeeping-staff',
    26 => 'subscription',
    27 => 'banquet-cleaning',
    28 => 'hall-management',
    29 => 'front-desk-dashboard',
    30 => 'inventory-dashboard',
    31 => 'admin-inventory',
    _ => 'overview',
  };
}

String hotelSubTabForReservation(int subIndex) {
  return switch (subIndex) {
    0 => 'all-bookings',
    1 => 'new-reservation',
    2 => 'room-calendar',
    3 => 'dashboard',
    _ => 'dashboard',
  };
}

String hotelSubTabForRooms(int subIndex) {
  return switch (subIndex) {
    0 => 'all-rooms',
    1 => 'room-calendar',
    2 => 'room-amenities',
    3 => 'room-configuration',
    4 => 'pricing-rules',
    5 => 'building-management',
    6 => 'floor-management',
    _ => 'all-rooms',
  };
}

String hotelSubTabForSettings(int subIndex) {
  if (subIndex >= 0 && subIndex < hotelSettingsSubLabels.length) {
    return hotelSettingsSubLabels[subIndex]
        .toLowerCase()
        .replaceAll(' ', '-')
        .replaceAll('/', '-');
  }
  return 'profile';
}

int hotelDefaultModuleIndexForRole(HotelRole role) {
  return switch (role) {
    HotelRole.admin => 0,
    HotelRole.reception => 29,
    HotelRole.housekeeping => 6,
    HotelRole.restaurantPos => 6,
    HotelRole.accounts => 11,
    HotelRole.inventory => 30,
  };
}

List<int> hotelAllowedModuleIndicesForRole(HotelRole role) {
  return switch (role) {
    HotelRole.admin => const [0, 4, 18, 19, 20, 21, 24, 31, 13, 22, 26, 17, 23],
    HotelRole.reception => const [29, 2, 1, 3, 19, 20, 5, 8, 9],
    HotelRole.housekeeping => const [3, 6, 27, 28, 25, 16],
    HotelRole.restaurantPos => const [7, 8],
    HotelRole.accounts => const [0, 12, 17],
    HotelRole.inventory => const [30, 10, 11],
  };
}
