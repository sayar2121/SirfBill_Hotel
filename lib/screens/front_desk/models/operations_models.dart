/// Operations Models (Housekeeping, Room Service, Maintenance)
library;

/// Housekeeping Models

class HousekeepingTask {
  final String id;
  final String propertyId;
  final String roomId;
  final String taskType; // Cleaning, TurnDown, DeepClean, Setup, Inspect
  final String priority; // Low, Medium, High, Urgent
  final String
      status; // Pending, Assigned, InProgress, Cleaning, Clean, Inspected, Available, Cancelled
  final String? assignedTo;
  final List<Map<String, dynamic>> checklist;
  final List<dynamic> minibarItems;
  final String? damageNotes;
  final String createdAt;
  final String updatedAt;

  const HousekeepingTask({
    required this.id,
    required this.propertyId,
    required this.roomId,
    required this.taskType,
    required this.priority,
    required this.status,
    this.assignedTo,
    required this.checklist,
    required this.minibarItems,
    this.damageNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory HousekeepingTask.fromJson(Map<String, dynamic> json) {
    return HousekeepingTask(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      roomId: json['room_id']?.toString() ?? '',
      taskType: json['task_type']?.toString() ?? 'Cleaning',
      priority: json['priority']?.toString() ?? 'Medium',
      status: json['status']?.toString() ?? 'Pending',
      assignedTo: json['assigned_to']?.toString(),
      checklist: (json['checklist'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e as Map<String, dynamic>))
              .toList() ??
          [],
      minibarItems: (json['minibar_items'] as List?) ?? [],
      damageNotes: json['damage_notes']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }
}

class HousekeepingTaskCreateRequest {
  final String propertyId;
  final String roomId;
  final String taskType;
  final String priority;
  final String status;
  final String? assignedTo;
  final List<Map<String, dynamic>> checklist;
  final List<dynamic> minibarItems;
  final String? damageNotes;

  HousekeepingTaskCreateRequest({
    required this.propertyId,
    required this.roomId,
    required this.taskType,
    required this.priority,
    required this.status,
    this.assignedTo,
    required this.checklist,
    required this.minibarItems,
    this.damageNotes,
  });

  Map<String, dynamic> toJson() => {
        'property_id': propertyId,
        'room_id': roomId,
        'task_type': taskType,
        'priority': priority,
        'status': status,
        if (assignedTo != null) 'assigned_to': assignedTo,
        'checklist': checklist,
        'minibar_items': minibarItems,
        if (damageNotes != null) 'damage_notes': damageNotes,
      };
}

class HousekeepingStatusUpdateRequest {
  final String status;
  final String? assignedTo;
  final List<Map<String, dynamic>>? checklist;
  final List<dynamic>? minibarItems;
  final String? damageNotes;

  HousekeepingStatusUpdateRequest({
    required this.status,
    this.assignedTo,
    this.checklist,
    this.minibarItems,
    this.damageNotes,
  });

  Map<String, dynamic> toJson() => {
        'status': status,
        if (assignedTo != null) 'assigned_to': assignedTo,
        if (checklist != null) 'checklist': checklist,
        if (minibarItems != null) 'minibar_items': minibarItems,
        if (damageNotes != null) 'damage_notes': damageNotes,
      };
}

/// Room Service Models

class RoomServiceOrder {
  final String id;
  final String propertyId;
  final String roomId;
  final String folioId;
  final String guestId;
  final String serviceType; // Food, Beverage, MiniBar, Laundry, Other
  final List<Map<String, dynamic>> items;
  final String totalAmount;
  final String
      status; // Pending, Confirmed, Preparing, Ready, Delivered, Cancelled
  final String? specialInstructions;
  final bool postedToFolio;
  final String createdAt;

  const RoomServiceOrder({
    required this.id,
    required this.propertyId,
    required this.roomId,
    required this.folioId,
    required this.guestId,
    required this.serviceType,
    required this.items,
    required this.totalAmount,
    required this.status,
    this.specialInstructions,
    required this.postedToFolio,
    required this.createdAt,
  });

  factory RoomServiceOrder.fromJson(Map<String, dynamic> json) {
    return RoomServiceOrder(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      roomId: json['room_id']?.toString() ?? '',
      folioId: json['folio_id']?.toString() ?? '',
      guestId: json['guest_id']?.toString() ?? '',
      serviceType: json['service_type']?.toString() ?? 'Food',
      items: (json['items'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e as Map<String, dynamic>))
              .toList() ??
          [],
      totalAmount: json['total_amount']?.toString() ?? '0.00',
      status: json['status']?.toString() ?? 'Pending',
      specialInstructions: json['special_instructions']?.toString(),
      postedToFolio: json['posted_to_folio'] == true,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class RoomServiceOrderCreateRequest {
  final String propertyId;
  final String roomId;
  final String folioId;
  final String guestId;
  final String serviceType;
  final List<Map<String, dynamic>> items;
  final String totalAmount;
  final String status;
  final String? specialInstructions;

  RoomServiceOrderCreateRequest({
    required this.propertyId,
    required this.roomId,
    required this.folioId,
    required this.guestId,
    required this.serviceType,
    required this.items,
    required this.totalAmount,
    required this.status,
    this.specialInstructions,
  });

  Map<String, dynamic> toJson() => {
        'property_id': propertyId,
        'room_id': roomId,
        'folio_id': folioId,
        'guest_id': guestId,
        'service_type': serviceType,
        'items': items,
        'total_amount': totalAmount,
        'status': status,
        if (specialInstructions != null)
          'special_instructions': specialInstructions,
      };
}

class RoomServiceStatusUpdateRequest {
  final String status;
  final String? assignedTo;

  RoomServiceStatusUpdateRequest({required this.status, this.assignedTo});

  Map<String, dynamic> toJson() => {
        'status': status,
        if (assignedTo != null) 'assigned_to': assignedTo,
      };
}

/// Maintenance Models

class MaintenanceTicket {
  final String id;
  final String propertyId;
  final String? roomId;
  final String title;
  final String description;
  final String priority; // Low, Medium, High, Critical
  final String status; // Open, InProgress, Approved, Completed, Rejected
  final bool blocksRoom;
  final String? cost;
  final String? assignedTo;
  final String createdAt;

  const MaintenanceTicket({
    required this.id,
    required this.propertyId,
    this.roomId,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.blocksRoom,
    this.cost,
    this.assignedTo,
    required this.createdAt,
  });

  factory MaintenanceTicket.fromJson(Map<String, dynamic> json) {
    return MaintenanceTicket(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      roomId: json['room_id']?.toString(),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      priority: json['priority']?.toString() ?? 'Medium',
      status: json['status']?.toString() ?? 'Open',
      blocksRoom: json['blocks_room'] == true,
      cost: json['cost']?.toString(),
      assignedTo: json['assigned_to']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class MaintenanceTicketCreateRequest {
  final String propertyId;
  final String? roomId;
  final String title;
  final String description;
  final String priority;
  final String status;
  final bool blocksRoom;
  final String? assignedTo;

  MaintenanceTicketCreateRequest({
    required this.propertyId,
    this.roomId,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.blocksRoom,
    this.assignedTo,
  });

  Map<String, dynamic> toJson() => {
        'property_id': propertyId,
        if (roomId != null) 'room_id': roomId,
        'title': title,
        'description': description,
        'priority': priority,
        'status': status,
        'blocks_room': blocksRoom,
        if (assignedTo != null) 'assigned_to': assignedTo,
      };
}

class MaintenanceStatusUpdateRequest {
  final String status;
  final String? cost;
  final String? assignedTo;

  MaintenanceStatusUpdateRequest(
      {required this.status, this.cost, this.assignedTo});

  Map<String, dynamic> toJson() => {
        'status': status,
        if (cost != null) 'cost': cost,
        if (assignedTo != null) 'assigned_to': assignedTo,
      };
}

/// Staff Models

class StaffAssignRequest {
  final String name;
  final String phone;
  final String email;
  final String? password;

  StaffAssignRequest({
    required this.name,
    required this.phone,
    required this.email,
    this.password,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'email': email,
        if (password != null) 'password': password,
      };
}
