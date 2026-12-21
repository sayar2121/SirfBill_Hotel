/// Reservation Models
library;

import 'guest_models.dart';

enum ReservationSource {
  walkIn,
  phone,
  website,
  ota,
  corporate,
  travelAgent,
  group,
  repeatGuest;

  String get value => name.toUpperCase();
}

enum ReservationStatus {
  pending,
  confirmed,
  checkedIn,
  checkedOut,
  cancelled,
  noShow;

  String get value => name.toUpperCase();
}

class HotelReservationRoom {
  final String id;
  final String reservationId;
  final String roomCategoryId;
  final String? roomId;
  final String? ratePlanId;
  final String nightlyRate;
  final List<Map<String, dynamic>> accompanyingGuests;
  final bool isComplimentary;
  final String discountAmount;
  final String? discountReason;

  const HotelReservationRoom({
    required this.id,
    required this.reservationId,
    required this.roomCategoryId,
    this.roomId,
    this.ratePlanId,
    required this.nightlyRate,
    required this.accompanyingGuests,
    required this.isComplimentary,
    required this.discountAmount,
    this.discountReason,
  });

  factory HotelReservationRoom.fromJson(Map<String, dynamic> json) {
    return HotelReservationRoom(
      id: json['id']?.toString() ?? '',
      reservationId: json['reservation_id']?.toString() ?? '',
      roomCategoryId: json['room_category_id']?.toString() ?? '',
      roomId: json['room_id']?.toString(),
      ratePlanId: json['rate_plan_id']?.toString(),
      nightlyRate: json['nightly_rate']?.toString() ?? '0.00',
      accompanyingGuests: (json['accompanying_guests'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e as Map<String, dynamic>))
              .toList() ??
          [],
      isComplimentary: json['is_complimentary'] == true,
      discountAmount: json['discount_amount']?.toString() ?? '0.00',
      discountReason: json['discount_reason']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'room_category_id': roomCategoryId,
        if (roomId != null) 'room_id': roomId,
        if (ratePlanId != null) 'rate_plan_id': ratePlanId,
        'nightly_rate': nightlyRate,
        'accompanying_guests': accompanyingGuests,
        'is_complimentary': isComplimentary,
        'discount_amount': discountAmount,
        if (discountReason != null) 'discount_reason': discountReason,
      };
}

class HotelFolioItem {
  final String id;
  final String folioId;
  final String
      sourceModule; // Room, RestaurantPOS, RoomService, MiniBar, Laundry, Spa, Other
  final String referenceId;
  final String description;
  final String amount;
  final String? taxAmount;
  final String postedBy;
  final String createdAt;

  const HotelFolioItem({
    required this.id,
    required this.folioId,
    required this.sourceModule,
    required this.referenceId,
    required this.description,
    required this.amount,
    this.taxAmount,
    required this.postedBy,
    required this.createdAt,
  });

