class HotelDashboardOverviewData {
  final int totalRooms;
  final int availableRooms;
  final int occupiedRooms;
  final int reservedRooms;
  final int dirtyRooms;
  final int maintenanceRooms;
  final int todaysCheckins;
  final int todaysCheckouts;
  final int expectedArrivals;
  final int expectedDepartures;
  final num roomRevenue;
  final num restaurantRevenue;
  final num banquetRevenue;
  final num totalCollection;
  final num outstandingPayments;
  final num occupancyPercentage;
  final num adr;
  final num revpar;

  const HotelDashboardOverviewData({
    this.totalRooms = 0,
    this.availableRooms = 0,
    this.occupiedRooms = 0,
    this.reservedRooms = 0,
    this.dirtyRooms = 0,
    this.maintenanceRooms = 0,
    this.todaysCheckins = 0,
    this.todaysCheckouts = 0,
    this.expectedArrivals = 0,
    this.expectedDepartures = 0,
    this.roomRevenue = 0,
    this.restaurantRevenue = 0,
    this.banquetRevenue = 0,
    this.totalCollection = 0,
    this.outstandingPayments = 0,
    this.occupancyPercentage = 0,
    this.adr = 0,
    this.revpar = 0,
  });

  factory HotelDashboardOverviewData.fromJson(Map<String, dynamic> json) {
    int i(String k, [String? alt]) =>
        (json[k] as num?)?.toInt() ??
        (alt != null ? (json[alt] as num?)?.toInt() : null) ??
        0;
    num n(String k, [String? alt]) =>
        (json[k] as num?) ??
        (alt != null ? (json[alt] as num?) : null) ??
        0;

    return HotelDashboardOverviewData(
      totalRooms: i('total_rooms'),
      availableRooms: i('available_rooms', 'available'),
      occupiedRooms: i('occupied_rooms', 'occupied'),
      reservedRooms: i('reserved_rooms', 'reserved'),
      dirtyRooms: i('dirty_rooms', 'dirty'),
      maintenanceRooms: i('maintenance_rooms', 'maintenance'),
      todaysCheckins: i('todays_checkins'),
      todaysCheckouts: i('todays_checkouts'),
      expectedArrivals: i('expected_arrivals'),
      expectedDepartures: i('expected_departures'),
      roomRevenue: n('room_revenue'),
      restaurantRevenue: n('restaurant_revenue'),
      banquetRevenue: n('banquet_revenue'),
      totalCollection: n('total_collection'),
      outstandingPayments: n('outstanding_payments'),
      occupancyPercentage: n('occupancy_percentage'),
      adr: n('adr'),
      revpar: n('revpar'),
    );
  }

  HotelDashboardOverviewData copyWithRoomCounts({
    required int totalRooms,
    required int availableRooms,
    required int occupiedRooms,
    required int reservedRooms,
    required int dirtyRooms,
    required int maintenanceRooms,
  }) {
    final occPct = totalRooms > 0 ? (occupiedRooms / totalRooms) * 100.0 : 0.0;
    return HotelDashboardOverviewData(
      totalRooms: totalRooms,
      availableRooms: availableRooms,
      occupiedRooms: occupiedRooms,
      reservedRooms: reservedRooms,
      dirtyRooms: dirtyRooms,
      maintenanceRooms: maintenanceRooms,
      todaysCheckins: todaysCheckins,
      todaysCheckouts: todaysCheckouts,
      expectedArrivals: expectedArrivals,
      expectedDepartures: expectedDepartures,
      roomRevenue: roomRevenue,
      restaurantRevenue: restaurantRevenue,
      banquetRevenue: banquetRevenue,
      totalCollection: totalCollection,
      outstandingPayments: outstandingPayments,
      occupancyPercentage: occupancyPercentage > 0 ? occupancyPercentage : occPct,
      adr: adr,
      revpar: revpar,
    );
  }
}
