import 'package:material_ui/material_ui.dart';
import '../models/housekeeping_models.dart';
import '../services/housekeeping_service.dart';

/// Detail dialog for a Damage / Extra-Fine report with live Resolved <-> Due status toggle.
Future<void> showDamageReportDetailDialog(
  BuildContext context, {
  required DamageReportRecord report,
  required VoidCallback onUpdated,
}) async {
  var current = report;
  bool updating = false;
  String? err;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final isResolved = current.isPaymentResolved;
        final payColor = isResolved ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
        final nextStatus = isResolved ? 'Due' : 'Resolved';

        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.gavel_rounded, color: payColor),
              const SizedBox(width: 8),
              Expanded(child: Text('Damage / Extra-Fine • Room ${current.roomNumber}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: payColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: Text(isResolved ? 'Resolved' : 'Due', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: payColor)),
              ),
            ],
          ),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                _kv('Description', current.description),
                if (current.guestName.isNotEmpty) _kv('Guest', current.guestName),
                if (current.bookingCode.isNotEmpty) _kv('Booking #', current.bookingCode),
                _kv('Severity', current.severity),
                _kv('Report Status', current.status),
                _kv('Fine Amount', '₹${current.estimatedCost.toStringAsFixed(2)}'),
                _kv('Balance Due', '₹${current.balanceDue.toStringAsFixed(2)}', valueColor: payColor),
                _kv('Payment Status', current.paymentStatus, valueColor: payColor),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: updating ? null : () => Navigator.pop(ctx), child: const Text('Close')),
            ElevatedButton.icon(
              onPressed: updating
                  ? null
                  : () async {
                      setS(() { updating = true; err = null; });
                      try {
                        final updated = await HousekeepingService.updateDamageStatus(current.id, nextStatus);
                        if (updated != null) {
                          current = updated;
                        } else {
                          current = DamageReportRecord(
                            id: current.id,
                            roomNumber: current.roomNumber,
                            description: current.description,
                            severity: current.severity,
                            estimatedCost: current.estimatedCost,
                            status: nextStatus,
                            reservationId: current.reservationId,
                            bookingCode: current.bookingCode,
                            guestName: current.guestName,
                            paymentStatus: nextStatus,
                            balanceDue: nextStatus == 'Resolved' ? 0 : current.estimatedCost,
                          );
                        }
                        onUpdated();
                        if (ctx.mounted) setS(() => updating = false);
                      } catch (e) {
                        if (ctx.mounted) setS(() { updating = false; err = e.toString(); });
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: isResolved ? const Color(0xFFD97706) : const Color(0xFF16A34A),
                foregroundColor: Colors.white,
              ),
              icon: Icon(isResolved ? Icons.undo_rounded : Icons.check_circle_outline_rounded, size: 16),
              label: Text(updating ? 'Updating...' : (isResolved ? 'Mark as Due' : 'Mark as Resolved')),
            ),
          ],
        );
      },
    ),
  );
}

Widget _kv(String label, String value, {Color? valueColor}) => Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600))),
          Expanded(child: Text(value, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: valueColor))),
        ],
      ),
    );
