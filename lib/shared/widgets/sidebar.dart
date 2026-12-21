import 'package:material_ui/material_ui.dart';

class NavItem {
  final int index;
  final String title;
  final IconData icon;
  final Color? color;
  final List<NavItem>? children;
  final bool isExpandable;
  final bool isExpanded;
  final VoidCallback? onExpand;
  final String? route;

  const NavItem({
    required this.index,
    required this.title,
    required this.icon,
    this.color,
    this.children,
    this.isExpandable = false,
    this.isExpanded = false,
    this.onExpand,
    this.route,
  });
}

class AppSidebar extends StatelessWidget {
  final List<NavItem> items;
  final int selectedIndex;
  final bool isExpanded;
  final bool isDark;
  final Color? backgroundColor;
  final Color? borderColor;
  final ValueChanged<int> onItemSelected;
  final Widget? footer;
  final Widget? header;
  final double expandedWidth;
  final double collapsedWidth;

  const AppSidebar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.isExpanded,
    required this.isDark,
    this.backgroundColor,
    this.borderColor,
    required this.onItemSelected,
    this.footer,
    this.header,
    this.expandedWidth = 240,
    this.collapsedWidth = 72,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? (isDark ? const Color(0xFF1E293B) : Colors.white);
    final border = borderColor ?? (isDark ? Colors.white12 : const Color(0xFFE2E8F0));
    final textColor = isDark ? Colors.white70 : const Color(0xFF475569);

    return Material(
      color: bg,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: isExpanded ? expandedWidth : collapsedWidth,
        decoration: BoxDecoration(border: Border(right: BorderSide(color: border))),
        child: Column(
          children: [
            if (header != null) header!,
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                itemCount: items.length,
                itemBuilder: (context, pos) {
                  final item = items[pos];
                  final isSelected = selectedIndex == item.index;
                  return _NavItemWidget(
                    item: item,
                    isSelected: isSelected,
                    isExpanded: isExpanded,
                    textColor: textColor,
                    onTap: () => onItemSelected(item.index),
                    onItemSelected: onItemSelected,
                  );
                },
              ),
            ),
            Divider(color: border, height: 1),
            if (footer != null) footer!,
          ],
        ),
      ),
    );
  }
}

class _NavItemWidget extends StatelessWidget {
  final NavItem item;
  final bool isSelected;
  final bool isExpanded;
  final Color textColor;
  final VoidCallback onTap;
  final ValueChanged<int> onItemSelected;

  const _NavItemWidget({
    required this.item,
    required this.isSelected,
    required this.isExpanded,
    required this.textColor,
    required this.onTap,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final showText = isExpanded;
    final selectedBg = item.color?.withValues(alpha: 0.12) ?? const Color(0xFF0F766E).withValues(alpha: 0.12);
    final iconColor = isSelected ? (item.color ?? const Color(0xFF0F766E)) : textColor;

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 40,
              padding: EdgeInsets.symmetric(horizontal: showText ? 12 : 0),
              decoration: BoxDecoration(
                color: isSelected ? selectedBg : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final canShowText = showText && constraints.maxWidth >= 60;
                  return Row(
                    mainAxisAlignment: canShowText ? MainAxisAlignment.start : MainAxisAlignment.center,
                    children: [
                      Icon(item.icon, size: 20, color: iconColor),
                      if (canShowText) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: iconColor,
                            ),
                          ),
                        ),
                        if (item.isExpandable)
                          Icon(
                            item.isExpanded ? Icons.keyboard_arrow_down_rounded : Icons.keyboard_arrow_right_rounded,
                            size: 18,
                            color: iconColor,
                          ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
          if (item.isExpandable && item.isExpanded && isSelected && showText)
            Padding(
              padding: const EdgeInsets.only(left: 24, top: 2, bottom: 4),
              child: Column(
                children: item.children!.map((child) => _SubMenuItem(
                      item: child,
                      isSelected: item.index == child.index,
                      onTap: () => onItemSelected(child.index),
                    )).toList(),
              ),
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class _SubMenuItem extends StatelessWidget {
  final NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _SubMenuItem({required this.item, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0F766E).withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.circle, size: 6, color: isSelected ? const Color(0xFF0F766E) : const Color(0xFF94A3B8)),
            const SizedBox(width: 10),
            Text(
              item.title,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? const Color(0xFF0F766E) : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppSidebarHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? logo;
  final EdgeInsetsGeometry? padding;

  const AppSidebarHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.logo,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1E293B);
    return Padding(
      padding: padding ?? const EdgeInsets.all(16),
      child: Row(
        children: [
          logo ??
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: const Color(0xFF1D4ED8), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.hotel, color: Colors.white, size: 18),
              ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor)),
                if (subtitle != null) Text(subtitle!, style: TextStyle(fontSize: 11, color: textColor.withValues(alpha: 0.7))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}