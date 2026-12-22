import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../notifiers/guest_crm_notifier.dart';

final guestCrmProvider = NotifierProvider<GuestCrmNotifier, GuestCrmState>(
  GuestCrmNotifier.new,
);
