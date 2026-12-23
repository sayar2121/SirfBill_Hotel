import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../../admin/models/hotel_building_model.dart';
import '../../admin/models/room_category_model.dart';
import '../../admin/services/hotel_building_service.dart';
import '../../admin/services/room_category_service.dart';
import '../models/hotel_floor_model.dart';
import '../models/hotel_room_model.dart';
import 'hotel_floor_room_service.dart';
import 'hotel_floor_service.dart';

class RoomsWorkspaceData {
  final String propertyId;
  final String propertyName;
  final String tenantId;
  final List<HotelBuilding> buildings;
  final List<HotelFloorItem> floors;
  final List<RoomCategoryOption> categories;
  final List<HotelRoomItem> rooms;

  const RoomsWorkspaceData({
    required this.propertyId,
    required this.propertyName,
    required this.tenantId,
    required this.buildings,
    required this.floors,
    required this.categories,
    required this.rooms,
  });
}

class HotelRoomsService {
  static final Dio _dio = ApiClient().dio;

  static Future<RoomsWorkspaceData> loadWorkspace() async {
    final propRes = await HotelFloorService.fetchPropertyAndBuildings();
    if (propRes.propertyId.isEmpty) {
      return const RoomsWorkspaceData(
        propertyId: '',
        propertyName: '',
        tenantId: '',
        buildings: [],
        floors: [],
        categories: [],
        rooms: [],
      );
    }

    final categoryMap = <String, RoomCategoryOption>{};
    final fullCategoryMap = <String, RoomCategoryItem>{};
    final roomMetaById = <String, Map<String, dynamic>>{};
    try {
      final fullDetails = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propRes.propertyId);
      final rawRooms = fullDetails?.data['rooms'];
      if (rawRooms is List) {
        for (final rm in rawRooms.whereType<Map<String, dynamic>>()) {
          final rid = rm['id']?.toString() ?? '';
          if (rid.isNotEmpty) roomMetaById[rid] = rm;
        }
      }
    } catch (_) {}
    try {
      final propCats = await RoomCategoryService.fetchRoomCategories(propertyId: propRes.propertyId);
      for (final c in propCats) {
        fullCategoryMap[c.id] = c;
        categoryMap[c.id] = RoomCategoryOption(id: c.id, name: c.name);
      }
    } catch (_) {}

    final allFloors = <HotelFloorItem>[];
    final allRooms = <HotelRoomItem>[];

    for (final b in propRes.buildings) {
      try {
        final bCats = await RoomCategoryService.fetchRoomCategories(
          propertyId: propRes.propertyId,
          buildingId: b.id,
        );
        for (final c in bCats) {
          fullCategoryMap[c.id] = c;
          categoryMap[c.id] = RoomCategoryOption(id: c.id, name: c.name);
        }
      } catch (_) {}

      try {
        final floorsRes = await HotelFloorService.fetchFloorsWithRooms(
          buildingId: b.id,
          fallbackPropertyId: propRes.propertyId,
          fallbackTenantId: propRes.tenantId,
        );
        for (final f in floorsRes.floors) {
          allFloors.add(f);
          final displayFloor = f.name.trim().isNotEmpty
              ? f.name
              : (f.floorNumber == 0 ? 'Ground Floor' : 'Floor ${f.floorNumber}');
          for (final r in f.rooms) {
            final fullCat = fullCategoryMap[r.categoryId];
            final rmMeta = roomMetaById[r.id];
            List<String> parseList(dynamic raw) {
              if (raw is List) {
                return raw.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
              }
              if (raw is String && raw.trim().isNotEmpty) {
                try {
                  final decoded = jsonDecode(raw);
                  if (decoded is List) {
                    return decoded.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
                  }
                } catch (_) {}
              }
              return const <String>[];
            }

            final metaPhotos = parseList(rmMeta?['photos']);
            final roomPhotos = r.photos.isNotEmpty ? r.photos : metaPhotos;
            final metaAmenities = parseList(rmMeta?['amenities']);
            final roomAmenities = r.amenities.isNotEmpty ? r.amenities : metaAmenities;
            final catPhotos = fullCat?.photos ?? const <String>[];
            final catAmenities = fullCat?.amenities ?? const <String>[];
            final seenAmenities = <String>{};
            final effectiveAmenities = <String>[
              for (final a in [...catAmenities, ...roomAmenities])
                if (a.trim().isNotEmpty && seenAmenities.add(a.trim().toLowerCase())) a.trim(),
            ];
            final bedCfg = (r.bedConfig?.trim().isNotEmpty == true ? r.bedConfig! : rmMeta?['bed_config']?.toString().trim()) ?? '';

            allRooms.add(
              HotelRoomItem(
                id: r.id,
                tenantId: f.tenantId.isNotEmpty ? f.tenantId : propRes.tenantId,
                propertyId: f.propertyId.isNotEmpty ? f.propertyId : propRes.propertyId,
                buildingId: b.id,
                buildingName: b.name,
                floorId: f.id,
                floorNumber: f.floorNumber,
                floorName: displayFloor,
                categoryId: r.categoryId,
                categoryName: fullCat?.name ?? 'General Room',
                basePrice: fullCat?.basePrice ?? 0,
                maxAdults: fullCat?.maxAdults ?? 2,
                maxChildren: fullCat?.maxChildren ?? 1,
                extraBedCharge: fullCat?.extraBedCharge ?? 0,
                roomNumber: r.roomNumber,
                status: r.status,
                bedConfig: bedCfg.isNotEmpty ? bedCfg : 'Queen',
                amenities: effectiveAmenities,
                photos: roomPhotos,
                categoryPhotos: catPhotos,
                isActive: r.isActive,
                isReserved: rmMeta?['is_reserved'] == true,
                nextReservationDate: rmMeta?['next_reservation_date']?.toString(),
              ),
            );
          }
        }
      } catch (_) {}
    }

