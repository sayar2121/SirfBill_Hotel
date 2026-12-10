import 'package:flutter/material.dart';
import 'kpi_data.dart';
import 'animated_kpi_card.dart';

class KPIGrid extends StatelessWidget {
  final List<KPIData> kpis;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;
  final AnimationController counterController;

  const KPIGrid({
    super.key,
    required this.kpis,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.counterController,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 1000 ? 8 : (constraints.maxWidth > 600 ? 4 : 2);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 1.35,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: kpis.length,
          itemBuilder: (context, index) {
            return AnimatedKPICard(
              kpi: kpis[index],
              cardBg: cardBg,
              borderColor: borderColor,
              isDark: isDark,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              animationDelay: index * 80,
              counterController: counterController,
            );
          },
        );
      },
    );
  }
}