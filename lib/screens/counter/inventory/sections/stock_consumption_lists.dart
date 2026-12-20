part of 'stock_consumption_section.dart';

Widget _buildEventsList(List<StockConsumptionGroup> events, bool isDark,
    {bool shrinkWrap = false}) {
  final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

  return ListView.builder(
    shrinkWrap: shrinkWrap,
    physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
    padding: EdgeInsets.all(shrinkWrap ? 14 : 24),
    itemCount: events.length,
    itemBuilder: (context, index) {
      final c = events[index];
      final isReversal = c.reason == 'REVERSAL';
      final isWastage = c.reason == 'WASTAGE';
      final accentColor = isReversal
          ? const Color(0xFF3B82F6)
          : (isWastage ? const Color(0xFFEF4444) : const Color(0xFF10B981));
      final reasonBadge =
          isReversal ? 'RESTOCKED' : (isWastage ? 'WASTAGE' : 'CONSUMED');

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color:
                  isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
        ),
        child: ExpansionTile(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          tilePadding: const EdgeInsets.all(16),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(
                isReversal ? Icons.replay_rounded : Icons.soup_kitchen_rounded,
                color: accentColor,
                size: 22),
          ),
          title: Row(
            children: [
              Text(
                c.dishName,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF0F172A)),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(4)),
                child: Text(c.orderId,
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3B82F6))),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4)),
                child: Text(reasonBadge,
                    style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: accentColor)),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6.0),
            child: Row(
              children: [
                Text(
                  '${c.portionsPrepared} portions prepared • Cost: ₹${c.totalBatchCost.toStringAsFixed(2)}',
                  style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B)),
                ),
                const SizedBox(width: 12),
                Text(
                  dateFormat.format(c.timestamp),
                  style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? const Color(0xFF64748B)
                          : const Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${c.deductions.length} commodity lines',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF0F172A))),
              const SizedBox(height: 2),
              Text(isReversal ? 'Restored to shelf' : 'Deducted from stock',
                  style: TextStyle(
                      fontSize: 11,
                      color: accentColor,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(12)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('AUTOMATED DEDUCTION TRACE (DUAL-UOM NORMALIZED)',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  ...c.deductions.map((d) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle_outline_rounded,
                                size: 14, color: accentColor),
                            const SizedBox(width: 8),
                            Text(d,
                                style: TextStyle(
                                    fontSize: 12.5,
                                    color: isDark
                                        ? Colors.white70
                                        : Colors.black87)),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildLedgerStreamList(List<StockConsumptionItem> items, bool isDark,
    {bool shrinkWrap = false}) {
  final dateFormat = DateFormat('dd MMM, hh:mm a');

  return ListView.builder(
    shrinkWrap: shrinkWrap,
    physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
    padding: EdgeInsets.all(shrinkWrap ? 14 : 24),
    itemCount: items.length,
    itemBuilder: (context, index) {
      final item = items[index];
      final isReversal = item.reason == 'REVERSAL';
      final isWastage = item.reason == 'WASTAGE';
      final accentColor = isReversal
          ? const Color(0xFF3B82F6)
          : (isWastage ? const Color(0xFFEF4444) : const Color(0xFF10B981));

      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color:
                  isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(
                  isReversal
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  color: accentColor,
                  size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.ingredientName,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color:
                              isDark ? Colors.white : const Color(0xFF0F172A))),
                  const SizedBox(height: 2),
                  Text('${item.dishName} • Order: ${item.orderNumber}',
                      style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF64748B))),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                '${item.signedQuantity > 0 ? "+" : ""}${item.signedQuantity.toStringAsFixed(1)} ${item.unit}',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: accentColor),
              ),
            ),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('₹${item.totalCost.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text('WAC: ₹${item.unitCost.toStringAsFixed(2)}/${item.unit}',
                      style: TextStyle(
                          fontSize: 10.5,
                          color: isDark
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF64748B))),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Text(dateFormat.format(item.timestamp),
                style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? const Color(0xFF64748B)
                        : const Color(0xFF94A3B8))),
          ],
        ),
      );
    },
  );
}
