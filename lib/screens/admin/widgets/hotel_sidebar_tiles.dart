import 'package:material_ui/material_ui.dart';

class HotelSubMenuTile extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const HotelSubMenuTile({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFF0F766E).withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 24) return const SizedBox.shrink();
            return Row(
              children: [
                Icon(
                  Icons.circle,
                  size: 6,
                  color: active ? const Color(0xFF0F766E) : const Color(0xFF94A3B8),
                ),
                if (constraints.maxWidth >= 50) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                        color: active ? const Color(0xFF0F766E) : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class HotelSidebarTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool showText;
  final Color color;
  final Color selectedBg;
  final Widget? trailing;
  final VoidCallback onTap;

  const HotelSidebarTile({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.showText,
    required this.color,
    required this.selectedBg,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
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
                Icon(icon, size: 20, color: color),
                if (canShowText) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: color,
                      ),
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
