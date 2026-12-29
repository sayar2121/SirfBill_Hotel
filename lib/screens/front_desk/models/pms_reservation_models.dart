import 'package:material_ui/material_ui.dart';

const List<String> pmsBookingSources = [
  'WalkIn',
  'Phone',
  'Website',
  'OTA',
  'Corporate',
  'TravelAgent',
  'Group',
  'RepeatGuest',
];

const List<String> pmsReservationStatuses = [
  'Confirmed',
  'Tentative',
  'CheckedIn',
  'CheckedOut',
  'Cancelled',
  'NoShow',
];

Color reservationStatusColor(String status) {
  return switch (status.trim().toLowerCase()) {
    'confirmed' => const Color(0xFF0284C7),
    'tentative' => const Color(0xFFD97706),
    'checkedin' || 'checked_in' => const Color(0xFF16A34A),
    'checkedout' || 'checked_out' => const Color(0xFF64748B),
    'cancelled' || 'noshow' || 'no_show' => const Color(0xFFDC2626),
    _ => const Color(0xFF1E3A8A),
  };
}

class PmsGuestOption {
  final String id;
  final String name;
  final String phone;
  final String email;

  const PmsGuestOption({
    required this.id,
    required this.name,
    this.phone = '',
    this.email = '',
  });

  factory PmsGuestOption.fromJson(Map<String, dynamic> json) {
    final full = json['full_name']?.toString().trim();
    final first = json['first_name']?.toString().trim() ?? '';
    final last = json['last_name']?.toString().trim() ?? '';
    final combined = '$first $last'.trim();
    final resolvedName = (full != null && full.isNotEmpty)
        ? full
        : (combined.isNotEmpty ? combined : (json['name']?.toString() ?? 'Guest'));
    return PmsGuestOption(
      id: json['id']?.toString() ?? '',
      name: resolvedName,
      phone: json['phone']?.toString() ?? json['mobile']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }
}

class PmsPartnerOption {
  final String id;
  final String name;
  final String code;
  final bool isActive;
  final double commissionPct;
  final int totalRooms;
  final int currentReservations;
  final String? checkInDate;
  final String? checkOutDate;
  final String? contactPerson;
  final String? phone;

  const PmsPartnerOption({
    required this.id,
    required this.name,
    this.code = '',
    this.isActive = true,
    this.commissionPct = 0,
    this.totalRooms = 0,
    this.currentReservations = 0,
    this.checkInDate,
    this.checkOutDate,
    this.contactPerson,
    this.phone,
  });

  factory PmsPartnerOption.fromJson(Map<String, dynamic> json) {
    return PmsPartnerOption(
      id: json['id']?.toString() ?? '',
      name: (json['name'] ?? json['group_name'] ?? json['company_name'] ?? 'Unnamed').toString(),
      code: (json['code'] ?? json['group_code'] ?? '').toString(),
      isActive: json['is_active'] != false,
      commissionPct: double.tryParse((json['commission_percentage'] ?? json['commission_rate'] ?? '0').toString()) ?? 0,
      totalRooms: (json['total_rooms'] as num?)?.toInt() ?? 0,
      currentReservations: (json['current_reservations'] as num?)?.toInt() ?? 0,
      checkInDate: json['check_in_date']?.toString(),
      checkOutDate: json['check_out_date']?.toString(),
      contactPerson: json['contact_person']?.toString(),
      phone: json['phone']?.toString(),
    );
  }
}

class PmsReservationSummary {
  final String id;
  final String bookingCode;
  final String propertyId;
  final String guestId;
  final String guestName;
  final String source;
  final String status;
  final String checkInDate;
  final String checkOutDate;
  final int nights;
  final int adults;
  final int children;
  final double totalAmount;
  final double advanceAmount;
  final String? roomNumber;
  final String? roomId;
  final String? specialRequests;

  const PmsReservationSummary({
    required this.id,
    required this.bookingCode,
    this.propertyId = '',
    this.guestId = '',
    this.guestName = 'Guest',
    this.source = 'WalkIn',
    this.status = 'Confirmed',
    required this.checkInDate,
    required this.checkOutDate,
    this.nights = 1,
    this.adults = 1,
    this.children = 0,
    this.totalAmount = 0,
    this.advanceAmount = 0,
    this.roomNumber,
    this.roomId,
    this.specialRequests,
  });

