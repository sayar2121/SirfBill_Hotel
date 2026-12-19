import 'package:flutter/material.dart';

Color roomStatusColor(String status) {
  return switch (status.trim().toLowerCase()) {
    'available' || 'clean' || 'inspected' => const Color(0xFF16A34A),
    'occupied' => const Color(0xFF2563EB),
    'reserved' => const Color(0xFF7C3AED),
    'dirty' => const Color(0xFFD97706),
    'maintenance' || 'out of order' => const Color(0xFFDC2626),
    _ => const Color(0xFF64748B),
  };
}

class HotelRoomItem {
  final String id;
  final String tenantId;
  final String propertyId;
  final String buildingId;
  final String buildingName;
  final String floorId;
  final int floorNumber;
  final String floorName;
  final String categoryId;
  final String categoryName;
  final String roomNumber;
  final String status;
  final String bedConfig;
  final List<String> amenities;
  final List<String> photos;
  final bool isActive;

  const HotelRoomItem({
    required this.id,
    this.tenantId = '',
    this.propertyId = '',
    required this.buildingId,
    this.buildingName = '',
    this.floorId = '',
    this.floorNumber = 0,
    this.floorName = '',
    this.categoryId = '',
    this.categoryName = 'Uncategorized',
    required this.roomNumber,
    this.status = 'Available',
    this.bedConfig = 'Queen',
    this.amenities = const [],
    this.photos = const [],
    this.isActive = true,
  });

  HotelRoomItem copyWith({
    String? categoryId,
    String? categoryName,
    String? roomNumber,
    String? status,
    String? bedConfig,
    List<String>? amenities,
    bool? isActive,
  }) {
    return HotelRoomItem(
      id: id,
      tenantId: tenantId,
      propertyId: propertyId,
      buildingId: buildingId,
      buildingName: buildingName,
      floorId: floorId,
      floorNumber: floorNumber,
      floorName: floorName,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      roomNumber: roomNumber ?? this.roomNumber,
      status: status ?? this.status,
      bedConfig: bedConfig ?? this.bedConfig,
      amenities: amenities ?? this.amenities,
      photos: photos,
      isActive: isActive ?? this.isActive,
    );
  }
}