  factory HotelFolioItem.fromJson(Map<String, dynamic> json) {
    return HotelFolioItem(
      id: json['id']?.toString() ?? '',
      folioId: json['folio_id']?.toString() ?? '',
      sourceModule: json['source_module']?.toString() ?? '',
      referenceId: json['reference_id']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      amount: json['amount']?.toString() ?? '0.00',
      taxAmount: json['tax_amount']?.toString(),
      postedBy: json['posted_by']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class HotelPayment {
  final String id;
  final String folioId;
  final String amount;
  final String mode; // Cash, Card, UPI, Bank Transfer, Khata, Advance
  final String? referenceNo;
  final String cashierId;
  final String createdAt;

  const HotelPayment({
    required this.id,
    required this.folioId,
    required this.amount,
    required this.mode,
    this.referenceNo,
    required this.cashierId,
    required this.createdAt,
  });

  factory HotelPayment.fromJson(Map<String, dynamic> json) {
    return HotelPayment(
      id: json['id']?.toString() ?? '',
      folioId: json['folio_id']?.toString() ?? '',
      amount: json['amount']?.toString() ?? '0.00',
      mode: json['mode']?.toString() ?? '',
      referenceNo: json['reference_no']?.toString(),
      cashierId: json['cashier_id']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class HotelFolio {
  final String id;
  final String folioNumber;
  final String propertyId;
  final String reservationId;
  final String guestId;
  final String totalCharges;
  final String totalPayments;
  final String totalTaxes;
  final String balanceDue;
  final String status; // Open, Settled, Cancelled
  final List<HotelFolioItem> items;
  final List<HotelPayment> payments;

  const HotelFolio({
    required this.id,
    required this.folioNumber,
    required this.propertyId,
    required this.reservationId,
    required this.guestId,
    required this.totalCharges,
    required this.totalPayments,
    required this.totalTaxes,
    required this.balanceDue,
    required this.status,
    required this.items,
    required this.payments,
  });

  factory HotelFolio.fromJson(Map<String, dynamic> json) {
    return HotelFolio(
      id: json['id']?.toString() ?? '',
      folioNumber: json['folio_number']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      reservationId: json['reservation_id']?.toString() ?? '',
      guestId: json['guest_id']?.toString() ?? '',
      totalCharges: json['total_charges']?.toString() ?? '0.00',
      totalPayments: json['total_payments']?.toString() ?? '0.00',
      totalTaxes: json['total_taxes']?.toString() ?? '0.00',
      balanceDue: json['balance_due']?.toString() ?? '0.00',
      status: json['status']?.toString() ?? 'Open',
      items: (json['items'] as List?)
              ?.map((e) => HotelFolioItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      payments: (json['payments'] as List?)
              ?.map((e) => HotelPayment.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class HotelReservation {
  final String id;
  final String bookingCode;
  final String propertyId;
  final String guestId;
  final ReservationSource source;
  final ReservationStatus status;
  final String checkInDate;
  final String checkOutDate;
  final int adults;
  final int children;
  final int nights;
  final String? specialRequests;
  final String? internalNotes;
  final String advanceAmount;
  final String totalEstimatedCharges;
  final String? corporateId;
  final String? travelAgentId;
  final String? otaId;
  final String? otaBookingId;
  final String? groupBookingId;
  final bool isRepeatGuest;
  final int previousStayCount;
  final String loyaltyDiscount;
  final String? confirmedAt;
  final String? cancelledAt;
  final String? cancellationReason;
  final String cancellationFee;
  final List<HotelReservationRoom> rooms;
  final HotelFolio? folio;
  final HotelGuest? guest;

  const HotelReservation({
    required this.id,
    required this.bookingCode,
    required this.propertyId,
    required this.guestId,
    required this.source,
    required this.status,
    required this.checkInDate,
    required this.checkOutDate,
    required this.adults,
    required this.children,
    required this.nights,
    this.specialRequests,
    this.internalNotes,
    required this.advanceAmount,
    required this.totalEstimatedCharges,
    this.corporateId,
    this.travelAgentId,
    this.otaId,
    this.otaBookingId,
    this.groupBookingId,
    required this.isRepeatGuest,
    required this.previousStayCount,
    required this.loyaltyDiscount,
    this.confirmedAt,
    this.cancelledAt,
    this.cancellationReason,
    required this.cancellationFee,
    required this.rooms,
    this.folio,
    this.guest,
  });

  factory HotelReservation.fromJson(Map<String, dynamic> json) {
    final sourceStr = json['source']?.toString() ?? 'WalkIn';
    final statusStr = json['status']?.toString() ?? 'Pending';

    return HotelReservation(
      id: json['id']?.toString() ?? '',
      bookingCode: json['booking_code']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      guestId: json['guest_id']?.toString() ?? '',
      source: ReservationSource.values.firstWhere(
        (e) => e.value.toLowerCase() == sourceStr.toLowerCase(),
        orElse: () => ReservationSource.walkIn,
      ),
      status: ReservationStatus.values.firstWhere(
        (e) => e.value.toLowerCase() == statusStr.toLowerCase(),
        orElse: () => ReservationStatus.pending,
      ),
      checkInDate: json['check_in_date']?.toString() ?? '',
      checkOutDate: json['check_out_date']?.toString() ?? '',
      adults: (json['adults'] as num?)?.toInt() ?? 1,
      children: (json['children'] as num?)?.toInt() ?? 0,
      nights: (json['nights'] as num?)?.toInt() ?? 1,
      specialRequests: json['special_requests']?.toString(),
      internalNotes: json['internal_notes']?.toString(),
      advanceAmount: json['advance_amount']?.toString() ?? '0.00',
      totalEstimatedCharges:
          json['total_estimated_charges']?.toString() ?? '0.00',
      corporateId: json['corporate_id']?.toString(),
      travelAgentId: json['travel_agent_id']?.toString(),
      otaId: json['ota_id']?.toString(),
      otaBookingId: json['ota_booking_id']?.toString(),
      groupBookingId: json['group_booking_id']?.toString(),
      isRepeatGuest: json['is_repeat_guest'] == true,
      previousStayCount: (json['previous_stay_count'] as num?)?.toInt() ?? 0,
      loyaltyDiscount: json['loyalty_discount']?.toString() ?? '0.00',
      confirmedAt: json['confirmed_at']?.toString(),
      cancelledAt: json['cancelled_at']?.toString(),
      cancellationReason: json['cancellation_reason']?.toString(),
      cancellationFee: json['cancellation_fee']?.toString() ?? '0.00',
      rooms: (json['rooms'] as List?)
              ?.map((e) =>
                  HotelReservationRoom.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      folio: json['folio'] is Map
          ? HotelFolio.fromJson(json['folio'] as Map<String, dynamic>)
          : null,
      guest: json['guest'] is Map
          ? HotelGuest.fromJson(json['guest'] as Map<String, dynamic>)
          : null,
    );
  }
}

class ReservationListResponse {
  final int total;
  final int offset;
  final int limit;
  final List<HotelReservation> reservations;

  ReservationListResponse({
    required this.total,
    required this.offset,
    required this.limit,
    required this.reservations,
  });

  factory ReservationListResponse.fromJson(Map<String, dynamic> json) {
    return ReservationListResponse(
      total: (json['total'] as num?)?.toInt() ?? 0,
      offset: (json['offset'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 50,
      reservations: (json['reservations'] as List?)
              ?.map((e) => HotelReservation.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
