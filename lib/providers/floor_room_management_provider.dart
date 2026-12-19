import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../notifiers/floor_room_management_notifier.dart';

export '../notifiers/floor_room_management_notifier.dart';

final floorRoomManagementProvider = NotifierProvider<FloorRoomManagementNotifier, FloorRoomManagementState>(
  FloorRoomManagementNotifier.new,
);