import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../widgets/restaurant_module_card.dart';
import 'hardware_promo_banner.dart';
import 'hardware_store_dialog.dart';

/// Shared feature tag pill used inside Bento cards.
class _CardTagPill extends StatelessWidget {
  final String label;
  final Color accentColor;
  final bool isDark;

  const _CardTagPill({
    required this.label,
    required this.accentColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark
            ? accentColor.withValues(alpha: 0.16)
            : accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? accentColor.withValues(alpha: 0.3)
              : accentColor.withValues(alpha: 0.18),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
        ),
      ),
    );
  }
}

/// Shared "Open ->" pill button used inside module cards.
class _OpenPillButton extends StatelessWidget {
  final Color color;
  final bool isHovered;
  final bool isCompact;

  const _OpenPillButton({
    required this.color,
    required this.isHovered,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 12 : 16,
        vertical: isCompact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: isHovered ? 0.45 : 0.25),
            blurRadius: isHovered ? 14 : 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Open',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: isCompact ? 11.5 : 12.5,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.arrow_forward_rounded,
            color: Colors.white,
            size: isCompact ? 13 : 14,
          ),
        ],
      ),
    );
  }
}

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
                  // Top section: Welcome pill + 01 index + Module Selector Heading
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

                      // Select a Module Heading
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

                      // Hotel Admin / Owner Glassmorphic Color-Coded Inner Card (enlarged)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(widget.isMobile ? 15 : 15),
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
                                          (tag) => _CardTagPill(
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
                        // Full-width Glassmorphic Quick Overview Bar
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
                                  _OverviewChip(
                                    icon: Icons.apartment_rounded,
                                    label: 'Property Mode: Hotel',
                                    color: isDark ? const Color(0xFF93C5FD) : primaryColor,
                                    isDark: isDark,
                                  ),
                                  _OverviewChip(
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

                  // Bottom section: Centered SirfBill Logo with balanced glow + Open -> Pill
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

                      final openButton = _OpenPillButton(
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

                      // Center the logo in the remaining space of the hero card, with Open -> at bottom-right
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

class _OverviewChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;

  const _OverviewChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.12 : 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }
}

/// 2. Right-Side 2x2 Square Grid Card (Front Desk, Housekeeping, Inventory, Accounts).
class BentoModuleCard extends StatefulWidget {
  final ModuleCardData data;
  final bool isDark;
  final bool isMobile;
  final VoidCallback onTap;

  const BentoModuleCard({
    super.key,
    required this.data,
    required this.isDark,
    this.isMobile = false,
    required this.onTap,
  });

  @override
  State<BentoModuleCard> createState() => _BentoModuleCardState();
}

class _BentoModuleCardState extends State<BentoModuleCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final primaryColor = widget.data.primaryColor;
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final descColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final cardBgTop = isDark ? const Color(0xFF18243E) : Colors.white;
    final cardBgBottom = isDark
        ? Color.lerp(const Color(0xFF131D35), primaryColor, 0.14)!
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
          borderRadius: BorderRadius.circular(widget.isMobile ? 16 : 20),
          border: Border.all(
            color: _isHovered
                ? primaryColor.withValues(alpha: 0.75)
                : primaryColor.withValues(alpha: isDark ? 0.35 : 0.22),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? primaryColor.withValues(alpha: 0.22)
                  : (isDark
                      ? Colors.black.withValues(alpha: 0.25)
                      : const Color(0xFF0F172A).withValues(alpha: 0.05)),
              blurRadius: _isHovered ? 22 : 14,
              offset: Offset(0, _isHovered ? 10 : 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(widget.isMobile ? 16 : 20),
            onTap: widget.onTap,
            child: Padding(
              padding: EdgeInsets.all(widget.isMobile ? 14 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Top row: Icon Badge + Watermark Index
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: widget.isMobile ? 36 : 36,
                            height: widget.isMobile ? 36 : 36,
                            decoration: BoxDecoration(
                              color: primaryColor.withValues(alpha: isDark ? 0.22 : 0.12),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              widget.data.icon,
                              color: primaryColor,
                              size: widget.isMobile ? 19 : 19,
                            ),
                          ),
                          Text(
                            widget.data.indexText,
                            style: TextStyle(
                              fontSize: widget.isMobile ? 12.5 : 13,
                              fontWeight: FontWeight.w800,
                              color: primaryColor.withValues(alpha: 0.8),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: widget.isMobile ? 10 : 6),

                      // Title
                      Text(
                        widget.data.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: widget.isMobile ? 14.5 : 15,
                          fontWeight: FontWeight.w800,
                          color: titleColor,
                          height: 1.2,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 3),

                      // Description
                      Text(
                        widget.data.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: widget.isMobile ? 11.5 : 11.5,
                          height: 1.3,
                          fontWeight: FontWeight.w500,
                          color: descColor,
                        ),
                      ),
                      if (widget.data.tags.isNotEmpty) ...[
                        SizedBox(height: widget.isMobile ? 10 : 7),
                        Wrap(
                          spacing: 5,
                          runSpacing: 4,
                          children: widget.data.tags
                              .map(
                                (tag) => _CardTagPill(
                                  label: tag,
                                  accentColor: primaryColor,
                                  isDark: isDark,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: widget.isMobile ? 12 : 5),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: _OpenPillButton(
                      color: primaryColor,
                      isHovered: _isHovered,
                      isCompact: true,
                    ),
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

/// 3. Bottom Horizontal Card: Need Restaurant POS Hardware?
class BentoHardwareCard extends StatefulWidget {
  final bool isDark;
  final bool isMobile;

  const BentoHardwareCard({
    super.key,
    required this.isDark,
    this.isMobile = false,
  });

  @override
  State<BentoHardwareCard> createState() => _BentoHardwareCardState();
}

class _BentoHardwareCardState extends State<BentoHardwareCard> {
  bool _isHovered = false;
  static const _emerald = Color(0xFF10B981);

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final descColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final cardBgTop = isDark ? const Color(0xFF122335) : Colors.white;
    final cardBgBottom = isDark
        ? Color.lerp(const Color(0xFF0F1B2D), _emerald, 0.12)!
        : _emerald.withValues(alpha: 0.05);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0.0, _isHovered ? -3.0 : 0.0, 0.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cardBgTop, cardBgBottom],
          ),
          borderRadius: BorderRadius.circular(widget.isMobile ? 16 : 20),
          border: Border.all(
            color: _isHovered
                ? _emerald.withValues(alpha: 0.75)
                : _emerald.withValues(alpha: isDark ? 0.35 : 0.24),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? _emerald.withValues(alpha: 0.2)
                  : (isDark
                      ? Colors.black.withValues(alpha: 0.25)
                      : const Color(0xFF0F172A).withValues(alpha: 0.05)),
              blurRadius: _isHovered ? 22 : 14,
              offset: Offset(0, _isHovered ? 10 : 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(widget.isMobile ? 16 : 20),
            onTap: () => HardwareStoreDialog.show(context),
            child: Padding(
              padding: EdgeInsets.all(widget.isMobile ? 16 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: widget.isMobile ? 38 : 40,
                        height: widget.isMobile ? 38 : 40,
                        decoration: BoxDecoration(
                          color: _emerald.withValues(alpha: isDark ? 0.22 : 0.12),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.print_rounded,
                          color: _emerald,
                          size: widget.isMobile ? 20 : 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Text(
                              'Need Restaurant POS Hardware?',
                              style: TextStyle(
                                fontSize: widget.isMobile ? 15 : 16,
                                fontWeight: FontWeight.w800,
                                color: titleColor,
                                letterSpacing: -0.2,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: _emerald.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'PRE-CONFIGURED FOR SIRFBILL',
                                style: TextStyle(
                                  color: _emerald,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Buy 80mm Thermal KOT Printers, Dual-Screen Touch POS Terminals, Cash Drawers & Waiter Handhelds with 1 Year Warranty & Free Setup.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: widget.isMobile ? 12 : 12.5,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                      color: descColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _CardTagPill(
                              label: '80mm KOT Printers',
                              accentColor: _emerald,
                              isDark: isDark,
                            ),
                            _CardTagPill(
                              label: 'Touch POS',
                              accentColor: _emerald,
                              isDark: isDark,
                            ),
                            _CardTagPill(
                              label: 'Cash Drawers',
                              accentColor: _emerald,
                              isDark: isDark,
                            ),
                            _CardTagPill(
                              label: '1 Yr Warranty',
                              accentColor: _emerald,
                              isDark: isDark,
                            ),
                          ],
                        ),
                      ),
                      if (!widget.isMobile) ...[
                        const SizedBox(width: 12),
                        _buildActions(context),
                      ],
                    ],
                  ),
                  if (widget.isMobile) ...[
                    const SizedBox(height: 14),
                    _buildActions(context),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.end,
      children: [
        OutlinedButton.icon(
          onPressed: HardwarePromoBanner.openWhatsApp,
          icon: const Icon(Icons.chat_rounded, size: 14),
          label: const Text('WhatsApp Inquiry'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _emerald,
            side: BorderSide(color: _emerald.withValues(alpha: 0.5)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
        ),
        ElevatedButton.icon(
          onPressed: () => HardwareStoreDialog.show(context),
          icon: const Icon(Icons.shopping_bag_outlined, size: 15),
          label: const Text('Buy Hardware'),
          style: ElevatedButton.styleFrom(
            backgroundColor: _emerald,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
        ),
      ],
    );
  }
}
