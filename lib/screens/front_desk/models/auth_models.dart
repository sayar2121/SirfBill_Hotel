/// Authentication & User Models
library;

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
      amenities:
          (building['amenities'] as List?)?.map((e) => e.toString()).toList() ??
              [],
      isActive: building['is_active'] != false,
      profileImageUrl: building['profile_image_url']?.toString(),
      photos:
          (building['photos'] as List?)?.map((e) => e.toString()).toList() ??
              [],
      logins: loginsMap.map(
        (key, value) => MapEntry(
            key, BuildingLogin.fromJson(value as Map<String, dynamic>)),
      ),
    );
  }
}
