import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sirfbill_hotel/models/hotel_role.dart';
import 'package:sirfbill_hotel/screens/admin/models/hotel_building_model.dart';
import 'package:sirfbill_hotel/screens/admin/widgets/building_form_dialog.dart';
import 'package:sirfbill_hotel/screens/admin/widgets/hotel_module_config.dart';
import 'package:sirfbill_hotel/screens/front_desk/models/hotel_floor_model.dart';
import 'package:sirfbill_hotel/screens/front_desk/screens/hotel_floors_screen.dart';
import 'package:sirfbill_hotel/screens/front_desk/widgets/floor_form_dialog.dart';
import 'package:sirfbill_hotel/screens/front_desk/widgets/hotel_floor_card.dart';

void main() {
  test('BuildingFloorsResult parses floors-with-rooms and sorts by floor_number', () {
    const json = {
      'building_id': 'b1',
      'building_name': 'Main Tower',
      'total_floors': 2,
      'floors': [
        {
          'id': 'f1',
          'floor_number': 1,
          'name': '1th Floor',
          'is_active': true,
          'rooms_count': 0,
          'rooms': [],
        },
        {
          'id': 'f0',
          'floor_number': 0,
          'name': 'Ground Floor',
          'is_active': true,
          'rooms_count': 1,
          'rooms': [
            {'id': 'r1', 'room_number': '001', 'category_id': 'c1', 'status': 'Available', 'is_active': true},
          ],
        },
      ],
    };

    final res = BuildingFloorsResult.fromJson(json);
    expect(res.buildingName, 'Main Tower');
    expect(res.floors.length, 2);
    expect(res.floors.first.floorNumber, 0);
    expect(res.floors.first.roomsCount, 1);
    expect(res.floors.first.rooms.first.roomNumber, '001');
    expect(res.floors.last.floorNumber, 1);
  });

  test('Floors module is wired into Front Desk and Admin role configs', () {
    expect(hotelIndexForTab('floors'), 19);
    expect(hotelTabForIndex(19), 'floors');
    expect(hotelAllowedModuleIndicesForRole(HotelRole.reception), contains(19));
    expect(hotelAllowedModuleIndicesForRole(HotelRole.admin), contains(19));
    expect(hotelAllowedModuleIndicesForRole(HotelRole.reception), isNot(contains(21)));
  });

  testWidgets('BuildingFormDialog displays Property Name instead of Property ID field', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BuildingFormDialog(
            defaultPropertyId: 'prop-uuid-123',
            defaultPropertyName: 'Grand Horizon Hotel',
            onCreated: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Grand Horizon Hotel'), findsOneWidget);
    expect(find.text('Property ID (optional if user has outlet_id)'), findsNothing);
  });

  testWidgets('FloorFormDialog shows building name and disables floor number on edit', (tester) async {
    const b = HotelBuilding(id: 'b1', propertyId: 'p1', name: 'Main Tower', code: 'A7K2');
    const floor = HotelFloorItem(id: 'f1', buildingId: 'b1', floorNumber: 1, name: '1th Floor');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FloorFormDialog(
            building: b,
            propertyName: 'Grand Horizon Hotel',
            existing: floor,
            onSaved: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit Floor'), findsOneWidget);
    expect(find.text('Building: Main Tower (A7K2)'), findsOneWidget);
    expect(find.text('Property: Grand Horizon Hotel'), findsOneWidget);
    expect(find.text('Floor Number (read-only)'), findsOneWidget);
  });

  testWidgets('HotelFloorCard disables delete when roomsCount > 0', (tester) async {
    const floor = HotelFloorItem(
      id: 'f0',
      buildingId: 'b1',
      buildingName: 'Main Tower',
      floorNumber: 0,
      name: 'Ground Floor',
      roomsCount: 2,
    );
    var deleted = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HotelFloorCard(
            floor: floor,
            buildingLabel: 'Main Tower (A7K2)',
            cardBg: Colors.white,
            borderColor: const Color(0xFFE2E8F0),
            textPrimary: const Color(0xFF0F172A),
            textSecondary: const Color(0xFF64748B),
            isDark: false,
            onEdit: () {},
            onDelete: () => deleted = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Building: Main Tower (A7K2) • Floor #0'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    expect(deleted, isFalse);
  });

  for (final size in [const Size(1280, 900), const Size(390, 844)]) {
    testWidgets('HotelFloorsScreen renders cleanly at ${size.width}x${size.height}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HotelFloorsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Floor Management'), findsOneWidget);
    });
  }
}
