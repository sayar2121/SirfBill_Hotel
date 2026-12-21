/// Front desk WebSocket event models.
library;

enum FrontDeskWsEvent {
  roomStatusUpdated,
  roomServiceUpdated,
  maintenanceUpdated;

  static FrontDeskWsEvent? fromString(String value) {
    return values.firstWhere(
      (event) =>
          event.name.toLowerCase().replaceAll('_', '.') == value.toLowerCase(),
      orElse: () => throw ArgumentError('Unknown event: $value'),
    );
  }
}

class WsRoomStatusUpdate {
  final String roomId;
  final String status;

  WsRoomStatusUpdate({required this.roomId, required this.status});

  factory WsRoomStatusUpdate.fromJson(Map<String, dynamic> json) {
    return WsRoomStatusUpdate(
      roomId: json['room_id']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}

class WsRoomServiceUpdate {
  final String orderId;
  final String status;

  WsRoomServiceUpdate({required this.orderId, required this.status});

  factory WsRoomServiceUpdate.fromJson(Map<String, dynamic> json) {
    return WsRoomServiceUpdate(
      orderId: json['order_id']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}

class WsMaintenanceUpdate {
  final String ticketId;
  final String status;

  WsMaintenanceUpdate({required this.ticketId, required this.status});

  factory WsMaintenanceUpdate.fromJson(Map<String, dynamic> json) {
    return WsMaintenanceUpdate(
      ticketId: json['ticket_id']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}

class WsEvent {
  final FrontDeskWsEvent event;
  final dynamic payload;

  WsEvent({required this.event, required this.payload});

  factory WsEvent.fromJson(Map<String, dynamic> json) {
    final eventString = json['event']?.toString() ?? '';
    final event = FrontDeskWsEvent.values.firstWhere(
      (value) => value.name == eventString.toLowerCase().replaceAll('.', '_'),
      orElse: () => throw ArgumentError('Unknown event: $eventString'),
    );

    final payload = switch (event) {
      FrontDeskWsEvent.roomStatusUpdated => WsRoomStatusUpdate.fromJson(json),
      FrontDeskWsEvent.roomServiceUpdated => WsRoomServiceUpdate.fromJson(json),
      FrontDeskWsEvent.maintenanceUpdated => WsMaintenanceUpdate.fromJson(json),
    };

    return WsEvent(event: event, payload: payload);
  }
}
