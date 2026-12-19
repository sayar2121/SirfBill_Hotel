import 'package:flutter/material.dart';

/// Opens a right-side slide-over panel on desktop/web (`width >= 1024`)
/// and a centered rounded dialog on mobile & tablet (`width < 1024`).
Future<T?> showResponsiveDetailPanel<T>({
  required BuildContext context,
  required Widget child,
  String barrierLabel = 'Details',
  double desktopWidth = 460,
  double dialogMaxWidth = 600,
}) {
  final width = MediaQuery.sizeOf(context).width;
  final isDesktop = width >= 1024;

  if (!isDesktop) {
    return showDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: barrierLabel,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: dialogMaxWidth,
            maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: child,
          ),
        ),
      ),
    );
  }

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: barrierLabel,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (_, __, ___) {
      return Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: desktopWidth,
          height: double.infinity,
          child: child,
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
