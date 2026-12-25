import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../notifiers/hotel_purchase_notifier.dart';

final hotelPurchaseProvider =
    NotifierProvider<HotelPurchaseNotifier, HotelPurchaseState>(
  HotelPurchaseNotifier.new,
);
