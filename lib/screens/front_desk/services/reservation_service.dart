/// Reservation Service
library;

import 'package:dio/dio.dart';
import '../../../config/api_client.dart' show ApiClient;
import '../models/reservation_models.dart';

class FrontDeskReservationService {
  static final Dio _dio = ApiClient().dio;

  static Future<ReservationListResponse> listReservations({
    required String propertyId,
    String? source,
    String? status,
    String? checkInFrom,
    String? checkInTo,
    String? guestId,
    int limit = 50,
    int offset = 0,
  }) async {
    final params = <String, dynamic>{
      'property_id': propertyId,
      'limit': limit,
      'offset': offset,
    };
    if (source != null) params['source'] = source;
    if (status != null) params['status'] = status;
    if (checkInFrom != null) params['check_in_from'] = checkInFrom;
    if (checkInTo != null) params['check_in_to'] = checkInTo;
    if (guestId != null) params['guest_id'] = guestId;

    final res =
        await _dio.get('/api/hotel/reservations', queryParameters: params);
    if (res.data is Map<String, dynamic>) {
      return ReservationListResponse.fromJson(res.data as Map<String, dynamic>);
    }
    return ReservationListResponse(
        total: 0, offset: 0, limit: limit, reservations: []);
  }

  static Future<HotelReservation?> getReservation(String reservationId) async {
    try {
      final res = await _dio.get('/api/hotel/reservations/$reservationId');
      if (res.data is Map<String, dynamic>) {
        return HotelReservation.fromJson(res.data as Map<String, dynamic>);
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  static Future<HotelReservation> createWalkInReservation(
      WalkInReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/walk-in',
        data: request.toJson());
    return _parseReservationResponse(res);
  }

  static Future<HotelReservation> createPhoneReservation(
      PhoneReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/phone',
        data: request.toJson());
    return _parseReservationResponse(res);
  }

  static Future<HotelReservation> createWebsiteReservation(
      WebsiteReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/website',
        data: request.toJson());
    return _parseReservationResponse(res);
  }

  static Future<HotelReservation> createOtaReservation(
      OtaReservationCreate request) async {
    final res =
        await _dio.post('/api/hotel/reservations/ota', data: request.toJson());
    return _parseReservationResponse(res);
  }

  static Future<HotelReservation> createCorporateReservation(
      CorporateReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/corporate',
        data: request.toJson());
    return _parseReservationResponse(res);
  }

  static Future<HotelReservation> createTravelAgentReservation(
      TravelAgentReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/travel-agent',
        data: request.toJson());
    return _parseReservationResponse(res);
  }

  static Future<HotelReservation> createGroupReservation(
      GroupReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/group',
        data: request.toJson());
    return _parseReservationResponse(res);
  }

  static Future<HotelReservation> createRepeatGuestReservation(
      RepeatGuestReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/repeat-guest',
        data: request.toJson());
    return _parseReservationResponse(res);
  }

  static HotelReservation _parseReservationResponse(Response res) {
    if (res.data is Map<String, dynamic>) {
      final data = res.data as Map<String, dynamic>;
      if (data['reservation'] is Map) {
        return HotelReservation.fromJson(
            data['reservation'] as Map<String, dynamic>);
      }
      return HotelReservation.fromJson(data);
    }
    throw Exception('Invalid reservation response');
  }

  static Future<void> cancelReservation(String reservationId,
      {String? reason, String? cancellationFee}) async {
    await _dio.patch(
      '/api/hotel/reservations/$reservationId/cancel',
      data: {
        if (reason != null) 'reason': reason,
        if (cancellationFee != null) 'cancellation_fee': cancellationFee,
      },
    );
  }

  // Check-in / Check-out
  static Future<void> checkIn(
      String reservationId, CheckInRequest request) async {
    await _dio.post('/api/hotel/check-in/$reservationId',
        data: request.toJson());
  }

  static Future<void> transferRoom(
      String reservationId, RoomTransferRequest request) async {
    await _dio.post('/api/hotel/reservations/$reservationId/transfer',
        data: request.toJson());
  }

  static Future<void> extendStay(
      String reservationId, StayExtensionRequest request) async {
    await _dio.post('/api/hotel/reservations/$reservationId/extend',
        data: request.toJson());
  }

  static Future<void> postRestaurantCharge(
      RestaurantRoomPostingRequest request) async {
    await _dio.post('/api/hotel/restaurant/post-to-room',
        data: request.toJson());
  }

  // Folio & Payments
  static Future<HotelFolio?> getFolio(String folioId) async {
    try {
      final res = await _dio.get('/api/hotel/folios/$folioId');
      if (res.data is Map<String, dynamic>) {
        return HotelFolio.fromJson(res.data as Map<String, dynamic>);
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  static Future<List<HotelFolioItem>> getFolioItems(String folioId) async {
    final res = await _dio.get('/api/hotel/folios/$folioId/items');
    if (res.data is List) {
      return (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(HotelFolioItem.fromJson)
          .toList();
    }
    return [];
  }

  static Future<void> recordPayment(
      String folioId, CheckoutSettlementRequest request) async {
    await _dio.post('/api/hotel/folios/$folioId/payments',
        data: request.toJson());
  }

  static Future<void> checkout(
      String reservationId, CheckoutSettlementRequest request) async {
    await _dio.post('/api/hotel/checkout/$reservationId',
        data: request.toJson());
  }

  // Corporate/TA/OTA/Group
  static Future<List<HotelCorporate>> listCorporates(String propertyId) async {
    final res = await _dio.get('/api/hotel/reservations/corporates',
        queryParameters: {'property_id': propertyId});
    if (res.data is List) {
      return (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(HotelCorporate.fromJson)
          .toList();
    }
    return [];
  }

  static Future<HotelCorporate> createCorporate(
      CorporateCreateRequest request) async {
    final res = await _dio.post('/api/hotel/reservations/corporates',
        data: request.toJson());
    if (res.data is Map<String, dynamic>) {
      return HotelCorporate.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Failed to create corporate');
  }
}
