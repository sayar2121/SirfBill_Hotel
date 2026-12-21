/// Check-in/out models
library;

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

/// Corporate models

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
