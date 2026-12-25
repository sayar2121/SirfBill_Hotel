import 'package:material_ui/material_ui.dart';
import '../../screens/counter/widgets/about/about_us_dialog.dart';
import '../../screens/home/widgets/hardware_store_dialog.dart';
import '../../widgets/call_us_navbar_pill.dart';
import 'app_button.dart';

class AppHeader extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget? centerWidget;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final bool showBackButton;
  final VoidCallback? onBack;
  final String? shopName;
  final DateTime? currentTime;
  final VoidCallback? onMenuPressed;
  final VoidCallback? onLogout;
  final VoidCallback? onRefresh;
  final VoidCallback? onBuyHardware;
  final List<Widget>? shortcuts;
  final bool isDesktop;

  const AppHeader({
    super.key,
    this.title,
    this.subtitle,
    this.leading,
    this.actions,
    this.centerWidget,
    this.backgroundColor,
    this.borderColor,
    this.height,
    this.padding,
    this.showBackButton = false,
    this.onBack,
    this.shopName,
    this.currentTime,
    this.onMenuPressed,
    this.onLogout,
    this.onRefresh,
    this.onBuyHardware,
    this.shortcuts,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerBg = backgroundColor ?? (isDark ? const Color(0xFF1E293B) : Colors.white);
    final border = borderColor ?? (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0));
    final effectiveHeight = height ?? (isDesktop ? 72 : 60);
    final effectivePadding = padding ?? EdgeInsets.symmetric(horizontal: isDesktop ? 20 : 12);
    final itemGap = isDesktop ? 10.0 : 8.0;

    final rightItems = <Widget>[
      if (actions != null) ...actions!,
      CallUsNavbarPill(compact: !isDesktop),
      if (currentTime != null) _DateTimePill(currentTime: currentTime!, isDesktop: isDesktop),
      if (shopName != null) _ShopNamePill(shopName: shopName!, isDesktop: isDesktop, onTap: onBuyHardware),
      if (onLogout != null) _ProfilePill(shopName: shopName, onLogout: onLogout!, isDesktop: isDesktop),
      if (onRefresh != null)
        AppIconButton(
          icon: Icons.refresh_rounded,
          onPressed: onRefresh,
          tooltip: 'Global Refresh',
        ),
    ];

    final hasCenterTitle = title != null || centerWidget != null;
    final hasShortcuts = shortcuts != null && shortcuts!.isNotEmpty && isDesktop;

    return Container(
      height: effectiveHeight,
      padding: effectivePadding,
      decoration: BoxDecoration(
        color: headerBg,
        border: Border(bottom: BorderSide(color: border, width: 1)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final useFlexibleRight = !isDesktop || constraints.maxWidth < 900;
          return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showBackButton && onBack != null)
            AppIconButton(icon: Icons.arrow_back_rounded, onPressed: onBack, tooltip: 'Back')
          else if (onMenuPressed != null)
            AppIconButton(icon: Icons.menu_rounded, onPressed: onMenuPressed, tooltip: 'Toggle Navigation Menu'),
          if (!hasCenterTitle) ...[
            SizedBox(width: itemGap),
            Image.asset(
              isDark ? 'assets/LOGO_DM.png' : 'assets/LOGO.png',
              height: isDesktop ? 40 : 30,
              fit: BoxFit.contain,
              alignment: Alignment.centerLeft,
              errorBuilder: (context, error, stackTrace) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.hotel_rounded,
                    color: const Color(0xFF10B981),
                    size: isDesktop ? 22 : 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'sirfbill',
                    style: TextStyle(
                      fontSize: isDesktop ? 17 : 15,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (hasCenterTitle) ...[
            SizedBox(width: itemGap),
            Expanded(
              child: title != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isDesktop ? 20 : 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : const Color(0xFF1E293B),
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: isDesktop ? 13 : 11,
                              color: isDark ? Colors.white70 : const Color(0xFF64748B),
                            ),
                          ),
                      ],
                    )
                  : centerWidget!,
            ),
          ] else if (hasShortcuts) ...[
            SizedBox(width: itemGap),
            Expanded(
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.keyboard,
                          size: 16,
                          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF1E293B),
                        ),
                        const SizedBox(width: 10),
                        for (int i = 0; i < shortcuts!.length; i++) ...[
                          shortcuts![i],
                          if (i < shortcuts!.length - 1) const SizedBox(width: 10),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: itemGap),
          ] else ...[
            const Spacer(),
          ],
          if (hasCenterTitle && hasShortcuts) ...[
            SizedBox(width: itemGap),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(
                    Icons.keyboard,
                    size: 16,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF1E293B),
                  ),
                  ...shortcuts!,
                ],
              ),
            ),
          ],
          if (rightItems.isNotEmpty) ...[
            if (hasCenterTitle) SizedBox(width: itemGap),
            if (!useFlexibleRight)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < rightItems.length; i++) ...[
                    if (i > 0) SizedBox(width: itemGap),
                    rightItems[i],
                  ],
                ],
              )
            else
              Flexible(
                fit: FlexFit.loose,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int i = 0; i < rightItems.length; i++) ...[
                        if (i > 0) SizedBox(width: itemGap),
                        rightItems[i],
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ],
      );
        },
      ),
    );
  }
}

