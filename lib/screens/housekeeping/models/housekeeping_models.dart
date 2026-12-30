class HousekeepingLinenItem {
  final String id;
  final String itemName;
  final int cleanCount;
  final int laundryCount;
  final String status;

  const HousekeepingLinenItem({
    required this.id,
    required this.itemName,
    this.cleanCount = 0,
    this.laundryCount = 0,
    this.status = 'In Stock',
  });

  factory HousekeepingLinenItem.fromJson(Map<String, dynamic> j) => HousekeepingLinenItem(
        id: (j['id'] ?? '').toString(),
        itemName: (j['item_name'] ?? j['name'] ?? '').toString(),
        cleanCount: (j['clean_count'] as num?)?.toInt() ?? 0,
        laundryCount: (j['laundry_count'] as num?)?.toInt() ?? 0,
        status: (j['status'] ?? 'In Stock').toString(),
      );
}

class MinibarCheckRecord {
  final String id;
  final String roomNumber;
  final String itemsSummary;
  final double amount;
  final String status;

  const MinibarCheckRecord({
    required this.id,
    required this.roomNumber,
    required this.itemsSummary,
    this.amount = 0,
    this.status = 'Checked',
  });

  factory MinibarCheckRecord.fromJson(Map<String, dynamic> j) => MinibarCheckRecord(
        id: (j['id'] ?? '').toString(),
        roomNumber: (j['room_number'] ?? '').toString(),
        itemsSummary: (j['items_summary'] ?? '').toString(),
        amount: double.tryParse((j['amount'] ?? '0').toString()) ?? 0,
        status: (j['status'] ?? 'Checked').toString(),
      );
}

class LostFoundRecord {
  final String id;
  final String itemName;
  final String roomNumber;
  final String foundBy;
  final String status;
  final String foundDate;

  const LostFoundRecord({
    required this.id,
    required this.itemName,
    required this.roomNumber,
    this.foundBy = '',
    this.status = 'Stored',
    this.foundDate = '',
  });

  factory LostFoundRecord.fromJson(Map<String, dynamic> j) => LostFoundRecord(
        id: (j['id'] ?? '').toString(),
        itemName: (j['item_name'] ?? '').toString(),
        roomNumber: (j['room_number'] ?? '').toString(),
        foundBy: (j['found_by_name'] ?? j['found_by'] ?? '').toString(),
        status: (j['status'] ?? 'Stored').toString(),
        foundDate: (j['found_date'] ?? j['created_at'] ?? '').toString().split('T').first,
      );
}

class DamageReportRecord {
  final String id;
  final String roomNumber;
  final String description;
  final String severity;
  final double estimatedCost;
  final String status;
  final String? reservationId;
  final String bookingCode;
  final String guestName;
  final String paymentStatus; // Paid | Resolved | Due
  final double balanceDue;

  const DamageReportRecord({
    required this.id,
    required this.roomNumber,
    required this.description,
    this.severity = 'Medium',
    this.estimatedCost = 0,
    this.status = 'Reported',
    this.reservationId,
    this.bookingCode = '',
    this.guestName = '',
    this.paymentStatus = 'Due',
    this.balanceDue = 0,
  });

  bool get isPaymentResolved {
    final p = paymentStatus.trim().toLowerCase();
    return p == 'paid' || p == 'resolved' || p == 'settled' || status.trim().toLowerCase() == 'resolved';
  }

  factory DamageReportRecord.fromJson(Map<String, dynamic> j) {
    final status = (j['status'] ?? 'Reported').toString();
    final est = double.tryParse((j['estimated_cost'] ?? '0').toString()) ?? 0;
    final bal = double.tryParse((j['balance_due'] ?? '').toString());
    final rawPay = (j['payment_status'] ?? '').toString().trim();
    final derivedPay = rawPay.isNotEmpty
        ? rawPay
        : (status == 'Resolved' || (bal != null && bal <= 0) ? 'Resolved' : 'Due');
    return DamageReportRecord(
      id: (j['id'] ?? '').toString(),
      roomNumber: (j['room_number'] ?? '').toString(),
      description: (j['description'] ?? '').toString(),
      severity: (j['severity'] ?? 'Medium').toString(),
      estimatedCost: est,
      status: status,
      reservationId: j['reservation_id']?.toString(),
      bookingCode: (j['booking_code'] ?? '').toString(),
      guestName: (j['guest_name'] ?? '').toString(),
      paymentStatus: derivedPay,
      balanceDue: bal ?? (derivedPay == 'Resolved' ? 0 : est),
    );
  }
}

class HousekeepingRoomRow {
  final String id, roomNumber, categoryName, status;
  final bool isReserved;
  final String? nextReservationDate;
  const HousekeepingRoomRow({
    required this.id,
    required this.roomNumber,
    required this.categoryName,
    required this.status,
    this.isReserved = false,
    this.nextReservationDate,
  });
}
