class BuildingRoleLogin {
  final String keyName;
  final String userId;
  final String loginId;
  final String? password;
  final String role;
  final String? name;

  const BuildingRoleLogin({
    required this.keyName,
    required this.userId,
    required this.loginId,
    this.password,
    required this.role,
    this.name,
  });

  factory BuildingRoleLogin.fromEntry(String keyName, Map<String, dynamic> json) {
    return BuildingRoleLogin(
      keyName: keyName,
      userId: json['user_id']?.toString() ?? '',
      loginId: json['login_id']?.toString() ?? '',
      password: json['password']?.toString(),
      role: json['role']?.toString() ?? keyName,
      name: json['name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key_name': keyName,
      'user_id': userId,
      'login_id': loginId,
      if (password != null) 'password': password,
      'role': role,
      if (name != null) 'name': name,
    };
  }
}

class DepartmentUserItem {
  final String role;
  final String userId;
  final String loginId;
  final String name;
  final bool isActive;
  final String status;
  final String? createdAt;
  final String? password;

  const DepartmentUserItem({
    required this.role,
    required this.userId,
    required this.loginId,
    required this.name,
    required this.isActive,
    required this.status,
    this.createdAt,
    this.password,
  });

  factory DepartmentUserItem.fromEntry(String roleKey, Map<String, dynamic> json) {
    return DepartmentUserItem(
      role: json['role']?.toString() ?? roleKey,
      userId: json['user_id']?.toString() ?? '',
      loginId: json['login_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      isActive: json['is_active'] != false,
      status: json['status']?.toString() ?? (json['user_id'] != null ? 'active' : 'not_created'),
      createdAt: json['created_at']?.toString(),
      password: (json['password'] ?? json['new_password'])?.toString(),
    );
  }

  DepartmentUserItem copyWith({
    String? name,
    bool? isActive,
    String? status,
    String? password,
    String? loginId,
    String? userId,
  }) {
    return DepartmentUserItem(
      role: role,
      userId: userId ?? this.userId,
      loginId: loginId ?? this.loginId,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
      status: status ?? this.status,
      createdAt: createdAt,
      password: password ?? this.password,
    );
  }
}

class HotelBuilding {
  final String id;
  final String propertyId;
  final String? tenantId;
  final String name;
  final String code;
  final String tradeLicenceNo;
  final String gstNo;
  final String fireLicenceNo;
  final String description;
  final int totalFloors;
  final String address;
  final List<String> amenities;
  final bool hasElevator;
  final bool hasParking;
  final bool isActive;
  final bool isMain;
  final String? gstCertificateFile;
  final String? fireLicenceFile;
  final String? tradeLicenceFile;
  final String? profileImageUrl;
  final List<String> photos;
  final String? createdAt;
  final List<BuildingRoleLogin> logins;

  const HotelBuilding({
    required this.id,
    required this.propertyId,
    this.tenantId,
    required this.name,
    required this.code,
    this.tradeLicenceNo = '',
    this.gstNo = '',
    this.fireLicenceNo = '',
    this.description = '',
    this.totalFloors = 1,
    this.address = '',
    this.amenities = const [],
    this.hasElevator = true,
    this.hasParking = false,
    this.isActive = true,
    this.isMain = false,
    this.gstCertificateFile,
    this.fireLicenceFile,
    this.tradeLicenceFile,
    this.profileImageUrl,
    this.photos = const [],
    this.createdAt,
    this.logins = const [],
  });

  static List<BuildingRoleLogin> parseLogins(dynamic rawLogins) {
    if (rawLogins is! Map<String, dynamic>) return const [];
    final list = <BuildingRoleLogin>[];
    for (final entry in rawLogins.entries) {
      if (entry.value is Map<String, dynamic>) {
        list.add(BuildingRoleLogin.fromEntry(entry.key, entry.value as Map<String, dynamic>));
      }
    }
    return list;
  }

  factory HotelBuilding.fromJson(Map<String, dynamic> json, {String? fallbackPropertyId}) {
    final rawAmenities = json['amenities'];
    final amenitiesList = rawAmenities is List
        ? rawAmenities.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];
    final rawPhotos = json['photos'];
    final photosList = rawPhotos is List
        ? rawPhotos.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];

