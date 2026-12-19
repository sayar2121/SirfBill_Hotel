import 'package:flutter/foundation.dart';
import '../config/api_client.dart';
import '../models/hotel_dashboard_model.dart';
import '../screens/admin/services/hotel_building_service.dart';
import '../screens/front_desk/services/hotel_floor_service.dart';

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
    } catch (e) {
      debugPrint('[HotelDashboardService] overview error: $e');
    }

    // Cross-check live room counts directly from the property's rooms so
    // Room Status Overview always matches Room Management exactly.
    try {
      final fullDetails = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propertyId);
      final statuses = <String>[];

      final rawRooms = fullDetails?.data['rooms'];
      if (rawRooms is List && rawRooms.isNotEmpty) {
        for (final rm in rawRooms.whereType<Map<String, dynamic>>()) {
          statuses.add((rm['status']?.toString() ?? '').trim().toLowerCase());
        }
      } else {
        // Fallback: aggregate from each building's floors-with-rooms
        final rawBuildings = fullDetails?.data['buildings'];
        if (rawBuildings is List) {
          for (final b in rawBuildings.whereType<Map<String, dynamic>>()) {
            final bid = b['id']?.toString() ?? '';
            if (bid.isEmpty) continue;
            try {
              final floorsRes = await HotelFloorService.fetchFloorsWithRooms(buildingId: bid);
              for (final f in floorsRes.floors) {
                for (final r in f.rooms) {
                  statuses.add(r.status.trim().toLowerCase());
                }
              }
            } catch (_) {}
          }
        }
      }

      if (statuses.isNotEmpty) {
        var available = 0;
        var occupied = 0;
        var reserved = 0;
        var dirty = 0;
        var maintenance = 0;
        for (final status in statuses) {
          if (status == 'available' || status == 'clean' || status == 'inspected') {
            available++;
          } else if (status == 'occupied') {
            occupied++;
          } else if (status == 'reserved') {
            reserved++;
          } else if (status == 'dirty') {
            dirty++;
          } else if (status.contains('maint') ||
              status.contains('out_of_order') ||
              status.contains('out of order') ||
              status.contains('out_of_service')) {
            maintenance++;
          }
        }
        overview = overview.copyWithRoomCounts(
          totalRooms: statuses.length,
          availableRooms: available,
          occupiedRooms: occupied,
          reservedRooms: reserved,
          dirtyRooms: dirty,
          maintenanceRooms: maintenance,
        );
      }
    } catch (e) {
      debugPrint('[HotelDashboardService] room counts sync error: $e');
    }

    return overview;
  }
}
