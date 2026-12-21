import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sirfbill_hotel/screens/accounts/screens/hotel_accounts_screen.dart';

void main() {
  for (final size in [const Size(1280, 900), const Size(390, 844)]) {
    testWidgets('HotelAccountsScreen aligns Export Statement right and stretches Cashbook at ${size.width}x${size.height}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HotelAccountsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Accounts & Finance'), findsOneWidget);
      expect(find.text('Export Statement'), findsOneWidget);
      expect(find.text('Cashbook'), findsOneWidget);

      if (size.width >= 1200) {
        final exportRect = tester.getRect(find.text('Export Statement'));
        expect(exportRect.right, greaterThan(size.width - 100));

        final tableWidth = tester.getSize(find.byType(DataTable)).width;
        expect(tableWidth, greaterThanOrEqualTo(size.width - 80));
      }
    });
  }
}
