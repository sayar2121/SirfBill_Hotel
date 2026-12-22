import '../../../config/api_constants.dart';
import '../../front_desk/models/front_desk_booking_models.dart';

class BanquetStats {
  final int totalHalls;
  final int upcomingEvents;
  final double advanceCollected;
  final double pendingSettlement;

  const BanquetStats({
    this.totalHalls = 0,
    this.upcomingEvents = 0,
    this.advanceCollected = 0,
    this.pendingSettlement = 0,
  });

  factory BanquetStats.fromJson(Map<String, dynamic> json) {
    return BanquetStats(
      totalHalls: (json['total_halls'] as num?)?.toInt() ?? 0,
      upcomingEvents: (json['upcoming_events'] as num?)?.toInt() ?? 0,
      advanceCollected: double.tryParse((json['advance_collected'] ?? '0').toString()) ?? 0,
      pendingSettlement: double.tryParse((json['pending_settlement'] ?? '0').toString()) ?? 0,
    );
  }
}

class BanquetHall {
  final String id;
  final String propertyId;
  final String? buildingId;
  final String buildingName;
  final String name;
  final String hallType;
  final int? floorNumber;
  final int capacity;
  final double baseRent;
  final Map<String, Map<String, double>> pricingByEventType;
  final List<String> amenities;
  final List<String> photos;
  final double? areaSqft;
  final String dimensions;
  final int? theaterCapacity;
  final int? banquetCapacity;
  final bool cateringIncluded;
  final bool isOutdoor;
  final int? parkingSlots;
  final String description;
  final bool isActive;
  final String status;
  final String manualStatus;
  final String? nextBookingDate;
  final Map<String, double>? suggestedPricing;

  const BanquetHall({
    required this.id,
    this.propertyId = '',
    this.buildingId,
    this.buildingName = '',
    required this.name,
    this.hallType = 'Banquet Hall',
    this.floorNumber,
    this.capacity = 100,
    this.baseRent = 0,
    this.pricingByEventType = const {},
    this.amenities = const [],
    this.photos = const [],
    this.areaSqft,
    this.dimensions = '',
    this.theaterCapacity,
    this.banquetCapacity,
    this.cateringIncluded = false,
    this.isOutdoor = false,
    this.parkingSlots,
    this.description = '',
    this.isActive = true,
    this.status = 'Available',
    this.manualStatus = 'Available',
    this.nextBookingDate,
    this.suggestedPricing,
  });

  static String fullPhotoUrl(String rawPath) {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) return trimmed;
    final base = ApiConstants.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$base$path';
  }

  static Map<String, double> _numMap(Map raw) {
    final out = <String, double>{};
    raw.forEach((k, v) {
      final parsed = double.tryParse(v?.toString() ?? '');
      if (parsed != null) out[k.toString()] = parsed;
    });
    return out;
  }

  factory BanquetHall.fromJson(Map<String, dynamic> json) {
    final rawPricing = json['pricing_by_event_type'];
    final pricing = <String, Map<String, double>>{};
    if (rawPricing is Map) {
      rawPricing.forEach((k, v) {
        if (v is Map) pricing[k.toString()] = _numMap(v);
      });
    }
    final rawSuggested = json['suggested_pricing'];
    final suggested = rawSuggested is Map ? _numMap(rawSuggested) : null;
    final rawAm = json['amenities'];
    final rawPhotos = json['photos'];
    return BanquetHall(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      buildingId: json['building_id']?.toString(),
      buildingName: (json['building_name'] ?? '').toString(),
      name: (json['name'] ?? 'Hall').toString(),
      hallType: (json['hall_type'] ?? 'Banquet Hall').toString(),
      floorNumber: (json['floor_number'] as num?)?.toInt(),
      capacity: (json['capacity'] as num?)?.toInt() ?? 100,
      baseRent: double.tryParse((json['base_rent'] ?? '0').toString()) ?? 0,
      pricingByEventType: pricing,
      amenities: rawAm is List ? rawAm.map((e) => e.toString()).toList() : const [],
      photos: rawPhotos is List ? rawPhotos.map((e) => e.toString()).toList() : const [],
      areaSqft: json['area_sqft'] != null ? double.tryParse(json['area_sqft'].toString()) : null,
      dimensions: (json['dimensions'] ?? '').toString(),
      theaterCapacity: (json['theater_capacity'] as num?)?.toInt(),
      banquetCapacity: (json['banquet_capacity'] as num?)?.toInt(),
      cateringIncluded: json['catering_included'] == true,
      isOutdoor: json['is_outdoor'] == true,
      parkingSlots: (json['parking_slots'] as num?)?.toInt(),
      description: (json['description'] ?? '').toString(),
      isActive: json['is_active'] != false,
      status: (json['status'] ?? (json['is_active'] == false ? 'Inactive' : 'Available')).toString(),
      manualStatus: (json['manual_status'] ?? 'Available').toString(),
      nextBookingDate: json['next_booking_date']?.toString(),
      suggestedPricing: suggested,
    );
  }
}

class BanquetPackage {
  final String id;
  final String propertyId;
  final String? buildingId;
  final String name;
  final String category;
  final String? eventType;
  final double price;
  final String unit;
  final String description;
  final bool isActive;

  const BanquetPackage({
    required this.id,
    this.propertyId = '',
    this.buildingId,
    required this.name,
    this.category = 'Catering',
    this.eventType,
    this.price = 0,
    this.unit = 'flat',
    this.description = '',
    this.isActive = true,
  });

