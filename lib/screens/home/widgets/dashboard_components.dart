import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'hardware_store_dialog.dart';

/// 1. Subtle dotted canvas background painter.
class DotGridPainter extends CustomPainter {
  final Color color;

  DotGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const double spacing = 22.0;
    const double radius = 1.0;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DotGridPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// 2. Top Action Bar with Update checker and Theme toggle.
class DashboardTopBar extends StatelessWidget {
  final bool isDark;
  final bool isMobile;
  final bool isCheckingUpdate;
  final VoidCallback onCheckUpdate;
  final VoidCallback onToggleTheme;

  const DashboardTopBar({
    super.key,
    required this.isDark,
    required this.isMobile,
    required this.isCheckingUpdate,
    required this.onCheckUpdate,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // SirfBill brand logo on the top-left (tightly cropped asset)
        Flexible(
          child: Image.asset(
            isDark ? 'assets/LOGO_DM.png' : 'assets/LOGO.png',
            height: isMobile ? 42 : 54,
            fit: BoxFit.contain,
            alignment: Alignment.centerLeft,
            errorBuilder: (context, error, stackTrace) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.hotel_rounded,
                  color: const Color(0xFF10B981),
                  size: isMobile ? 26 : 30,
                ),
                const SizedBox(width: 8),
                Text(
                  'sirfbill',
                  style: TextStyle(
                    fontSize: isMobile ? 20 : 24,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Buy Hardware Product Button
        isMobile
            ? IconButton(
                tooltip: 'Buy Hardware Products',
                onPressed: () => HardwareStoreDialog.show(context),
                icon: const Icon(
                  Icons.storefront_rounded,
                  color: Color(0xFF10B981),
                  size: 20,
                ),
              )
            : TextButton.icon(
                onPressed: () => HardwareStoreDialog.show(context),
                icon: const Icon(Icons.storefront_rounded, size: 16, color: Color(0xFF10B981)),
                label: const Text(
                  'Buy Hardware',
                  style: TextStyle(
                    color: Color(0xFF10B981),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.1),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: const Color(0xFF10B981).withValues(alpha: 0.2)),
                  ),
                ),
              ),
        const SizedBox(width: 8),
        if (!kIsWeb)
          isMobile
              ? IconButton(
                  tooltip: 'Check Updates',
                  onPressed: isCheckingUpdate ? null : onCheckUpdate,
                  icon: isCheckingUpdate
                      ? SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: isDark ? Colors.white70 : const Color(0xFF64748B),
                          ),
                        )
                      : Icon(
                          Icons.system_update_alt_rounded,
                          size: 19,
                          color: isDark ? Colors.white70 : const Color(0xFF64748B),
                        ),
                )
              : TextButton.icon(
                  onPressed: isCheckingUpdate ? null : onCheckUpdate,
                  icon: isCheckingUpdate
                      ? SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: isDark ? Colors.white70 : const Color(0xFF64748B),
                          ),
                        )
                      : Icon(
                          Icons.system_update_alt_rounded,
                          size: 16,
                          color: isDark ? Colors.white70 : const Color(0xFF64748B),
                        ),
                  label: Text(
                    isCheckingUpdate ? 'Checking...' : 'Check Updates',
                    style: TextStyle(
                      color: isDark ? Colors.white70 : const Color(0xFF64748B),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
        const SizedBox(width: 4),
        IconButton(
          onPressed: onToggleTheme,
          icon: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            color: isDark ? Colors.white : const Color(0xFF1E293B),
            size: isMobile ? 20 : 22,
          ),
        ),
          ],
        ),
      ],
    );
  }
}

/// 4. Dashboard Title and Module Selection Header.
class DashboardHeader extends StatelessWidget {
  final bool isDark;
  final bool isMobile;
  final bool isTablet;
  final bool isWeb;
  final bool isCompactHeight;

  const DashboardHeader({
    super.key,
    required this.isDark,
    required this.isMobile,
    required this.isTablet,
    required this.isWeb,
    required this.isCompactHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // SirfBill Branded Logo (Enlarged and Clear)
        Center(
          child: ClipRect(
            child: Align(
              alignment: Alignment.center,
              heightFactor: isMobile ? 0.85 : 0.72,
              child: Image.asset(
            isDark ? 'assets/LOGO_DM.png' : 'assets/LOGO.png',
            height: isMobile
                ? 72
                : (isTablet
                    ? (isCompactHeight ? 110 : 135)
                    : (isCompactHeight ? 240 : 340)),
            width: isMobile
                ? 200
                : (isTablet
                    ? (isCompactHeight ? 280 : 340)
                    : (isCompactHeight ? 560 : 800)),
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Column(
              children: [
                Icon(
                  Icons.restaurant_rounded,
                  color: const Color(0xFF10B981),
                  size: isMobile ? 32 : (isTablet ? 36 : 42),
                ),
                const SizedBox(height: 2),
                Text(
                  'sirfbill',
                  style: TextStyle(
                    fontSize: isMobile ? 18 : (isTablet ? 20 : 24),
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
            ),
          ),
        ),
        ),

        // Welcome Badge
        if (!isMobile) ...[
          Center(
            child: Text(
              'WELCOME BACK!',
              style: TextStyle(
                fontSize: isTablet ? 10 : 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.0,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
            ),
          ),
          const SizedBox(height: 4),
        ],

        // "Select a Module" Header
        Center(
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: isWeb ? 32 : (isMobile ? 18.5 : (isTablet ? 22 : 24)),
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                letterSpacing: -0.5,
              ),
              children: const [
                TextSpan(text: 'Select a '),
                TextSpan(
                  text: 'Module',
                  style: TextStyle(color: Color(0xFF10B981)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),

        // Subtitle
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              isMobile
                  ? 'Tap a module to continue and manage orders.'
                  : 'Choose a module to continue and manage your restaurant.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isWeb ? 14 : (isMobile ? 11.5 : (isTablet ? 12 : 12.5)),
                fontWeight: FontWeight.w500,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 5. Footer branding widget.
class DashboardFooter extends StatelessWidget {
  final bool isDark;
  final bool isMobile;

  const DashboardFooter({
    super.key,
    required this.isDark,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Container(
            constraints: BoxConstraints(maxWidth: isMobile ? 20 : 32),
            height: 1,
            color: isDark ? Colors.white.withValues(alpha: 0.15) : const Color(0xFFCBD5E1),
          ),
        ),
        SizedBox(width: isMobile ? 8 : 12),
        Flexible(
          flex: 4,
          child: Text(
            'SirfBill Restaurant • Naiyo24',
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(
              color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
              fontSize: isMobile ? 10.5 : 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ),
        SizedBox(width: isMobile ? 8 : 12),
        Flexible(
          child: Container(
            constraints: BoxConstraints(maxWidth: isMobile ? 20 : 32),
            height: 1,
            color: isDark ? Colors.white.withValues(alpha: 0.15) : const Color(0xFFCBD5E1),
          ),
        ),
      ],
    );
  }
}

