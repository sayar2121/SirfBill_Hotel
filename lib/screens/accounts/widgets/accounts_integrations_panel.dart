import 'package:material_ui/material_ui.dart';

class AccountsIntegrationsPanel extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;
  final bool isDark;

  const AccountsIntegrationsPanel({
    super.key,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    const integrations = [
      ('Room Revenue', '₹1,64,000', 'Auto-posted from Check-Out', Color(0xFF1D4ED8), Icons.hotel_rounded),
      ('Restaurant Revenue', '₹42,500', 'Room Service & Dining Transfers', Color(0xFF16A34A), Icons.restaurant_rounded),
      ('Banquet Revenue', '₹35,000', 'Event & Hall Bookings', Color(0xFF7C3AED), Icons.celebration_rounded),
      ('Laundry Revenue', '₹6,400', 'Guest Laundry Folios', Color(0xFF0F766E), Icons.local_laundry_service_rounded),
      ('Other Service Revenue', '₹4,800', 'Minibar & Spa Extras', Color(0xFF2563EB), Icons.room_service_rounded),
      ('Advance Deposits', '₹48,000', 'Check-In & Reservation Advances', Color(0xFF16A34A), Icons.savings_rounded),
      ('Refunds', '₹3,200', 'Cancelled Bookings', Color(0xFFDC2626), Icons.assignment_return_rounded),
      ('Discounts', '₹7,500', 'Corporate & Early Bird', Color(0xFFD97706), Icons.local_offer_rounded),
      ('Taxes (GST)', '₹28,400', '12% & 18% Tax Slabs', Color(0xFF1E3A8A), Icons.percent_rounded),
      ('Vendor Expense', '₹52,000', 'Purchase & Maintenance Bills', Color(0xFFDC2626), Icons.local_shipping_rounded),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.hub_rounded, size: 17, color: Color(0xFF1D4ED8)),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Accounting Integrations (Live Sync)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final cols = width >= 1100 ? 5 : (width >= 700 ? 3 : (width >= 420 ? 2 : 1));
              final itemWidth = (width - 12 * (cols - 1)) / cols;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: integrations.map((e) {
                  return Container(
                    width: itemWidth,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withValues(alpha: 0.03) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: e.$4.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                          child: Icon(e.$5, size: 17, color: e.$4),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                              Text(e.$3, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
                              const SizedBox(height: 2),
                              Text(e.$2, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: e.$4)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
