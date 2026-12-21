import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/hotel_role.dart';
import '../screens/auth/role_login_screen.dart';
import '../screens/home/dashboard_screen.dart';
import '../screens/admin/screens/hotel_dashboard_screen.dart';
import '../screens/admin/screens/hotel_login_screen.dart';
import '../screens/front_desk/screens/new_reservation_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../utils/initial_route_resolver.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

final goRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: getInitialAppRoute(),
  redirect: (BuildContext context, GoRouterState state) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    final isLoggedIn = token != null && token.isNotEmpty;

    final loc = state.matchedLocation;
    final isPublicRoute = loc == '/role_login' ||
        loc == '/splash' ||
        loc == '/dashboard' ||
        loc == '/hotel-login' ||
        loc == '/hotel-dashboard' ||
        loc == '/front-desk' ||
        loc == '/housekeeping' ||
        loc == '/accounts' ||
        loc == '/inventory' ||
        loc == '/admin' ||
        loc == '/new-reservation';

    if (!isLoggedIn && !isPublicRoute) {
      return '/splash';
    }

    return null;
  },
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/role_login',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final roleName = extra?['roleName'] as String? ?? 'Hotel Admin / Owner';
        final primaryColor = (extra?['themeColor'] ?? extra?['primaryColor']) as Color? ?? const Color(0xFF1E3A8A);
        final nextRoute = extra?['nextRoute'] as String? ?? '/hotel-dashboard';
        return RoleLoginScreen(
          roleName: roleName,
          themeColor: primaryColor,
          nextRoute: nextRoute,
        );
      },
    ),
    GoRoute(
      path: '/hotel-login',
      builder: (context, state) => const HotelLoginScreen(),
    ),
    GoRoute(
      path: '/new-reservation',
      builder: (context, state) => const NewReservationScreen(),
    ),
    GoRoute(
      path: '/hotel-dashboard',
      builder: (context, state) {
        final role = state.extra is HotelRole
            ? state.extra as HotelRole
            : HotelRole.admin;
        return HotelDashboardScreen(initialRole: role);
      },
    ),
    GoRoute(
      path: '/front-desk',
      builder: (context, state) => HotelDashboardScreen(
        initialRole: HotelRole.reception,
        initialTab: state.uri.queryParameters['tab'],
      ),
    ),
    GoRoute(
      path: '/housekeeping',
      builder: (context, state) => HotelDashboardScreen(
        initialRole: HotelRole.housekeeping,
        initialTab: state.uri.queryParameters['tab'],
      ),
    ),
    GoRoute(
      path: '/accounts',
      builder: (context, state) => HotelDashboardScreen(
        initialRole: HotelRole.accounts,
        initialTab: state.uri.queryParameters['tab'],
      ),
    ),
    GoRoute(
      path: '/inventory',
      builder: (context, state) => HotelDashboardScreen(
        initialRole: HotelRole.inventory,
        initialTab: state.uri.queryParameters['tab'],
      ),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => HotelDashboardScreen(
        initialRole: HotelRole.admin,
        initialTab: state.uri.queryParameters['tab'],
      ),
    ),
  ],
);
