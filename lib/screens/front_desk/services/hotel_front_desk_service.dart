import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../config/api_client.dart'
    show ApiClient;
import '../../admin/services/hotel_building_service.dart'
    show HotelBuildingService;
import '../models/hotel_front_desk_models.dart';

class HotelFrontDeskService {
  static final Dio _dio = ApiClient().dio;

  // ============================================================
  // AUTH HELPERS
  // ============================================================

  static Future<FrontDeskAuthUser?> getCurrentUser() async {
    try {
      final res = await _dio.get('/api/auth/debug/auth');
      if (res.data is Map) {
        return FrontDeskAuthUser.fromJson(res.data as Map<String, dynamic>);
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  // ============================================================
  // BUILDING & PROPERTY CONTEXT
  // ============================================================

  /// Get building details with department logins
  static Future<BuildingDetails?> getBuildingDetails(String buildingId) async {
    try {
      final res = await _dio.get('/api/hotel/buildings/$buildingId');
      if (res.data is Map<String, dynamic>) {
        return BuildingDetails.fromJson(res.data as Map<String, dynamic>);
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  /// Get property full details
  static Future<Map<String, dynamic>?> getPropertyFullDetails(String propertyId) async {
    try {
      final res = await _dio.get('/api/hotel/properties/$propertyId/full-details');
      if (res.data is Map<String, dynamic>) {
        return res.data as Map<String, dynamic>;
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  // ============================================================
  // ROOM INVENTORY
  // ============================================================

  static Future<List<HotelFloorItem>> getFloors({required String buildingId}) async {
    final res = await _dio.get('/api/hotel/floors', queryParameters: {'building_id': buildingId});
    if (res.data is List) {
      return (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(HotelFloorItem.fromJson)
          .toList();
    }
    return [];
  }

  static Future<List<RoomCategoryResponse>> getRoomCategories({
    required String propertyId,
    String? buildingId,
  }) async {
    final params = <String, String>{'property_id': propertyId};
    if (buildingId != null) params['building_id'] = buildingId;
    final res = await _dio.get('/api/hotel/room-categories', queryParameters: params);
    if (res.data is List) {
      return (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(RoomCategoryResponse.fromJson)
          .toList();
    }
    return [];
  }

  static Future<List<RoomResponse>> getRooms({
    required String buildingId,
    String? floorId,
    String? categoryId,
  }) async {
    final params = <String, String>{'building_id': buildingId};
    if (floorId != null) params['floor_id'] = floorId;
    if (categoryId != null) params['category_id'] = categoryId;
    final res = await _dio.get('/api/hotel/rooms', queryParameters: params);
    if (res.data is List) {
      return (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(RoomResponse.fromJson)
          .toList();
    }
    return [];
  }

  // ============================================================
  // RATE PLANS (Public)
  // ============================================================

  static Future<List<PricingPlanResponse>> getActiveRatePlans({String category = 'ROOM'}) async {
    final res = await _dio.get('/api/pricing/plans', queryParameters: {'category': category});
    if (res.data is List) {
      return (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(PricingPlanResponse.fromJson)
          .toList();
    }
    return [];
  }

  // ============================================================
  // GUEST MANAGEMENT
  // ============================================================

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

  static Future<HotelGuest?> findGuestByPhone(String propertyId, String phone) async {
    try {
      final res = await _dio.get(
        '/api/hotel/guests',
        queryParameters: {'property_id': propertyId, 'phone': phone},
      );
      if (res.data is List && (res.data as List).isNotEmpty) {
        return HotelGuest.fromJson((res.data as List).first as Map<String, dynamic>);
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

  // ============================================================
  // RESERVATIONS
  // ============================================================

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

    final res = await _dio.get('/api/hotel/reservations', queryParameters: params);
    if (res.data is Map<String, dynamic>) {
      return ReservationListResponse.fromJson(res.data as Map<String, dynamic>);
    }
    return ReservationListResponse(total: 0, offset: 0, limit: limit, reservations: []);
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

  static Future<HotelReservation> createWalkInReservation(WalkInReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/walk-in', data: request.toJson());
    return _parseReservationResponse(res);
  }

  static Future<HotelReservation> createPhoneReservation(PhoneReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/phone', data: request.toJson());
    return _parseReservationResponse(res);
  }

  static Future<HotelReservation> createWebsiteReservation(WebsiteReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/website', data: request.toJson());
    return _parseReservationResponse(res);
  }

  static Future<HotelReservation> createOtaReservation(OtaReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/ota', data: request.toJson());
    return _parseReservationResponse(res);
  }

  static Future<HotelReservation> createCorporateReservation(CorporateReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/corporate', data: request.toJson());
    return _parseReservationResponse(res);
  }

  static Future<HotelReservation> createTravelAgentReservation(TravelAgentReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/travel-agent', data: request.toJson());
    return _parseReservationResponse(res);
  }

  static Future<HotelReservation> createGroupReservation(GroupReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/group', data: request.toJson());
    return _parseReservationResponse(res);
  }

  static Future<HotelReservation> createRepeatGuestReservation(RepeatGuestReservationCreate request) async {
    final res = await _dio.post('/api/hotel/reservations/repeat-guest', data: request.toJson());
    return _parseReservationResponse(res);
  }

  static HotelReservation _parseReservationResponse(Response res) {
    if (res.data is Map<String, dynamic>) {
      final data = res.data as Map<String, dynamic>;
      if (data['reservation'] is Map) {
        return HotelReservation.fromJson(data['reservation'] as Map<String, dynamic>);
      }
      return HotelReservation.fromJson(data);
    }
    throw Exception('Invalid reservation response');
  }

  static Future<void> cancelReservation(String reservationId, {String? reason, String? cancellationFee}) async {
    await _dio.patch(
      '/api/hotel/reservations/$reservationId/cancel',
      data: {
        if (reason != null) 'reason': reason,
        if (cancellationFee != null) 'cancellation_fee': cancellationFee,
      },
    );
  }

  // ============================================================
  // CHECK-IN / CHECK-OUT
  // ============================================================

  static Future<void> checkIn(String reservationId, CheckInRequest request) async {
    await _dio.post('/api/hotel/check-in/$reservationId', data: request.toJson());
  }

  static Future<void> transferRoom(String reservationId, RoomTransferRequest request) async {
    await _dio.post('/api/hotel/reservations/$reservationId/transfer', data: request.toJson());
  }

  static Future<void> extendStay(String reservationId, StayExtensionRequest request) async {
    await _dio.post('/api/hotel/reservations/$reservationId/extend', data: request.toJson());
  }

  static Future<void> postRestaurantCharge(RestaurantRoomPostingRequest request) async {
    await _dio.post('/api/hotel/restaurant/post-to-room', data: request.toJson());
  }

  // ============================================================
  // FOLIO & PAYMENTS
  // ============================================================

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

  static Future<void> recordPayment(String folioId, CheckoutSettlementRequest request) async {
    await _dio.post('/api/hotel/folios/$folioId/payments', data: request.toJson());
  }

  static Future<void> checkout(String reservationId, CheckoutSettlementRequest request) async {
    await _dio.post('/api/hotel/checkout/$reservationId', data: request.toJson());
  }

  // ============================================================
  // CORPORATE / TRAVEL AGENT / OTA / GROUP
  // ============================================================

  static Future<List<HotelCorporate>> listCorporates(String propertyId) async {
    final res = await _dio.get('/api/hotel/reservations/corporates', queryParameters: {'property_id': propertyId});
    if (res.data is List) {
      return (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(HotelCorporate.fromJson)
          .toList();
    }
    return [];
  }

  static Future<HotelCorporate> createCorporate(CorporateCreateRequest request) async {
    final res = await _dio.post('/api/hotel/reservations/corporates', data: request.toJson());
    if (res.data is Map<String, dynamic>) {
      return HotelCorporate.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Failed to create corporate');
  }

  // ============================================================
  // HOUSEKEEPING
  // ============================================================

  static Future<HousekeepingTask> createHousekeepingTask(HousekeepingTaskCreateRequest request) async {
    final res = await _dio.post('/api/hotel/housekeeping/tasks', data: request.toJson());
    if (res.data is Map<String, dynamic>) {
      return HousekeepingTask.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Failed to create housekeeping task');
  }

  static Future<void> updateHousekeepingTaskStatus(String taskId, HousekeepingStatusUpdateRequest request) async {
    await _dio.patch('/api/hotel/housekeeping/tasks/$taskId/status', data: request.toJson());
  }

  // ============================================================
  // ROOM SERVICE
  // ============================================================

  static Future<RoomServiceOrder> createRoomServiceOrder(RoomServiceOrderCreateRequest request) async {
    final res = await _dio.post('/api/hotel/room-service/orders', data: request.toJson());
    if (res.data is Map<String, dynamic>) {
      return RoomServiceOrder.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Failed to create room service order');
  }

  static Future<void> updateRoomServiceOrderStatus(String orderId, RoomServiceStatusUpdateRequest request) async {
    await _dio.patch('/api/hotel/room-service/orders/$orderId/status', data: request.toJson());
  }

  // ============================================================
  // MAINTENANCE
  // ============================================================

  static Future<MaintenanceTicket> createMaintenanceTicket(MaintenanceTicketCreateRequest request) async {
    final res = await _dio.post('/api/hotel/maintenance/tickets', data: request.toJson());
    if (res.data is Map<String, dynamic>) {
      return MaintenanceTicket.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Failed to create maintenance ticket');
  }

  static Future<void> updateMaintenanceTicketStatus(String ticketId, MaintenanceStatusUpdateRequest request) async {
    await _dio.patch('/api/hotel/maintenance/tickets/$ticketId/status', data: request.toJson());
  }

  // ============================================================
  // STAFF MANAGEMENT
  // ============================================================

  static Future<List<Map<String, dynamic>>> listBuildingStaff(String buildingId) async {
    final res = await _dio.get('/api/hotel/staff/buildings/$buildingId');
    if (res.data is List) {
      return (res.data as List).whereType<Map<String, dynamic>>().toList();
    }
    return [];
  }

  static Future<void> updateStaff(String userId, StaffAssignRequest request) async {
    await _dio.patch('/api/hotel/staff/$userId', data: request.toJson());
  }

  static Future<void> resetStaffPassword(String userId, {String? newPassword}) async {
    final params = <String, String>{};
    if (newPassword != null) params['new_password'] = newPassword;
    await _dio.post('/api/hotel/staff/$userId/reset-password', queryParameters: params);
  }

  // ============================================================
  // REPORTS & ANALYTICS
  // ============================================================

  static Future<Map<String, dynamic>> getSourceBreakdown({
    required String propertyId,
    required String startDate,
    required String endDate,
  }) async {
    final res = await _dio.get('/api/hotel/reservations/analytics/source-breakdown', queryParameters: {
      'property_id': propertyId,
      'start_date': startDate,
      'end_date': endDate,
    });
    if (res.data is Map<String, dynamic>) {
      return res.data as Map<String, dynamic>;
    }
    return {};
  }

  static Future<Map<String, dynamic>> getHotelSummary(String propertyId) async {
    final res = await _dio.get('/api/hotel/reports/summary', queryParameters: {'property_id': propertyId});
    if (res.data is Map<String, dynamic>) {
      return res.data as Map<String, dynamic>;
    }
    return {};
  }

  // ============================================================
  // ERROR HANDLING
  // ============================================================

  static String extractErrorMessage(Object error) {
    return HotelBuildingService.extractErrorMessage(error);
  }
}