import 'dart:convert';

class HotelPropertySummary {
  final String id;
  final String name;
  final String? code;
  final String address;
  final String? city;
  final String? state;
  final String? phone;
  final String? email;
  final bool isActive;
  final String? createdAt;
  final String? adminLoginId;

  const HotelPropertySummary({
    required this.id,
    required this.name,
    this.code,
    this.address = '',
    this.city,
    this.state,
    this.phone,
    this.email,
    this.isActive = true,
    this.createdAt,
    this.adminLoginId,
  });

  factory HotelPropertySummary.fromJson(Map<String, dynamic> json) {
    return HotelPropertySummary(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString(),
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      isActive: json['is_active'] != false,
      createdAt: json['created_at']?.toString(),
      adminLoginId: json['admin_login_id']?.toString(),
    );
  }
}

class HotelPropertyDetails {
  final String id;
  final String tenantId;
  final String name;
  final String code;
  final String address;
  final String city;
  final String state;
  final String gstin;
  final String phone;
  final String email;
  final String checkInTime;
  final String checkOutTime;
  final Map<String, dynamic> cformConfig;
  final Map<String, dynamic> taxConfig;
  final Map<String, dynamic> cancellationPolicy;
  final bool isActive;
  final String? createdAt;
  final String? adminLoginId;
  final int buildingsCount;
  final int roomsCount;

  const HotelPropertyDetails({
    required this.id,
    this.tenantId = '',
    required this.name,
    this.code = '',
    this.address = '',
    this.city = '',
    this.state = '',
    this.gstin = '',
    this.phone = '',
    this.email = '',
    this.checkInTime = '14:00',
    this.checkOutTime = '11:00',
    this.cformConfig = const {},
    this.taxConfig = const {},
    this.cancellationPolicy = const {},
    this.isActive = true,
    this.createdAt,
    this.adminLoginId,
    this.buildingsCount = 0,
    this.roomsCount = 0,
  });

  static Map<String, dynamic> _parseMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return const {};
  }

  factory HotelPropertyDetails.fromFullDetailsJson(
    Map<String, dynamic> fullJson, {
    String? adminLoginId,
  }) {
    final p = fullJson['property'] is Map<String, dynamic>
        ? fullJson['property'] as Map<String, dynamic>
        : fullJson;
    final buildings = fullJson['buildings'];
    final rooms = fullJson['rooms'];
    return HotelPropertyDetails(
      id: p['id']?.toString() ?? '',
      tenantId: p['tenant_id']?.toString() ?? '',
      name: p['name']?.toString() ?? '',
      code: p['code']?.toString() ?? '',
      address: p['address']?.toString() ?? '',
      city: p['city']?.toString() ?? '',
      state: p['state']?.toString() ?? '',
      gstin: p['gstin']?.toString() ?? '',
      phone: p['phone']?.toString() ?? '',
      email: p['email']?.toString() ?? '',
      checkInTime: (p['check_in_time']?.toString().trim().isNotEmpty == true)
          ? p['check_in_time'].toString().trim()
          : '14:00',
      checkOutTime: (p['check_out_time']?.toString().trim().isNotEmpty == true)
          ? p['check_out_time'].toString().trim()
          : '11:00',
      cformConfig: _parseMap(p['cform_config']),
      taxConfig: _parseMap(p['tax_config']),
      cancellationPolicy: _parseMap(p['cancellation_policy']),
      isActive: p['is_active'] != false,
      createdAt: p['created_at']?.toString(),
      adminLoginId: p['admin_login_id']?.toString() ?? adminLoginId,
      buildingsCount: buildings is List ? buildings.length : 0,
      roomsCount: rooms is List ? rooms.length : 0,
    );
  }

  HotelPropertyDetails applyPatch(Map<String, dynamic> patch) {
    return HotelPropertyDetails(
      id: id,
      tenantId: tenantId,
      name: patch.containsKey('name') ? (patch['name']?.toString() ?? name) : name,
      code: patch.containsKey('code') ? (patch['code']?.toString() ?? '') : code,
      address: patch.containsKey('address') ? (patch['address']?.toString() ?? address) : address,
      city: patch.containsKey('city') ? (patch['city']?.toString() ?? '') : city,
      state: patch.containsKey('state') ? (patch['state']?.toString() ?? '') : state,
      gstin: patch.containsKey('gstin') ? (patch['gstin']?.toString() ?? '') : gstin,
      phone: patch.containsKey('phone') ? (patch['phone']?.toString() ?? '') : phone,
      email: patch.containsKey('email') ? (patch['email']?.toString() ?? '') : email,
      checkInTime: patch.containsKey('check_in_time') ? (patch['check_in_time']?.toString() ?? checkInTime) : checkInTime,
      checkOutTime: patch.containsKey('check_out_time') ? (patch['check_out_time']?.toString() ?? checkOutTime) : checkOutTime,
      cformConfig: patch.containsKey('cform_config') ? _parseMap(patch['cform_config']) : cformConfig,
      taxConfig: patch.containsKey('tax_config') ? _parseMap(patch['tax_config']) : taxConfig,
      cancellationPolicy: patch.containsKey('cancellation_policy') ? _parseMap(patch['cancellation_policy']) : cancellationPolicy,
      isActive: patch.containsKey('is_active') ? (patch['is_active'] == true) : isActive,
      createdAt: createdAt,
      adminLoginId: adminLoginId,
      buildingsCount: buildingsCount,
      roomsCount: roomsCount,
    );
  }
}
