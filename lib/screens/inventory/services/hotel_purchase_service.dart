import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../models/hotel_purchase_models.dart';

class HotelPurchaseService {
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

  static Future<List<PurchaseVendor>> fetchVendors(String propertyId) async =>
      _list((await _dio.get('/api/hotel/purchase/vendors', queryParameters: {'property_id': propertyId})).data)
          .map(PurchaseVendor.fromJson)
          .toList();
  static Future<void> createVendor(Map<String, dynamic> payload) => _dio.post('/api/hotel/purchase/vendors', data: payload);
  static Future<void> updateVendor(String id, Map<String, dynamic> payload) => _dio.patch('/api/hotel/purchase/vendors/$id', data: payload);
  static Future<void> deleteVendor(String id) => _dio.delete('/api/hotel/purchase/vendors/$id');

  static Future<List<PurchaseRequisition>> fetchRequisitions(String propertyId, {String? buildingId}) async =>
      _list((await _dio.get('/api/hotel/purchase/requisitions', queryParameters: {
        'property_id': propertyId,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      })).data)
          .map(PurchaseRequisition.fromJson)
          .toList();
  static Future<void> createRequisition(Map<String, dynamic> payload) => _dio.post('/api/hotel/purchase/requisitions', data: payload);
  static Future<void> decideRequisition(String id, String status, {String? remarks}) =>
      _dio.patch('/api/hotel/purchase/requisitions/$id/decision', data: {'status': status, if (remarks != null && remarks.isNotEmpty) 'remarks': remarks});

  static Future<List<PurchaseOrder>> fetchOrders(String propertyId, {String? buildingId}) async =>
      _list((await _dio.get('/api/hotel/purchase/orders', queryParameters: {
        'property_id': propertyId,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      })).data)
          .map(PurchaseOrder.fromJson)
          .toList();
  static Future<PurchaseOrder> createOrder(Map<String, dynamic> payload) async {
    final res = await _dio.post('/api/hotel/purchase/orders', data: payload);
    return PurchaseOrder.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  static Future<void> updateOrder(String id, Map<String, dynamic> payload) => _dio.patch('/api/hotel/purchase/orders/$id', data: payload);

  static Future<Uint8List> downloadOrderPdfBytes(String poId) async {
    final res = await _dio.get<List<int>>(
      '/api/hotel/purchase/orders/$poId/pdf',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(res.data ?? const []);
  }

  static Future<PurchaseOrder> sendOrderEmail(String poId) async {
    final res = await _dio.post('/api/hotel/purchase/orders/$poId/send-email');
    return PurchaseOrder.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  static Future<List<Map<String, dynamic>>> fetchGrns(String propertyId, {String? buildingId}) async =>
      _list((await _dio.get('/api/hotel/purchase/grns', queryParameters: {
        'property_id': propertyId,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      })).data);

  static Future<Map<String, dynamic>> createGrn(Map<String, dynamic> payload) async {
    final res = await _dio.post('/api/hotel/purchase/grns', data: payload);
    return Map<String, dynamic>.from(res.data as Map);
  }

  static Future<Map<String, dynamic>> uploadGrnInvoiceFile(String grnId, Uint8List bytes, String filename) async {
    final form = FormData.fromMap({'file': MultipartFile.fromBytes(bytes, filename: filename)});
    final res = await _dio.post('/api/hotel/purchase/grns/$grnId/invoice-file', data: form);
    return Map<String, dynamic>.from(res.data as Map);
  }

  static Future<List<PurchaseInvoice>> fetchInvoices(String propertyId, {String? buildingId}) async =>
      _list((await _dio.get('/api/hotel/purchase/invoices', queryParameters: {
        'property_id': propertyId,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      })).data)
          .map(PurchaseInvoice.fromJson)
          .toList();
  static Future<void> createInvoice(Map<String, dynamic> payload) => _dio.post('/api/hotel/purchase/invoices', data: payload);

  static Future<List<Map<String, dynamic>>> fetchPayments(String propertyId, {String? buildingId}) async =>
      _list((await _dio.get('/api/hotel/purchase/payments', queryParameters: {
        'property_id': propertyId,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      })).data);
  static Future<void> createPayment(Map<String, dynamic> payload) => _dio.post('/api/hotel/purchase/payments', data: payload);

  static Future<List<Map<String, dynamic>>> fetchReturns(String propertyId, {String? buildingId}) async =>
      _list((await _dio.get('/api/hotel/purchase/returns', queryParameters: {
        'property_id': propertyId,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      })).data);
  static Future<void> createReturn(Map<String, dynamic> payload) => _dio.post('/api/hotel/purchase/returns', data: payload);

  static Future<List<Map<String, dynamic>>> fetchOutstanding(String propertyId) async =>
      _list((await _dio.get('/api/hotel/purchase/outstanding', queryParameters: {'property_id': propertyId})).data);

  static Future<Map<String, dynamic>> fetchVendorLedger(String vendorId, String propertyId) async {
    final res = await _dio.get('/api/hotel/purchase/vendors/$vendorId/ledger', queryParameters: {'property_id': propertyId});
    return Map<String, dynamic>.from(res.data as Map);
  }

  static Future<PurchaseAnalyticsSummary> fetchAnalytics(String propertyId, {String? buildingId}) async {
    final res = await _dio.get('/api/hotel/purchase/analytics', queryParameters: {
      'property_id': propertyId,
      if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
    });
    return PurchaseAnalyticsSummary.fromJson(Map<String, dynamic>.from(res.data as Map));
  }
}
