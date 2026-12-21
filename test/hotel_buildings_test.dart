import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sirfbill_hotel/models/hotel_role.dart';
import 'package:sirfbill_hotel/screens/admin/models/hotel_building_model.dart';
import 'package:sirfbill_hotel/screens/admin/screens/hotel_buildings_screen.dart';
import 'package:sirfbill_hotel/screens/admin/widgets/building_amenities_picker.dart';
import 'package:sirfbill_hotel/screens/admin/widgets/building_department_users_dialog.dart';
import 'package:sirfbill_hotel/screens/admin/widgets/building_form_dialog.dart';
import 'package:sirfbill_hotel/screens/admin/widgets/building_license_dialog.dart';
import 'package:sirfbill_hotel/screens/admin/widgets/hotel_module_config.dart';

void main() {
  test('CreateBuildingResult parses exact POST /api/hotel/buildings 201 response', () {
    const sampleResponse = {
      'building': {
        'id': '2e22d1aa-9b87-4ff8-be8e-c04fb5da1f72',
        'tenant_id': '0ce7f242-fee3-4f34-aad3-afc956078000',
        'property_id': 'a42cb20c-d168-4206-a2b1-2de30455a5ba',
        'name': 'Main Tower',
        'code': 'A7K2',
        'trade_licence_file': null,
        'gst_certificate_file': null,
        'fire_licence_file': null,
        'trade_licence_no': null,
        'gst_no': null,
        'fire_licence_no': null,
        'description': null,
        'total_floors': 1,
        'address': null,
        'amenities': [],
        'has_elevator': true,
        'has_parking': false,
        'is_active': true,
        'is_main': false,
        'created_at': '2026-12-18T10:00:00',
      },
      'logins': {
        'building_manager': {'user_id': 'u1', 'login_id': 'BLD-A7K2-MGR-1F2E', 'password': '8hexchars', 'role': 'building_manager'},
        'front_desk': {'user_id': 'u2', 'login_id': 'BLD-A7K2-FD-3A4B', 'password': '8hexchars', 'role': 'front_desk'},
        'housekeeping': {'user_id': 'u3', 'login_id': 'BLD-A7K2-HK-5C6D', 'password': '8hexchars', 'role': 'housekeeping'},
        'inventory': {'user_id': 'u4', 'login_id': 'BLD-A7K2-INV-7E8F', 'password': '8hexchars', 'role': 'inventory'},
        'accounts': {'user_id': 'u5', 'login_id': 'BLD-A7K2-ACC-9A0B', 'password': '8hexchars', 'role': 'accounts'},
      },
    };

    final result = CreateBuildingResult.fromJson(sampleResponse);
    expect(result.building.id, '2e22d1aa-9b87-4ff8-be8e-c04fb5da1f72');
    expect(result.building.code, 'A7K2');
    expect(result.building.hasElevator, isTrue);
    expect(result.logins.length, 5);
    expect(result.logins.first.password, '8hexchars');
  });

  test('HotelBuilding parses full-details item (without passwords) and copyWithLicenses', () {
    final fullDetailsBuilding = HotelBuilding.fromJson({
      'id': 'b1',
      'name': 'North Wing',
      'code': 'NW01',
      'total_floors': 3,
      'is_main': true,
      'logins': {
        'front_desk': {'user_id': 'u2', 'login_id': 'BLD-NW01-FD-1122', 'role': 'front_desk', 'name': 'FD'},
      },
    }, fallbackPropertyId: 'prop-1');

    expect(fullDetailsBuilding.propertyId, 'prop-1');
    expect(fullDetailsBuilding.logins.length, 1);
    expect(fullDetailsBuilding.logins.first.password, isNull);

    final updated = fullDetailsBuilding.copyWithLicenses(
      gstNo: '27AABCU9603R1ZM',
      gstCertificateFile: '/uploads/licenses/b1/gst.pdf',
    );
    expect(updated.gstNo, '27AABCU9603R1ZM');
    expect(updated.gstCertificateFile, '/uploads/licenses/b1/gst.pdf');
  });

  test('Buildings module is wired into Admin role config', () {
    expect(hotelIndexForTab('buildings'), 19);
    expect(hotelTabForIndex(19), 'buildings');
    expect(hotelAllowedModuleIndicesForRole(HotelRole.admin), contains(19));
  });

  for (final size in [const Size(1280, 900), const Size(390, 844)]) {
    testWidgets('HotelBuildingsScreen renders and opens Add Building dialog at ${size.width}x${size.height}', (tester) async {
      SharedPreferences.setMockInitialValues({
        'assigned_outlet_id': 'a42cb20c-d168-4206-a2b1-2de30455a5ba',
      });
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HotelBuildingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Buildings Management'), findsOneWidget);
      await tester.tap(find.text('Add Building').first);
      await tester.pumpAndSettle();

      expect(find.text('Add New Building'), findsOneWidget);
      expect(find.text('Create Building'), findsOneWidget);
    });
  }

  testWidgets('BuildingLicenseDialog renders all 3 license inputs cleanly', (tester) async {
    const b = HotelBuilding(id: 'b1', propertyId: 'p1', name: 'Main Tower', code: 'A7K2');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BuildingLicenseDialog(building: b, onUpdated: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Upload / Edit Licenses'), findsOneWidget);
    expect(find.text('Save Licenses'), findsOneWidget);
  });

  testWidgets('BuildingFormDialog hides Building Code on create and shows it on edit', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BuildingFormDialog(
            defaultPropertyId: 'p1',
            onCreated: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Add New Building'), findsOneWidget);
    expect(find.text('Building Code'), findsNothing);

    const existing = HotelBuilding(id: 'b1', propertyId: 'p1', name: 'Main Tower', code: 'A7K2');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BuildingFormDialog(
            existing: existing,
            defaultPropertyId: 'p1',
            onUpdated: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Edit Building'), findsOneWidget);
    expect(find.text('Building Code'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
  });

  testWidgets('BuildingAmenitiesPicker toggles preset checkbox and accepts custom amenities', (tester) async {
    var currentAmenities = <String>{};
    final customController = TextEditingController();
    addTearDown(customController.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) {
                return BuildingAmenitiesPicker(
                  selectedAmenities: currentAmenities,
                  customAmenitiesController: customController,
                  onChanged: (next) => setState(() => currentAmenities = next),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1. Room Amenities'), findsOneWidget);
    await tester.tap(find.text('1. Room Amenities'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Air Conditioning (AC)'));
    await tester.pumpAndSettle();
    expect(currentAmenities, contains('Air Conditioning (AC)'));

    await tester.enterText(find.byType(TextFormField).last, 'Helipad Access, Private Butler');
    await tester.pumpAndSettle();
    expect(customController.text, 'Helipad Access, Private Butler');
  });

  for (final size in [const Size(1280, 900), const Size(390, 844)]) {
    testWidgets('BuildingDepartmentUsersDialog renders at ${size.width}x${size.height}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const b = HotelBuilding(id: 'b1', propertyId: 'p1', name: 'Main Tower', code: 'A7K2');
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BuildingDepartmentUsersDialog(building: b),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Department Users — Main Tower'), findsOneWidget);
      expect(find.text('Recreate Missing'), findsOneWidget);
    });
  }
}
