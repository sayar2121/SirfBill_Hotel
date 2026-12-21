import '../../../config/api_constants.dart';

class GuestIdDocument {
  final String idType;
  final String idNumber;
  final String customDetails;
  final String? documentUrl;

  const GuestIdDocument({
    required this.idType,
    required this.idNumber,
    this.customDetails = '',
    this.documentUrl,
  });

  factory GuestIdDocument.fromJson(Map<String, dynamic> json) {
    return GuestIdDocument(
      idType: (json['id_type'] ?? 'ID').toString(),
      idNumber: (json['id_number'] ?? '').toString(),
      customDetails: (json['custom_details'] ?? '').toString(),
      documentUrl: json['document_url']?.toString(),
    );
  }

  String get maskedNumber {
    final trimmed = idNumber.trim();
    if (trimmed.length <= 4) return trimmed;
    return '••••${trimmed.substring(trimmed.length - 4)}';
  }
}

class GuestProfileItem {
  final String id;
  final String fullName;
  final String phone;
  final String email;
  final String address;
  final String country;
  final String category;
  final String guestCode;
  final int loyaltyPoints;
  final List<GuestIdDocument> idDocuments;

  const GuestProfileItem({
    required this.id,
    required this.fullName,
    this.phone = '',
    this.email = '',
    this.address = '',
    this.country = 'India',
    this.category = 'Regular',
    this.guestCode = '',
    this.loyaltyPoints = 0,
    this.idDocuments = const [],
  });

  factory GuestProfileItem.fromJson(Map<String, dynamic> json) {
    final rawDocs = json['id_documents'];
    final docs = rawDocs is List
        ? rawDocs.whereType<Map<String, dynamic>>().map(GuestIdDocument.fromJson).toList()
        : const <GuestIdDocument>[];
    final first = json['first_name']?.toString().trim() ?? '';
    final last = json['last_name']?.toString().trim() ?? '';
    final combined = '$first $last'.trim();
    final name = (json['full_name']?.toString().trim().isNotEmpty == true)
        ? json['full_name'].toString().trim()
        : (combined.isNotEmpty ? combined : (json['name']?.toString() ?? 'Guest'));

    return GuestProfileItem(
      id: json['id']?.toString() ?? '',
      fullName: name,
      phone: (json['phone'] ?? json['mobile'] ?? '').toString(),
      email: json['email']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      country: (json['country']?.toString().trim().isNotEmpty == true) ? json['country'].toString().trim() : 'India',
      category: (json['category']?.toString().trim().isNotEmpty == true) ? json['category'].toString().trim() : 'Regular',
      guestCode: json['guest_code']?.toString() ?? '',
      loyaltyPoints: (json['loyalty_points'] as num?)?.toInt() ?? 0,
      idDocuments: docs,
    );
  }
}

class AvailableRoomOption {
  final String id;
  final String roomNumber;
  final String floorId;
  final int floorNumber;
  final String buildingId;
  final String categoryId;
  final String categoryName;
  final double basePrice;
  final double? defaultBasePrice;
  final String? appliedRuleName;
  final String bedConfig;
  final String status;
  final String? reservedUntil;
  final List<String> amenities;
  final List<String> photos;

  const AvailableRoomOption({
    required this.id,
    required this.roomNumber,
    this.floorId = '',
    this.floorNumber = 0,
    this.buildingId = '',
    required this.categoryId,
    required this.categoryName,
    required this.basePrice,
    this.defaultBasePrice,
    this.appliedRuleName,
    this.bedConfig = 'Queen',
    this.status = 'Available',
    this.reservedUntil,
    this.amenities = const [],
    this.photos = const [],
  });

  AvailableRoomOption copyWith({String? status, String? reservedUntil}) {
    return AvailableRoomOption(
      id: id,
      roomNumber: roomNumber,
      floorId: floorId,
      floorNumber: floorNumber,
      buildingId: buildingId,
      categoryId: categoryId,
      categoryName: categoryName,
      basePrice: basePrice,
      defaultBasePrice: defaultBasePrice,
      appliedRuleName: appliedRuleName,
      bedConfig: bedConfig,
      status: status ?? this.status,
      reservedUntil: reservedUntil ?? this.reservedUntil,
      amenities: amenities,
      photos: photos,
    );
  }

