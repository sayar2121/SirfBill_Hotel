import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/front_desk_booking_models.dart';

class FrontDeskBookingService {
  static final Dio _dio = ApiClient().dio;

  /// GET /api/hotel/guests?property_id={property_id}&q={search_text}
  static Future<List<GuestProfileItem>> searchGuests({
    required String propertyId,
    required String query,
  }) async {
    if (propertyId.trim().isEmpty) return const [];
    final res = await _dio.get(
      '/api/hotel/guests',
      queryParameters: {
        'property_id': propertyId.trim(),
        if (query.trim().isNotEmpty) 'q': query.trim(),
      },
    );
    final data = res.data;
    final list = data is List
        ? data
        : (data is Map ? (data['guests'] ?? data['items'] ?? data['data']) : null);
    if (list is List) {
      return list
          .whereType<Map<String, dynamic>>()
          .map(GuestProfileItem.fromJson)
          .where((g) => g.id.isNotEmpty)
          .toList();
    }
    return const [];
  }

  /// GET /api/hotel/guests/{guest_id} (returns decrypted id_documents)
  static Future<GuestProfileItem> getGuestProfile(String guestId) async {
    final res = await _dio.get('/api/hotel/guests/$guestId');
    if (res.data is Map<String, dynamic>) {
      return GuestProfileItem.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response format from guest detail endpoint');
  }

  /// POST /api/hotel/guests/with-documents (multipart/form-data) when documents exist,
  /// or POST /api/hotel/guests (application/json) when no documents are attached.
  static Future<GuestProfileItem> createGuest({
    required String propertyId,
    required String fullName,
    required String phone,
    String email = '',
    String address = '',
    String country = 'India',
    String category = 'Regular',
    List<({Uint8List bytes, String fileName, String idType, String idNumber, String customDetails})> documents = const [],
  }) async {
    if (documents.isEmpty) {
      final parts = fullName.trim().split(RegExp(r'\s+'));
      final firstName = parts.isNotEmpty ? parts.first : fullName.trim();
      final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
      final res = await _dio.post(
        '/api/hotel/guests',
        data: {
          'property_id': propertyId.trim(),
          'full_name': fullName.trim(),
          'first_name': firstName,
          if (lastName.isNotEmpty) 'last_name': lastName,
          'phone': phone.trim(),
          if (email.trim().isNotEmpty) 'email': email.trim(),
          if (address.trim().isNotEmpty) 'address': address.trim(),
          'country': country.trim().isNotEmpty ? country.trim() : 'India',
          'category': category,
        },
      );
      if (res.data is Map<String, dynamic>) {
        return GuestProfileItem.fromJson(res.data as Map<String, dynamic>);
      }
      throw Exception('Unexpected response format from create guest endpoint');
    }

    final meta = documents
        .map((d) => {
              'id_type': d.idType.trim(),
              if (d.idNumber.trim().isNotEmpty) 'id_number': d.idNumber.trim(),
              if (d.customDetails.trim().isNotEmpty) 'custom_details': d.customDetails.trim(),
            })
        .toList();
    final formMap = <String, dynamic>{
      'property_id': propertyId.trim(),
      'full_name': fullName.trim(),
      'phone': phone.trim(),
      if (email.trim().isNotEmpty) 'email': email.trim(),
      if (address.trim().isNotEmpty) 'address': address.trim(),
      'country': country.trim().isNotEmpty ? country.trim() : 'India',
      'category': category,
      'documents': documents
          .map((d) => MultipartFile.fromBytes(d.bytes, filename: d.fileName))
          .toList(),
      'documents_meta': jsonEncode(meta),
    };
    final res = await _dio.post('/api/hotel/guests/with-documents', data: FormData.fromMap(formMap));
    if (res.data is Map<String, dynamic>) {
      final map = res.data as Map<String, dynamic>;
      final inner = map['guest'] is Map<String, dynamic> ? map['guest'] as Map<String, dynamic> : map;
      return GuestProfileItem.fromJson(inner);
    }
    throw Exception('Unexpected response format from create guest with documents endpoint');
  }

  /// POST /api/hotel/guests/{guest_id}/documents/batch (multipart/form-data)
  static Future<GuestProfileItem> uploadGuestDocumentsBatch({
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
      'documents': documents
          .map((d) => MultipartFile.fromBytes(d.bytes, filename: d.fileName))
          .toList(),
      'documents_meta': jsonEncode(meta),
    });
    final res = await _dio.post('/api/hotel/guests/$guestId/documents/batch', data: formData);
    if (res.data is Map<String, dynamic>) {
      final map = res.data as Map<String, dynamic>;
      final inner = map['guest'] is Map<String, dynamic> ? map['guest'] as Map<String, dynamic> : map;
      return GuestProfileItem.fromJson(inner);
    }
    throw Exception('Unexpected response format from batch document upload endpoint');
  }

  /// GET /api/hotel/reservations/available-rooms
  static Future<List<AvailableRoomOption>> fetchAvailableRooms({
    required String propertyId,
    required String checkInDate,
    required String checkOutDate,
    String? buildingId,
    String? categoryId,
  }) async {
    final res = await _dio.get(
      '/api/hotel/reservations/available-rooms',
      queryParameters: {
        'property_id': propertyId.trim(),
        'check_in_date': checkInDate,
        'check_out_date': checkOutDate,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
        if (categoryId != null && categoryId.isNotEmpty) 'category_id': categoryId,
      },
    );
    final data = res.data;
    final list = data is List
        ? data
        : (data is Map ? (data['rooms'] ?? data['items'] ?? data['data']) : null);
    if (list is List) {
      return list
          .whereType<Map<String, dynamic>>()
          .map(AvailableRoomOption.fromJson)
          .where((r) => r.id.isNotEmpty)
          .toList();
    }
    return const [];
  }

  /// POST /api/hotel/reservations/front-desk-booking (201 Created)
  static Future<FrontDeskBookingResult> createFrontDeskBooking(Map<String, dynamic> body) async {
    final res = await _dio.post('/api/hotel/reservations/front-desk-booking', data: body);
    if (res.data is Map<String, dynamic>) {
      return FrontDeskBookingResult.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response format from front-desk-booking endpoint');
  }

  /// POST /api/hotel/reservations/{reservation_id}/collect-payment (200 OK)
  static Future<FrontDeskBookingResult> collectPayment({
    required String reservationId,
    required String amount,
    required String mode,
    String? referenceNo,
  }) async {
    final res = await _dio.post(
      '/api/hotel/reservations/$reservationId/collect-payment',
      data: {
        'amount': amount.trim(),
        'mode': mode,
        if (referenceNo != null && referenceNo.trim().isNotEmpty) 'reference_no': referenceNo.trim(),
      },
    );
    if (res.data is Map<String, dynamic>) {
      return FrontDeskBookingResult.fromJson(
        res.data as Map<String, dynamic>,
        fallbackReservationId: reservationId,
      );
    }
    throw Exception('Unexpected response format from collect-payment endpoint');
  }

  /// GET /api/hotel/reservations/{reservation_id}/receipt (200 OK)
  static Future<FrontDeskBookingResult> fetchReceipt(String reservationId) async {
    final res = await _dio.get('/api/hotel/reservations/$reservationId/receipt');
    if (res.data is Map<String, dynamic>) {
      return FrontDeskBookingResult.fromJson(
        res.data as Map<String, dynamic>,
        fallbackReservationId: reservationId,
      );
    }
    throw Exception('Unexpected response format from receipt endpoint');
  }

  static String extractErrorMessage(Object e) => HotelBuildingService.extractErrorMessage(e);
}
