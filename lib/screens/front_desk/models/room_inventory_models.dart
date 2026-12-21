/// Room Inventory Models (Floors, Categories, Rooms, Rate Plans)
library;

import 'package:material_ui/material_ui.dart';

class HotelFloorItem {
  final String id;
  final int floorNumber;
  final String name;
  final String? description;
  final bool isActive;

  const HotelFloorItem({
    required this.id,
    required this.floorNumber,
    required this.name,
    this.description,
    required this.isActive,
  });

  factory HotelFloorItem.fromJson(Map<String, dynamic> json) {
    return HotelFloorItem(
      id: json['id']?.toString() ?? '',
      floorNumber: (json['floor_number'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      isActive: json['is_active'] != false,
    );
  }
}

class RoomCategoryResponse {
  final String id;
  final String name;
  final String basePrice;
  final int maxAdults;
  final int maxChildren;
  final int standardOccupancy;
  final String extraBedCharge;
  final List<String> amenities;
  final List<String> photos;

  const RoomCategoryResponse({
    required this.id,
    required this.name,
    required this.basePrice,
    required this.maxAdults,
    required this.maxChildren,
    required this.standardOccupancy,
    required this.extraBedCharge,
    required this.amenities,
    required this.photos,
  });

  factory RoomCategoryResponse.fromJson(Map<String, dynamic> json) {
    return RoomCategoryResponse(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      basePrice: json['base_price']?.toString() ?? '0.00',
      maxAdults: (json['max_adults'] as num?)?.toInt() ?? 2,
      maxChildren: (json['max_children'] as num?)?.toInt() ?? 1,
      standardOccupancy: (json['standard_occupancy'] as num?)?.toInt() ?? 2,
      extraBedCharge: json['extra_bed_charge']?.toString() ?? '0.00',
      amenities:
          (json['amenities'] as List?)?.map((e) => e.toString()).toList() ?? [],
      photos:
          (json['photos'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}

class RoomResponse {
  final String id;
  final String roomNumber;
  final int floorNumber;
  final String floorId;
  final String categoryId;
  final String bedConfig;
  final String status;
  final bool isActive;
  final List<String> amenities;
  final List<String> photos;

  const RoomResponse({
    required this.id,
    required this.roomNumber,
    required this.floorNumber,
    required this.floorId,
    required this.categoryId,
    required this.bedConfig,
    required this.status,
    required this.isActive,
    required this.amenities,
    required this.photos,
  });

  factory RoomResponse.fromJson(Map<String, dynamic> json) {
    return RoomResponse(
      id: json['id']?.toString() ?? '',
      roomNumber: json['room_number']?.toString() ?? '',
      floorNumber: (json['floor_number'] as num?)?.toInt() ?? 0,
      floorId: json['floor_id']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      bedConfig: json['bed_config']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Available',
      isActive: json['is_active'] != false,
      amenities:
          (json['amenities'] as List?)?.map((e) => e.toString()).toList() ?? [],
      photos:
          (json['photos'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'available':
      case 'clean':
        return const Color(0xFF16A34A);
      case 'occupied':
        return const Color(0xFF2563EB);
      case 'reserved':
        return const Color(0xFF7C3AED);
      case 'dirty':
        return const Color(0xFFD97706);
      case 'cleaning':
        return const Color(0xFF8B5CF6);
      case 'inspected':
        return const Color(0xFF06B6D4);
      case 'outoforder':
      case 'out_of_order':
      case 'maintenance':
        return const Color(0xFFDC2626);
      case 'blocked':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF64748B);
    }
  }
}

class PricingPlanResponse {
  final String id;
  final String planCode;
  final String name;
  final String? description;
  final double price;
  final double? offerPrice;
  final String currency;
  final String billingCycle;
  final List<String> features;
  final bool isActive;

  const PricingPlanResponse({
    required this.id,
    required this.planCode,
    required this.name,
    this.description,
    required this.price,
    this.offerPrice,
    required this.currency,
    required this.billingCycle,
    required this.features,
    required this.isActive,
  });

  factory PricingPlanResponse.fromJson(Map<String, dynamic> json) {
    return PricingPlanResponse(
      id: json['id']?.toString() ?? '',
      planCode: json['plan_code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      offerPrice: (json['offer_price'] as num?)?.toDouble(),
      currency: json['currency']?.toString() ?? 'INR',
      billingCycle: json['billing_cycle']?.toString() ?? 'MONTHLY',
      features:
          (json['features'] as List?)?.map((e) => e.toString()).toList() ?? [],
      isActive: json['is_active'] != false,
    );
  }
}