    return HotelBuilding(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? fallbackPropertyId ?? '',
      tenantId: json['tenant_id']?.toString(),
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      tradeLicenceNo: json['trade_licence_no']?.toString() ?? '',
      gstNo: json['gst_no']?.toString() ?? '',
      fireLicenceNo: json['fire_licence_no']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      totalFloors: (json['total_floors'] as num?)?.toInt() ?? 1,
      address: json['address']?.toString() ?? '',
      amenities: amenitiesList,
      hasElevator: json['has_elevator'] != false,
      hasParking: json['has_parking'] == true,
      isActive: json['is_active'] != false,
      isMain: json['is_main'] == true,
      gstCertificateFile: json['gst_certificate_file']?.toString(),
      fireLicenceFile: json['fire_licence_file']?.toString(),
      tradeLicenceFile: json['trade_licence_file']?.toString(),
      profileImageUrl: json['profile_image_url']?.toString(),
      photos: photosList,
      createdAt: json['created_at']?.toString(),
      logins: parseLogins(json['logins']),
    );
  }

  HotelBuilding copyWithLicenses({
    String? tradeLicenceFile,
    String? gstCertificateFile,
    String? fireLicenceFile,
    String? tradeLicenceNo,
    String? gstNo,
    String? fireLicenceNo,
  }) {
    return HotelBuilding(
      id: id,
      propertyId: propertyId,
      tenantId: tenantId,
      name: name,
      code: code,
      tradeLicenceNo: tradeLicenceNo ?? this.tradeLicenceNo,
      gstNo: gstNo ?? this.gstNo,
      fireLicenceNo: fireLicenceNo ?? this.fireLicenceNo,
      description: description,
      totalFloors: totalFloors,
      address: address,
      amenities: amenities,
      hasElevator: hasElevator,
      hasParking: hasParking,
      isActive: isActive,
      isMain: isMain,
      gstCertificateFile: gstCertificateFile ?? this.gstCertificateFile,
      fireLicenceFile: fireLicenceFile ?? this.fireLicenceFile,
      tradeLicenceFile: tradeLicenceFile ?? this.tradeLicenceFile,
      profileImageUrl: profileImageUrl,
      photos: photos,
      createdAt: createdAt,
      logins: logins,
    );
  }

  HotelBuilding copyWithMain(bool main) {
    return HotelBuilding(
      id: id,
      propertyId: propertyId,
      tenantId: tenantId,
      name: name,
      code: code,
      tradeLicenceNo: tradeLicenceNo,
      gstNo: gstNo,
      fireLicenceNo: fireLicenceNo,
      description: description,
      totalFloors: totalFloors,
      address: address,
      amenities: amenities,
      hasElevator: hasElevator,
      hasParking: hasParking,
      isActive: isActive,
      isMain: main,
      gstCertificateFile: gstCertificateFile,
      fireLicenceFile: fireLicenceFile,
      tradeLicenceFile: tradeLicenceFile,
      profileImageUrl: profileImageUrl,
      photos: photos,
      createdAt: createdAt,
      logins: logins,
    );
  }
}

class CreateBuildingResult {
  final HotelBuilding building;
  final List<BuildingRoleLogin> logins;

  const CreateBuildingResult({
    required this.building,
    required this.logins,
  });

  factory CreateBuildingResult.fromJson(Map<String, dynamic> json) {
    final buildingMap = json['building'] is Map<String, dynamic>
        ? json['building'] as Map<String, dynamic>
        : json;
    final logins = HotelBuilding.parseLogins(json['logins']);
    return CreateBuildingResult(
      building: HotelBuilding.fromJson(buildingMap).copyWithLogins(logins),
      logins: logins,
    );
  }
}

extension on HotelBuilding {
  HotelBuilding copyWithLogins(List<BuildingRoleLogin> newLogins) {
    return HotelBuilding(
      id: id,
      propertyId: propertyId,
      tenantId: tenantId,
      name: name,
      code: code,
      tradeLicenceNo: tradeLicenceNo,
      gstNo: gstNo,
      fireLicenceNo: fireLicenceNo,
      description: description,
      totalFloors: totalFloors,
      address: address,
      amenities: amenities,
      hasElevator: hasElevator,
      hasParking: hasParking,
      isActive: isActive,
      isMain: isMain,
      gstCertificateFile: gstCertificateFile,
      fireLicenceFile: fireLicenceFile,
      tradeLicenceFile: tradeLicenceFile,
      profileImageUrl: profileImageUrl,
      photos: photos,
      createdAt: createdAt,
      logins: newLogins.isNotEmpty ? newLogins : logins,
    );
  }
}
