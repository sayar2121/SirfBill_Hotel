import '../../../config/api_constants.dart';

const List<String> defaultRoomAmenities = [
  'Bed', 'Mattress', 'Pillow', 'Bedsheet', 'Blanket', 'Bedside Table',
  'Wardrobe', 'Clothes Hangers', 'Dressing Mirror', 'Chair', 'Table',
  'Curtains', 'Dustbin', 'Air Conditioner', 'Ceiling Fan', 'Television',
  'TV Remote', 'Wi-Fi', 'Telephone', 'Electric Kettle', 'Tea Cups',
  'Drinking Glasses', 'Bottled Water', 'Attached Bathroom', 'Western Toilet',
  'Wash Basin', 'Shower', 'Hot Water', 'Bath Soap', 'Shampoo', 'Hand Wash',
  'Toilet Paper', 'Bath Towel', 'Hand Towel', 'Bathroom Mirror',
  'Toilet Brush', 'Room Slippers', 'Laundry Bag', 'Luggage Rack', 'Reading Light',
];

class RoomCategoryItem {
  final String id;
  final String tenantId;
  final String propertyId;
  final String? buildingId;
  final String name;
  final double basePrice;
  final int maxAdults;
  final int maxChildren;
  final int standardOccupancy;
  final double extraBedCharge;
  final List<String> amenities;
  final List<String> photos;
  final String? createdAt;
  final String? updatedAt;

  const RoomCategoryItem({
    required this.id,
    this.tenantId = '',
    required this.propertyId,
    this.buildingId,
    required this.name,
    required this.basePrice,
    this.maxAdults = 2,
    this.maxChildren = 1,
    this.standardOccupancy = 2,
    this.extraBedCharge = 0.0,
    this.amenities = const [],
    this.photos = const [],
    this.createdAt,
    this.updatedAt,
  });

  static double _parseDecimal(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
    }
    return const [];
  }

  factory RoomCategoryItem.fromJson(Map<String, dynamic> json) {
    final rawBuildingId = json['building_id']?.toString().trim();
    return RoomCategoryItem(
      id: json['id']?.toString() ?? '',
      tenantId: json['tenant_id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      buildingId: (rawBuildingId == null || rawBuildingId.isEmpty) ? null : rawBuildingId,
      name: json['name']?.toString() ?? '',
      basePrice: _parseDecimal(json['base_price']),
      maxAdults: (json['max_adults'] as num?)?.toInt() ?? 2,
      maxChildren: (json['max_children'] as num?)?.toInt() ?? 1,
      standardOccupancy: (json['standard_occupancy'] as num?)?.toInt() ?? 2,
      extraBedCharge: _parseDecimal(json['extra_bed_charge']),
      amenities: _parseStringList(json['amenities']),
      photos: _parseStringList(json['photos']),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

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
}

class HotelAmenityItem {
  final String id;
  final String name;
  final String category;
  final String? icon;
  final String? description;
  final bool isActive;

  const HotelAmenityItem({
    required this.id,
    required this.name,
    this.category = 'Room',
    this.icon,
    this.description,
    this.isActive = true,
  });

  factory HotelAmenityItem.fromJson(Map<String, dynamic> json) {
    return HotelAmenityItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Room',
      icon: json['icon']?.toString(),
      description: json['description']?.toString(),
      isActive: json['is_active'] != false,
    );
  }
}
