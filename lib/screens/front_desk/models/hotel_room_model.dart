import 'package:material_ui/material_ui.dart';
import '../../../config/api_constants.dart';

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
  final double basePrice;
  final int maxAdults;
  final int maxChildren;
  final double extraBedCharge;
  final String roomNumber;
  final String status;
  final String bedConfig;
  final List<String> amenities;
  final List<String> photos;
  final List<String> categoryPhotos;
  final bool isActive;
  final bool isReserved;
  final String? nextReservationDate;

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
    this.basePrice = 0,
    this.maxAdults = 2,
    this.maxChildren = 1,
    this.extraBedCharge = 0,
    required this.roomNumber,
    this.status = 'Available',
    this.bedConfig = 'Queen',
    this.amenities = const [],
    this.photos = const [],
    this.categoryPhotos = const [],
    this.isActive = true,
    this.isReserved = false,
    this.nextReservationDate,
  });

  static String fullPhotoUrl(String rawPath) {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final base = ApiConstants.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$base$path';
  }

  HotelRoomItem copyWith({
    String? categoryId,
    String? categoryName,
    String? roomNumber,
    String? status,
    String? bedConfig,
    List<String>? amenities,
    List<String>? photos,
    List<String>? categoryPhotos,
    bool? isActive,
    bool? isReserved,
    String? nextReservationDate,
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
      basePrice: basePrice,
      maxAdults: maxAdults,
      maxChildren: maxChildren,
      extraBedCharge: extraBedCharge,
      roomNumber: roomNumber ?? this.roomNumber,
      status: status ?? this.status,
      bedConfig: bedConfig ?? this.bedConfig,
      amenities: amenities ?? this.amenities,
      photos: photos ?? this.photos,
      categoryPhotos: categoryPhotos ?? this.categoryPhotos,
      isActive: isActive ?? this.isActive,
      isReserved: isReserved ?? this.isReserved,
      nextReservationDate: nextReservationDate ?? this.nextReservationDate,
    );
  }
}