  factory AvailableRoomOption.fromJson(Map<String, dynamic> json) {
    final rawAmenities = json['amenities'];
    final rawPhotos = json['photos'];
    final rawRule = json['applied_pricing_rule'];
    final ruleName = rawRule is Map ? rawRule['name']?.toString() : null;
    final effective = double.tryParse((json['effective_rate'] ?? json['base_price'] ?? '0').toString()) ?? 0.0;
    final defPrice = json['default_base_price'] != null
        ? double.tryParse(json['default_base_price'].toString())
        : null;
    return AvailableRoomOption(
      id: json['id']?.toString() ?? '',
      roomNumber: json['room_number']?.toString() ?? '',
      floorId: json['floor_id']?.toString() ?? '',
      floorNumber: (json['floor_number'] as num?)?.toInt() ?? 0,
      buildingId: json['building_id']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      categoryName: json['category_name']?.toString() ?? 'Standard',
      basePrice: effective,
      defaultBasePrice: defPrice,
      appliedRuleName: ruleName,
      bedConfig: json['bed_config']?.toString() ?? 'Queen',
      status: json['status']?.toString() ?? 'Available',
      reservedUntil: json['reserved_until']?.toString(),
      amenities: rawAmenities is List ? rawAmenities.map((e) => e.toString()).toList() : const [],
      photos: rawPhotos is List ? rawPhotos.map((e) => e.toString()).toList() : const [],
    );
  }
}

class BookingReceiptRoom {
  final String roomNumber;
  final String categoryName;
  final double nightlyRate;
  final double discountAmount;
  final bool isComplimentary;
  final double? defaultBasePrice;
  final String? pricingRuleId;
  final String? pricingRuleName;
  final double? pricingAdjustmentAmount;

  const BookingReceiptRoom({
    required this.roomNumber,
    required this.categoryName,
    required this.nightlyRate,
    required this.discountAmount,
    required this.isComplimentary,
    this.defaultBasePrice,
    this.pricingRuleId,
    this.pricingRuleName,
    this.pricingAdjustmentAmount,
  });

  factory BookingReceiptRoom.fromJson(Map<String, dynamic> json) {
    return BookingReceiptRoom(
      roomNumber: json['room_number']?.toString() ?? '',
      categoryName: json['category_name']?.toString() ?? '',
      nightlyRate: double.tryParse((json['nightly_rate'] ?? '0').toString()) ?? 0,
      discountAmount: double.tryParse((json['discount_amount'] ?? '0').toString()) ?? 0,
      isComplimentary: json['is_complimentary'] == true,
      defaultBasePrice: json['default_base_price'] != null
          ? double.tryParse(json['default_base_price'].toString())
          : null,
      pricingRuleId: json['pricing_rule_id']?.toString(),
      pricingRuleName: json['pricing_rule_name']?.toString(),
      pricingAdjustmentAmount: json['pricing_adjustment_amount'] != null
          ? double.tryParse(json['pricing_adjustment_amount'].toString())
          : null,
    );
  }
}

class BookingReceiptPayment {
  final String id;
  final double amount;
  final String mode;
  final String? referenceNo;
  final String? createdAt;

  const BookingReceiptPayment({
    required this.id,
    required this.amount,
    required this.mode,
    this.referenceNo,
    this.createdAt,
  });

