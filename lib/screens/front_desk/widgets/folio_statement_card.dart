import 'package:material_ui/material_ui.dart';
import '../models/pms_reservation_models.dart';

/// Shared itemized Folio Statement & Post-Checkout Receipt widget so both views match line-for-line.
class FolioStatementCard extends StatelessWidget {
  final PmsReservationFullDetails details;
  final bool isReceipt;
  final double? settlementPaidNow;
  final String? settlementMode;
  final String? settlementRef;

  const FolioStatementCard({
    super.key,
    required this.details,
    this.isReceipt = false,
    this.settlementPaidNow,
    this.settlementMode,
    this.settlementRef,
  });

  double _num(dynamic v) => double.tryParse((v ?? 0).toString()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final folio = details.folio;
    final folioNo = (folio?['folio_number'] ?? details.summary.bookingCode).toString();
    final charges = details.folioItems;
    final payments = details.folioPayments;

    final itemsSum = charges.fold<double>(0, (s, c) => s + _num(c['amount'] ?? c['total_amount']));
    final totalCharges = charges.isNotEmpty
        ? itemsSum
        : _num(folio?['total_charges'] ?? folio?['total_amount'] ?? details.summary.totalAmount);
    final totalTaxes = _num(folio?['total_taxes']);
    final grandTotal = totalCharges + totalTaxes;

    final basePaid = payments.isNotEmpty
        ? payments.fold<double>(0, (s, p) => s + _num(p['amount']))
        : _num(folio?['total_payments'] ?? details.summary.advanceAmount);

    final extraPaid = (isReceipt && (settlementPaidNow ?? 0) > 0 && payments.isEmpty) ? (settlementPaidNow ?? 0) : 0.0;
    final totalPaid = (isReceipt && payments.isNotEmpty && (settlementPaidNow ?? 0) > 0 && basePaid < grandTotal)
        ? (basePaid + (settlementPaidNow ?? 0))
        : (basePaid + extraPaid);
    final balance = (grandTotal - totalPaid).clamp(0.0, double.infinity);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(isReceipt ? Icons.receipt_long_rounded : Icons.description_outlined, size: 16, color: const Color(0xFF1E3A8A)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isReceipt ? 'Detailed Check-Out Receipt • $folioNo' : 'Detailed Folio Statement • $folioNo',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: (balance <= 0.01 ? const Color(0xFF16A34A) : const Color(0xFFD97706)).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  balance <= 0.01 ? 'Settled' : 'Balance Due',
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: balance <= 0.01 ? const Color(0xFF16A34A) : const Color(0xFFD97706)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${details.summary.guestName} • ${details.summary.bookingCode} • Room ${details.summary.roomNumber ?? 'Assigned'} (${details.summary.checkInDate} → ${details.summary.checkOutDate}, ${details.summary.nights}N)',
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
          ),
          const Divider(height: 16),
          const Text('CHARGES BREAKDOWN', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFF64748B), letterSpacing: 0.5)),
          const SizedBox(height: 6),
          if (charges.isEmpty)
            _lineRow(
              'Room Tariff (${details.summary.nights} Night${details.summary.nights == 1 ? '' : 's'})',
              '',
              totalCharges,
            )
          else
            ...charges.map((c) {
              final desc = (c['description'] ?? c['title'] ?? c['item_type'] ?? 'Charge').toString();
              final type = (c['item_type'] ?? '').toString();
              final qty = _num(c['quantity']);
              final unitP = _num(c['unit_price']);
              final amt = _num(c['amount'] ?? c['total_amount']);
              final meta = [
                if (type.isNotEmpty) type,
                if (qty > 1 && unitP > 0) '${qty.toStringAsFixed(0)} × ₹${unitP.toStringAsFixed(0)}',
                if ((c['notes'] ?? '').toString().isNotEmpty) c['notes'].toString(),
              ].join(' • ');
              return _lineRow(desc, meta, amt);
            }),
          const Divider(height: 14),
          const Text('PAYMENTS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFF64748B), letterSpacing: 0.5)),
          const SizedBox(height: 6),
          if (payments.isEmpty && totalPaid <= 0)
            const Padding(
              padding: EdgeInsets.only(bottom: 4),
              child: Text('No payments recorded yet.', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            )
          else ...[
            ...payments.map((p) {
              final mode = (p['payment_mode'] ?? p['mode'] ?? 'Payment').toString();
              final ref = (p['reference_no'] ?? '').toString();
              final dt = (p['payment_date'] ?? p['created_at'] ?? '').toString().split('T').first;
              final amt = _num(p['amount']);
              return _lineRow('$mode${ref.isNotEmpty ? ' ($ref)' : ''}', dt, amt, valueColor: const Color(0xFF16A34A));
            }),
            if (payments.isEmpty && basePaid > 0) _lineRow('Advance / Paid Previously', '', basePaid, valueColor: const Color(0xFF16A34A)),
            if (isReceipt && (settlementPaidNow ?? 0) > 0 && basePaid < grandTotal)
              _lineRow(
                'Check-Out Settlement (${settlementMode ?? 'Payment'}${(settlementRef ?? '').isNotEmpty ? ' • $settlementRef' : ''})',
                DateTime.now().toIso8601String().split('T').first,
                settlementPaidNow!,
                valueColor: const Color(0xFF16A34A),
              ),
          ],
          const Divider(height: 16),
          _totalRow('Total Charges', totalCharges, bold: false),
          if (totalTaxes > 0) _totalRow('Taxes', totalTaxes, bold: false),
          _totalRow('Total Paid', totalPaid, bold: false, color: const Color(0xFF16A34A)),
          const SizedBox(height: 4),
          _totalRow(
            balance <= 0.01 ? 'Final Balance' : 'Balance Due',
            balance,
            bold: true,
            color: balance > 0.01 ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
          ),
        ],
      ),
    );
  }

  Widget _lineRow(String title, String subtitle, double amount, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
                if (subtitle.isNotEmpty) Text(subtitle, style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('₹${amount.toStringAsFixed(2)}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: valueColor ?? const Color(0xFF0F172A))),
        ],
      ),
    );
  }

  Widget _totalRow(String label, double amount, {required bool bold, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: bold ? 13 : 12, fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: const Color(0xFF334155))),
          Text('₹${amount.toStringAsFixed(2)}', style: TextStyle(fontSize: bold ? 13.5 : 12, fontWeight: bold ? FontWeight.w800 : FontWeight.w700, color: color ?? const Color(0xFF0F172A))),
        ],
      ),
    );
  }
}
