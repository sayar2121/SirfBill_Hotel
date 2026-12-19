import '../config/api_client.dart';
import '../models/hotel_dashboard_model.dart';
import '../screens/admin/services/hotel_building_service.dart';

class HotelDashboardService {
  static Future<HotelDashboardOverviewData> fetchOverview() async {
    final propertyId = await HotelBuildingService.resolveDefaultPropertyId();

    HotelDashboardOverviewData overview = const HotelDashboardOverviewData();
    try {
      final res = await ApiClient().dio.get(
        '/api/hotel/dashboard/overview',
        queryParameters: {
          if (propertyId.isNotEmpty) 'property_id': propertyId,
        },
      );
      if (res.data is Map<String, dynamic>) {
        overview = HotelDashboardOverviewData.fromJson(res.data as Map<String, dynamic>);
      }
    } catch (_) {}

    // Always cross-check live room counts from full-details so Room Status Overview
    // matches the exact rooms shown in Room Management (including Maintenance, Dirty, etc.).
    try {
      final fullDetails = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propertyId);
      final rawRooms = fullDetails?.data['rooms'];
      if (rawRooms is List) {
        var available = 0;
        var occupied = 0;
        var reserved = 0;
        var dirty = 0;
        var maintenance = 0;
        for (final rm in rawRooms.whereType<Map<String, dynamic>>()) {
          final status = (rm['status']?.toString() ?? '').trim().toLowerCase();
          if (status == 'available' || status == 'clean' || status == 'inspected') {
            available++;
          } else if (status == 'occupied') {
            occupied++;
          } else if (status == 'reserved') {
            reserved++;
          } else if (status == 'dirty') {
            dirty++;
          } else if (status == 'maintenance' ||
              status == 'out_of_order' ||
              status == 'out of order' ||
              status == 'out_of_service') {
            maintenance++;
          }
        }
        overview = overview.copyWithRoomCounts(
          totalRooms: rawRooms.length,
          availableRooms: available,
          occupiedRooms: occupied,
          reservedRooms: reserved,
          dirtyRooms: dirty,
          maintenanceRooms: maintenance,
        );
      }
    } catch (_) {}

    return overview;
  }
}
