import 'dart:convert';

/// ============================================================
/// CORE AUTH MODELS
/// ============================================================

class FrontDeskAuthUser {
  final String id;
  final String role;
  final String name;
  final String phone;
  final String tenantId;
  final String outletId; // building_id for front_desk

  const FrontDeskAuthUser({
    required this.id,
    required this.role,
    required this.name,
    required this.phone,
    required this.tenantId,
    required this.outletId,
  });

  factory FrontDeskAuthUser.fromJson(Map<String, dynamic> json) {
    return FrontDeskAuthUser(
      id: json['user_id']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      tenantId: json['tenant_id']?.toString() ?? '',
      outletId: json['outlet_id']?.toString() ?? '',
    );
  }
}

class OtpSendRequest {
  final String phone;
  final String channel; // 'sms' | 'whatsapp'

  OtpSendRequest({required this.phone, required this.channel});

  Map<String, dynamic> toJson() => {'phone': phone, 'channel': channel};
}

class OtpVerifyRequest {
  final String phone;
  final String otp;
  final String? name;

  OtpVerifyRequest({required this.phone, required this.otp, this.name});

  Map<String, dynamic> toJson() => {
    'phone': phone,
    'otp': otp,
    if (name != null) 'name': name,
  };
}

class OtpVerifyResponse {
  final String accessToken;
  final FrontDeskAuthUser user;

  OtpVerifyResponse({required this.accessToken, required this.user});

  factory OtpVerifyResponse.fromJson(Map<String, dynamic> json) {
    return OtpVerifyResponse(
      accessToken: json['access_token']?.toString() ?? '',
      user: FrontDeskAuthUser.fromJson(json['user'] ?? {}),
    );
  }
}

/// ============================================================
/// PROPERTY & BUILDING MODELS
/// ============================================================

class BuildingLogin {
  final String userId;
  final String loginId;
  final String password;
  final String role;
  final String name;

  const BuildingLogin({
    required this.userId,
    required this.loginId,
    required this.password,
    required this.role,
    required this.name,
  });

