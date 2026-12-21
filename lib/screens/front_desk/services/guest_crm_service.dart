import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/guest_crm_models.dart';

class GuestCrmService {
  static final Dio _dio = ApiClient().dio;

  /// GET /api/hotel/guests/stats?property_id={propertyId}
  static Future<GuestCrmStats> fetchStats(String propertyId) async {
    final res = await _dio.get('/api/hotel/guests/stats', queryParameters: {'property_id': propertyId.trim()});
    if (res.data is Map<String, dynamic>) {
      return GuestCrmStats.fromJson(res.data as Map<String, dynamic>);
    }
    return const GuestCrmStats();
  }

  /// GET /api/hotel/guests
  static Future<List<GuestCrmProfile>> fetchGuests({
    required String propertyId,
    String? q,
    String? category,
    int limit = 100,
    int offset = 0,
  }) async {
    final res = await _dio.get(
      '/api/hotel/guests',
      queryParameters: {
        'property_id': propertyId.trim(),
        'limit': limit,
        'offset': offset,
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
        if (category != null && category.isNotEmpty && category != 'All') 'category': category,
      },
    );
    final data = res.data;
    final list = data is List ? data : (data is Map ? (data['guests'] ?? data['items'] ?? data['data']) : null);
    if (list is List) {
      return list.whereType<Map<String, dynamic>>().map(GuestCrmProfile.fromJson).toList();
    }
    return const [];
  }

  /// GET /api/hotel/guests/{guest_id}
  static Future<GuestCrmProfile> fetchGuestDetail(String guestId) async {
    final res = await _dio.get('/api/hotel/guests/$guestId');
    if (res.data is Map<String, dynamic>) {
      return GuestCrmProfile.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response from guest detail endpoint');
  }

  /// POST /api/hotel/guests or POST /api/hotel/guests/with-documents
  static Future<GuestCrmProfile> createGuest({
    required String propertyId,
    required String fullName,
    required String phone,
    String email = '',
    String address = '',
    String country = 'India',
    String category = 'Regular',
    String dob = '',
    String gender = '',
    String notes = '',
    List<({Uint8List bytes, String fileName, String idType, String idNumber, String customDetails})> documents = const [],
  }) async {
    if (documents.isEmpty) {
      final res = await _dio.post(
        '/api/hotel/guests',
        data: {
          'property_id': propertyId.trim(),
          'full_name': fullName.trim(),
          'phone': phone.trim(),
          if (email.trim().isNotEmpty) 'email': email.trim(),
          if (address.trim().isNotEmpty) 'address': address.trim(),
          'country': country.trim().isNotEmpty ? country.trim() : 'India',
          'category': category,
          if (dob.trim().isNotEmpty) 'dob': dob.trim(),
          if (gender.trim().isNotEmpty) 'gender': gender.trim(),
          if (notes.trim().isNotEmpty) 'notes': notes.trim(),
        },
      );
      if (res.data is Map<String, dynamic>) {
        return GuestCrmProfile.fromJson(res.data as Map<String, dynamic>);
      }
      throw Exception('Unexpected response from create guest endpoint');
    }

    final meta = documents
        .map((d) => {
              'id_type': d.idType.trim(),
              if (d.idNumber.trim().isNotEmpty) 'id_number': d.idNumber.trim(),
              if (d.customDetails.trim().isNotEmpty) 'custom_details': d.customDetails.trim(),
            })
        .toList();
    final formData = FormData.fromMap({
      'property_id': propertyId.trim(),
      'full_name': fullName.trim(),
      'phone': phone.trim(),
      if (email.trim().isNotEmpty) 'email': email.trim(),
      if (address.trim().isNotEmpty) 'address': address.trim(),
      'country': country.trim().isNotEmpty ? country.trim() : 'India',
      'category': category,
      if (dob.trim().isNotEmpty) 'dob': dob.trim(),
      if (gender.trim().isNotEmpty) 'gender': gender.trim(),
      if (notes.trim().isNotEmpty) 'notes': notes.trim(),
      'documents': documents.map((d) => MultipartFile.fromBytes(d.bytes, filename: d.fileName)).toList(),
      'documents_meta': jsonEncode(meta),
    });
    final res = await _dio.post('/api/hotel/guests/with-documents', data: formData);
    if (res.data is Map<String, dynamic>) {
      final map = res.data as Map<String, dynamic>;
      final inner = map['guest'] is Map<String, dynamic> ? map['guest'] as Map<String, dynamic> : map;
      return GuestCrmProfile.fromJson(inner);
    }
    throw Exception('Unexpected response from create guest with documents endpoint');
  }

  /// PATCH /api/hotel/guests/{guest_id}
  static Future<GuestCrmProfile> updateGuest(String guestId, Map<String, dynamic> payload) async {
    final res = await _dio.patch('/api/hotel/guests/$guestId', data: payload);
    if (res.data is Map<String, dynamic>) {
      return GuestCrmProfile.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response from update guest endpoint');
  }

  /// DELETE /api/hotel/guests/{guest_id}
  static Future<void> deleteGuest(String guestId) async {
    await _dio.delete('/api/hotel/guests/$guestId');
  }

  /// POST /api/hotel/guests/{guest_id}/documents/batch
  static Future<GuestCrmProfile> uploadDocumentsBatch({
    required String guestId,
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
    final res = await _dio.post('/api/hotel/guests/$guestId/documents/batch', data: formData);
    if (res.data is Map<String, dynamic>) {
      final map = res.data as Map<String, dynamic>;
      final inner = map['guest'] is Map<String, dynamic> ? map['guest'] as Map<String, dynamic> : map;
      return GuestCrmProfile.fromJson(inner);
    }
    throw Exception('Unexpected response from batch upload endpoint');
  }

  /// DELETE /api/hotel/guests/{guest_id}/documents/{doc_index}
  static Future<GuestCrmProfile> deleteDocument(String guestId, int docIndex) async {
    final res = await _dio.delete('/api/hotel/guests/$guestId/documents/$docIndex');
    if (res.data is Map<String, dynamic>) {
      final map = res.data as Map<String, dynamic>;
      final inner = map['guest'] is Map<String, dynamic> ? map['guest'] as Map<String, dynamic> : map;
      return GuestCrmProfile.fromJson(inner);
    }
    throw Exception('Unexpected response from delete document endpoint');
  }

  static String extractErrorMessage(Object e) => HotelBuildingService.extractErrorMessage(e);
}
