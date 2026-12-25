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

/// Maps a banquet hall / cleaning status string to a consistent semantic accent color.
Color hallStatusColor(String status) => switch (status.toLowerCase()) {
      'available' || 'clean' => const Color(0xFF16A34A),
      'booked' || 'dirty' => const Color(0xFFDC2626),
      'quoted' || 'inspection' => const Color(0xFF7C3AED),
      'maintenance' || 'cleaning' => const Color(0xFFD97706),
      'assigned' => const Color(0xFF2563EB),
      'inactive' => const Color(0xFF64748B),
      _ => const Color(0xFF16A34A),
    };

/// Shared status-color-coded header for right-side sliding detail panels.
class DetailPanelHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final List<Widget> trailingActions;

  const DetailPanelHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    this.trailingActions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 10, 16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.2 : 0.1),
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
                Text(subtitle, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: accent)),
              ],
            ),
          ),
          ...trailingActions,
          IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: textSecondary)),
        ],
      ),
    );
  }
}
