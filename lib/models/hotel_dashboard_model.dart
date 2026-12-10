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
    this.totalRooms = 64,
    this.availableRooms = 18,
    this.occupiedRooms = 36,
    this.reservedRooms = 5,
    this.dirtyRooms = 3,
    this.maintenanceRooms = 2,
    this.todaysCheckins = 12,
    this.todaysCheckouts = 9,
    this.expectedArrivals = 14,
    this.expectedDepartures = 11,
    this.roomRevenue = 148500,
    this.restaurantRevenue = 42850,
    this.banquetRevenue = 85000,
    this.totalCollection = 234200,
    this.outstandingPayments = 42150,
    this.occupancyPercentage = 78.1,
    this.adr = 4125,
    this.revpar = 3222,
  });

  factory HotelDashboardOverviewData.fromJson(Map<String, dynamic> json) {
    int i(String k, int def) => (json[k] as num?)?.toInt() ?? def;
    num n(String k, num def) => (json[k] as num?) ?? def;

    return HotelDashboardOverviewData(
      totalRooms: i('total_rooms', 64),
      availableRooms: i('available_rooms', 18),
      occupiedRooms: i('occupied_rooms', 36),
      reservedRooms: i('reserved_rooms', 5),
      dirtyRooms: i('dirty_rooms', 3),
      maintenanceRooms: i('maintenance_rooms', 2),
      todaysCheckins: i('todays_checkins', 12),
      todaysCheckouts: i('todays_checkouts', 9),
      expectedArrivals: i('expected_arrivals', 14),
      expectedDepartures: i('expected_departures', 11),
      roomRevenue: n('room_revenue', 148500),
      restaurantRevenue: n('restaurant_revenue', 42850),
      banquetRevenue: n('banquet_revenue', 85000),
      totalCollection: n('total_collection', 234200),
      outstandingPayments: n('outstanding_payments', 42150),
      occupancyPercentage: n('occupancy_percentage', 78.1),
      adr: n('adr', 4125),
      revpar: n('revpar', 3222),
    );
  }
}