  factory BanquetPackage.fromJson(Map<String, dynamic> json) {
    return BanquetPackage(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      buildingId: json['building_id']?.toString(),
      name: (json['name'] ?? 'Package').toString(),
      category: (json['category'] ?? 'Catering').toString(),
      eventType: json['event_type']?.toString(),
      price: double.tryParse((json['price'] ?? '0').toString()) ?? 0,
      unit: (json['unit'] ?? 'flat').toString(),
      description: (json['description'] ?? '').toString(),
      isActive: json['is_active'] != false,
    );
  }
}

class BanquetPayment {
  final String id;
  final double amount;
  final String mode;
  final String referenceNo;
  final String createdAt;

  const BanquetPayment({
    required this.id,
    required this.amount,
    this.mode = 'Cash',
    this.referenceNo = '',
    this.createdAt = '',
  });

  factory BanquetPayment.fromJson(Map<String, dynamic> json) {
    return BanquetPayment(
      id: json['id']?.toString() ?? '',
      amount: double.tryParse((json['amount'] ?? '0').toString()) ?? 0,
      mode: (json['mode'] ?? 'Cash').toString(),
      referenceNo: (json['reference_no'] ?? '').toString(),
      createdAt: (json['paid_at'] ?? json['created_at'] ?? '').toString(),
    );
  }
}

class BanquetBooking {
  final String id;
  final String propertyId;
  final String? buildingId;
  final String buildingName;
  final String hallId;
  final String hallName;
  final String bookingCode;
  final String eventTitle;
  final String eventType;
  final String clientName;
  final String clientPhone;
  final String clientEmail;
  final String eventDate;
  final String eventEndDate;
  final int daysCount;
  final String startTime;
  final String endTime;
  final int expectedGuests;
  final double hallRent;
  final double cateringAmount;
  final double decorationAmount;
  final double additionalServices;
  final double discountAmount;
  final double discountPercentage;
  final double taxAmount;
  final double totalQuotation;
  final double advancePaid;
  final double balanceDue;
  final String paymentStatus;
  final String status;
  final String notes;
  final List<GuestIdDocument> clientDocuments;
  final String? receiptUrl;
  final List<BanquetPayment> payments;

  const BanquetBooking({
    required this.id,
    this.propertyId = '',
    this.buildingId,
    this.buildingName = '',
    this.hallId = '',
    this.hallName = '',
    this.bookingCode = '',
    this.eventTitle = '',
    this.eventType = 'Wedding',
    this.clientName = '',
    this.clientPhone = '',
    this.clientEmail = '',
    this.eventDate = '',
    this.eventEndDate = '',
    this.daysCount = 1,
    this.startTime = '',
    this.endTime = '',
    this.expectedGuests = 50,
    this.hallRent = 0,
    this.cateringAmount = 0,
    this.decorationAmount = 0,
    this.additionalServices = 0,
    this.discountAmount = 0,
    this.discountPercentage = 0,
    this.taxAmount = 0,
    this.totalQuotation = 0,
    this.advancePaid = 0,
    this.balanceDue = 0,
    this.paymentStatus = 'Pending',
    this.status = 'Quoted',
    this.notes = '',
    this.clientDocuments = const [],
    this.receiptUrl,
    this.payments = const [],
  });

  String get fullReceiptUrl {
    final raw = receiptUrl?.trim() ?? '';
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    final base = ApiConstants.baseUrl.replaceAll(RegExp(r'/+$'), '');
    return '$base${raw.startsWith('/') ? raw : '/$raw'}';
  }

  factory BanquetBooking.fromJson(Map<String, dynamic> json) {
    final rawPay = json['payments'];
    final pays = rawPay is List
        ? rawPay.whereType<Map<String, dynamic>>().map(BanquetPayment.fromJson).toList()
        : const <BanquetPayment>[];
    final rawDocs = json['client_documents'];
    final docs = rawDocs is List
        ? rawDocs.whereType<Map<String, dynamic>>().map(GuestIdDocument.fromJson).toList()
        : const <GuestIdDocument>[];
    double d(String k) => double.tryParse((json[k] ?? '0').toString()) ?? 0;
    return BanquetBooking(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      buildingId: json['building_id']?.toString(),
      buildingName: (json['building_name'] ?? '').toString(),
      hallId: json['hall_id']?.toString() ?? '',
      hallName: (json['hall_name'] ?? '').toString(),
      bookingCode: (json['booking_code'] ?? '').toString(),
      eventTitle: (json['event_title'] ?? '').toString(),
      eventType: (json['event_type'] ?? 'Wedding').toString(),
      clientName: (json['client_name'] ?? '').toString(),
      clientPhone: (json['client_phone'] ?? '').toString(),
      clientEmail: (json['client_email'] ?? '').toString(),
      eventDate: (json['event_date'] ?? '').toString().split('T').first,
      eventEndDate: (json['event_end_date'] ?? json['event_date'] ?? '').toString().split('T').first,
      daysCount: (json['days_count'] as num?)?.toInt() ?? 1,
      startTime: (json['start_time'] ?? '').toString(),
      endTime: (json['end_time'] ?? '').toString(),
      expectedGuests: (json['expected_guests'] as num?)?.toInt() ?? 50,
      hallRent: d('hall_rent'),
      cateringAmount: d('catering_amount'),
      decorationAmount: d('decoration_amount'),
      additionalServices: d('additional_services'),
      discountAmount: d('discount_amount'),
      discountPercentage: d('discount_percentage'),
      taxAmount: d('tax_amount'),
      totalQuotation: d('total_quotation'),
      advancePaid: d('advance_paid'),
      balanceDue: d('balance_due'),
      paymentStatus: (json['payment_status'] ?? 'Pending').toString(),
      status: (json['status'] ?? 'Quoted').toString(),
      notes: (json['notes'] ?? '').toString(),
      clientDocuments: docs,
      receiptUrl: json['receipt_url']?.toString(),
      payments: pays,
    );
  }
}
