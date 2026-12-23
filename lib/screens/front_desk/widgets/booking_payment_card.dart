import 'package:material_ui/material_ui.dart';
import '../models/hotel_pricing_models.dart';

class BookingPaymentCard extends StatelessWidget {
  final List<HotelPricingRule> pricingRules;
  final String selectedRuleChoice;
  final ValueChanged<String> onRuleChoiceChanged;
  final TextEditingController advanceCtrl;
  final TextEditingController requestsCtrl;
  final String paymentMode;
  final ValueChanged<String> onPaymentModeChanged;
  final int adults;
  final ValueChanged<int> onAdultsChanged;
  final int children;
  final ValueChanged<int> onChildrenChanged;
  final bool checkInNow;
  final bool isFutureCheckIn;
  final ValueChanged<bool> onCheckInNowChanged;
  final Color cardBg;
  final Color border;
  final Color textPrimary;

  const BookingPaymentCard({
    super.key,
    required this.pricingRules,
    required this.selectedRuleChoice,
    required this.onRuleChoiceChanged,
    required this.advanceCtrl,
    required this.requestsCtrl,
    required this.paymentMode,
    required this.onPaymentModeChanged,
    required this.adults,
    required this.onAdultsChanged,
    required this.children,
    required this.onChildrenChanged,
    required this.checkInNow,
    this.isFutureCheckIn = false,
    required this.onCheckInNowChanged,
    required this.cardBg,
    required this.border,
    required this.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final validChoice = selectedRuleChoice == 'auto' ||
            selectedRuleChoice == 'none' ||
            pricingRules.any((r) => r.id == selectedRuleChoice)
        ? selectedRuleChoice
        : 'auto';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: const Color(0xFF1E3A8A).withValues(alpha: 0.14),
                child: const Text('3', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF1E3A8A))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Pricing Rule, Payment & Check-In', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: textPrimary)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: validChoice,
            decoration: InputDecoration(
              labelText: 'Pricing Rule (Applied to Payment & Invoice)',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            items: [
              const DropdownMenuItem(value: 'auto', child: Text('Auto (Best Active Rule)')),
              const DropdownMenuItem(value: 'none', child: Text('Default Base Price (No Rule)')),
              ...pricingRules.map((r) => DropdownMenuItem(
                    value: r.id,
                    child: Text('${r.name} (${r.badgeText})'),
                  )),
            ],
            onChanged: (v) {
              if (v != null) onRuleChoiceChanged(v);
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 170,
                child: TextFormField(
                  controller: advanceCtrl,
                  decoration: InputDecoration(labelText: 'Advance Paid (₹)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                ),
              ),
              SizedBox(
                width: 170,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: paymentMode,
                  decoration: InputDecoration(labelText: 'Payment Mode', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  items: const ['Cash', 'UPI', 'Card', 'BankTransfer', 'Online']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) { if (v != null) onPaymentModeChanged(v); },
                ),
              ),
              SizedBox(
                width: 100,
                child: TextFormField(
                  initialValue: '$adults',
                  decoration: InputDecoration(labelText: 'Adults', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  onChanged: (v) => onAdultsChanged(int.tryParse(v) ?? 1),
                ),
              ),
              SizedBox(
                width: 100,
                child: TextFormField(
                  initialValue: '$children',
                  decoration: InputDecoration(labelText: 'Children', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  onChanged: (v) => onChildrenChanged(int.tryParse(v) ?? 0),
                ),
              ),
              SizedBox(
                width: 260,
                child: TextFormField(
                  controller: requestsCtrl,
                  decoration: InputDecoration(labelText: 'Special Requests', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Check-in Immediately', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: textPrimary)),
                    Text(
                      isFutureCheckIn
                          ? 'Post-dated booking — saved as Booked (use Early Check-In if guest arrives early)'
                          : 'On = CheckedIn & Room Occupied • Off = Reserve for Later',
                      style: TextStyle(fontSize: 11.5, color: isFutureCheckIn ? const Color(0xFFD97706) : null),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isFutureCheckIn ? false : checkInNow,
                onChanged: isFutureCheckIn ? null : onCheckInNowChanged,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
