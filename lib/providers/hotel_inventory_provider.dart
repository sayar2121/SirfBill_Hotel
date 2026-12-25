import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../notifiers/hotel_inventory_notifier.dart';

final hotelInventoryProvider =
    NotifierProvider<HotelInventoryNotifier, HotelInventoryState>(
  HotelInventoryNotifier.new,
);
