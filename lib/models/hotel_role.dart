import 'package:material_ui/material_ui.dart';

/// Five role-based access areas for SirfBill Hotel's unified authentication.
enum HotelRole {
  admin(
    id: 'admin',
    title: 'Hotel Admin / Owner',
    subtitle: 'Full control: dashboard, rooms, bookings, pricing, staff, reports & settings',
    icon: Icons.admin_panel_settings_rounded,
    color: Color(0xFF1E3A8A),
    route: '/hotel-dashboard',
  ),
  reception(
    id: 'reception',
    title: 'Front Desk / Reception',
    subtitle: 'Reservations, check-in/out, room allocation, deposits & room billing',
    icon: Icons.support_agent_rounded,
    color: Color(0xFF0F766E),
    route: '/hotel-dashboard',
  ),
  housekeeping(
    id: 'housekeeping',
    title: 'Housekeeping',
    subtitle: 'Room cleaning, room status, inspections & maintenance requests',
    icon: Icons.cleaning_services_rounded,
    color: Color(0xFFD97706),
    route: '/hotel-dashboard',
  ),
  restaurantPos(
    id: 'restaurant_pos',
    title: 'Restaurant / POS Staff',
    subtitle: 'Cashier POS, Waiter, Kitchen KDS, Restaurant Manager & Room Posting',
    icon: Icons.restaurant_menu_rounded,
    color: Color(0xFFDC2626),
    route: '/counter/billing',
  ),
  accounts(
    id: 'accounts',
    title: 'Accounts / Finance',
    subtitle: 'Guest folios, room & restaurant charges, payments, refunds & reports',
    icon: Icons.account_balance_wallet_rounded,
    color: Color(0xFF7C3AED),
    route: '/hotel-dashboard',
  ),
  inventory(
    id: 'inventory',
    title: 'Inventory / Storekeeper',
    subtitle: 'Multi-store stock, batch & expiry, transfers, audits & department consumption',
    icon: Icons.inventory_2_rounded,
    color: Color(0xFF0284C7),
    route: '/inventory',
  );

  const HotelRole({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;
}
