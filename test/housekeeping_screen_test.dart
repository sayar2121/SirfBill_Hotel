import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sirfbill_hotel/screens/housekeeping/screens/hotel_housekeeping_screen.dart';

void main() {
  for (final size in [const Size(1280, 900), const Size(390, 844)]) {
    testWidgets('HotelHousekeepingScreen renders cleanly at ${size.width}x${size.height}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HotelHousekeepingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Housekeeping Management'), findsOneWidget);
      expect(find.byType(DataTable), findsOneWidget);

      // Verify DataTable spans at least the full container width on desktop
      if (size.width >= 1200) {
        final tableWidth = tester.getSize(find.byType(DataTable)).width;
        expect(tableWidth, greaterThanOrEqualTo(size.width - 80));
      }
    });
  }
}
