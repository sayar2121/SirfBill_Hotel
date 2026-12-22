import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../notifiers/pricing_rules_notifier.dart';

final pricingRulesProvider = NotifierProvider<PricingRulesNotifier, PricingRulesState>(
  PricingRulesNotifier.new,
);
