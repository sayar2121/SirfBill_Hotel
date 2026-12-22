import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../../admin/services/hotel_building_service.dart';
import '../../front_desk/models/front_desk_booking_models.dart';
import '../models/banquet_models.dart';

class BanquetService {
  static final Dio _dio = ApiClient().dio;

  static Future<BanquetStats> fetchStats({required String propertyId, String? buildingId}) async {
    final res = await _dio.get(
      '/api/hotel/banquets/stats',
      queryParameters: {
        'property_id': propertyId.trim(),
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      },
    );
    if (res.data is Map<String, dynamic>) {
      return BanquetStats.fromJson(res.data as Map<String, dynamic>);
    }
    return const BanquetStats();
  }

  static Future<List<BanquetHall>> fetchHalls({
    required String propertyId,
    String? buildingId,
    bool? isActive,
  }) async {
    final res = await _dio.get(
      '/api/hotel/banquets/halls',
      queryParameters: {
        'property_id': propertyId.trim(),
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
        if (isActive != null) 'is_active': isActive,
      },
    );
    if (res.data is List) {
      return (res.data as List).whereType<Map<String, dynamic>>().map(BanquetHall.fromJson).toList();
    }
    return const [];
  }

  static Future<List<BanquetHall>> fetchAvailableHalls({
    required String propertyId,
    required String eventDate,
    String? eventEndDate,
    required String eventType,
    String? buildingId,
  }) async {
    final res = await _dio.get(
      '/api/hotel/banquets/halls/available',
      queryParameters: {
        'property_id': propertyId.trim(),
        'event_date': eventDate,
        if (eventEndDate != null && eventEndDate.isNotEmpty) 'event_end_date': eventEndDate,
        'event_type': eventType,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      },
    );
    if (res.data is List) {
      return (res.data as List).whereType<Map<String, dynamic>>().map(BanquetHall.fromJson).toList();
    }
    return const [];
  }

