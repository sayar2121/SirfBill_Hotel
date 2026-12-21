class HotelPricingRule {
  final String id;
  final String propertyId;
  final String? buildingId;
  final String? roomCategoryId;
  final String name;
  final String reason;
  final String adjustmentType; // 'discount' | 'markup' | 'flat_override'
  final double percentage;
  final double? flatOverride;
  final String? startDate;
  final String? endDate;
  final List<String> daysOfWeek;
  final int priority;
  final bool isActive;
  final String createdAt;

  const HotelPricingRule({
    required this.id,
    required this.propertyId,
    this.buildingId,
    this.roomCategoryId,
    required this.name,
    this.reason = '',
    this.adjustmentType = 'discount',
    this.percentage = 0,
    this.flatOverride,
    this.startDate,
    this.endDate,
    this.daysOfWeek = const [],
    this.priority = 10,
    this.isActive = true,
    this.createdAt = '',
  });

  factory HotelPricingRule.fromJson(Map<String, dynamic> json) {
    final rawDays = json['days_of_week'];
    final days = rawDays is List ? rawDays.map((e) => e.toString()).toList() : const <String>[];
    return HotelPricingRule(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      buildingId: json['building_id']?.toString(),
      roomCategoryId: json['room_category_id']?.toString(),
      name: (json['name'] ?? 'Pricing Rule').toString(),
      reason: (json['reason'] ?? '').toString(),
      adjustmentType: (json['adjustment_type'] ?? 'discount').toString(),
      percentage: double.tryParse((json['percentage'] ?? '0').toString()) ?? 0,
      flatOverride: json['flat_override'] != null
          ? double.tryParse(json['flat_override'].toString())
          : null,
      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString(),
      daysOfWeek: days,
      priority: (json['priority'] as num?)?.toInt() ?? 10,
      isActive: json['is_active'] != false,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  String get badgeText {
    if (adjustmentType == 'flat_override' && flatOverride != null) {
      return 'Flat ₹${flatOverride!.toStringAsFixed(0)}';
    }
    if (adjustmentType == 'markup') {
      return '+${percentage.toStringAsFixed(percentage % 1 == 0 ? 0 : 1)}% Markup';
    }
    return '-${percentage.toStringAsFixed(percentage % 1 == 0 ? 0 : 1)}% Off';
  }
}

class HotelPricingHistoryItem {
  final String id;
  final String propertyId;
  final String? roomCategoryId;
  final String? pricingRuleId;
  final String action;
  final String ruleName;
  final String? adjustmentType;
  final double? percentage;
  final double? flatOverride;
  final double? previousBasePrice;
  final double? newBasePrice;
  final String notes;
  final String changedByName;
  final String createdAt;

  const HotelPricingHistoryItem({
    required this.id,
    required this.propertyId,
    this.roomCategoryId,
    this.pricingRuleId,
    required this.action,
    this.ruleName = '',
    this.adjustmentType,
    this.percentage,
    this.flatOverride,
    this.previousBasePrice,
    this.newBasePrice,
    this.notes = '',
    this.changedByName = '',
    this.createdAt = '',
  });

  factory HotelPricingHistoryItem.fromJson(Map<String, dynamic> json) {
    return HotelPricingHistoryItem(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      roomCategoryId: json['room_category_id']?.toString(),
      pricingRuleId: json['pricing_rule_id']?.toString(),
      action: (json['action'] ?? '').toString(),
      ruleName: (json['rule_name'] ?? '').toString(),
      adjustmentType: json['adjustment_type']?.toString(),
      percentage: json['percentage'] != null ? double.tryParse(json['percentage'].toString()) : null,
      flatOverride: json['flat_override'] != null ? double.tryParse(json['flat_override'].toString()) : null,
      previousBasePrice: json['previous_base_price'] != null
          ? double.tryParse(json['previous_base_price'].toString())
          : null,
      newBasePrice: json['new_base_price'] != null
          ? double.tryParse(json['new_base_price'].toString())
          : null,
      notes: (json['notes'] ?? '').toString(),
      changedByName: (json['changed_by_name'] ?? json['changed_by'] ?? '').toString(),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class PricingCalculationPreview {
  final String propertyId;
  final String categoryId;
  final String categoryName;
  final double defaultBasePrice;
  final double effectiveRate;
  final double adjustmentAmount;
  final Map<String, dynamic>? appliedRule;

  const PricingCalculationPreview({
    required this.propertyId,
    required this.categoryId,
    required this.categoryName,
    required this.defaultBasePrice,
    required this.effectiveRate,
    required this.adjustmentAmount,
    this.appliedRule,
  });

  factory PricingCalculationPreview.fromJson(Map<String, dynamic> json) {
    return PricingCalculationPreview(
      propertyId: json['property_id']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      categoryName: (json['category_name'] ?? '').toString(),
      defaultBasePrice: double.tryParse((json['default_base_price'] ?? '0').toString()) ?? 0,
      effectiveRate: double.tryParse((json['effective_rate'] ?? '0').toString()) ?? 0,
      adjustmentAmount: double.tryParse((json['adjustment_amount'] ?? '0').toString()) ?? 0,
      appliedRule: json['applied_rule'] is Map<String, dynamic>
          ? json['applied_rule'] as Map<String, dynamic>
          : null,
    );
  }
}
