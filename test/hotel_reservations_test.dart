import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sirfbill_hotel/screens/front_desk/models/pms_reservation_models.dart';
import 'package:sirfbill_hotel/screens/front_desk/screens/hotel_reservation_dashboard_screen.dart';
import 'package:sirfbill_hotel/screens/front_desk/screens/hotel_reservation_screen.dart';
import 'package:sirfbill_hotel/screens/front_desk/screens/hotel_room_calendar_screen.dart';
import 'package:sirfbill_hotel/screens/front_desk/screens/new_reservation_screen.dart';
import 'package:sirfbill_hotel/screens/front_desk/widgets/new_reservation_source_fields.dart';

void main() {
  test('PmsReservationFullDetails parses full reservation payload', () {
    final details = PmsReservationFullDetails.fromJson({
      'reservation': {
        'id': 'r1',
        'booking_code': 'RES-2026-001',
        'property_id': 'p1',
        'guest_id': 'g1',
        'source': 'Corporate',
        'status': 'Confirmed',
        'check_in_date': '2026-12-21',
        'check_out_date': '2026-12-23',
        'nights': 2,
        'total_amount': '7000.00',
      },
      'guest': {'id': 'g1', 'full_name': 'Aarav Sen', 'phone': '9876543210'},
      'corporate': {'id': 'c1', 'name': 'Acme Corp'},
      'rooms': [
        {'room_number': '101', 'nightly_rate': '3500.00'},
      ],
      'folio': {'folio_number': 'FOL-1001', 'status': 'Open', 'balance': '7000.00'},
    });

    expect(details.summary.bookingCode, 'RES-2026-001');
    expect(details.summary.guestName, 'Aarav Sen');
    expect(details.partnerType, 'Corporate');
    expect(details.partner?['name'], 'Acme Corp');
    expect(details.rooms.length, 1);
    expect(details.folio?['folio_number'], 'FOL-1001');
  });

  testWidgets('NewReservationSourceFields switches fields per booking source', (tester) async {
    final c = TextEditingController();
    addTearDown(c.dispose);

    Widget buildWithSource(String source) => MaterialApp(
          home: Scaffold(
            body: NewReservationSourceFields(
              source: source,
              corporates: const [PmsPartnerOption(id: 'c1', name: 'Acme Corp')],
              agents: const [PmsPartnerOption(id: 'a1', name: 'Best Travels')],
              otas: const [PmsPartnerOption(id: 'o1', name: 'Booking.com')],
              groups: const [PmsPartnerOption(id: 'g1', name: 'Wedding Group')],
              selectedCorporateId: null,
              selectedAgentId: null,
              selectedOtaId: null,
              selectedGroupId: null,
              onCorporateChanged: (_) {},
              onAgentChanged: (_) {},
              onOtaChanged: (_) {},
              onGroupChanged: (_) {},
              callerNameCtrl: c,
              callerPhoneCtrl: c,
              callRefCtrl: c,
              webBookingIdCtrl: c,
              utmSourceCtrl: c,
              otaBookingIdCtrl: c,
              otaConfirmCtrl: c,
              corpRateCtrl: c,
              corpVoucherCtrl: c,
              agentVoucherCtrl: c,
              groupRateCtrl: c,
              loyaltyDiscountCtrl: c,
            ),
          ),
        );

    await tester.pumpWidget(buildWithSource('OTA'));
    expect(find.text('OTA Partner *'), findsOneWidget);
    expect(find.text('OTA Booking ID *'), findsOneWidget);

    await tester.pumpWidget(buildWithSource('Corporate'));
    expect(find.text('Corporate Account *'), findsOneWidget);

    await tester.pumpWidget(buildWithSource('TravelAgent'));
    expect(find.text('Travel Agent *'), findsOneWidget);

    await tester.pumpWidget(buildWithSource('Group'));
    expect(find.text('Group Booking *'), findsOneWidget);
  });

  for (final size in [const Size(1280, 900), const Size(390, 844)]) {
    testWidgets('Reservation screens render cleanly at ${size.width}x${size.height}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final screen in const [
        HotelReservationScreen(),
        HotelRoomCalendarScreen(),
        HotelReservationDashboardScreen(),
        NewReservationScreen(),
      ]) {
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: screen)));
        await tester.pumpAndSettle();
      }
    });
  }
}
