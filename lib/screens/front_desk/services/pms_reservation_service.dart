import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/pms_reservation_models.dart';

class PmsReservationService {
  static final Dio _dio = ApiClient().dio;

  /// GET /api/hotel/reservations/calendar
  static Future<({List<Map<String, dynamic>> rooms, List<PmsReservationSummary> reservations})>
      fetchCalendar({
    required String propertyId,
    required String startDate,
    required String endDate,
    String? buildingId,
  }) async {
    final res = await _dio.get(
      '/api/hotel/reservations/calendar',
      queryParameters: {
        'property_id': propertyId,
        'start_date': startDate,
        'end_date': endDate,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      },
    );
    final data = res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : const {};
    final rawRooms = data['rooms'];
    final rawRes = data['reservations'];
    return (
      rooms: rawRooms is List ? rawRooms.whereType<Map<String, dynamic>>().toList() : <Map<String, dynamic>>[],
      reservations: rawRes is List
          ? rawRes.whereType<Map<String, dynamic>>().map(PmsReservationSummary.fromJson).toList()
          : <PmsReservationSummary>[],
    );
  }

  /// GET /api/hotel/reservations/ (trailing slash for full filtering & pagination)
  static Future<({int total, int offset, int limit, List<PmsReservationSummary> reservations})>
      fetchReservations({
    required String propertyId,
    String? q,
    String? source,
    String? status,
    String? checkInFrom,
    String? checkInTo,
    String? guestId,
    String? corporateId,
    String? travelAgentId,
    String? otaId,
    String? groupBookingId,
    int limit = 50,
    int offset = 0,
  }) async {
    final res = await _dio.get(
      '/api/hotel/reservations/',
      queryParameters: {
        'property_id': propertyId,
        'limit': limit,
        'offset': offset,
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
        if (source != null && source.isNotEmpty) 'source': source,
        if (status != null && status.isNotEmpty) 'status': status,
        if (checkInFrom != null && checkInFrom.isNotEmpty) 'check_in_from': checkInFrom,
        if (checkInTo != null && checkInTo.isNotEmpty) 'check_in_to': checkInTo,
        if (guestId != null && guestId.isNotEmpty) 'guest_id': guestId,
        if (corporateId != null && corporateId.isNotEmpty) 'corporate_id': corporateId,
        if (travelAgentId != null && travelAgentId.isNotEmpty) 'travel_agent_id': travelAgentId,
        if (otaId != null && otaId.isNotEmpty) 'ota_id': otaId,
        if (groupBookingId != null && groupBookingId.isNotEmpty) 'group_booking_id': groupBookingId,
      },
    );
    final data = res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : const {};
    final raw = data['reservations'];
    return (
      total: (data['total'] as num?)?.toInt() ?? 0,
      offset: (data['offset'] as num?)?.toInt() ?? offset,
      limit: (data['limit'] as num?)?.toInt() ?? limit,
      reservations: raw is List
          ? raw.whereType<Map<String, dynamic>>().map(PmsReservationSummary.fromJson).toList()
          : <PmsReservationSummary>[],
    );
  }

