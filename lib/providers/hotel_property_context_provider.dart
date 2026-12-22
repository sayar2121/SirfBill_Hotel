import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../notifiers/hotel_property_context_notifier.dart';

final hotelPropertyContextProvider =
    NotifierProvider<HotelPropertyContextNotifier, HotelPropertyContextState>(
  HotelPropertyContextNotifier.new,
);
