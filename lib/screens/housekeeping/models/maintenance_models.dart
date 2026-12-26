class MaintenanceTicket {
  final String id;
  final String ticketCode;
  final String propertyId;
  final String? roomId;
  final String? roomNumber;
  final String areaLabel;
  final String category;
  final String issue;
  final String priority; // Low, Medium, High, Critical
  final String assignedTo;
  final String? assignedStaffId;
  final bool blockRoom;
  final String? previousRoomStatus;
  final double estimatedCost;
  final double actualCost;
  final String status; // Pending, InProgress, Completed, Cancelled
  final String notes;
  final String reportedBy;
  final String createdAt;

  const MaintenanceTicket({
    required this.id,
    this.ticketCode = '',
    this.propertyId = '',
    this.roomId,
    this.roomNumber,
    this.areaLabel = '',
    this.category = 'General',
    required this.issue,
    this.priority = 'Medium',
    this.assignedTo = 'Unassigned',
    this.assignedStaffId,
    this.blockRoom = false,
    this.previousRoomStatus,
    this.estimatedCost = 0,
    this.actualCost = 0,
    this.status = 'Pending',
    this.notes = '',
    this.reportedBy = '',
    this.createdAt = '',
  });

  String get displayArea => (roomNumber != null && roomNumber!.isNotEmpty)
      ? 'Room $roomNumber'
      : (areaLabel.isNotEmpty ? areaLabel : 'Common Area');

  factory MaintenanceTicket.fromJson(Map<String, dynamic> j) => MaintenanceTicket(
        id: (j['id'] ?? '').toString(),
        ticketCode: (j['ticket_code'] ?? '').toString(),
        propertyId: (j['property_id'] ?? '').toString(),
        roomId: j['room_id']?.toString(),
        roomNumber: j['room_number']?.toString(),
        areaLabel: (j['area_label'] ?? '').toString(),
        category: (j['category'] ?? 'General').toString(),
        issue: (j['issue'] ?? '').toString(),
        priority: (j['priority'] ?? 'Medium').toString(),
        assignedTo: (j['assigned_to'] ?? 'Unassigned').toString(),
        assignedStaffId: j['assigned_staff_id']?.toString(),
        blockRoom: j['block_room'] == true,
        previousRoomStatus: j['previous_room_status']?.toString(),
        estimatedCost: double.tryParse((j['estimated_cost'] ?? '0').toString()) ?? 0,
        actualCost: double.tryParse((j['actual_cost'] ?? '0').toString()) ?? 0,
        status: (j['status'] ?? 'Pending').toString(),
        notes: (j['notes'] ?? '').toString(),
        reportedBy: (j['reported_by'] ?? j['created_by'] ?? j['assigned_by'] ?? '').toString(),
        createdAt: (j['created_at'] ?? '').toString().split('T').first,
      );
}