  /// GET /api/hotel/reservations/{reservation_id}
  static Future<PmsReservationFullDetails> fetchDetails(String reservationId) async {
    final res = await _dio.get('/api/hotel/reservations/$reservationId');
    if (res.data is Map<String, dynamic>) {
      return PmsReservationFullDetails.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response format from reservation details endpoint');
  }

  /// GET /api/hotel/reservations/analytics/source-breakdown
  static Future<List<PmsSourceAnalyticsItem>> fetchSourceBreakdown({
    required String propertyId,
    String? startDate,
    String? endDate,
  }) async {
    final res = await _dio.get(
      '/api/hotel/reservations/analytics/source-breakdown',
      queryParameters: {
        'property_id': propertyId,
        if (startDate != null && startDate.isNotEmpty) 'start_date': startDate,
        if (endDate != null && endDate.isNotEmpty) 'end_date': endDate,
      },
    );
    final data = res.data;
    final list = data is List
        ? data
        : (data is Map ? (data['breakdown'] ?? data['sources'] ?? data['data'] ?? data['items']) : null);
    if (list is List) {
      return list.whereType<Map<String, dynamic>>().map(PmsSourceAnalyticsItem.fromJson).toList();
    }
    return const [];
  }

  /// Creates reservation via the appropriate source endpoint.
  static Future<Map<String, dynamic>> createBySource({
    required String source,
    required Map<String, dynamic> payload,
  }) async {
    final path = switch (source) {
      'WalkIn' => '/api/hotel/reservations/walk-in',
      'Phone' => '/api/hotel/reservations/phone',
      'Website' => '/api/hotel/reservations/website',
      'OTA' => '/api/hotel/reservations/ota',
      'Corporate' => '/api/hotel/reservations/corporate',
      'TravelAgent' => '/api/hotel/reservations/travel-agent',
      'Group' => '/api/hotel/reservations/group',
      'RepeatGuest' => '/api/hotel/reservations/repeat-guest',
      _ => '/api/hotel/reservations',
    };
    final res = await _dio.post(path, data: payload);
    if (res.data is Map<String, dynamic>) {
      return res.data as Map<String, dynamic>;
    }
    return const {};
  }

  /// POST /api/hotel/reservations/{reservation_id}/check-in
  static Future<Map<String, dynamic>> checkIn({
    required String reservationId,
    required String roomId,
    String depositAmount = '0.00',
    String paymentMode = 'Cash',
    String earlyCheckInFee = '0.00',
    Map<String, dynamic>? idDocument,
    List<Map<String, dynamic>> accompanyingGuests = const [],
  }) async {
    final res = await _dio.post(
      '/api/hotel/reservations/$reservationId/check-in',
      data: {
        'room_id': roomId,
        'accompanying_guests': accompanyingGuests,
        if (idDocument != null) 'id_document': idDocument,
        'deposit_amount': depositAmount,
        'payment_mode': paymentMode,
        'early_check_in_fee': earlyCheckInFee,
      },
    );
    return res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : const {};
  }

  /// POST /api/hotel/reservations/{reservation_id}/check-out
  static Future<Map<String, dynamic>> checkOut({
    required String reservationId,
    String paymentAmount = '0.00',
    String paymentMode = 'Cash',
    String? referenceNo,
    bool markRoomDirty = true,
  }) async {
    final res = await _dio.post(
      '/api/hotel/reservations/$reservationId/check-out',
      data: {
        'payment_amount': paymentAmount.trim().isEmpty ? '0.00' : paymentAmount.trim(),
        'payment_mode': paymentMode,
        if (referenceNo != null && referenceNo.trim().isNotEmpty) 'reference_no': referenceNo.trim(),
        'mark_room_dirty': markRoomDirty,
      },
    );
    return res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : const {};
  }

  /// POST /api/hotel/reservations/{reservation_id}/transfer-room
  static Future<Map<String, dynamic>> transferRoom({
    required String reservationId,
    required String newRoomId,
  }) async {
    final res = await _dio.post(
      '/api/hotel/reservations/$reservationId/transfer-room',
      data: {'new_room_id': newRoomId},
    );
    return res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : const {};
  }

  /// POST /api/hotel/reservations/{reservation_id}/extend-stay
  static Future<Map<String, dynamic>> extendStay({
    required String reservationId,
    required String newCheckOutDate,
  }) async {
    final res = await _dio.post(
      '/api/hotel/reservations/$reservationId/extend-stay',
      data: {'new_check_out_date': newCheckOutDate},
    );
    return res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : const {};
  }

  /// PATCH /api/hotel/reservations/{reservation_id}
  static Future<Map<String, dynamic>> updateReservation({
    required String reservationId,
    required Map<String, dynamic> payload,
  }) async {
    final res = await _dio.patch(
      '/api/hotel/reservations/$reservationId',
      data: payload,
    );
    return res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : const {};
  }

  /// DELETE /api/hotel/reservations/{reservation_id}
  static Future<void> deleteReservation(String reservationId) async {
    await _dio.delete('/api/hotel/reservations/$reservationId');
  }

  /// PATCH /api/hotel/reservations/{reservation_id}/cancel?reason=...&cancellation_fee=...
  static Future<void> cancelReservation({
    required String reservationId,
    required String reason,
    String cancellationFee = '0.00',
  }) async {
    await _dio.patch(
      '/api/hotel/reservations/$reservationId/cancel',
      queryParameters: {
        'reason': reason.trim(),
        'cancellation_fee': cancellationFee.trim().isNotEmpty ? cancellationFee.trim() : '0.00',
      },
    );
  }

  /// POST /api/hotel/folios/{folio_id}/items
  static Future<Map<String, dynamic>> addFolioCharge({
    required String folioId,
    required Map<String, dynamic> payload,
  }) async {
    final res = await _dio.post('/api/hotel/folios/$folioId/items', data: payload);
    return res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : const {};
  }

  static String extractErrorMessage(Object e) => HotelBuildingService.extractErrorMessage(e);
}
