import 'package:material_ui/material_ui.dart';
import 'dashboard_card.dart';

class RevenueItem {
  final String title;
  final String amount;
  final String trend;
  final bool isPositive;
  final Color color;
  final bool isTotal;

  const RevenueItem({
    required this.title,
    required this.amount,
    required this.trend,
    required this.isPositive,
    required this.color,
    this.isTotal = false,
  });
}

List<RevenueItem> getDefaultRevenueItems() {
  return [
    const RevenueItem(title: 'Room Revenue', amount: '₹12,45,800', trend: '+8.2%', isPositive: true, color: Color(0xFF1D4ED8)),
    const RevenueItem(title: 'F&B Revenue', amount: '₹3,24,500', trend: '+5.1%', isPositive: true, color: Color(0xFF16A34A)),
    const RevenueItem(title: 'Spa & Wellness', amount: '₹1,87,200', trend: '-2.3%', isPositive: false, color: Color(0xFFD97706)),
    const RevenueItem(title: 'Other Services', amount: '₹89,400', trend: '+12.5%', isPositive: true, color: Color(0xFF7C3AED)),
    const RevenueItem(title: 'Total Revenue', amount: '₹18,46,900', trend: '+7.8%', isPositive: true, color: Color(0xFF0F172A), isTotal: true),
  ];
}

class RevenueSummary extends StatelessWidget {
  final List<RevenueItem> items;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;

  const RevenueSummary({
    super.key,
    required this.items,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      title: 'Revenue Summary',
      subtitle: 'This month vs last month',
      icon: Icons.attach_money_rounded,
      iconColor: const Color(0xFF16A34A),
      cardBg: cardBg,
      borderColor: borderColor,
      isDark: isDark,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      child: Column(
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Container(
            margin: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: item.isTotal ? const Color(0xFF1D4ED8).withValues(alpha: 0.1) : (isDark ? const Color(0xFF334155) : const Color(0xFFF8FAFC)),
              borderRadius: BorderRadius.circular(12),
              border: item.isTotal ? Border.all(color: const Color(0xFF1D4ED8).withValues(alpha: 0.3)) : Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item.isTotal ? Icons.account_balance_wallet_rounded : Icons.receipt_long_rounded, color: item.color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: TextStyle(fontSize: 12.5, fontWeight: item.isTotal ? FontWeight.bold : FontWeight.w600, color: textPrimary)),
                      Text(item.trend, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: item.isPositive ? const Color(0xFF16A34A) : const Color(0xFFDC2626))),
                    ],
                  ),
                ),
                Text(
                  item.amount,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: item.isTotal ? FontWeight.bold : FontWeight.w600,
                    color: item.isTotal ? const Color(0xFF1D4ED8) : textPrimary,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}