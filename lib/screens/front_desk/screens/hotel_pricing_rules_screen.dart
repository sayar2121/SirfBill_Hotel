import 'package:material_ui/material_ui.dart';

class HotelPricingRulesScreen extends StatefulWidget {
  const HotelPricingRulesScreen({super.key});

  @override
  State<HotelPricingRulesScreen> createState() =>
      _HotelPricingRulesScreenState();
}

class _HotelPricingRulesScreenState extends State<HotelPricingRulesScreen> {
  int _activeTab = 0;
  bool _seasonalEnabled = true;
  bool _dynamicEnabled = true;
  bool _offersEnabled = true;
  String _seasonName = 'Holiday Season';
  int _seasonAdjustment = 30;

  bool _highOccupancyRule = true;
  bool _weekdayDiscountRule = true;
  bool _longStayRule = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final isWide = MediaQuery.of(context).size.width >= 950;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.sell_rounded, size: 22, color: Color(0xFF1D4ED8)),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Pricing Rules', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                            Text('Set pricing strategy and special rules', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                          ],
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.bar_chart_rounded, size: 17),
                      label: const Text('View Analytics', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor),
                  ),
                  child: Wrap(
                    spacing: 4,
                    children: List.generate(4, (i) {
                      const labels = ['General Pricing', 'Seasonal Pricing', 'Special Offers', 'Bulk Update'];
                      final sel = _activeTab == i;
                      return GestureDetector(
                        onTap: () => setState(() => _activeTab = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: sel ? const Color(0xFF0F172A) : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            labels[i],
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: sel ? FontWeight.w600 : FontWeight.w500,
                              color: sel ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF475569)),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const Divider(height: 24),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildBasePriceTable(borderColor)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildSeasonalCard(borderColor)),
                    ],
                  )
                else ...[
                  _buildBasePriceTable(borderColor),
                  const SizedBox(height: 16),
                  _buildSeasonalCard(borderColor),
                ],
                const SizedBox(height: 16),
                _buildDynamicRulesCard(borderColor),
                const SizedBox(height: 16),
                _buildSpecialOffersCard(borderColor),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D4ED8).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_rounded, size: 18, color: Color(0xFF1D4ED8)),
                      SizedBox(width: 10),
                      Text('Pricing rules will be applied automatically during booking.', style: TextStyle(fontSize: 12.5)),
                    ],
                  ),
                ),
              ],
            ),
      ),
    );
  }

  Widget _buildBasePriceTable(Color borderColor) {
    const rows = [
      ('Standard', '₹4,000', '₹4,500'),
      ('Deluxe', '₹4,500', '₹5,000'),
      ('Suite', '₹6,500', '₹7,500'),
      ('Premium', '₹7,000', '₹8,500'),
    ];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.payments_outlined, size: 16, color: Color(0xFF1D4ED8)),
              ),
              const SizedBox(width: 8),
              const Text('Base Price by Room Type', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 12),
          Table(
            border: TableBorder.all(color: borderColor, borderRadius: BorderRadius.circular(10)),
            children: [
              TableRow(
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
                ),
                children: const [
                  Padding(padding: EdgeInsets.all(10), child: Text('Room Type', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
                  Padding(padding: EdgeInsets.all(10), child: Text('Weekday (Mon-Thu)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                  Padding(padding: EdgeInsets.all(10), child: Text('Weekend (Fri-Sun)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                ],
              ),
              ...rows.map((r) => TableRow(children: [
                    Padding(padding: const EdgeInsets.all(10), child: Text(r.$1, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600))),
                    Padding(padding: const EdgeInsets.all(10), child: Text(r.$2, style: const TextStyle(fontSize: 12.5))),
                    Padding(padding: const EdgeInsets.all(10), child: Text(r.$3, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF1D4ED8)))),
                  ])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSeasonalCard(Color borderColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldFill = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.calendar_month_outlined, size: 16, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 8),
                  const Text('Seasonal Pricing', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                ],
              ),
              Switch(value: _seasonalEnabled, activeThumbColor: const Color(0xFF1D4ED8), onChanged: (v) => setState(() => _seasonalEnabled = v)),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _seasonName,
            decoration: InputDecoration(
              labelText: 'Season Name',
              isDense: true,
              filled: true,
              fillColor: fieldFill,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
            ),
            items: const ['Holiday Season', 'Peak Summer', 'Monsoon Offer']
                .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13))))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _seasonName = v);
            },
          ),
          const SizedBox(height: 12),
          InputDecorator(
            decoration: InputDecoration(
              labelText: 'Date Range',
              isDense: true,
              filled: true,
              fillColor: fieldFill,
              prefixIcon: const Icon(Icons.date_range_outlined, size: 16),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
            ),
            child: const Text('24 Dec 2026 – 02 Jan 2027', style: TextStyle(fontSize: 12.5)),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: fieldFill,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Price Adjustment', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                Row(
                  children: [
                    IconButton(onPressed: () => setState(() => _seasonAdjustment -= 5), icon: const Icon(Icons.remove_circle_outline, size: 20)),
                    Text('+$_seasonAdjustment %', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8))),
                    IconButton(onPressed: () => setState(() => _seasonAdjustment += 5), icon: const Icon(Icons.add_circle_outline, size: 20)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicRulesCard(Color borderColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.bolt_rounded, size: 16, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 8),
                  const Text('Dynamic Rules', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                ],
              ),
              Switch(value: _dynamicEnabled, activeThumbColor: const Color(0xFF1D4ED8), onChanged: (v) => setState(() => _dynamicEnabled = v)),
            ],
          ),
          const SizedBox(height: 6),
          _ruleRow('Increase price for high occupancy', 'When occupancy > 80%', '+20 %', _highOccupancyRule, (v) => setState(() => _highOccupancyRule = v)),
          _ruleRow('Apply weekday discount', 'Mon – Thu', '-10 %', _weekdayDiscountRule, (v) => setState(() => _weekdayDiscountRule = v)),
          _ruleRow('Apply long stay discount', 'Stay 3+ nights', '-15 %', _longStayRule, (v) => setState(() => _longStayRule = v)),
        ],
      ),
    );
  }

  Widget _ruleRow(String title, String cond, String adj, bool val, ValueChanged<bool> onChanged) {
    final isPositive = adj.startsWith('+');
    final badgeColor = isPositive ? const Color(0xFF16A34A) : const Color(0xFF1D4ED8);
    return Row(
      children: [
        Checkbox(value: val, activeColor: const Color(0xFF1D4ED8), onChanged: (v) => onChanged(v ?? false)),
        Expanded(child: Text(title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500))),
        Text(cond, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        const SizedBox(width: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(adj, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: badgeColor)),
        ),
      ],
    );
  }

  Widget _buildSpecialOffersCard(Color borderColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.card_giftcard_rounded, size: 16, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 8),
                  const Text('Special Offers', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                ],
              ),
              Switch(value: _offersEnabled, activeThumbColor: const Color(0xFF1D4ED8), onChanged: (v) => setState(() => _offersEnabled = v)),
            ],
          ),
          const SizedBox(height: 8),
          _offerRow('Corporate Discount', 'For corporate guests', '-15%'),
          const SizedBox(height: 10),
          _offerRow('Early Bird Offer', 'Book 30 days in advance', '-10%'),
        ],
      ),
    );
  }

  Widget _offerRow(String title, String sub, String badge) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              Text(sub, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(14)),
          child: Text(badge, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
        const SizedBox(width: 10),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.edit_outlined, size: 14),
          label: const Text('Edit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }
}
