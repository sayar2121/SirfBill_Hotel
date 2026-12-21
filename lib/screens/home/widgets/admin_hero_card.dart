import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import '../../../widgets/restaurant_module_card.dart';
import 'bento_card_primitives.dart';

/// 1. Largest Left Card: Hotel Admin / Owner + SirfBill Logo + Quick Overview.
class AdminHeroCard extends StatefulWidget {
  final ModuleCardData data;
  final bool isDark;
  final bool isMobile;
  final bool isCompactLayout;
  final bool showBottomLogo;
  final int activeModuleCount;
  final VoidCallback onTap;

  const AdminHeroCard({
    super.key,
    required this.data,
    required this.isDark,
    required this.isMobile,
    this.isCompactLayout = false,
    this.showBottomLogo = true,
    required this.activeModuleCount,
    required this.onTap,
  });

  @override
  State<AdminHeroCard> createState() => _AdminHeroCardState();
}

class _AdminHeroCardState extends State<AdminHeroCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final primaryColor = widget.data.primaryColor;
    final accentTint = isDark ? const Color(0xFF3B82F6) : primaryColor;
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final descColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final cardBgTop = isDark ? const Color(0xFF16223F) : Colors.white;
    final cardBgBottom = isDark
        ? const Color(0xFF111A33)
        : primaryColor.withValues(alpha: 0.04);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0.0, _isHovered ? -4.0 : 0.0, 0.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cardBgTop, cardBgBottom],
          ),
          borderRadius: BorderRadius.circular(widget.isMobile ? 20 : 24),
          border: Border.all(
            color: _isHovered
                ? accentTint.withValues(alpha: 0.7)
                : accentTint.withValues(alpha: isDark ? 0.35 : 0.22),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? accentTint.withValues(alpha: 0.22)
                  : (isDark
                      ? Colors.black.withValues(alpha: 0.35)
                      : const Color(0xFF0F172A).withValues(alpha: 0.07)),
              blurRadius: _isHovered ? 28 : 18,
              offset: Offset(0, _isHovered ? 12 : 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(widget.isMobile ? 20 : 24),
            onTap: widget.onTap,
            child: Padding(
              padding: EdgeInsets.all(widget.isMobile ? 18 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : primaryColor.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.1)
                                    : primaryColor.withValues(alpha: 0.15),
                              ),
                            ),
                            child: Text(
                              'WELCOME BACK!',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.6,
                                color: isDark ? const Color(0xFFCBD5E1) : primaryColor,
                              ),
                            ),
                          ),
                          Text(
                            widget.data.indexText,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: accentTint.withValues(alpha: 0.85),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: widget.isMobile ? 12 : 14),
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: widget.isMobile ? 24 : 30,
                            fontWeight: FontWeight.w900,
                            color: titleColor,
                            letterSpacing: -0.6,
                            height: 1.15,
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
                      const SizedBox(height: 6),
                      Text(
                        'Choose a module to continue and manage your hotel property.',
                        style: TextStyle(
                          fontSize: widget.isMobile ? 12.5 : 13.5,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                          color: descColor,
                        ),
                      ),
                      SizedBox(height: widget.isMobile ? 12 : 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: isDark
                                    ? [
                                        accentTint.withValues(alpha: 0.18),
                                        accentTint.withValues(alpha: 0.07),
                                      ]
                                    : [
                                        primaryColor.withValues(alpha: 0.11),
                                        primaryColor.withValues(alpha: 0.04),
                                      ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: accentTint.withValues(alpha: isDark ? 0.34 : 0.24),
                                width: 1.2,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: widget.isMobile ? 44 : 48,
                                      height: widget.isMobile ? 44 : 48,
                                      decoration: BoxDecoration(
                                        color: accentTint.withValues(alpha: isDark ? 0.26 : 0.15),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: accentTint.withValues(alpha: 0.28),
                                        ),
                                      ),
                                      child: Icon(
                                        widget.data.icon,
                                        color: isDark ? const Color(0xFF93C5FD) : primaryColor,
                                        size: widget.isMobile ? 22 : 24,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            widget.data.title,
                                            style: TextStyle(
                                              fontSize: widget.isMobile ? 16.5 : 18.5,
                                              fontWeight: FontWeight.w800,
                                              color: titleColor,
                                              letterSpacing: -0.2,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            widget.data.description,
                                            style: TextStyle(
                                              fontSize: widget.isMobile ? 12 : 12.5,
                                              height: 1.38,
                                              color: isDark
                                                  ? const Color(0xFFCBD5E1)
                                                  : const Color(0xFF334155),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (widget.data.tags.isNotEmpty) ...[
                                  const SizedBox(height: 14),
                                  Wrap(
                                    spacing: 7,
                                    runSpacing: 7,
                                    children: widget.data.tags
                                        .map(
                                          (tag) => BentoCardTagPill(
                                            label: tag,
                                            accentColor: accentTint,
                                            isDark: isDark,
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (!widget.isCompactLayout) ...[
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? accentTint.withValues(alpha: 0.1)
                                    : primaryColor.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: accentTint.withValues(alpha: isDark ? 0.25 : 0.16),
                                ),
                              ),
                              child: Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  BentoOverviewChip(
                                    icon: Icons.apartment_rounded,
                                    label: 'Property Mode: Hotel',
                                    color: isDark ? const Color(0xFF93C5FD) : primaryColor,
                                    isDark: isDark,
                                  ),
                                  BentoOverviewChip(
                                    icon: Icons.grid_view_rounded,
                                    label: 'Active Modules: ${widget.activeModuleCount}',
                                    color: const Color(0xFF10B981),
                                    isDark: isDark,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Builder(
                    builder: (context) {
                      final logoWidget = Container(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(100),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF10B981).withValues(alpha: isDark ? 0.16 : 0.10),
                              blurRadius: 48,
                              spreadRadius: 4,
                            ),
                            BoxShadow(
                              color: accentTint.withValues(alpha: isDark ? 0.12 : 0.06),
                              blurRadius: 36,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Image.asset(
                          isDark ? 'assets/LOGO_DM.png' : 'assets/LOGO.png',
                          height: widget.isMobile ? 120 : 150,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.hotel_rounded,
                                color: Color(0xFF10B981),
                                size: 40,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'sirfbill',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  color: titleColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );

                      final openButton = BentoOpenPillButton(
                        color: primaryColor,
                        isHovered: _isHovered,
                        isCompact: widget.isMobile,
                      );

                      if (!widget.showBottomLogo) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Align(
                            alignment: Alignment.bottomRight,
                            child: openButton,
                          ),
                        );
                      }

                      if (widget.isMobile) {
                        return Column(
                          children: [
                            const SizedBox(height: 8),
                            Center(child: logoWidget),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: openButton,
                            ),
                          ],
                        );
                      }

                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Center(child: logoWidget),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: openButton,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
