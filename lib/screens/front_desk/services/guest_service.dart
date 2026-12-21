/// Guest Management Service
library;

import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../models/guest_models.dart';

class FrontDeskGuestService {
  static final Dio _dio = ApiClient().dio;

  static Future<HotelGuest> createGuest(GuestCreateRequest request) async {
    final res = await _dio.post('/api/hotel/guests', data: request.toJson());
    if (res.data is Map<String, dynamic>) {
      return HotelGuest.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Failed to create guest');
  }

  static Future<HotelGuest?> getGuest(String guestId) async {
    try {
      final res = await _dio.get('/api/hotel/guests/$guestId');
      if (res.data is Map<String, dynamic>) {
        return HotelGuest.fromJson(res.data as Map<String, dynamic>);
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  static Future<HotelGuest?> findGuestByPhone(
      String propertyId, String phone) async {
    try {
      final res = await _dio.get(
        '/api/hotel/guests',
        queryParameters: {'property_id': propertyId, 'phone': phone},
      );
      if (res.data is List && (res.data as List).isNotEmpty) {
        return HotelGuest.fromJson(
            (res.data as List).first as Map<String, dynamic>);
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  static Future<void> uploadGuestDocument({
    required String guestId,
    required String idType,
    required String idNumber,
    required String filePath,
    Map<String, dynamic>? cformData,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      'id_type': idType,
      'id_number': idNumber,
      if (cformData != null) 'cform_data': jsonEncode(cformData),
    });
    await _dio.post('/api/hotel/guests/$guestId/documents', data: formData);
  }

  static Future<void> deleteGuestDocument(String guestId, int docIndex) async {
    await _dio.delete('/api/hotel/guests/$guestId/documents/$docIndex');
  }
}
