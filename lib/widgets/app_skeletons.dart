import 'package:material_ui/material_ui.dart';

/// Animated shimmer box for layout-matched skeleton loading states.
class AppSkeletonBox extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;

  const AppSkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 8,
  });

  @override
  State<AppSkeletonBox> createState() => _AppSkeletonBoxState();
}

class _AppSkeletonBoxState extends State<AppSkeletonBox> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final highlight = isDark ? const Color(0xFF475569) : const Color(0xFFF1F5F9);

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Color.lerp(base, highlight, _ctrl.value),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// 4/2/1 responsive KPI card strip skeleton.
class AppKpiStripSkeleton extends StatelessWidget {
  final int count;
  const AppKpiStripSkeleton({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    return LayoutBuilder(
      builder: (_, c) {
        final cols = c.maxWidth >= 900 ? 4 : (c.maxWidth >= 460 ? 2 : 1);
        final w = (c.maxWidth - 12 * (cols - 1)) / cols;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: List.generate(
            count,
            (_) => Container(
              width: w,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
              child: const Row(
                children: [
                  AppSkeletonBox(width: 38, height: 38, radius: 19),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppSkeletonBox(width: 90, height: 11),
                        SizedBox(height: 8),
                        AppSkeletonBox(width: 64, height: 18),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Responsive 3/2/1 card grid skeleton matching Hall, Room, Building, Category & Staff cards.
class AppCardGridSkeleton extends StatelessWidget {
  final int count;
  final double cardHeight;
  final bool hasImage;

  const AppCardGridSkeleton({
    super.key,
    this.count = 6,
    this.cardHeight = 260,
    this.hasImage = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    return LayoutBuilder(
      builder: (_, c) {
        final cols = c.maxWidth >= 960 ? 3 : (c.maxWidth >= 600 ? 2 : 1);
        final w = (c.maxWidth - 14 * (cols - 1)) / cols;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: List.generate(
            count,
            (_) => Container(
              width: w,
              height: cardHeight,
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasImage) const AppSkeletonBox(width: double.infinity, height: 120, radius: 13),
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppSkeletonBox(width: 150, height: 16),
                          SizedBox(height: 8),
                          AppSkeletonBox(width: 200, height: 12),
                          SizedBox(height: 8),
                          AppSkeletonBox(width: 120, height: 12),
                          Spacer(),
                          Row(
                            children: [
                              AppSkeletonBox(width: 72, height: 24, radius: 12),
                              SizedBox(width: 8),
                              AppSkeletonBox(width: 72, height: 24, radius: 12),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Full-width DataTable skeleton matching Inventory, Purchase, Housekeeping, Reservations & CRM tables.
class AppTableSkeleton extends StatelessWidget {
  final int rows;
  final int columns;

  const AppTableSkeleton({super.key, this.rows = 6, this.columns = 5});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSkeletonBox(width: 180, height: 18),
          const SizedBox(height: 14),
          ...List.generate(
            rows + 1,
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: List.generate(
                  columns,
                  (c) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: c == columns - 1 ? 0 : 12),
                      child: AppSkeletonBox(height: r == 0 ? 12 : 16, radius: 6),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal scrolling card picker skeleton (for Room & Hall booking pickers).
class AppHorizontalCardsSkeleton extends StatelessWidget {
  final double height;
  final double cardWidth;
  final int count;

  const AppHorizontalCardsSkeleton({
    super.key,
    this.height = 190,
    this.cardWidth = 235,
    this.count = 4,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: count,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, __) => Container(
          width: cardWidth,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSkeletonBox(width: 70, height: 20, radius: 10),
              SizedBox(height: 10),
              AppSkeletonBox(width: 150, height: 15),
              SizedBox(height: 6),
              AppSkeletonBox(width: 180, height: 11),
              Spacer(),
              AppSkeletonBox(width: 90, height: 14),
            ],
          ),
        ),
      ),
    );
  }
}

/// 2x2 fixed-height dashboard section skeleton matching Inventory & Front Desk dashboards.
class AppDashboardSectionsSkeleton extends StatelessWidget {
  const AppDashboardSectionsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    Widget section() => Container(
          height: 280,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSkeletonBox(width: 170, height: 16),
              SizedBox(height: 14),
              AppSkeletonBox(width: double.infinity, height: 48, radius: 10),
              SizedBox(height: 10),
              AppSkeletonBox(width: double.infinity, height: 48, radius: 10),
              SizedBox(height: 10),
              AppSkeletonBox(width: double.infinity, height: 48, radius: 10),
            ],
          ),
        );

    return LayoutBuilder(
      builder: (_, c) {
        if (c.maxWidth < 820) {
          return Column(children: [section(), const SizedBox(height: 14), section()]);
        }
        return Column(
          children: [
            Row(children: [Expanded(child: section()), const SizedBox(width: 14), Expanded(child: section())]),
            const SizedBox(height: 14),
            Row(children: [Expanded(child: section()), const SizedBox(width: 14), Expanded(child: section())]),
          ],
        );
      },
    );
  }
}

/// Side detail drawer / dialog skeleton.
class AppDetailPanelSkeleton extends StatelessWidget {
  const AppDetailPanelSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSkeletonBox(width: 220, height: 22),
          SizedBox(height: 14),
          AppSkeletonBox(width: double.infinity, height: 120, radius: 12),
          SizedBox(height: 16),
          AppSkeletonBox(width: 160, height: 14),
          SizedBox(height: 10),
          AppSkeletonBox(width: double.infinity, height: 14),
          SizedBox(height: 10),
          AppSkeletonBox(width: double.infinity, height: 14),
          SizedBox(height: 10),
          AppSkeletonBox(width: 240, height: 14),
        ],
      ),
    );
  }
}
