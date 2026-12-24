import 'package:material_ui/material_ui.dart';
import 'package:sirfbill_hotel/shared/widgets/index.dart';

class HeaderShortcutItem {
  final String keyLabel;
  final String title;
  final int moduleIndex;

  const HeaderShortcutItem({
    required this.keyLabel,
    required this.title,
    required this.moduleIndex,
  });
}

class CounterDashboardHeader extends StatelessWidget {
  final bool isDesktop;
  final DateTime currentTime;
  final String shopName;
  final VoidCallback onMenuPressed;
  final VoidCallback onLogout;
  final VoidCallback? onRefresh;
  final VoidCallback? onBuyHardware;
  final bool showShortcuts;
  final List<HeaderShortcutItem> shortcutItems;
  final ValueChanged<int>? onShortcutModule;

  const CounterDashboardHeader({
    super.key,
    required this.isDesktop,
    required this.currentTime,
    required this.shopName,
    required this.onMenuPressed,
    required this.onLogout,
    this.onRefresh,
    this.onBuyHardware,
    this.showShortcuts = true,
    this.shortcutItems = const [],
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
      onRefresh: onRefresh,
      onBuyHardware: onBuyHardware,
      shortcuts: showShortcuts && isDesktop && shortcutItems.isNotEmpty
          ? shortcutItems.map((s) => _buildShortcutChip(context, s)).toList()
          : null,
    );
  }

  Widget _buildShortcutChip(BuildContext context, HeaderShortcutItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () => onShortcutModule?.call(item.moduleIndex),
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
              child: Text(
                item.keyLabel,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              item.title,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
