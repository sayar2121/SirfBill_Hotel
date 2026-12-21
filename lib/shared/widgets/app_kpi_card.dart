import 'package:material_ui/material_ui.dart';

class KPIData {
  final String title;
  final num value;
  final String trend;
  final bool isPositive;
  final IconData icon;
  final Color color;
  final String subtitle;
  final List<double> sparkline;
  final bool isPercent;
  final bool isCurrency;

  const KPIData({
    required this.title,
    required this.value,
    required this.trend,
    required this.isPositive,
    required this.icon,
    required this.color,
    required this.subtitle,
    required this.sparkline,
    this.isPercent = false,
    this.isCurrency = false,
  });
}

class AppKPICard extends StatefulWidget {
  final KPIData kpi;
  final Color? cardBg;
  final Color? borderColor;
  final bool isDark;
  final Color? textPrimary;
  final Color? textSecondary;
  final int animationDelay;
  final AnimationController? counterController;
  final VoidCallback? onTap;

  const AppKPICard({
    super.key,
    required this.kpi,
    this.cardBg,
    this.borderColor,
    required this.isDark,
    this.textPrimary,
    this.textSecondary,
    this.animationDelay = 0,
    this.counterController,
    this.onTap,
  });

  @override
  State<AppKPICard> createState() => _AppKPICardState();
}

class _AppKPICardState extends State<AppKPICard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 500), vsync: this);
    _slideAnimation = Tween<double>(begin: 30, end: 0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    Future.delayed(Duration(milliseconds: widget.animationDelay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final cardBg = widget.cardBg ?? (isDark ? const Color(0xFF1E293B) : Colors.white);
    final textPrimary = widget.textPrimary ?? (isDark ? Colors.white : const Color(0xFF0F172A));
    final textSecondary = widget.textSecondary ?? (isDark ? Colors.white70 : const Color(0xFF64748B));

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Transform.scale(scale: _scaleAnimation.value, child: Opacity(opacity: _controller.value, child: child)),
        );
      },
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: widget.kpi.color.withValues(alpha: isDark ? 0.3 : 0.18)),
            gradient: isDark
                ? null
                : LinearGradient(colors: [Colors.white, widget.kpi.color.withValues(alpha: 0.07)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            boxShadow: isDark
                ? null
                : [BoxShadow(color: widget.kpi.color.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 3))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  CircleAvatar(radius: 15, backgroundColor: widget.kpi.color.withValues(alpha: 0.12), child: Icon(widget.kpi.icon, color: widget.kpi.color, size: 15)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: widget.kpi.isPositive ? const Color(0xFF16A34A).withValues(alpha: 0.15) : const Color(0xFFDC2626).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(widget.kpi.isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded, size: 8, color: widget.kpi.isPositive ? const Color(0xFF16A34A) : const Color(0xFFDC2626)),
                        const SizedBox(width: 1),
                        Text(widget.kpi.trend, style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: widget.kpi.isPositive ? const Color(0xFF16A34A) : const Color(0xFFDC2626))),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(widget.kpi.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, color: textSecondary)),
              const SizedBox(height: 2),
              AnimatedBuilder(
                animation: widget.counterController ?? const AlwaysStoppedAnimation(1.0),
                builder: (context, child) {
                  final animatedValue = widget.kpi.value * (widget.counterController?.value ?? 1.0);
                  String displayValue;
                  if (widget.kpi.isCurrency) {
                    displayValue = '₹${animatedValue.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
                  } else if (widget.kpi.isPercent) {
                    displayValue = '${animatedValue.toStringAsFixed(0)}%';
                  } else {
                    displayValue = animatedValue.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
                  }
                  return Text(displayValue, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textPrimary));
                },
              ),
              const SizedBox(height: 2),
              Text(widget.kpi.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 9, color: textSecondary)),
              const SizedBox(height: 6),
              SizedBox(height: 22, child: CustomPaint(painter: _SparklinePainter(data: widget.kpi.sparkline, color: widget.kpi.color, isDark: isDark), size: const Size(double.infinity, 22))),
            ],
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;
  final bool isDark;

  _SparklinePainter({required this.data, required this.color, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    final paint = Paint()..color = color..strokeWidth = 2..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final path = Path();
    final width = size.width;
    final height = size.height;
    final stepX = width / (data.length - 1);
    final minVal = data.reduce((a, b) => a < b ? a : b);
    final maxVal = data.reduce((a, b) => a > b ? a : b);
    final range = maxVal - minVal == 0 ? 1 : maxVal - minVal;
    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = height - ((data[i] - minVal) / range) * height * 0.8 - height * 0.1;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    final areaPath = Path.from(path)..lineTo(width, height)..lineTo(0, height)..close();
    final gradient = LinearGradient(colors: [color.withValues(alpha: 0.3), color.withValues(alpha: 0.05)], begin: Alignment.topCenter, end: Alignment.bottomCenter);
    canvas.drawPath(areaPath, Paint()..shader = gradient.createShader(Rect.fromLTWH(0, 0, width, height)));
    canvas.drawPath(path, paint);
    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = height - ((data[i] - minVal) / range) * height * 0.8 - height * 0.1;
      canvas.drawCircle(Offset(x, y), 3, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(x, y), 2, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AppKPIGrid extends StatelessWidget {
  final List<KPIData> kpis;
  final Color? cardBg;
  final Color? borderColor;
  final bool isDark;
  final Color? textPrimary;
  final Color? textSecondary;
  final AnimationController? counterController;
  final int crossAxisCount;
  final double childAspectRatio;
  final double spacing;

  const AppKPIGrid({
    super.key,
    required this.kpis,
    this.cardBg,
    this.borderColor,
    required this.isDark,
    this.textPrimary,
    this.textSecondary,
    this.counterController,
    this.crossAxisCount = 4,
    this.childAspectRatio = 1.35,
    this.spacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final count = constraints.maxWidth > 1000 ? 8 : (constraints.maxWidth > 600 ? 4 : 2);
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: count, childAspectRatio: childAspectRatio, crossAxisSpacing: spacing, mainAxisSpacing: spacing),
        itemCount: kpis.length,
        itemBuilder: (context, index) => AppKPICard(kpi: kpis[index], cardBg: cardBg, borderColor: borderColor, isDark: isDark, textPrimary: textPrimary, textSecondary: textSecondary, animationDelay: index * 80, counterController: counterController),
      );
    });
  }
}