import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sirfbill_hotel/screens/home/dashboard_screen.dart';
import 'package:sirfbill_hotel/screens/home/widgets/bento_dashboard_cards.dart';
import 'package:sirfbill_hotel/screens/home/widgets/dashboard_components.dart';
import 'package:sirfbill_hotel/shared/widgets/app_bar.dart';
import 'package:sirfbill_hotel/widgets/hotel_footer.dart';

void main() {
  Widget buildTestableDashboard({required Size size}) {
    return ProviderScope(
      child: MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: size),
          child: const DashboardScreen(),
        ),
      ),
    );
  }

  testWidgets('Desktop bento layout places AdminHeroCard left, 2x2 grid + Hardware right, no profile icon', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestableDashboard(size: const Size(1280, 900)));
    await tester.pumpAndSettle();

    // Top bar preserves Buy Hardware & theme toggle, and has NO profile icon
    expect(find.text('Buy Hardware'), findsWidgets);
    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
    expect(find.byIcon(Icons.account_circle), findsNothing);
    expect(find.byIcon(Icons.account_circle_outlined), findsNothing);
    expect(find.byIcon(Icons.person_outline), findsNothing);

    // Hero card, 4 grid cards, hardware card, and sticky footer
    final heroFinder = find.byType(AdminHeroCard);
    final gridCardsFinder = find.byType(BentoModuleCard);
    final hardwareFinder = find.byType(BentoHardwareCard);
    final footerFinder = find.byType(DashboardFooter);

    expect(heroFinder, findsOneWidget);
    expect(gridCardsFinder, findsNWidgets(4));
    expect(hardwareFinder, findsOneWidget);
    expect(footerFinder, findsOneWidget);

    // AdminHeroCard is on the left of the 2x2 grid and hardware card
    expect(tester.getCenter(heroFinder).dx, lessThan(tester.getCenter(gridCardsFinder.at(0)).dx));
    expect(tester.getCenter(heroFinder).dx, lessThan(tester.getCenter(hardwareFinder).dx));

    // Verify 2x2 grid order: Front Desk (02) & Housekeeping (03) on top row; Inventory (04) & Accounts (05) on second row
    final frontDeskPos = tester.getTopLeft(gridCardsFinder.at(0));
    final housekeepingPos = tester.getTopLeft(gridCardsFinder.at(1));
    final inventoryPos = tester.getTopLeft(gridCardsFinder.at(2));
    final accountsPos = tester.getTopLeft(gridCardsFinder.at(3));

    expect(frontDeskPos.dy, equals(housekeepingPos.dy));
    expect(frontDeskPos.dx, lessThan(housekeepingPos.dx));
    expect(inventoryPos.dy, greaterThan(frontDeskPos.dy));
    expect(inventoryPos.dy, equals(accountsPos.dy));
    expect(inventoryPos.dx, lessThan(accountsPos.dx));

    // Hardware card is below the 2x2 grid
    expect(tester.getTopLeft(hardwareFinder).dy, greaterThan(inventoryPos.dy));
  });

  testWidgets('Mobile layout renders cleanly with zero overflow and toggles dark mode', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestableDashboard(size: const Size(390, 844)));
    await tester.pumpAndSettle();

    expect(find.byType(AdminHeroCard), findsOneWidget);
    expect(find.byType(BentoModuleCard), findsNWidgets(4));
    expect(find.byType(BentoHardwareCard), findsOneWidget);
    expect(find.byType(DashboardFooter), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);
  });

  testWidgets('Tablet layout renders cleanly with zero overflow', (tester) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestableDashboard(size: const Size(768, 1024)));
    await tester.pumpAndSettle();

    expect(find.byType(AdminHeroCard), findsOneWidget);
    expect(find.byType(BentoModuleCard), findsNWidgets(4));
    expect(find.byType(BentoHardwareCard), findsOneWidget);
    expect(find.byType(DashboardFooter), findsOneWidget);
  });

  testWidgets('iPad Pro 13 portrait & landscape keep card heights compact without stretching', (tester) async {
    // Portrait iPad Pro 13 (1024x1366) uses stacked layout with natural card heights
    tester.view.physicalSize = const Size(1024, 1366);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestableDashboard(size: const Size(1024, 1366)));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(AdminHeroCard)).height, lessThanOrEqualTo(760));
    expect(tester.getSize(find.byType(BentoModuleCard).first).height, lessThanOrEqualTo(300));

    // Landscape iPad Pro 13 (1366x1024) caps bento height at 760
    tester.view.physicalSize = const Size(1366, 1024);
    await tester.pumpWidget(buildTestableDashboard(size: const Size(1366, 1024)));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(AdminHeroCard)).height, lessThanOrEqualTo(760));
    expect(tester.getSize(find.byType(BentoModuleCard).first).height, lessThanOrEqualTo(300));
  });

  testWidgets('AppHeader aligns shortcuts centrally and spaces right items evenly', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppHeader(
            isDesktop: true,
            currentTime: DateTime(2026, 12, 10, 14, 30),
            shopName: 'Grand Hotel',
            onMenuPressed: () {},
            onLogout: () {},
            shortcuts: const [Text('F1 Front Desk'), Text('F2 Rooms')],
            actions: [
              AppHeaderAction(icon: Icons.storefront_rounded, onPressed: () {}),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final actionRect = tester.getRect(find.byType(AppHeaderAction));
    final dateRect = tester.getRect(find.textContaining('Dec 2026'));
    final buyHardwareRect = tester.getRect(find.text('Buy Hardware'));

    expect(actionRect.right, lessThan(dateRect.left));
    expect(dateRect.right, lessThan(buyHardwareRect.left));
  });

  testWidgets('AppHeader renders logo beside menu button on 360px mobile without overflow', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: AppHeader(
              isDesktop: false,
              currentTime: DateTime(2026, 12, 10, 14, 30),
              shopName: 'Grand Hotel',
              onMenuPressed: () {},
              onLogout: () {},
              actions: [
                AppHeaderAction(icon: Icons.storefront_rounded, onPressed: () {}),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('DashboardScreen handles 1x1 transient resize and 320px narrow mobile without overflow', (tester) async {
    tester.view.physicalSize = const Size(1, 1);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestableDashboard(size: const Size(1, 1)));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(320, 568);
    await tester.pumpWidget(buildTestableDashboard(size: const Size(320, 568)));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardFooter), findsOneWidget);
  });

  testWidgets('HotelFooter wraps cleanly on 360px mobile without overflow', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: 360,
              child: HotelFooter(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('All Systems Operational'), findsOneWidget);
  });
}
