import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sirfbill_hotel/screens/admin/widgets/hotel_dashboard_overview.dart';

void main() {
  testWidgets('HotelDashboardOverview transforms cards and text for dark mode', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(
            body: HotelDashboardOverview(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Room Status Overview'), findsOneWidget);
    expect(find.text('Daily Revenue (Last 7 Days)'), findsOneWidget);

    final containers = tester.widgetList<Container>(find.byType(Container));
    final darkCards = containers.where((c) {
      final dec = c.decoration;
      return dec is BoxDecoration && dec.color == const Color(0xFF1E293B);
    });
    expect(darkCards.length, greaterThanOrEqualTo(18));

    final whiteCards = containers.where((c) {
      final dec = c.decoration;
      return dec is BoxDecoration && dec.color == Colors.white;
    });
    expect(whiteCards, isEmpty);
  });
}
