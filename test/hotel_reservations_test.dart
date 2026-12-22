import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sirfbill_hotel/screens/front_desk/models/front_desk_booking_models.dart';
import 'package:sirfbill_hotel/screens/front_desk/models/pms_reservation_models.dart';
import 'package:sirfbill_hotel/screens/front_desk/screens/hotel_reservation_dashboard_screen.dart';
import 'package:sirfbill_hotel/screens/front_desk/screens/hotel_reservation_screen.dart';
import 'package:sirfbill_hotel/screens/front_desk/screens/hotel_room_calendar_screen.dart';
import 'package:sirfbill_hotel/screens/front_desk/screens/new_reservation_screen.dart';
import 'package:sirfbill_hotel/screens/front_desk/widgets/available_room_picker_card.dart';
import 'package:sirfbill_hotel/screens/front_desk/widgets/booking_live_summary_card.dart';
import 'package:sirfbill_hotel/screens/front_desk/widgets/monthly_reservation_calendar.dart';

void main() {
  test('PmsReservationFullDetails and FrontDeskBookingResult parse payloads', () {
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

    final booking = FrontDeskBookingResult.fromJson({
      'reservation': {'id': 'res-1'},
      'folio_id': 'fol-1',
      'folio_number': 'FOL-A1B2C3D4',
      'total_charges': 5000.0,
      'advance_paid': 2000.0,
      'balance_due': 3000.0,
      'payment_status': 'Partial',
      'receipt_url': '/uploads/receipts/receipt_WI.pdf',
      'receipt': {
        'booking_code': 'WI-1234ABCD',
        'folio_number': 'FOL-A1B2C3D4',
        'guest_name': 'John Doe',
        'guest_phone': '9876543210',
        'check_in_date': '2026-12-21',
        'check_out_date': '2026-12-23',
        'nights': 2,
        'rooms': [],
        'total_charges': 5000.0,
        'total_taxes': 0.0,
        'total_payments': 2000.0,
        'balance_due': 3000.0,
        'payment_status': 'Partial',
        'payments': [],
      },
    });
    expect(booking.balanceDue, 3000.0);
    expect(booking.receipt.bookingCode, 'WI-1234ABCD');
  });

  testWidgets('BookingLiveSummaryCard computes total, advance, and balance due', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BookingLiveSummaryCard(
            isReturningGuest: true,
            guestName: 'John Doe',
            selectedRoom: const AvailableRoomOption(
              id: 'r1',
              roomNumber: '101',
              categoryId: 'c1',
              categoryName: 'Deluxe King',
              basePrice: 2500,
            ),
            nights: 2,
            nightlyRate: 2500,
            discountAmount: 0,
            advancePaid: 2000,
            checkInNow: true,
            submitting: false,
            onSubmit: () {},
            cardBg: Colors.white,
            border: const Color(0xFFE2E8F0),
            textPrimary: const Color(0xFF0F172A),
            textSecondary: const Color(0xFF64748B),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Returning Guest'), findsOneWidget);
    expect(find.text('₹5000.00'), findsOneWidget);
    expect(find.text('₹2000.00'), findsOneWidget);
    expect(find.text('₹3000.00'), findsOneWidget);
    expect(find.text('Confirm & Check-In Now'), findsOneWidget);
  });

  testWidgets('AvailableRoomPickerCard displays room status and Check-Out button', (tester) async {
    final rateCtrl = TextEditingController(text: '2500');
    final discCtrl = TextEditingController(text: '0');
    addTearDown(() {
      rateCtrl.dispose();
      discCtrl.dispose();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AvailableRoomPickerCard(
              checkIn: DateTime(2026, 12, 21),
              checkOut: DateTime(2026, 12, 23),
              onCheckInChanged: (_) {},
              onCheckOutChanged: (_) {},
              availableRooms: const [
                AvailableRoomOption(
                  id: 'r1',
                  roomNumber: '101',
                  categoryId: 'c1',
                  categoryName: 'Deluxe King',
                  basePrice: 2500,
                  status: 'Inspected',
                ),
              ],
              loadingRooms: false,
              selectedRoom: null,
              onRoomSelected: (_) {},
              nightlyRateCtrl: rateCtrl,
              discountCtrl: discCtrl,
              cardBg: Colors.white,
              border: const Color(0xFFE2E8F0),
              textPrimary: const Color(0xFF0F172A),
              textSecondary: const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Check-In: 2026-12-21'), findsOneWidget);
    expect(find.text('Check-Out: 2026-12-23'), findsOneWidget);
    expect(find.text('Inspected'), findsOneWidget);
  });

  testWidgets('MonthlyReservationCalendar renders spanning bar with guest name', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: MonthlyReservationCalendar(
              monthDate: DateTime(2026, 12, 1),
              reservations: const [
                PmsReservationSummary(
                  id: 'res-1',
                  bookingCode: 'WI-001',
                  propertyId: 'p1',
                  guestId: 'g1',
                  guestName: 'Aarav Sen',
                  roomNumber: '101',
                  source: 'WalkIn',
                  status: 'Confirmed',
                  checkInDate: '2026-12-21',
                  checkOutDate: '2026-12-23',
                  nights: 2,
                  totalAmount: 5000,
                ),
              ],
              cardBg: Colors.white,
              borderColor: const Color(0xFFE2E8F0),
              isDark: false,
              onMutated: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aarav Sen • Rm 101'), findsOneWidget);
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
        await tester.pumpWidget(ProviderScope(child: MaterialApp(home: Scaffold(body: screen))));
        await tester.pumpAndSettle();
      }
    });
  }
}