  factory PmsReservationSummary.fromJson(Map<String, dynamic> json) {
    final res = json['reservation'] is Map<String, dynamic>
        ? json['reservation'] as Map<String, dynamic>
        : json;
    final guest = json['guest'] is Map ? json['guest'] as Map : const {};
    String firstNonEmpty(List<dynamic> candidates, String fallback) {
      for (final c in candidates) {
        final s = c?.toString().trim() ?? '';
        if (s.isNotEmpty && s.toLowerCase() != 'null') return s;
      }
      return fallback;
    }

    final guestName = firstNonEmpty(
      [res['guest_name'], guest['full_name'], guest['name'], res['caller_name']],
      'Guest',
    );
    final rawRooms = res['rooms'];
    final firstRoom = rawRooms is List && rawRooms.isNotEmpty && rawRooms.first is Map
        ? rawRooms.first as Map
        : const {};
    return PmsReservationSummary(
      id: res['id']?.toString() ?? '',
      bookingCode: res['booking_code']?.toString() ?? '',
      propertyId: res['property_id']?.toString() ?? '',
      guestId: res['guest_id']?.toString() ?? '',
      guestName: guestName,
      source: res['source']?.toString() ?? 'WalkIn',
      status: res['status']?.toString() ?? 'Confirmed',
      checkInDate: (res['check_in_date']?.toString() ?? '').split('T').first,
      checkOutDate: (res['check_out_date']?.toString() ?? '').split('T').first,
      nights: (res['nights'] as num?)?.toInt() ?? 1,
      adults: (res['adults'] as num?)?.toInt() ?? 1,
      children: (res['children'] as num?)?.toInt() ?? 0,
      totalAmount: double.tryParse((res['total_amount'] ?? res['total_estimated_charges'] ?? '0').toString()) ?? 0,
      advanceAmount: double.tryParse((res['advance_amount'] ?? '0').toString()) ?? 0,
      roomNumber: (res['room_number'] ?? firstRoom['room_number'])?.toString(),
      roomId: (res['room_id'] ?? firstRoom['room_id'])?.toString(),
      specialRequests: res['special_requests']?.toString(),
    );
  }
}

class PmsReservationFullDetails {
  final PmsReservationSummary summary;
  final Map<String, dynamic> rawReservation;
  final Map<String, dynamic>? guest;
  final Map<String, dynamic>? partner;
  final String? partnerType;
  final List<Map<String, dynamic>> rooms;
  final Map<String, dynamic>? folio;
  final List<Map<String, dynamic>> folioItems;
  final List<Map<String, dynamic>> folioPayments;
  final List<Map<String, dynamic>> housekeepingNotes;
  final List<Map<String, dynamic>> lostAndFound;

  const PmsReservationFullDetails({
    required this.summary,
    required this.rawReservation,
    this.guest,
    this.partner,
    this.partnerType,
    this.rooms = const [],
    this.folio,
    this.folioItems = const [],
    this.folioPayments = const [],
    this.housekeepingNotes = const [],
    this.lostAndFound = const [],
  });

  factory PmsReservationFullDetails.fromJson(Map<String, dynamic> json) {
    final res = json['reservation'] is Map<String, dynamic>
        ? json['reservation'] as Map<String, dynamic>
        : json;
    Map<String, dynamic>? partner;
    String? partnerType;
    for (final entry in const [
      ('corporate', 'Corporate'),
      ('travel_agent', 'Travel Agent'),
      ('ota', 'OTA'),
      ('group_booking', 'Group Booking'),
    ]) {
      if (json[entry.$1] is Map<String, dynamic>) {
        partner = json[entry.$1] as Map<String, dynamic>;
        partnerType = entry.$2;
        break;
      }
    }
    final rawRooms = json['rooms'];
    final rooms = rawRooms is List
        ? rawRooms.whereType<Map<String, dynamic>>().toList()
        : const <Map<String, dynamic>>[];

    List<Map<String, dynamic>> mapList(dynamic v) =>
        v is List ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : const [];

    return PmsReservationFullDetails(
      summary: PmsReservationSummary.fromJson(json),
      rawReservation: res,
      guest: json['guest'] is Map<String, dynamic> ? json['guest'] as Map<String, dynamic> : null,
      partner: partner,
      partnerType: partnerType,
      rooms: rooms,
      folio: json['folio'] is Map<String, dynamic> ? json['folio'] as Map<String, dynamic> : null,
      folioItems: mapList(json['folio_items']),
      folioPayments: mapList(json['folio_payments']),
      housekeepingNotes: mapList(json['housekeeping_notes']),
      lostAndFound: mapList(json['lost_and_found']),
    );
  }
}

class PmsSourceAnalyticsItem {
  final String source;
  final int count;
  final double revenue;

  const PmsSourceAnalyticsItem({
    required this.source,
    required this.count,
    required this.revenue,
  });

  factory PmsSourceAnalyticsItem.fromJson(Map<String, dynamic> json) {
    return PmsSourceAnalyticsItem(
      source: (json['source'] ?? 'Unknown').toString(),
      count: (json['count'] ?? json['bookings'] ?? json['total'] as num?)?.toInt() ?? 0,
      revenue: double.tryParse((json['revenue'] ?? json['total_revenue'] ?? json['amount'] ?? '0').toString()) ?? 0,
    );
  }
}
