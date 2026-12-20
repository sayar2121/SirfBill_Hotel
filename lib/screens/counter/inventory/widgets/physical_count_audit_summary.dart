part of 'physical_count_audit_dialog.dart';

mixin _PhysicalCountAuditSummaryMixin on State<PhysicalCountAuditDialog> {
  void _showAuditSummaryModal(Map<String, dynamic> res, int count) {
    double parseVal(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    final batchId = res['audit_batch_id']?.toString() ??
        'BATCH-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final itemsAdjusted = res['items_adjusted'] ?? count;
    final netVariance = parseVal(res['net_variance_rupees']);
    final surplus = parseVal(res['total_surplus_rupees']);
    final deficit = parseVal(res['total_deficit_rupees']);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded,
                color: Color(0xFF10B981), size: 24),
            SizedBox(width: 8),
            Text('Audit Batch Recorded',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Audit Batch ID: $batchId',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13)),
              const Divider(height: 20),
              _summaryRow('Items Counted:', '$count ingredients'),
              _summaryRow(
                  'Ledger Adjustments:', '$itemsAdjusted entries posted'),
              _summaryRow('Total Surplus:', '₹${surplus.toStringAsFixed(2)}',
                  valueColor: Colors.teal),
              _summaryRow('Total Deficit:', '₹${deficit.toStringAsFixed(2)}',
                  valueColor: Colors.red),
              const Divider(height: 20),
              _summaryRow(
                'Net Variance Impact:',
                '₹${netVariance.toStringAsFixed(2)}',
                isBold: true,
                valueColor: netVariance >= 0 ? Colors.teal : Colors.red,
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {bool isBold = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