  factory BookingReceiptPayment.fromJson(Map<String, dynamic> json) {
    return BookingReceiptPayment(
      id: json['id']?.toString() ?? '',
      amount: double.tryParse((json['amount'] ?? '0').toString()) ?? 0,
      mode: json['mode']?.toString() ?? 'Cash',
      referenceNo: json['reference_no']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}

class BookingReceiptData {
  final String bookingCode;
  final String folioNumber;
  final String guestName;
  final String guestPhone;
  final String checkInDate;
  final String checkOutDate;
  final int nights;
  final List<BookingReceiptRoom> rooms;
  final double totalCharges;
  final double totalTaxes;
  final double totalPayments;
  final double balanceDue;
  final String paymentStatus;
  final List<BookingReceiptPayment> payments;

  const BookingReceiptData({
    required this.bookingCode,
    required this.folioNumber,
    required this.guestName,
    required this.guestPhone,
    required this.checkInDate,
    required this.checkOutDate,
    required this.nights,
    required this.rooms,
    required this.totalCharges,
    required this.totalTaxes,
    required this.totalPayments,
    required this.balanceDue,
    required this.paymentStatus,
    required this.payments,
  });

  factory BookingReceiptData.fromJson(Map<String, dynamic> json) {
    final rawRooms = json['rooms'];
    final rawPayments = json['payments'];
    return BookingReceiptData(
      bookingCode: json['booking_code']?.toString() ?? '',
      folioNumber: json['folio_number']?.toString() ?? '',
      guestName: json['guest_name']?.toString() ?? '',
      guestPhone: json['guest_phone']?.toString() ?? '',
      checkInDate: json['check_in_date']?.toString() ?? '',
      checkOutDate: json['check_out_date']?.toString() ?? '',
      nights: (json['nights'] as num?)?.toInt() ?? 1,
      rooms: rawRooms is List
          ? rawRooms.whereType<Map<String, dynamic>>().map(BookingReceiptRoom.fromJson).toList()
          : const [],
      totalCharges: double.tryParse((json['total_charges'] ?? '0').toString()) ?? 0,
      totalTaxes: double.tryParse((json['total_taxes'] ?? '0').toString()) ?? 0,
      totalPayments: double.tryParse((json['total_payments'] ?? '0').toString()) ?? 0,
      balanceDue: double.tryParse((json['balance_due'] ?? '0').toString()) ?? 0,
      paymentStatus: json['payment_status']?.toString() ?? 'Unpaid',
      payments: rawPayments is List
          ? rawPayments.whereType<Map<String, dynamic>>().map(BookingReceiptPayment.fromJson).toList()
          : const [],
    );
  }
}

class FrontDeskBookingResult {
  final String reservationId;
  final String folioId;
  final String folioNumber;
  final double totalCharges;
  final double advancePaid;
  final double balanceDue;
  final String paymentStatus;
  final String receiptUrl;
  final BookingReceiptData receipt;

  const FrontDeskBookingResult({
    required this.reservationId,
    required this.folioId,
    required this.folioNumber,
    required this.totalCharges,
    required this.advancePaid,
    required this.balanceDue,
    required this.paymentStatus,
    required this.receiptUrl,
    required this.receipt,
  });

  String get fullReceiptUrl {
    final trimmed = receiptUrl.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) return trimmed;
    final base = ApiConstants.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$base$path';
  }

  factory FrontDeskBookingResult.fromJson(
    Map<String, dynamic> json, {
    String fallbackReservationId = '',
  }) {
    final resMap = json['reservation'] is Map ? json['reservation'] as Map : const {};
    final receiptMap = json['receipt'] is Map<String, dynamic>
        ? json['receipt'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return FrontDeskBookingResult(
      reservationId: resMap['id']?.toString() ?? json['reservation_id']?.toString() ?? fallbackReservationId,
      folioId: json['folio_id']?.toString() ?? '',
      folioNumber: json['folio_number']?.toString() ?? receiptMap['folio_number']?.toString() ?? '',
      totalCharges: double.tryParse((json['total_charges'] ?? receiptMap['total_charges'] ?? '0').toString()) ?? 0,
      advancePaid: double.tryParse((json['advance_paid'] ?? json['total_payments'] ?? receiptMap['total_payments'] ?? '0').toString()) ?? 0,
      balanceDue: double.tryParse((json['balance_due'] ?? receiptMap['balance_due'] ?? '0').toString()) ?? 0,
      paymentStatus: json['payment_status']?.toString() ?? receiptMap['payment_status']?.toString() ?? 'Unpaid',
      receiptUrl: json['receipt_url']?.toString() ?? '',
      receipt: BookingReceiptData.fromJson(receiptMap),
    );
  }
}
