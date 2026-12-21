/// Guest Models
library;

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
              ?.map((e) => GuestDocument.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      loyaltyPoints: (json['loyalty_points'] as num?)?.toInt() ?? 0,
      totalSpending: (json['total_spending'] as num?)?.toDouble() ?? 0.0,
      outstandingBalance:
          (json['outstanding_balance'] as num?)?.toDouble() ?? 0.0,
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
        if (idDocuments != null)
          'id_documents': idDocuments!.map((e) => e.toJson()).toList(),
      };
}