class _DateTimePill extends StatelessWidget {
  final DateTime currentTime;
  final bool isDesktop;

  const _DateTimePill({required this.currentTime, required this.isDesktop});

  void _openCalendarDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.calendar_month_rounded, color: Color(0xFF166534)),
            const SizedBox(width: 8),
            Expanded(child: Text(_formatDate(currentTime), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
            Text(_formatTime(currentTime), style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
          ],
        ),
        content: SizedBox(
          width: 340,
          height: 300,
          child: CalendarDatePicker(
            initialDate: currentTime,
            firstDate: DateTime(2020),
            lastDate: DateTime(2035),
            onDateChanged: (_) {},
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Open Calendar',
      child: InkWell(
        onTap: () => _openCalendarDialog(context),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 38,
          padding: EdgeInsets.symmetric(horizontal: isDesktop ? 12 : 8, vertical: 2),
          decoration: BoxDecoration(color: const Color(0xFFF1F8F5), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.35))),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isDesktop) ...[const Icon(Icons.calendar_today, color: Color(0xFF166534), size: 15), const SizedBox(width: 8)],
              Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_formatDate(currentTime), style: TextStyle(color: const Color(0xFF166534), fontSize: isDesktop ? 12 : 10, fontWeight: FontWeight.bold, height: 1.1)),
                Text(_formatTime(currentTime), style: TextStyle(color: const Color(0xFF1E293B), fontSize: isDesktop ? 11 : 9, height: 1.1)),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(DateTime date) {
    int hour = date.hour;
    String period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return '$hour:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')} $period';
  }
}

class _ShopNamePill extends StatelessWidget {
  final String shopName;
  final bool isDesktop;
  final VoidCallback? onTap;

  const _ShopNamePill({required this.shopName, required this.isDesktop, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Buy Certified POS Thermal Printers, Cash Drawers & KOT Displays',
      child: InkWell(
        onTap: onTap ?? () => HardwareStoreDialog.show(context),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 38,
          padding: EdgeInsets.symmetric(horizontal: isDesktop ? 12 : 8, vertical: 2),
          decoration: BoxDecoration(color: const Color(0xFF10B981).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFF10B981), width: 1.2)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.storefront_rounded, color: Color(0xFF059669), size: 17), if (isDesktop) ...[const SizedBox(width: 6), const Text('Buy Hardware', style: TextStyle(color: Color(0xFF065F46), fontSize: 12, fontWeight: FontWeight.w700))]]),
        ),
      ),
    );
  }
}

class _ProfilePill extends StatelessWidget {
  final String? shopName;
  final VoidCallback onLogout;
  final bool isDesktop;

  const _ProfilePill({required this.shopName, required this.onLogout, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return PopupMenuButton<String>(
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      elevation: 4,
      offset: const Offset(0, 45),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0))),
      onSelected: (value) {
        if (value == 'about') {
          AboutUsDialog.show(context);
        } else if (value == 'logout') {
          onLogout();
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'about', child: Row(children: [Icon(Icons.info_outline_rounded, size: 18), SizedBox(width: 8), Text('About SirfBill', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600))])),
        const PopupMenuDivider(height: 1),
        const PopupMenuItem(value: 'logout', child: Row(children: [Icon(Icons.logout, size: 18, color: Colors.redAccent), SizedBox(width: 8), Text('Logout', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.redAccent))])),
      ],
      child: Container(
        height: 38,
        padding: EdgeInsets.symmetric(horizontal: isDesktop ? 10 : 8, vertical: 2),
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFE2E8F0)), borderRadius: BorderRadius.circular(10)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(radius: 13, backgroundColor: Color(0xFFF1F5F9), child: Icon(Icons.person, size: 16, color: Color(0xFF1E293B))),
            if (isDesktop) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shopName?.isNotEmpty == true ? shopName! : 'SirfBill Hotel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E293B)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Color(0xFF64748B)),
            ],
          ],
        ),
      ),
    );
  }
}

class AppHeaderAction extends StatelessWidget {
  final IconData icon;
  final String? label;
  final VoidCallback? onPressed;
  final Color? color;
  final bool isLoading;

  const AppHeaderAction({super.key, required this.icon, this.label, this.onPressed, this.color, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return AppIconButton(icon: icon, onPressed: onPressed, tooltip: label, color: color, isLoading: isLoading);
  }
}