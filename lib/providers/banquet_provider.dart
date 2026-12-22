import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../notifiers/banquet_notifier.dart';

final banquetProvider = NotifierProvider<BanquetNotifier, BanquetState>(
  BanquetNotifier.new,
);