  factory BuildingLogin.fromJson(Map<String, dynamic> json) {
    return BuildingLogin(
      userId: json['user_id']?.toString() ?? '',
      loginId: json['login_id']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}

class BuildingDetails {
  final String id;
  final String propertyId;
  final String name;
  final String code;
  final int totalFloors;
  final String address;
  final List<String> amenities;
  final bool isActive;
  final String? profileImageUrl;
  final List<String> photos;
  final Map<String, BuildingLogin> logins;

  const BuildingDetails({
    required this.id,
    required this.propertyId,
    required this.name,
    required this.code,
    required this.totalFloors,
    required this.address,
    required this.amenities,
    required this.isActive,
    this.profileImageUrl,
    required this.photos,
    required this.logins,
  });

  factory BuildingDetails.fromJson(Map<String, dynamic> json) {
    final building = json['building'] is Map ? json['building'] as Map : json;
    final loginsMap = json['logins'] is Map ? json['logins'] as Map : {};

    return BuildingDetails(
      id: building['id']?.toString() ?? '',
      propertyId: building['property_id']?.toString() ?? '',
      name: building['name']?.toString() ?? '',
      code: building['code']?.toString() ?? '',
      totalFloors: (building['total_floors'] as num?)?.toInt() ?? 0,
      address: building['address']?.toString() ?? '',
      amenities: (building['amenities'] as List?)?.map((e) => e.toString()).toList() ?? [],
      isActive: building['is_active'] != false,
      profileImageUrl: building['profile_image_url']?.toString(),
      photos: (building['photos'] as List?)?.map((e) => e.toString()).toList() ?? [],
      logins: loginsMap.map(
        (key, value) => MapEntry(key, BuildingLogin.fromJson(value as Map)),
      ),
    );
  }
}

/// ============================================================
/// ROOM INVENTORY MODELS
/// ============================================================

class HotelFloorItem {
  final String id;
  final int floorNumber;
  final String name;
  final String? description;
  final bool isActive;

  const HotelFloorItem({
    required this.id,
    required this.floorNumber,
    required this.name,
    this.description,
    required this.isActive,
  });

  factory HotelFloorItem.fromJson(Map<String, dynamic> json) {
    return HotelFloorItem(
      id: json['id']?.toString() ?? '',
      floorNumber: (json['floor_number'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      isActive: json['is_active'] != false,
    );
  }
}

class RoomCategoryResponse {
  final String id;
  final String name;
  final String basePrice;
  final int maxAdults;
  final int maxChildren;
  final int standardOccupancy;
  final String extraBedCharge;
  final List<String> amenities;
  final List<String> photos;

  const RoomCategoryResponse({
    required this.id,
    required this.name,
    required this.basePrice,
    required this.maxAdults,
    required this.maxChildren,
    required this.standardOccupancy,
    required this.extraBedCharge,
    required this.amenities,
    required this.photos,
  });

  factory RoomCategoryResponse.fromJson(Map<String, dynamic> json) {
    return RoomCategoryResponse(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      basePrice: json['base_price']?.toString() ?? '0.00',
      maxAdults: (json['max_adults'] as num?)?.toInt() ?? 2,
      maxChildren: (json['max_children'] as num?)?.toInt() ?? 1,
      standardOccupancy: (json['standard_occupancy'] as num?)?.toInt() ?? 2,
      extraBedCharge: json['extra_bed_charge']?.toString() ?? '0.00',
      amenities: (json['amenities'] as List?)?.map((e) => e.toString()).toList() ?? [],
      photos: (json['photos'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}

class RoomResponse {
  final String id;
  final String roomNumber;
  final int floorNumber;
  final String floorId;
  final String categoryId;
  final String bedConfig;
  final String status;
  final bool isActive;
  final List<String> amenities;
  final List<String> photos;

  const RoomResponse({
    required this.id,
    required this.roomNumber,
    required this.floorNumber,
    required this.floorId,
    required this.categoryId,
    required this.bedConfig,
    required this.status,
    required this.isActive,
    required this.amenities,
    required this.photos,
  });

  factory RoomResponse.fromJson(Map<String, dynamic> json) {
    return RoomResponse(
      id: json['id']?.toString() ?? '',
      roomNumber: json['room_number']?.toString() ?? '',
      floorNumber: (json['floor_number'] as num?)?.toInt() ?? 0,
      floorId: json['floor_id']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      bedConfig: json['bed_config']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Available',
      isActive: json['is_active'] != false,
      amenities: (json['amenities'] as List?)?.map((e) => e.toString()).toList() ?? [],
      photos: (json['photos'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'available':
      case 'clean':
        return const Color(0xFF16A34A);
      case 'occupied':
        return const Color(0xFF2563EB);
      case 'reserved':
        return const Color(0xFF7C3AED);
      case 'dirty':
        return const Color(0xFFD97706);
      case 'cleaning':
        return const Color(0xFF8B5CF6);
      case 'inspected':
        return const Color(0xFF06B6D4);
      case 'outoforder':
      case 'out_of_order':
      case 'maintenance':
        return const Color(0xFFDC2626);
      case 'blocked':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF64748B);
    }
  }
}

/// ============================================================
/// RATE PLAN MODELS (Public)
/// ============================================================

class PricingPlanResponse {
  final String id;
  final String planCode;
  final String name;
  final String? description;
  final double price;
  final double? offerPrice;
  final String currency;
  final String billingCycle;
  final List<String> features;
  final bool isActive;

  const PricingPlanResponse({
    required this.id,
    required this.planCode,
    required this.name,
    this.description,
    required this.price,
    this.offerPrice,
    required this.currency,
    required this.billingCycle,
    required this.features,
    required this.isActive,
  });

  factory PricingPlanResponse.fromJson(Map<String, dynamic> json) {
    return PricingPlanResponse(
      id: json['id']?.toString() ?? '',
      planCode: json['plan_code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      offerPrice: (json['offer_price'] as num?)?.toDouble(),
      currency: json['currency']?.toString() ?? 'INR',
      billingCycle: json['billing_cycle']?.toString() ?? 'MONTHLY',
      features: (json['features'] as List?)?.map((e) => e.toString()).toList() ?? [],
      isActive: json['is_active'] != false,
    );
  }
}

/// ============================================================
/// GUEST MODELS
/// ============================================================

class GuestDocument {
  final String idType;
  final String idNumber;
  final String? documentUrl;
  final Map<String, dynamic> cformData;
  final String? verifiedBy;
  final String? verifiedAt;

  const GuestDocument({
    required this.idType,
    required this.idNumber,
    this.documentUrl,
    required this.cformData,
    this.verifiedBy,
    this.verifiedAt,
  });

  factory GuestDocument.fromJson(Map<String, dynamic> json) {
    return GuestDocument(
      idType: json['id_type']?.toString() ?? '',
      idNumber: json['id_number']?.toString() ?? '',
      documentUrl: json['document_url']?.toString(),
      cformData: json['cform_data'] is Map
          ? Map<String, dynamic>.from(json['cform_data'] as Map)
          : {},
      verifiedBy: json['verified_by']?.toString(),
      verifiedAt: json['verified_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id_type': idType,
    'id_number': idNumber,
    if (documentUrl != null) 'document_url': documentUrl,
    'cform_data': cformData,
  };
}

class HotelGuest {
  final String id;
  final String tenantId;
  final String propertyId;
  final String guestCode;
  final String fullName;
  final String phone;
  final String? email;
  final String? address;
  final String country;
  final String category; // VIP, Regular, Corporate, OTA
  final Map<String, dynamic> preferences;
  final List<GuestDocument> idDocuments;
  final int loyaltyPoints;
  final double totalSpending;
  final double outstandingBalance;
  final String? dob;
  final String? anniversary;
  final String createdAt;

  const HotelGuest({
    required this.id,
    required this.tenantId,
    required this.propertyId,
    required this.guestCode,
    required this.fullName,
    required this.phone,
    this.email,
    this.address,
    required this.country,
    required this.category,
    required this.preferences,
    required this.idDocuments,
    required this.loyaltyPoints,
    required this.totalSpending,
    required this.outstandingBalance,
    this.dob,
    this.anniversary,
    required this.createdAt,
  });

  factory HotelGuest.fromJson(Map<String, dynamic> json) {
    return HotelGuest(
      id: json['id']?.toString() ?? '',
      tenantId: json['tenant_id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      guestCode: json['guest_code']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString(),
      address: json['address']?.toString(),
      country: json['country']?.toString() ?? 'India',
      category: json['category']?.toString() ?? 'Regular',
      preferences: json['preferences'] is Map
          ? Map<String, dynamic>.from(json['preferences'] as Map)
          : {},
      idDocuments: (json['id_documents'] as List?)
              ?.map((e) => GuestDocument.fromJson(e as Map))
              .toList() ??
          [],
      loyaltyPoints: (json['loyalty_points'] as num?)?.toInt() ?? 0,
      totalSpending: (json['total_spending'] as num?)?.toDouble() ?? 0.0,
      outstandingBalance: (json['outstanding_balance'] as num?)?.toDouble() ?? 0.0,
      dob: json['dob']?.toString(),
      anniversary: json['anniversary']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class GuestCreateRequest {
  final String propertyId;
  final String fullName;
  final String phone;
  final String? email;
  final String? address;
  final String country;
  final String category;
  final Map<String, dynamic>? preferences;
  final List<GuestDocument>? idDocuments;

  GuestCreateRequest({
    required this.propertyId,
    required this.fullName,
    required this.phone,
    this.email,
    this.address,
    required this.country,
    required this.category,
    this.preferences,
    this.idDocuments,
  });

  Map<String, dynamic> toJson() => {
    'property_id': propertyId,
    'full_name': fullName,
    'phone': phone,
    if (email != null) 'email': email,
    if (address != null) 'address': address,
    'country': country,
    'category': category,
    if (preferences != null) 'preferences': preferences,
    if (idDocuments != null) 'id_documents': idDocuments!.map((e) => e.toJson()).toList(),
  };
}

/// ============================================================
/// RESERVATION MODELS
/// ============================================================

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
              ?.map((e) => Map<String, dynamic>.from(e as Map))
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
  final String sourceModule; // Room, RestaurantPOS, RoomService, MiniBar, Laundry, Spa, Other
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
              ?.map((e) => HotelFolioItem.fromJson(e as Map))
              .toList() ??
          [],
      payments: (json['payments'] as List?)
              ?.map((e) => HotelPayment.fromJson(e as Map))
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
      totalEstimatedCharges: json['total_estimated_charges']?.toString() ?? '0.00',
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
              ?.map((e) => HotelReservationRoom.fromJson(e as Map))
              .toList() ??
          [],
      folio: json['folio'] is Map ? HotelFolio.fromJson(json['folio'] as Map) : null,
      guest: json['guest'] is Map ? HotelGuest.fromJson(json['guest'] as Map) : null,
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
              ?.map((e) => HotelReservation.fromJson(e as Map))
              .toList() ??
          [],
    );
  }
}

/// Reservation Create Requests

abstract class BaseReservationCreate {
  final String propertyId;
  final String guestId;
  final String checkInDate;
  final String checkOutDate;
  final int adults;
  final int children;
  final String? specialRequests;
  final String? internalNotes;
  final String advanceAmount;
  final List<Map<String, dynamic>> rooms;

  BaseReservationCreate({
    required this.propertyId,
    required this.guestId,
    required this.checkInDate,
    required this.checkOutDate,
    required this.adults,
    required this.children,
    this.specialRequests,
    this.internalNotes,
    required this.advanceAmount,
    required this.rooms,
  });

  Map<String, dynamic> toBaseJson() => {
    'property_id': propertyId,
    'guest_id': guestId,
    'check_in_date': checkInDate,
    'check_out_date': checkOutDate,
    'adults': adults,
    'children': children,
    if (specialRequests != null) 'special_requests': specialRequests,
    if (internalNotes != null) 'internal_notes': internalNotes,
    'advance_amount': advanceAmount,
    'rooms': rooms,
  };
}

class WalkInReservationCreate extends BaseReservationCreate {
  WalkInReservationCreate({
    required super.propertyId,
    required super.guestId,
    required super.checkInDate,
    required super.checkOutDate,
    required super.adults,
    required super.children,
    super.specialRequests,
    super.internalNotes,
    required super.advanceAmount,
    required super.rooms,
  });

  @override
  Map<String, dynamic> toJson() => {...toBaseJson(), 'source': 'WalkIn', 'status': 'Confirmed'};
}

class PhoneReservationCreate extends BaseReservationCreate {
  final String callerName;
  final String callerPhone;
  final String callReference;

  PhoneReservationCreate({
    required super.propertyId,
    required super.guestId,
    required super.checkInDate,
    required super.checkOutDate,
    required super.adults,
    required super.children,
    super.specialRequests,
    super.internalNotes,
    required super.advanceAmount,
    required super.rooms,
    required this.callerName,
    required this.callerPhone,
    required this.callReference,
  });

  @override
  Map<String, dynamic> toJson() => {
    ...toBaseJson(),
    'source': 'Phone',
    'status': 'Confirmed',
    'caller_name': callerName,
    'caller_phone': callerPhone,
    'call_reference': callReference,
  };
}

class WebsiteReservationCreate extends BaseReservationCreate {
  final String websiteBookingId;
  final String? utmSource;
  final String? utmMedium;
  final String? utmCampaign;
  final String? referrerUrl;

  WebsiteReservationCreate({
    required super.propertyId,
    required super.guestId,
    required super.checkInDate,
    required super.checkOutDate,
    required super.adults,
    required super.children,
    super.specialRequests,
    super.internalNotes,
    required super.advanceAmount,
    required super.rooms,
    required this.websiteBookingId,
    this.utmSource,
    this.utmMedium,
    this.utmCampaign,
    this.referrerUrl,
  });

  @override
  Map<String, dynamic> toJson() => {
    ...toBaseJson(),
    'source': 'Website',
    'status': 'Confirmed',
    'website_booking_id': websiteBookingId,
    if (utmSource != null) 'utm_source': utmSource,
    if (utmMedium != null) 'utm_medium': utmMedium,
    if (utmCampaign != null) 'utm_campaign': utmCampaign,
    if (referrerUrl != null) 'referrer_url': referrerUrl,
  };
}

class OtaReservationCreate extends BaseReservationCreate {
  final String otaId;
  final String otaBookingId;
  final String? otaConfirmationNumber;

  OtaReservationCreate({
    required super.propertyId,
    required super.guestId,
    required super.checkInDate,
    required super.checkOutDate,
    required super.adults,
    required super.children,
    super.specialRequests,
    super.internalNotes,
    required super.advanceAmount,
    required super.rooms,
    required this.otaId,
    required this.otaBookingId,
    this.otaConfirmationNumber,
  });

  @override
  Map<String, dynamic> toJson() => {
    ...toBaseJson(),
    'source': 'OTA',
    'status': 'Confirmed',
    'ota_id': otaId,
    'ota_booking_id': otaBookingId,
    if (otaConfirmationNumber != null) 'ota_confirmation_number': otaConfirmationNumber,
  };
}

class CorporateReservationCreate extends BaseReservationCreate {
  final String corporateId;
  final String? corporateContractRate;
  final String? corporateVoucherNumber;

  CorporateReservationCreate({
    required super.propertyId,
    required super.guestId,
    required super.checkInDate,
    required super.checkOutDate,
    required super.adults,
    required super.children,
    super.specialRequests,
    super.internalNotes,
    required super.advanceAmount,
    required super.rooms,
    required this.corporateId,
    this.corporateContractRate,
    this.corporateVoucherNumber,
  });

  @override
  Map<String, dynamic> toJson() => {
    ...toBaseJson(),
    'source': 'Corporate',
    'status': 'Confirmed',
    'corporate_id': corporateId,
    if (corporateContractRate != null) 'corporate_contract_rate': corporateContractRate,
    if (corporateVoucherNumber != null) 'corporate_voucher_number': corporateVoucherNumber,
  };
}

class TravelAgentReservationCreate extends BaseReservationCreate {
  final String travelAgentId;

  TravelAgentReservationCreate({
    required super.propertyId,
    required super.guestId,
    required super.checkInDate,
    required super.checkOutDate,
    required super.adults,
    required super.children,
    super.specialRequests,
    super.internalNotes,
    required super.advanceAmount,
    required super.rooms,
    required this.travelAgentId,
  });

  @override
  Map<String, dynamic> toJson() => {
    ...toBaseJson(),
    'source': 'TravelAgent',
    'status': 'Confirmed',
    'travel_agent_id': travelAgentId,
  };
}

class GroupReservationCreate extends BaseReservationCreate {
  final String groupBookingId;
  final String? groupRoomNumber;
  final String? groupRateOverride;

  GroupReservationCreate({
    required super.propertyId,
    required super.guestId,
    required super.checkInDate,
    required super.checkOutDate,
    required super.adults,
    required super.children,
    super.specialRequests,
    super.internalNotes,
    required super.advanceAmount,
    required super.rooms,
    required this.groupBookingId,
    this.groupRoomNumber,
    this.groupRateOverride,
  });

  @override
  Map<String, dynamic> toJson() => {
    ...toBaseJson(),
    'source': 'Group',
    'status': 'Confirmed',
    'group_booking_id': groupBookingId,
    if (groupRoomNumber != null) 'group_room_number': groupRoomNumber,
    if (groupRateOverride != null) 'group_rate_override': groupRateOverride,
  };
}

class RepeatGuestReservationCreate extends BaseReservationCreate {
  RepeatGuestReservationCreate({
    required super.propertyId,
    required super.guestId,
    required super.checkInDate,
    required super.checkOutDate,
    required super.adults,
    required super.children,
    super.specialRequests,
    super.internalNotes,
    required super.advanceAmount,
    required super.rooms,
  });

  @override
  Map<String, dynamic> toJson() => {
    ...toBaseJson(),
    'source': 'RepeatGuest',
    'status': 'Confirmed',
  };
}

/// Check-in/out models

class CheckInRequest {
  final String roomId;
  final CheckInIdDocument idDocument;
  final List<Map<String, dynamic>> accompanyingGuests;
  final String depositAmount;
  final String paymentMode; // Cash, Card, UPI

  CheckInRequest({
    required this.roomId,
    required this.idDocument,
    required this.accompanyingGuests,
    required this.depositAmount,
    required this.paymentMode,
  });

  Map<String, dynamic> toJson() => {
    'room_id': roomId,
    'id_document': idDocument.toJson(),
    'accompanying_guests': accompanyingGuests,
    'deposit_amount': depositAmount,
    'payment_mode': paymentMode,
  };
}

class CheckInIdDocument {
  final String idType;
  final String idNumber;
  final String? documentUrl;
  final Map<String, dynamic> cformData;

  CheckInIdDocument({
    required this.idType,
    required this.idNumber,
    this.documentUrl,
    required this.cformData,
  });

  Map<String, dynamic> toJson() => {
    'id_type': idType,
    'id_number': idNumber,
    if (documentUrl != null) 'document_url': documentUrl,
    'cform_data': cformData,
  };
}

class RoomTransferRequest {
  final String newRoomId;
  final String reason;

  RoomTransferRequest({required this.newRoomId, required this.reason});

  Map<String, dynamic> toJson() => {'new_room_id': newRoomId, 'reason': reason};
}

class StayExtensionRequest {
  final String newCheckOutDate;

  StayExtensionRequest({required this.newCheckOutDate});

  Map<String, dynamic> toJson() => {'new_check_out_date': newCheckOutDate};
}

class RestaurantRoomPostingRequest {
  final String propertyId;
  final String roomNumber;
  final String restaurantOrderId;
  final String outletName;
  final String description;
  final String amount;
  final String cgst;
  final String sgst;

  RestaurantRoomPostingRequest({
    required this.propertyId,
    required this.roomNumber,
    required this.restaurantOrderId,
    required this.outletName,
    required this.description,
    required this.amount,
    required this.cgst,
    required this.sgst,
  });

  Map<String, dynamic> toJson() => {
    'property_id': propertyId,
    'room_number': roomNumber,
    'restaurant_order_id': restaurantOrderId,
    'outlet_name': outletName,
    'description': description,
    'amount': amount,
    'cgst': cgst,
    'sgst': sgst,
  };
}

class CheckoutSettlementRequest {
  final String amount;
  final String mode; // Cash, Card, UPI, Bank Transfer, Khata
  final String? referenceNo;

  CheckoutSettlementRequest({
    required this.amount,
    required this.mode,
    this.referenceNo,
  });

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'mode': mode,
    if (referenceNo != null) 'reference_no': referenceNo,
  };
}

/// Corporate/TA/OTA/Group models

class HotelCorporate {
  final String id;
  final String propertyId;
  final String name;
  final String code;
  final String? gstin;
  final String? contactPerson;
  final String? phone;
  final String? email;
  final String? address;
  final String creditLimit;
  final String paymentTerms; // NET_15, NET_30, NET_45, NET_60
  final String discountPercentage;
  final bool isActive;

  const HotelCorporate({
    required this.id,
    required this.propertyId,
    required this.name,
    required this.code,
    this.gstin,
    this.contactPerson,
    this.phone,
    this.email,
    this.address,
    required this.creditLimit,
    required this.paymentTerms,
    required this.discountPercentage,
    required this.isActive,
  });

  factory HotelCorporate.fromJson(Map<String, dynamic> json) {
    return HotelCorporate(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      gstin: json['gstin']?.toString(),
      contactPerson: json['contact_person']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      address: json['address']?.toString(),
      creditLimit: json['credit_limit']?.toString() ?? '0.00',
      paymentTerms: json['payment_terms']?.toString() ?? 'NET_30',
      discountPercentage: json['discount_percentage']?.toString() ?? '0.00',
      isActive: json['is_active'] != false,
    );
  }
}

class CorporateCreateRequest {
  final String propertyId;
  final String name;
  final String code;
  final String? gstin;
  final String? contactPerson;
  final String? phone;
  final String? email;
  final String? address;
  final String creditLimit;
  final String paymentTerms;
  final String discountPercentage;

  CorporateCreateRequest({
    required this.propertyId,
    required this.name,
    required this.code,
    this.gstin,
    this.contactPerson,
    this.phone,
    this.email,
    this.address,
    required this.creditLimit,
    required this.paymentTerms,
    required this.discountPercentage,
  });

  Map<String, dynamic> toJson() => {
    'property_id': propertyId,
    'name': name,
    'code': code,
    if (gstin != null) 'gstin': gstin,
    if (contactPerson != null) 'contact_person': contactPerson,
    if (phone != null) 'phone': phone,
    if (email != null) 'email': email,
    if (address != null) 'address': address,
    'credit_limit': creditLimit,
    'payment_terms': paymentTerms,
    'discount_percentage': discountPercentage,
  };
}

/// ============================================================
/// OPERATIONS MODELS (Housekeeping, Room Service, Maintenance)
/// ============================================================

class HousekeepingTask {
  final String id;
  final String propertyId;
  final String roomId;
  final String taskType; // Cleaning, TurnDown, DeepClean, Setup, Inspect
  final String priority; // Low, Medium, High, Urgent
  final String status; // Pending, Assigned, InProgress, Cleaning, Clean, Inspected, Available, Cancelled
  final String? assignedTo;
  final List<Map<String, dynamic>> checklist;
  final List<dynamic> minibarItems;
  final String? damageNotes;
  final String createdAt;
  final String updatedAt;

  const HousekeepingTask({
    required this.id,
    required this.propertyId,
    required this.roomId,
    required this.taskType,
    required this.priority,
    required this.status,
    this.assignedTo,
    required this.checklist,
    required this.minibarItems,
    this.damageNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory HousekeepingTask.fromJson(Map<String, dynamic> json) {
    return HousekeepingTask(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      roomId: json['room_id']?.toString() ?? '',
      taskType: json['task_type']?.toString() ?? 'Cleaning',
      priority: json['priority']?.toString() ?? 'Medium',
      status: json['status']?.toString() ?? 'Pending',
      assignedTo: json['assigned_to']?.toString(),
      checklist: (json['checklist'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      minibarItems: (json['minibar_items'] as List?) ?? [],
      damageNotes: json['damage_notes']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }
}

class HousekeepingTaskCreateRequest {
  final String propertyId;
  final String roomId;
  final String taskType;
  final String priority;
  final String status;
  final String? assignedTo;
  final List<Map<String, dynamic>> checklist;
  final List<dynamic> minibarItems;
  final String? damageNotes;

  HousekeepingTaskCreateRequest({
    required this.propertyId,
    required this.roomId,
    required this.taskType,
    required this.priority,
    required this.status,
    this.assignedTo,
    required this.checklist,
    required this.minibarItems,
    this.damageNotes,
  });

  Map<String, dynamic> toJson() => {
    'property_id': propertyId,
    'room_id': roomId,
    'task_type': taskType,
    'priority': priority,
    'status': status,
    if (assignedTo != null) 'assigned_to': assignedTo,
    'checklist': checklist,
    'minibar_items': minibarItems,
    if (damageNotes != null) 'damage_notes': damageNotes,
  };
}

class HousekeepingStatusUpdateRequest {
  final String status;
  final String? assignedTo;
  final List<Map<String, dynamic>>? checklist;
  final List<dynamic>? minibarItems;
  final String? damageNotes;

  HousekeepingStatusUpdateRequest({
    required this.status,
    this.assignedTo,
    this.checklist,
    this.minibarItems,
    this.damageNotes,
  });

  Map<String, dynamic> toJson() => {
    'status': status,
    if (assignedTo != null) 'assigned_to': assignedTo,
    if (checklist != null) 'checklist': checklist,
    if (minibarItems != null) 'minibar_items': minibarItems,
    if (damageNotes != null) 'damage_notes': damageNotes,
  };
}

class RoomServiceOrder {
  final String id;
  final String propertyId;
  final String roomId;
  final String folioId;
  final String guestId;
  final String serviceType; // Food, Beverage, MiniBar, Laundry, Other
  final List<Map<String, dynamic>> items;
  final String totalAmount;
  final String status; // Pending, Confirmed, Preparing, Ready, Delivered, Cancelled
  final String? specialInstructions;
  final bool postedToFolio;
  final String createdAt;

  const RoomServiceOrder({
    required this.id,
    required this.propertyId,
    required this.roomId,
    required this.folioId,
    required this.guestId,
    required this.serviceType,
    required this.items,
    required this.totalAmount,
    required this.status,
    this.specialInstructions,
    required this.postedToFolio,
    required this.createdAt,
  });

  factory RoomServiceOrder.fromJson(Map<String, dynamic> json) {
    return RoomServiceOrder(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      roomId: json['room_id']?.toString() ?? '',
      folioId: json['folio_id']?.toString() ?? '',
      guestId: json['guest_id']?.toString() ?? '',
      serviceType: json['service_type']?.toString() ?? 'Food',
      items: (json['items'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      totalAmount: json['total_amount']?.toString() ?? '0.00',
      status: json['status']?.toString() ?? 'Pending',
      specialInstructions: json['special_instructions']?.toString(),
      postedToFolio: json['posted_to_folio'] == true,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class RoomServiceOrderCreateRequest {
  final String propertyId;
  final String roomId;
  final String folioId;
  final String guestId;
  final String serviceType;
  final List<Map<String, dynamic>> items;
  final String totalAmount;
  final String status;
  final String? specialInstructions;

  RoomServiceOrderCreateRequest({
    required this.propertyId,
    required this.roomId,
    required this.folioId,
    required this.guestId,
    required this.serviceType,
    required this.items,
    required this.totalAmount,
    required this.status,
    this.specialInstructions,
  });

  Map<String, dynamic> toJson() => {
    'property_id': propertyId,
    'room_id': roomId,
    'folio_id': folioId,
    'guest_id': guestId,
    'service_type': serviceType,
    'items': items,
    'total_amount': totalAmount,
    'status': status,
    if (specialInstructions != null) 'special_instructions': specialInstructions,
  };
}

class RoomServiceStatusUpdateRequest {
  final String status;
  final String? assignedTo;

  RoomServiceStatusUpdateRequest({required this.status, this.assignedTo});

  Map<String, dynamic> toJson() => {
    'status': status,
    if (assignedTo != null) 'assigned_to': assignedTo,
  };
}

class MaintenanceTicket {
  final String id;
  final String propertyId;
  final String? roomId;
  final String title;
  final String description;
  final String priority; // Low, Medium, High, Critical
  final String status; // Open, InProgress, Approved, Completed, Rejected
  final bool blocksRoom;
  final String? cost;
  final String? assignedTo;
  final String createdAt;

  const MaintenanceTicket({
    required this.id,
    required this.propertyId,
    this.roomId,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.blocksRoom,
    this.cost,
    this.assignedTo,
    required this.createdAt,
  });

  factory MaintenanceTicket.fromJson(Map<String, dynamic> json) {
    return MaintenanceTicket(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      roomId: json['room_id']?.toString(),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      priority: json['priority']?.toString() ?? 'Medium',
      status: json['status']?.toString() ?? 'Open',
      blocksRoom: json['blocks_room'] == true,
      cost: json['cost']?.toString(),
      assignedTo: json['assigned_to']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class MaintenanceTicketCreateRequest {
  final String propertyId;
  final String? roomId;
  final String title;
  final String description;
  final String priority;
  final String status;
  final bool blocksRoom;
  final String? assignedTo;

  MaintenanceTicketCreateRequest({
    required this.propertyId,
    this.roomId,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.blocksRoom,
    this.assignedTo,
  });

  Map<String, dynamic> toJson() => {
    'property_id': propertyId,
    if (roomId != null) 'room_id': roomId,
    'title': title,
    'description': description,
    'priority': priority,
    'status': status,
    'blocks_room': blocksRoom,
    if (assignedTo != null) 'assigned_to': assignedTo,
  };
}

class MaintenanceStatusUpdateRequest {
  final String status;
  final String? cost;
  final String? assignedTo;

  MaintenanceStatusUpdateRequest({required this.status, this.cost, this.assignedTo});

  Map<String, dynamic> toJson() => {
    'status': status,
    if (cost != null) 'cost': cost,
    if (assignedTo != null) 'assigned_to': assignedTo,
  };
}

/// ============================================================
/// STAFF MODELS
/// ============================================================

class StaffAssignRequest {
  final String name;
  final String phone;
  final String email;
  final String? password;

  StaffAssignRequest({
    required this.name,
    required this.phone,
    required this.email,
    this.password,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'email': email,
    if (password != null) 'password': password,
  };
}

/// ============================================================
/// WEBSOCKET EVENTS
/// ============================================================

enum FrontDeskWsEvent {
  roomStatusUpdated,
  roomServiceUpdated,
  maintenanceUpdated;

  static FrontDeskWsEvent? fromString(String s) {
    return values.firstWhere(
      (e) => e.name.toLowerCase().replaceAll('_', '.') == s.toLowerCase(),
      orElse: () => throw ArgumentError('Unknown event: $s'),
    );
  }
}

class WsRoomStatusUpdate {
  final String roomId;
  final String status;

  WsRoomStatusUpdate({required this.roomId, required this.status});

  factory WsRoomStatusUpdate.fromJson(Map<String, dynamic> json) {
    return WsRoomStatusUpdate(
      roomId: json['room_id']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}

class WsRoomServiceUpdate {
  final String orderId;
  final String status;

  WsRoomServiceUpdate({required this.orderId, required this.status});

  factory WsRoomServiceUpdate.fromJson(Map<String, dynamic> json) {
    return WsRoomServiceUpdate(
      orderId: json['order_id']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}

class WsMaintenanceUpdate {
  final String ticketId;
  final String status;

  WsMaintenanceUpdate({required this.ticketId, required this.status});

  factory WsMaintenanceUpdate.fromJson(Map<String, dynamic> json) {
    return WsMaintenanceUpdate(
      ticketId: json['ticket_id']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}

class WsEvent {
  final FrontDeskWsEvent event;
  final dynamic payload;

  WsEvent({required this.event, required this.payload});

  factory WsEvent.fromJson(Map<String, dynamic> json) {
    final eventStr = json['event']?.toString() ?? '';
    final event = FrontDeskWsEvent.values.firstWhere(
      (e) => e.name == eventStr.toLowerCase().replaceAll('.', '_'),
      orElse: () => throw ArgumentError('Unknown event: $eventStr'),
    );

    dynamic payload;
    switch (event) {
      case FrontDeskWsEvent.roomStatusUpdated:
        payload = WsRoomStatusUpdate.fromJson(json);
        break;
      case FrontDeskWsEvent.roomServiceUpdated:
        payload = WsRoomServiceUpdate.fromJson(json);
        break;
      case FrontDeskWsEvent.maintenanceUpdated:
        payload = WsMaintenanceUpdate.fromJson(json);
        break;
    }

    return WsEvent(event: event, payload: payload);
  }
}