import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sirfbill_hotel/models/hotel_role.dart';
import 'package:sirfbill_hotel/screens/admin/models/room_category_model.dart';
import 'package:sirfbill_hotel/screens/admin/screens/hotel_room_categories_screen.dart';
import 'package:sirfbill_hotel/screens/admin/widgets/hotel_module_config.dart';
import 'package:sirfbill_hotel/screens/admin/widgets/room_category_card.dart';
import 'package:sirfbill_hotel/screens/admin/widgets/room_category_form_dialog.dart';

void main() {
  test('RoomCategoryItem parses API JSON and resolves photo URLs', () {
    final item = RoomCategoryItem.fromJson({
      'id': 'c1',
      'tenant_id': 't1',
      'property_id': 'p1',
      'building_id': null,
      'name': 'Deluxe King',
      'base_price': '3500.00',
      'max_adults': 2,
      'max_children': 1,
      'standard_occupancy': 2,
      'extra_bed_charge': '800.00',
      'amenities': ['WiFi', 'AC', 'Mini Bar'],
      'photos': ['/uploads/room_categories/p1/c1/photo_a1b2.jpg'],
    });

    expect(item.buildingId, isNull);
    expect(item.basePrice, 3500.0);
    expect(item.extraBedCharge, 800.0);
    expect(item.amenities.length, 3);
    dotenv.loadFromString(envString: 'API_BASE_URL=http://192.168.0.233:8033');
    expect(
      RoomCategoryItem.fullPhotoUrl(item.photos.first),
      'http://192.168.0.233:8033/uploads/room_categories/p1/c1/photo_a1b2.jpg',
    );
  });

  test('Room Categories module is wired into Admin and Front Desk configs', () {
    expect(hotelIndexForTab('room-categories'), 21);
    expect(hotelTabForIndex(21), 'room-categories');
    expect(hotelAllowedModuleIndicesForRole(HotelRole.admin), contains(21));
    expect(hotelAllowedModuleIndicesForRole(HotelRole.reception), contains(21));
  });

  testWidgets('RoomCategoryFormDialog renders scope and inputs cleanly', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RoomCategoryFormDialog(
            tenantId: 't1',
            propertyId: '',
            propertyName: 'Grand Horizon Hotel',
            buildings: const [],
            onCreated: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add Room Category'), findsOneWidget);
    expect(find.text('Property: Grand Horizon Hotel'), findsOneWidget);
    expect(find.text('Property-level (all buildings)'), findsOneWidget);
    expect(find.text('Create Category'), findsOneWidget);
  });

  testWidgets('RoomCategoryCard displays price, scope, and occupancy badges', (tester) async {
    const item = RoomCategoryItem(
      id: 'c1',
      propertyId: 'p1',
      name: 'Deluxe King',
      basePrice: 3500,
      maxAdults: 2,
      maxChildren: 1,
      standardOccupancy: 2,
      extraBedCharge: 800,
      amenities: ['WiFi', 'AC'],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RoomCategoryCard(
            category: item,
            scopeLabel: 'Property-level',
            cardBg: Colors.white,
            borderColor: const Color(0xFFE2E8F0),
            textPrimary: const Color(0xFF0F172A),
            textSecondary: const Color(0xFF64748B),
            isDark: false,
            onViewDetails: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Deluxe King'), findsOneWidget);
    expect(find.text('Property-level'), findsOneWidget);
    expect(find.text('₹3500.00 / night'), findsOneWidget);
    expect(find.text('Adults: 2'), findsOneWidget);
  });

  for (final size in [const Size(1280, 900), const Size(390, 844)]) {
    testWidgets('HotelRoomCategoriesScreen renders cleanly at ${size.width}x${size.height}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HotelRoomCategoriesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Room Categories'), findsOneWidget);
      expect(find.text('Property-level'), findsWidgets);
    });
  }
}
