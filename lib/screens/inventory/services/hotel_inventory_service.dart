import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../models/hotel_inventory_models.dart';

class HotelInventoryService {
  static final Dio _dio = ApiClient().dio;

  static String extractError(Object e) {
    if (e is DioException) {
      final d = e.response?.data;
      if (d is Map && d['detail'] != null) return d['detail'].toString();
      return e.message ?? 'Request failed';
    }
    return e.toString();
  }

  static List<Map<String, dynamic>> _list(dynamic data) {
    if (data is List) return data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    return const [];
  }

  static Future<InventoryStats> fetchStats(String propertyId, {String? buildingId, String? storeId}) async {
    final res = await _dio.get('/api/hotel/inventory/stats', queryParameters: {
      'property_id': propertyId,
      if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      if (storeId != null && storeId.isNotEmpty) 'store_id': storeId,
    });
    return InventoryStats.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  static Future<List<InventoryStore>> fetchStores(String propertyId, {String? buildingId}) async {
    final res = await _dio.get('/api/hotel/inventory/stores', queryParameters: {
      'property_id': propertyId,
      if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
    });
    return _list(res.data).map(InventoryStore.fromJson).toList();
  }

  static Future<void> createStore(Map<String, dynamic> payload) => _dio.post('/api/hotel/inventory/stores', data: payload);
  static Future<void> updateStore(String id, Map<String, dynamic> payload) => _dio.patch('/api/hotel/inventory/stores/$id', data: payload);
  static Future<void> deleteStore(String id) => _dio.delete('/api/hotel/inventory/stores/$id');

  static Future<List<InventoryUnit>> fetchUnits(String propertyId) async {
    final res = await _dio.get('/api/hotel/inventory/units', queryParameters: {'property_id': propertyId});
    return _list(res.data).map(InventoryUnit.fromJson).toList();
  }

  static Future<void> createUnit(Map<String, dynamic> payload) => _dio.post('/api/hotel/inventory/units', data: payload);
  static Future<void> deleteUnit(String id) => _dio.delete('/api/hotel/inventory/units/$id');

  static Future<List<InventoryCategory>> fetchCategories(String propertyId) async {
    final res = await _dio.get('/api/hotel/inventory/categories', queryParameters: {'property_id': propertyId});
    return _list(res.data).map(InventoryCategory.fromJson).toList();
  }

  static Future<void> createCategory(Map<String, dynamic> payload) => _dio.post('/api/hotel/inventory/categories', data: payload);
  static Future<void> deleteCategory(String id) => _dio.delete('/api/hotel/inventory/categories/$id');

  static Future<List<InventoryItem>> fetchItems(
    String propertyId, {
    String? buildingId,
    String? storeId,
    String? category,
    String? q,
    bool lowStockOnly = false,
  }) async {
    final res = await _dio.get('/api/hotel/inventory/items', queryParameters: {
      'property_id': propertyId,
      if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      if (storeId != null && storeId.isNotEmpty) 'store_id': storeId,
      if (category != null && category.isNotEmpty && category != 'All') 'category': category,
      if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      if (lowStockOnly) 'low_stock_only': true,
    });
    return _list(res.data).map(InventoryItem.fromJson).toList();
  }

  static Future<InventoryItem> createItem(Map<String, dynamic> payload) async {
    final res = await _dio.post('/api/hotel/inventory/items', data: payload);
    return InventoryItem.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  static Future<InventoryItem> uploadItemPhoto(String itemId, Uint8List bytes, String filename) async {
    final form = FormData.fromMap({'file': MultipartFile.fromBytes(bytes, filename: filename)});
    final res = await _dio.post('/api/hotel/inventory/items/$itemId/photo', data: form);
    return InventoryItem.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  static Future<void> updateItem(String id, Map<String, dynamic> payload) => _dio.patch('/api/hotel/inventory/items/$id', data: payload);
  static Future<void> deleteItem(String id) => _dio.delete('/api/hotel/inventory/items/$id');

  static Future<List<Map<String, dynamic>>> fetchMovements(String propertyId, {String? buildingId, String? storeId}) async {
    final res = await _dio.get('/api/hotel/inventory/stock-movements', queryParameters: {
      'property_id': propertyId,
      if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      if (storeId != null && storeId.isNotEmpty) 'store_id': storeId,
    });
    return _list(res.data);
  }

  static Future<void> createMovement(Map<String, dynamic> payload) => _dio.post('/api/hotel/inventory/stock-movements', data: payload);

  static Future<List<Map<String, dynamic>>> fetchTransfers(String propertyId, {String? buildingId}) async =>
      _list((await _dio.get('/api/hotel/inventory/transfers', queryParameters: {
        'property_id': propertyId,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      })).data);
  static Future<void> createTransfer(Map<String, dynamic> payload) => _dio.post('/api/hotel/inventory/transfers', data: payload);
  static Future<void> updateTransferStatus(String id, Map<String, dynamic> payload) =>
      _dio.patch('/api/hotel/inventory/transfers/$id/status', data: payload);

  static Future<List<Map<String, dynamic>>> fetchAdjustments(String propertyId, {String? buildingId}) async =>
      _list((await _dio.get('/api/hotel/inventory/adjustments', queryParameters: {
        'property_id': propertyId,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      })).data);
  static Future<void> createAdjustment(Map<String, dynamic> payload) => _dio.post('/api/hotel/inventory/adjustments', data: payload);

  static Future<List<Map<String, dynamic>>> fetchBatches(String propertyId, {String? buildingId, String? storeId}) async =>
      _list((await _dio.get('/api/hotel/inventory/batches', queryParameters: {
        'property_id': propertyId,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
        if (storeId != null && storeId.isNotEmpty) 'store_id': storeId,
      })).data);
  static Future<void> createBatch(Map<String, dynamic> payload) => _dio.post('/api/hotel/inventory/batches', data: payload);

  static Future<List<InventoryItem>> fetchLowStockAlerts(String propertyId, {String? buildingId, String? storeId}) async {
    final res = await _dio.get('/api/hotel/inventory/alerts/low-stock', queryParameters: {
      'property_id': propertyId,
      if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      if (storeId != null && storeId.isNotEmpty) 'store_id': storeId,
    });
    return _list(res.data).map(InventoryItem.fromJson).toList();
  }

  static Future<List<Map<String, dynamic>>> fetchWastage(String propertyId, {String? buildingId}) async =>
      _list((await _dio.get('/api/hotel/inventory/wastage', queryParameters: {
        'property_id': propertyId,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      })).data);
  static Future<void> createWastage(Map<String, dynamic> payload) => _dio.post('/api/hotel/inventory/wastage', data: payload);

  static Future<List<Map<String, dynamic>>> fetchAudits(String propertyId, {String? buildingId}) async =>
      _list((await _dio.get('/api/hotel/inventory/audits', queryParameters: {
        'property_id': propertyId,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      })).data);
  static Future<void> createAudit(Map<String, dynamic> payload) => _dio.post('/api/hotel/inventory/audits', data: payload);

  static Future<InventoryValuationSummary> fetchValuation(String propertyId, {String? buildingId, String? storeId}) async {
    final res = await _dio.get('/api/hotel/inventory/valuation', queryParameters: {
      'property_id': propertyId,
      if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      if (storeId != null && storeId.isNotEmpty) 'store_id': storeId,
    });
    return InventoryValuationSummary.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  static Future<List<Map<String, dynamic>>> fetchConsumption(String propertyId, {String? buildingId, String? storeId}) async =>
      _list((await _dio.get('/api/hotel/inventory/consumption', queryParameters: {
        'property_id': propertyId,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
        if (storeId != null && storeId.isNotEmpty) 'store_id': storeId,
      })).data);
  static Future<void> createConsumption(Map<String, dynamic> payload) => _dio.post('/api/hotel/inventory/consumption', data: payload);
}