  static Future<BanquetHall> createHall(Map<String, dynamic> payload) async {
    final res = await _dio.post('/api/hotel/banquets/halls', data: payload);
    return BanquetHall.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<BanquetHall> updateHall(String hallId, Map<String, dynamic> payload) async {
    final res = await _dio.patch('/api/hotel/banquets/halls/$hallId', data: payload);
    return BanquetHall.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<BanquetHall> updateHallStatus(String hallId, String status) async {
    final res = await _dio.patch('/api/hotel/banquets/halls/$hallId/status', data: {'status': status});
    return BanquetHall.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<BanquetHall> uploadHallPhotos(
    String hallId,
    List<({Uint8List bytes, String fileName})> files,
  ) async {
    final formData = FormData.fromMap({
      'photos': files.map((f) => MultipartFile.fromBytes(f.bytes, filename: f.fileName)).toList(),
    });
    final res = await _dio.post('/api/hotel/banquets/halls/$hallId/photos', data: formData);
    return BanquetHall.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<BanquetHall> deleteHallPhoto(String hallId, String photoUrl) async {
    final res = await _dio.delete(
      '/api/hotel/banquets/halls/$hallId/photos',
      queryParameters: {'photo_url': photoUrl},
    );
    return BanquetHall.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<void> deleteHall(String hallId) async {
    await _dio.delete('/api/hotel/banquets/halls/$hallId');
  }

  static Future<List<BanquetPackage>> fetchPackages({
    required String propertyId,
    String? category,
    String? eventType,
    bool? isActive,
  }) async {
    final res = await _dio.get(
      '/api/hotel/banquets/packages',
      queryParameters: {
        'property_id': propertyId.trim(),
        if (category != null && category.isNotEmpty) 'category': category,
        if (eventType != null && eventType.isNotEmpty) 'event_type': eventType,
        if (isActive != null) 'is_active': isActive,
      },
    );
    if (res.data is List) {
      return (res.data as List).whereType<Map<String, dynamic>>().map(BanquetPackage.fromJson).toList();
    }
    return const [];
  }

  static Future<BanquetPackage> createPackage(Map<String, dynamic> payload) async {
    final res = await _dio.post('/api/hotel/banquets/packages', data: payload);
    return BanquetPackage.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<BanquetPackage> updatePackage(String id, Map<String, dynamic> payload) async {
    final res = await _dio.patch('/api/hotel/banquets/packages/$id', data: payload);
    return BanquetPackage.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<void> deletePackage(String id) async {
    await _dio.delete('/api/hotel/banquets/packages/$id');
  }

  static Future<({int total, List<BanquetBooking> bookings})> fetchBookings({
    required String propertyId,
    String? buildingId,
    String? hallId,
    String? eventType,
    String? status,
    String? q,
    int limit = 50,
    int offset = 0,
  }) async {
    final res = await _dio.get(
      '/api/hotel/banquets/bookings',
      queryParameters: {
        'property_id': propertyId.trim(),
        'limit': limit,
        'offset': offset,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
        if (hallId != null && hallId.isNotEmpty) 'hall_id': hallId,
        if (eventType != null && eventType.isNotEmpty && eventType != 'All') 'event_type': eventType,
        if (status != null && status.isNotEmpty && status != 'All') 'status': status,
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      },
    );
    final data = res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : const {};
    final raw = data['bookings'];
    return (
      total: (data['total'] as num?)?.toInt() ?? 0,
      bookings: raw is List ? raw.whereType<Map<String, dynamic>>().map(BanquetBooking.fromJson).toList() : <BanquetBooking>[],
    );
  }

  static Future<BanquetBooking> fetchBookingDetail(String id) async {
    final res = await _dio.get('/api/hotel/banquets/bookings/$id');
    return BanquetBooking.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<BanquetBooking> createBooking(Map<String, dynamic> payload) async {
    final res = await _dio.post('/api/hotel/banquets/bookings', data: payload);
    return BanquetBooking.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<BanquetBooking> updateBooking(String id, Map<String, dynamic> payload) async {
    final res = await _dio.patch('/api/hotel/banquets/bookings/$id', data: payload);
    return BanquetBooking.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<BanquetBooking> collectPayment(String id, Map<String, dynamic> payload) async {
    final res = await _dio.post('/api/hotel/banquets/bookings/$id/collect-payment', data: payload);
    return BanquetBooking.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<BanquetBooking> cancelBooking(String id) async {
    final res = await _dio.patch('/api/hotel/banquets/bookings/$id/cancel');
    return BanquetBooking.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<void> deleteBooking(String id) async {
    await _dio.delete('/api/hotel/banquets/bookings/$id');
  }

  static Future<String> fetchBookingReceiptUrl(String id) async {
    final res = await _dio.get('/api/hotel/banquets/bookings/$id/receipt');
    if (res.data is Map<String, dynamic>) {
      return (res.data as Map<String, dynamic>)['receipt_url']?.toString() ?? '';
    }
    return '';
  }

  static Future<List<GuestIdDocument>> uploadBookingDocuments({
    required String bookingId,
    required List<({Uint8List bytes, String fileName, String idType, String idNumber, String customDetails})> documents,
  }) async {
    final meta = documents
        .map((d) => {
              'id_type': d.idType.trim(),
              if (d.idNumber.trim().isNotEmpty) 'id_number': d.idNumber.trim(),
              if (d.customDetails.trim().isNotEmpty) 'custom_details': d.customDetails.trim(),
            })
        .toList();
    final formData = FormData.fromMap({
      'documents': documents.map((d) => MultipartFile.fromBytes(d.bytes, filename: d.fileName)).toList(),
      'documents_meta': jsonEncode(meta),
    });
    final res = await _dio.post('/api/hotel/banquets/bookings/$bookingId/documents', data: formData);
    final raw = res.data is Map<String, dynamic> ? (res.data as Map<String, dynamic>)['client_documents'] : null;
    if (raw is List) {
      return raw.whereType<Map<String, dynamic>>().map(GuestIdDocument.fromJson).toList();
    }
    return const [];
  }

  static Future<List<GuestIdDocument>> deleteBookingDocument(String bookingId, int docIndex) async {
    final res = await _dio.delete('/api/hotel/banquets/bookings/$bookingId/documents/$docIndex');
    final raw = res.data is Map<String, dynamic> ? (res.data as Map<String, dynamic>)['client_documents'] : null;
    if (raw is List) {
      return raw.whereType<Map<String, dynamic>>().map(GuestIdDocument.fromJson).toList();
    }
    return const [];
  }

  static String extractErrorMessage(Object e) => HotelBuildingService.extractErrorMessage(e);
}
