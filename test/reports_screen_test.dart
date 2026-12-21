import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sirfbill_hotel/screens/admin/screens/hotel_remaining_modules.dart';

void main() {
  for (final size in [const Size(1280, 900), const Size(390, 844), const Size(360, 640)]) {
    testWidgets('HotelReportsScreen renders cleanly at ${size.width}x${size.height}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HotelReportsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reports & Analytics'), findsOneWidget);
      expect(find.text('Export All Reports'), findsOneWidget);
      expect(find.text('Occupancy'), findsOneWidget);
      expect(find.byType(DataTable), findsOneWidget);
    });
  }
}
