import 'package:material_ui/material_ui.dart';

/// Opens a global right-side sliding panel (`SlideTransition`) on every screen size
/// (mobile, tablet, desktop, and web) with each card's own content widget.
Future<T?> showResponsiveDetailPanel<T>({
  required BuildContext context,
  required Widget child,
  String barrierLabel = 'Details',
  double desktopWidth = 460,
  double dialogMaxWidth = 600,
}) {
  final screenWidth = MediaQuery.sizeOf(context).width;
  final panelWidth = screenWidth < desktopWidth + 40
      ? screenWidth * 0.94
      : desktopWidth;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: barrierLabel,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (_, __, ___) {
      return Align(
        alignment: Alignment.centerRight,
        child: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: panelWidth,
            height: double.infinity,
            child: child,
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, __, panel) {
      final slide = Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
      return SlideTransition(position: slide, child: panel);
    },
  );
}
