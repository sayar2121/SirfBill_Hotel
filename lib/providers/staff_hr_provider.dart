import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../notifiers/staff_hr_notifier.dart';

final staffHrProvider = NotifierProvider<StaffHrNotifier, StaffHrState>(
  StaffHrNotifier.new,
);
