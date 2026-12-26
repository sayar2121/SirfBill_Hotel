import '../../../config/api_constants.dart';

class InventoryStats {
  final int totalItems;
  final int lowStockAlerts;
  final int activeStores;
  final double totalValuation;
  final int expiringSoonCount;

  const InventoryStats({
    this.totalItems = 0,
    this.lowStockAlerts = 0,
    this.activeStores = 0,
    this.totalValuation = 0,
    this.expiringSoonCount = 0,
  });

  factory InventoryStats.fromJson(Map<String, dynamic> j) => InventoryStats(
        totalItems: (j['total_items'] as num?)?.toInt() ?? 0,
        lowStockAlerts: (j['low_stock_alerts'] as num?)?.toInt() ?? 0,
        activeStores: (j['active_stores'] as num?)?.toInt() ?? 0,
        totalValuation: (j['total_valuation'] as num?)?.toDouble() ?? 0,
        expiringSoonCount: (j['expiring_soon_count'] as num?)?.toInt() ?? 0,
      );
}

class InventoryStore {
  final String id;
  final String propertyId;
  final String? buildingId;
  final String name;
  final String code;
  final String department;
  final String? managerName;
  final bool isActive;

  const InventoryStore({
    required this.id,
    this.propertyId = '',
    this.buildingId,
    required this.name,
    this.code = '',
    this.department = 'General',
    this.managerName,
    this.isActive = true,
  });

  factory InventoryStore.fromJson(Map<String, dynamic> j) => InventoryStore(
        id: (j['id'] ?? '').toString(),
        propertyId: (j['property_id'] ?? '').toString(),
        buildingId: j['building_id']?.toString(),
        name: (j['name'] ?? '').toString(),
        code: (j['code'] ?? '').toString(),
        department: (j['department'] ?? 'General').toString(),
        managerName: j['manager_name']?.toString(),
        isActive: j['is_active'] != false,
      );
}

class InventoryUnit {
  final String id;
  final String name;
  final String shortCode;

  const InventoryUnit({required this.id, required this.name, required this.shortCode});

  factory InventoryUnit.fromJson(Map<String, dynamic> j) => InventoryUnit(
        id: (j['id'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        shortCode: (j['short_code'] ?? j['name'] ?? '').toString(),
      );
}

class InventoryCategory {
  final String id;
  final String name;
  final String description;

  const InventoryCategory({required this.id, required this.name, this.description = ''});

  factory InventoryCategory.fromJson(Map<String, dynamic> j) => InventoryCategory(
        id: (j['id'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        description: (j['description'] ?? '').toString(),
      );
}

class InventoryItem {
  final String id;
  final String propertyId;
  final String? storeId;
  final String storeName;
  final String? buildingId;
  final String? buildingName;
  final String? vendorId;
  final String? vendorName;
  final String department;
  final String itemCode;
  final String name;
  final String category;
  final String unit;
  final double currentStock;
  final double minStock;
  final double reorderQty;
  final double unitCost;
  final double valuation;
  final String? hsnCode;
  final double gstRate;
  final String? storageLocation;
  final String? photoUrl;
  final String? notes;
  final String? batchNumber;
  final String? expiryDate;
  final String status;
  final bool isActive;

  const InventoryItem({
    required this.id,
    this.propertyId = '',
    this.storeId,
    this.storeName = 'Main Store',
    this.buildingId,
    this.buildingName,
    this.vendorId,
    this.vendorName,
    this.department = 'General',
    this.itemCode = '',
    required this.name,
    this.category = 'General',
    this.unit = 'Pcs',
    this.currentStock = 0,
    this.minStock = 0,
    this.reorderQty = 0,
    this.unitCost = 0,
    this.valuation = 0,
    this.hsnCode,
    this.gstRate = 0,
    this.storageLocation,
    this.photoUrl,
    this.notes,
    this.batchNumber,
    this.expiryDate,
    this.status = 'In Stock',
    this.isActive = true,
  });

  String get fullPhotoUrl {
    final p = photoUrl ?? '';
    if (p.isEmpty) return '';
    if (p.startsWith('http://') || p.startsWith('https://')) return p;
    return '${ApiConstants.baseUrl}$p';
  }

  factory InventoryItem.fromJson(Map<String, dynamic> j) => InventoryItem(
        id: (j['id'] ?? '').toString(),
        propertyId: (j['property_id'] ?? '').toString(),
        storeId: j['store_id']?.toString(),
        storeName: (j['store_name'] ?? 'Main Store').toString(),
        buildingId: j['building_id']?.toString(),
        buildingName: j['building_name']?.toString(),
        vendorId: j['vendor_id']?.toString(),
        vendorName: j['vendor_name']?.toString(),
        department: (j['department'] ?? 'General').toString(),
        itemCode: (j['item_code'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        category: (j['category'] ?? 'General').toString(),
        unit: (j['unit'] ?? 'Pcs').toString(),
        currentStock: (j['current_stock'] as num?)?.toDouble() ?? 0,
        minStock: (j['min_stock'] as num?)?.toDouble() ?? 0,
        reorderQty: (j['reorder_qty'] as num?)?.toDouble() ?? 0,
        unitCost: (j['unit_cost'] as num?)?.toDouble() ?? 0,
        valuation: (j['valuation'] as num?)?.toDouble() ?? 0,
        hsnCode: j['hsn_code']?.toString(),
        gstRate: (j['gst_rate'] as num?)?.toDouble() ?? 0,
        storageLocation: j['storage_location']?.toString(),
        photoUrl: j['photo_url']?.toString(),
        notes: j['notes']?.toString(),
        batchNumber: j['batch_number']?.toString(),
        expiryDate: j['expiry_date']?.toString(),
        status: (j['status'] ?? 'In Stock').toString(),
        isActive: j['is_active'] != false,
      );
}

class InventoryRecordEntry {
  final String id;
  final String title;
  final String subtitle;
  final String badge;
  final String date;
  final double quantity;
  final double amount;
  final Map<String, dynamic> raw;

  const InventoryRecordEntry({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.badge = '',
    this.date = '',
    this.quantity = 0,
    this.amount = 0,
    this.raw = const {},
  });

  factory InventoryRecordEntry.fromMovement(Map<String, dynamic> j) => InventoryRecordEntry(
        id: (j['id'] ?? '').toString(),
        title: (j['item_name'] ?? j['item_id'] ?? 'Movement').toString(),
        subtitle: '${j['store_name'] ?? ''} ${j['department'] != null ? '• ${j['department']}' : ''} ${j['notes'] ?? ''}'.trim(),
        badge: (j['movement_type'] ?? 'IN').toString(),
        date: (j['created_at'] ?? '').toString().split('T').first,
        quantity: (j['quantity'] as num?)?.toDouble() ?? 0,
        amount: (j['unit_cost'] as num?)?.toDouble() ?? 0,
        raw: j,
      );
}

class InventoryValuationSummary {
  final double totalValuation;
  final List<Map<String, dynamic>> byStore;
  final List<Map<String, dynamic>> byCategory;

  const InventoryValuationSummary({
    this.totalValuation = 0,
    this.byStore = const [],
    this.byCategory = const [],
  });

  factory InventoryValuationSummary.fromJson(Map<String, dynamic> j) => InventoryValuationSummary(
        totalValuation: (j['total_valuation'] as num?)?.toDouble() ?? 0,
        byStore: (j['by_store'] is List) ? (j['by_store'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : const [],
        byCategory: (j['by_category'] is List) ? (j['by_category'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : const [],
      );
}
