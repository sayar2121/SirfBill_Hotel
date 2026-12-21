/// Reservation Create Requests
library;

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

  Map<String, dynamic> toJson() =>
      {...toBaseJson(), 'source': 'WalkIn', 'status': 'Confirmed'};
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

  Map<String, dynamic> toJson() => {
        ...toBaseJson(),
        'source': 'OTA',
        'status': 'Confirmed',
        'ota_id': otaId,
        'ota_booking_id': otaBookingId,
        if (otaConfirmationNumber != null)
          'ota_confirmation_number': otaConfirmationNumber,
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

  Map<String, dynamic> toJson() => {
        ...toBaseJson(),
        'source': 'Corporate',
        'status': 'Confirmed',
        'corporate_id': corporateId,
        if (corporateContractRate != null)
          'corporate_contract_rate': corporateContractRate,
        if (corporateVoucherNumber != null)
          'corporate_voucher_number': corporateVoucherNumber,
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

  Map<String, dynamic> toJson() => {
        ...toBaseJson(),
        'source': 'RepeatGuest',
        'status': 'Confirmed',
      };
}
