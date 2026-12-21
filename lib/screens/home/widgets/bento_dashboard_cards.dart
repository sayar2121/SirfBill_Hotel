import 'package:material_ui/material_ui.dart';
import '../../../widgets/restaurant_module_card.dart';
import 'bento_card_primitives.dart';
import 'hardware_promo_banner.dart';
import 'hardware_store_dialog.dart';

export 'admin_hero_card.dart';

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
                                (tag) => BentoCardTagPill(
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
                    child: BentoOpenPillButton(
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
                            BentoCardTagPill(
                              label: '80mm KOT Printers',
                              accentColor: _emerald,
                              isDark: isDark,
                            ),
                            BentoCardTagPill(
                              label: 'Touch POS',
                              accentColor: _emerald,
                              isDark: isDark,
                            ),
                            BentoCardTagPill(
                              label: 'Cash Drawers',
                              accentColor: _emerald,
                              isDark: isDark,
                            ),
                            BentoCardTagPill(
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