    allRooms.sort((a, b) {
      final bCmp = a.buildingName.compareTo(b.buildingName);
      if (bCmp != 0) return bCmp;
      final fCmp = a.floorNumber.compareTo(b.floorNumber);
      if (fCmp != 0) return fCmp;
      return a.roomNumber.compareTo(b.roomNumber);
    });

    return RoomsWorkspaceData(
      propertyId: propRes.propertyId,
      propertyName: propRes.propertyName,
      tenantId: propRes.tenantId,
      buildings: propRes.buildings,
      floors: allFloors,
      categories: categoryMap.values.toList()..sort((a, b) => a.name.compareTo(b.name)),
      rooms: allRooms,
    );
  }

  static Future<void> updateRoomStatus({
    required String roomId,
    required String status,
  }) async {
    await HotelFloorRoomService.updateRoomStatus(roomId: roomId, status: status);
  }

  /// Updates room status via the live endpoint, and attempts PATCH /api/hotel/rooms/{room_id}
  /// for full room metadata edits. Returns a warning note if the backend does not yet expose
  /// the full PATCH endpoint.
  static Future<String?> updateRoomDetails({
    required HotelRoomItem original,
    required String roomNumber,
    required String categoryId,
    required String status,
    required String bedConfig,
    required List<String> amenities,
  }) async {
    if (status != original.status) {
      await updateRoomStatus(roomId: original.id, status: status);
    }

    final metadataChanged = roomNumber.trim() != original.roomNumber ||
        categoryId != original.categoryId ||
        bedConfig.trim() != original.bedConfig ||
        jsonEncode(amenities) != jsonEncode(original.amenities);

    if (!metadataChanged) return null;

    try {
      await _dio.patch(
        '/api/hotel/rooms/${original.id}',
        data: {
          'room_number': roomNumber.trim(),
          'category_id': categoryId,
          'bed_config': bedConfig.trim(),
          'amenities': amenities,
        },
      );
      return null;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 404 || code == 405) {
        return 'Status saved. Full room edit endpoint (PATCH /api/hotel/rooms/{id}) is not yet enabled on the backend.';
      }
      rethrow;
    }
  }

  /// POST /api/hotel/reservations/{reservation_id}/transfer-room (200 OK)
  static Future<Map<String, dynamic>> transferGuestRoom({
    required String reservationId,
    required String newRoomId,
  }) async {
    final res = await _dio.post(
      '/api/hotel/reservations/$reservationId/transfer-room',
      data: {'new_room_id': newRoomId},
    );
    if (res.data is Map<String, dynamic>) {
      return res.data as Map<String, dynamic>;
    }
    return const {};
  }

  static Future<void> deleteRoom(String roomId) async {
    await _dio.delete('/api/hotel/rooms/$roomId');
  }

  static String extractErrorMessage(Object e) => HotelBuildingService.extractErrorMessage(e);
}
