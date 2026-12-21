import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/front_desk_booking_models.dart';
import '../services/front_desk_booking_service.dart';

class BookingReceiptModal extends StatefulWidget {
  final FrontDeskBookingResult initialResult;

  const BookingReceiptModal({super.key, required this.initialResult});

  @override
  State<BookingReceiptModal> createState() => _BookingReceiptModalState();
}

class _BookingReceiptModalState extends State<BookingReceiptModal> {
  late FrontDeskBookingResult _result;
  bool _collecting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _result = widget.initialResult;
  }

  Future<void> _openPdf() async {
    final url = _result.fullReceiptUrl;
    if (url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _collectDuePayment() async {
    final amtCtrl = TextEditingController(text: _result.balanceDue.toStringAsFixed(2));
    final refCtrl = TextEditingController();
    var mode = 'UPI';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Collect Due Payment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: amtCtrl, decoration: const InputDecoration(labelText: 'Amount (₹)', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: mode,
                decoration: const InputDecoration(labelText: 'Payment Mode', border: OutlineInputBorder()),
                items: const ['Cash', 'UPI', 'Card', 'BankTransfer', 'Online']
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) { if (v != null) setLocal(() => mode = v); },
              ),
              const SizedBox(height: 10),
              TextField(controller: refCtrl, decoration: const InputDecoration(labelText: 'Reference # (optional)', border: OutlineInputBorder())),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Collect')),
          ],
        ),
      ),
    );
    if (confirmed != true) return;

    setState(() {
      _collecting = true;
      _error = null;
    });
    try {
      final updated = await FrontDeskBookingService.collectPayment(
        reservationId: _result.reservationId,
        amount: amtCtrl.text.trim(),
        mode: mode,
        referenceNo: refCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _result = updated;
        _collecting = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _collecting = false;
        _error = FrontDeskBookingService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _result.receipt;
    final isPaid = _result.balanceDue <= 0;
    final statusColor = isPaid ? const Color(0xFF16A34A) : const Color(0xFFD97706);

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A)),
          const SizedBox(width: 8),
          const Expanded(child: Text('Booking Confirmed & Receipt')),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
            child: Text(_result.paymentStatus, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: statusColor)),
          ),
        ],
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_error != null) ...[
                Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
                const SizedBox(height: 8),
              ],
              _row('Booking Code', r.bookingCode.isNotEmpty ? r.bookingCode : _result.reservationId),
              _row('Folio Number', _result.folioNumber),
              _row('Guest', '${r.guestName} (${r.guestPhone})'),
              _row('Dates', '${r.checkInDate} → ${r.checkOutDate} (${r.nights}N)'),
              const Divider(height: 18),
              ...r.rooms.map((rm) {
                final ruleTxt = (rm.pricingRuleName != null && rm.pricingRuleName!.isNotEmpty)
                    ? ' • [${rm.pricingRuleName!}${rm.pricingAdjustmentAmount != null ? ': ${rm.pricingAdjustmentAmount! >= 0 ? '+' : ''}₹${rm.pricingAdjustmentAmount!.toStringAsFixed(0)}/night' : ''}]'
                    : '';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'Room ${rm.roomNumber} (${rm.categoryName}) • ₹${rm.nightlyRate.toStringAsFixed(0)}/night$ruleTxt',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                );
              }),
              const Divider(height: 18),
              _row('Total Charges', '₹${_result.totalCharges.toStringAsFixed(2)}'),
              _row('Advance / Paid', '₹${_result.advancePaid.toStringAsFixed(2)}'),
              _row('Balance Due', '₹${_result.balanceDue.toStringAsFixed(2)}'),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
        if (_result.balanceDue > 0)
          OutlinedButton.icon(
            onPressed: _collecting ? null : _collectDuePayment,
            icon: const Icon(Icons.payments_outlined, size: 16),
            label: Text(_collecting ? 'Collecting...' : 'Collect Due Payment'),
          ),
        if (_result.fullReceiptUrl.isNotEmpty)
          ElevatedButton.icon(
            onPressed: _openPdf,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
            icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
            label: const Text('View / Print PDF Receipt'),
          ),
      ],
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
          Text(v.isEmpty ? '—' : v, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
