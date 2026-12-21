import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sirfbill_hotel/screens/front_desk/widgets/dashboard/kpi_data.dart';
import 'package:sirfbill_hotel/screens/front_desk/widgets/dashboard/kpi_grid.dart';

void main() {
  final sampleKpis = List.generate(
    8,
    (i) => KPIData(
      title: 'Metric Title $i Long Name',
      value: 124500 + i * 100,
      subtitle: 'vs yesterday',
      trend: '+12.5%',
      isPositive: i.isEven,
      icon: Icons.hotel_rounded,
      color: Colors.blue,
      isCurrency: i.isEven,
      sparkline: const [10, 20, 15, 30, 25, 40],
    ),
  );

  for (final width in [1040.0, 768.0, 390.0]) {
    testWidgets('KPIGrid renders 8 cards cleanly with zero overflow at width $width', (tester) async {
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 300),
      )..value = 1.0;
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SizedBox(
                width: width,
                child: KPIGrid(
                  kpis: sampleKpis,
                  cardBg: Colors.white,
                  borderColor: const Color(0xFFE2E8F0),
                  isDark: false,
                  textPrimary: const Color(0xFF0F172A),
                  textSecondary: const Color(0xFF64748B),
                  counterController: controller,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.textContaining('Metric Title 0'), findsOneWidget);
      expect(find.textContaining('Metric Title 7'), findsOneWidget);
    });
  }
}
