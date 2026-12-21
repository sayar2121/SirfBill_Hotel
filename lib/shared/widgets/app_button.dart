import 'package:material_ui/material_ui.dart';

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final ButtonStyle? style;
  final bool isLoading;
  final bool isFullWidth;
  final double? height;
  final double? width;
  final double? iconSize;
  final double? fontSize;
  final FontWeight? fontWeight;
  final EdgeInsetsGeometry? padding;
  final ButtonType type;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.style,
    this.isLoading = false,
    this.isFullWidth = false,
    this.height,
    this.width,
    this.iconSize,
    this.fontSize,
    this.fontWeight,
    this.padding,
    this.type = ButtonType.primary,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDisabled = onPressed == null || isLoading;

    Widget child = isLoading
        ? SizedBox(
            width: iconSize ?? 20,
            height: iconSize ?? 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(type == ButtonType.primary ? Colors.white : (isDark ? Colors.white : const Color(0xFF1E293B))),
            ),
          )
        : Row(
            mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: iconSize ?? 18),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: fontSize ?? 13,
                  fontWeight: fontWeight ?? FontWeight.w600,
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: iconSize ?? 18),
              ],
            ],
          );

    final defaultStyle = _getDefaultStyle(type, isDark);

    final isOutline = type == ButtonType.outline;
    final isText = type == ButtonType.text;

    final Widget buttonWidget = isFullWidth
        ? SizedBox(
            width: double.infinity,
            height: height ?? 48,
            child: isOutline
                ? OutlinedButton(onPressed: isDisabled ? null : onPressed, style: style ?? defaultStyle, child: child)
                : isText
                    ? TextButton(onPressed: isDisabled ? null : onPressed, style: style ?? defaultStyle, child: child)
                    : ElevatedButton(onPressed: isDisabled ? null : onPressed, style: style ?? defaultStyle, child: child),
          )
        : SizedBox(
            height: height ?? 44,
            width: width,
            child: isOutline
                ? OutlinedButton(onPressed: isDisabled ? null : onPressed, style: style ?? defaultStyle, child: child)
                : isText
                    ? TextButton(onPressed: isDisabled ? null : onPressed, style: style ?? defaultStyle, child: child)
                    : ElevatedButton(onPressed: isDisabled ? null : onPressed, style: style ?? defaultStyle, child: child),
          );

    return Padding(padding: padding ?? EdgeInsets.zero, child: buttonWidget);
  }

  ButtonStyle _getDefaultStyle(ButtonType type, bool isDark) {
    switch (type) {
      case ButtonType.primary:
        return ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1D4ED8),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF94A3B8),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        );
      case ButtonType.secondary:
        return ElevatedButton.styleFrom(
          backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
          foregroundColor: isDark ? Colors.white : const Color(0xFF1E293B),
          disabledBackgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        );
      case ButtonType.outline:
        return OutlinedButton.styleFrom(
          foregroundColor: isDark ? Colors.white : const Color(0xFF1E293B),
          side: BorderSide(color: isDark ? Colors.white24 : const Color(0xFFE2E8F0)),
          disabledForegroundColor: isDark ? Colors.white24 : const Color(0xFF94A3B8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        );
      case ButtonType.text:
        return TextButton.styleFrom(
          foregroundColor: const Color(0xFF1D4ED8),
          disabledForegroundColor: const Color(0xFF94A3B8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        );
      case ButtonType.danger:
        return ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFDC2626),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFFCA5A5),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        );
      case ButtonType.success:
        return ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF16A34A),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF86EFAC),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        );
    }
  }
}

enum ButtonType { primary, secondary, outline, text, danger, success }

class AppIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? color;
  final Color? backgroundColor;
  final double? size;
  final double? iconSize;
  final ButtonType type;
  final bool isLoading;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.color,
    this.backgroundColor,
    this.size,
    this.iconSize,
    this.type = ButtonType.secondary,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDisabled = onPressed == null || isLoading;

    final effectiveColor = color ?? (isDark ? Colors.white : const Color(0xFF1E293B));
    final effectiveBgColor = backgroundColor ?? _getIconButtonBgColor(type, isDark);

    Widget child = isLoading
        ? SizedBox(
            width: iconSize ?? 20,
            height: iconSize ?? 20,
            child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(effectiveColor)),
          )
        : Icon(icon, size: iconSize ?? 20, color: effectiveColor);

    final button = InkWell(
      onTap: isDisabled ? null : onPressed,
      borderRadius: BorderRadius.circular((size ?? 38) / 2),
      child: Container(
        width: size ?? 38,
        height: size ?? 38,
        decoration: BoxDecoration(
          color: effectiveBgColor,
          borderRadius: BorderRadius.circular((size ?? 38) / 2),
          border: type == ButtonType.outline ? Border.all(color: isDark ? Colors.white24 : const Color(0xFFE2E8F0)) : null,
        ),
        child: Center(child: child),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }

  Color _getIconButtonBgColor(ButtonType type, bool isDark) {
    switch (type) {
      case ButtonType.primary:
        return const Color(0xFF1D4ED8).withValues(alpha: 0.1);
      case ButtonType.secondary:
        return isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9);
      case ButtonType.danger:
        return const Color(0xFFDC2626).withValues(alpha: 0.1);
      case ButtonType.success:
        return const Color(0xFF16A34A).withValues(alpha: 0.1);
      default:
        return Colors.transparent;
    }
  }
}

class AppButtonRow extends StatelessWidget {
  final List<Widget> buttons;
  final MainAxisAlignment alignment;
  final CrossAxisAlignment crossAxisAlignment;
  final WrapAlignment wrapAlignment;
  final WrapCrossAlignment wrapCrossAlignment;
  final double spacing;
  final bool wrap;

  const AppButtonRow({
    super.key,
    required this.buttons,
    this.alignment = MainAxisAlignment.end,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.wrapAlignment = WrapAlignment.end,
    this.wrapCrossAlignment = WrapCrossAlignment.center,
    this.spacing = 12,
    this.wrap = false,
  });

  @override
  Widget build(BuildContext context) {
    if (wrap) {
      return Wrap(
        alignment: wrapAlignment,
        crossAxisAlignment: wrapCrossAlignment,
        spacing: spacing,
        runSpacing: spacing,
        children: buttons,
      );
    }
    return Row(
      mainAxisAlignment: alignment,
      crossAxisAlignment: crossAxisAlignment,
      children: buttons.map((b) => Padding(padding: EdgeInsets.only(left: spacing), child: b)).toList(),
    );
  }
}