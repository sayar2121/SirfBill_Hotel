import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:sirfbill_hotel/shared/widgets/index.dart';

class CounterDashboardHeader extends StatelessWidget {
  final bool isDesktop;
  final DateTime currentTime;
  final String shopName;
  final VoidCallback onMenuPressed;
  final VoidCallback onLogout;
  final bool showShortcuts;
  final ValueChanged<int>? onShortcutModule;

  const CounterDashboardHeader({
    super.key,
    required this.isDesktop,
    required this.currentTime,
    required this.shopName,
    required this.onMenuPressed,
    required this.onLogout,
    this.showShortcuts = true,
    this.onShortcutModule,
  });

  @override
  Widget build(BuildContext context) {
    return AppHeader(
      isDesktop: isDesktop,
      currentTime: currentTime,
      shopName: shopName,
      onMenuPressed: onMenuPressed,
      onLogout: onLogout,
      shortcuts: showShortcuts && isDesktop ? _buildShortcuts(context) : null,
      actions: [
        AppHeaderAction(icon: Icons.storefront_rounded, onPressed: () {}),
      ],
    );
  }

  List<Widget> _buildShortcuts(BuildContext context) {
    final shortcuts = _shortcutsForRoute(GoRouterState.of(context).uri.path);
    return shortcuts.map((s) => _buildShortcutChip(context, s.$1, s.$2)).toList();
  }

  Widget _buildShortcutChip(BuildContext context, String key, String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    VoidCallback? onTap;
    switch (label.toLowerCase()) {
      case 'front desk':
        onTap = () => onShortcutModule?.call(2);
        break;
      case 'reservations':
        onTap = () => onShortcutModule?.call(1);
        break;
      case 'rooms':
        onTap = () => onShortcutModule?.call(3);
        break;
      case 'guests':
        onTap = () => onShortcutModule?.call(4);
        break;
      case 'room service':
        onTap = () => onShortcutModule?.call(7);
        break;
      case 'settings':
        onTap = () => onShortcutModule?.call(17);
        break;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(key, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B))),
            ),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF1E293B))),
          ],
        ),
      ),
    );
  }

  List<(String, String)> _shortcutsForRoute(String path) {
    if (path.startsWith('/housekeeping')) {
      return const [('F1', 'Rooms'), ('F2', 'Housekeeping'), ('F3', 'Maintenance')];
    }
    if (path.startsWith('/restaurant-pos')) {
      return const [('F1', 'POS'), ('F2', 'Room Service')];
    }
    if (path.startsWith('/accounts')) {
      return const [('F1', 'Dashboard'), ('F2', 'Accounts'), ('F3', 'Reports')];
    }
    return const [
      ('F1', 'Front Desk'),
      ('F2', 'Reservations'),
      ('F3', 'Rooms'),
      ('F4', 'Guests'),
      ('F5', 'Room Service'),
    ];
  }
}