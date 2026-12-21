import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sirfbill_hotel/screens/front_desk/models/hotel_room_model.dart';
import 'package:sirfbill_hotel/screens/front_desk/screens/hotel_rooms_screen.dart';
import 'package:sirfbill_hotel/screens/front_desk/services/hotel_floor_room_service.dart';
import 'package:sirfbill_hotel/screens/front_desk/widgets/color_coded_room_card.dart';
import 'package:sirfbill_hotel/screens/front_desk/widgets/room_detail_drawer.dart';

void main() {
  testWidgets('ColorCodedRoomCard shows category name and no UUID IDs', (tester) async {
    const room = HotelRoomItem(
      id: 'room-uuid-9999',
      buildingId: 'bldg-uuid-8888',
      buildingName: 'Main Tower',
      floorName: '1st Floor',
      categoryId: 'cat-uuid-7777',
      categoryName: 'Deluxe King',
      roomNumber: '101',
      status: 'Available',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ColorCodedRoomCard(room: room, isDark: false, onTap: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Room 101'), findsOneWidget);
    expect(find.text('Deluxe King'), findsOneWidget);
    expect(find.text('room-uuid-9999'), findsNothing);
    expect(find.text('cat-uuid-7777'), findsNothing);
  });

  testWidgets('RoomDetailDrawer slides from right and toggles into edit mode', (tester) async {
    const room = HotelRoomItem(
      id: 'r1',
      buildingId: 'b1',
      buildingName: 'Main Tower',
      floorName: '1st Floor',
      categoryId: 'c1',
      categoryName: 'Deluxe King',
      roomNumber: '101',
      status: 'Available',
      bedConfig: 'King',
    );
    const categories = [
      RoomCategoryOption(id: 'c1', name: 'Deluxe King'),
      RoomCategoryOption(id: 'c2', name: 'Suite'),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showRoomDetailDrawer(
                context: context,
                room: room,
                categories: categories,
                onUpdated: (_) {},
                onDeleted: (_) {},
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Room 101'), findsOneWidget);
    expect(find.text('Deluxe King'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('Room Status'), findsOneWidget);
  });

  for (final size in [const Size(1280, 900), const Size(390, 844)]) {
    testWidgets('HotelRoomsScreen renders cleanly at ${size.width}x${size.height}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: HotelRoomsScreen())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Room Management'), findsOneWidget);
    });
  }
}
