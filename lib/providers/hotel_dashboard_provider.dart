import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../notifiers/hotel_dashboard_notifier.dart';

final hotelDashboardProvider = NotifierProvider<HotelDashboardNotifier, HotelDashboardState>(
  HotelDashboardNotifier.new,
);
