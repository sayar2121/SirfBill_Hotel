import 'package:material_ui/material_ui.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final double? borderRadius;
  final double? elevation;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;
  final bool isSelected;
  final Color? selectedColor;
  final Border? border;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.borderColor,
    this.borderRadius,
    this.elevation,
    this.boxShadow,
    this.onTap,
    this.isSelected = false,
    this.selectedColor,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor = color ?? (isDark ? const Color(0xFF1E293B) : Colors.white);
    final defaultBorderColor = borderColor ?? (isDark ? Colors.white12 : const Color(0xFFE2E8F0));
    final defaultRadius = borderRadius ?? 16.0;
    final effectiveBorder = border ?? Border.all(color: isSelected ? (selectedColor ?? const Color(0xFF1D4ED8)) : defaultBorderColor, width: isSelected ? 2 : 1);

    final card = Container(
      margin: margin,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected ? (selectedColor?.withValues(alpha: 0.08) ?? const Color(0xFF1D4ED8).withValues(alpha: 0.08)) : defaultColor,
        borderRadius: BorderRadius.circular(defaultRadius),
        border: effectiveBorder,
        boxShadow: boxShadow ?? (isDark ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: elevation ?? 12, offset: const Offset(0, 4))]),
      ),
      child: child,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(defaultRadius),
        child: card,
      );
    }

    return card;
  }
}

class AppCardHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Widget? action;
  final EdgeInsetsGeometry? padding;

  const AppCardHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.action,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subtitleColor = isDark ? Colors.white70 : const Color(0xFF64748B);

    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (iconColor ?? const Color(0xFF1D4ED8)).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: iconColor ?? const Color(0xFF1D4ED8)),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
                if (subtitle != null) Text(subtitle!, style: TextStyle(fontSize: 11.5, color: subtitleColor)),
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

class AppCardSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Widget child;
  final Color? cardColor;
  final Color? borderColor;
  final double? borderRadius;
  final EdgeInsetsGeometry? headerPadding;
  final EdgeInsetsGeometry? contentPadding;

  const AppCardSection({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    required this.child,
    this.cardColor,
    this.borderColor,
    this.borderRadius,
    this.headerPadding,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: cardColor,
      borderColor: borderColor,
      borderRadius: borderRadius,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: title,
            subtitle: subtitle,
            icon: icon,
            iconColor: iconColor,
            padding: headerPadding,
          ),
          Padding(
            padding: contentPadding ?? const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: child,
          ),
        ],
      ),
    );
  }
}