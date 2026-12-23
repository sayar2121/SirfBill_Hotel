import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../config/api_constants.dart';
import '../models/pms_reservation_models.dart';
import '../services/pms_reservation_service.dart';

class ReservationCheckOutDialog extends StatefulWidget {
  final String reservationId;
  final VoidCallback onSuccess;

  const ReservationCheckOutDialog({
    super.key,
    required this.reservationId,
    required this.onSuccess,
  });

  @override
  State<ReservationCheckOutDialog> createState() => _ReservationCheckOutDialogState();
}

class _ReservationCheckOutDialogState extends State<ReservationCheckOutDialog> {
  bool _loading = true;
  bool _submitting = false;
  String? _error;
  PmsReservationFullDetails? _details;
  Map<String, dynamic>? _completedResult;

  final _payCtrl = TextEditingController(text: '0.00');
  final _refCtrl = TextEditingController();
  String _paymentMode = 'UPI';
  bool _markRoomDirty = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _payCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final d = await PmsReservationService.fetchDetails(widget.reservationId);
      final bal = _balanceDue(d);
      if (!mounted) return;
      _payCtrl.text = bal > 0 ? bal.toStringAsFixed(2) : '0.00';
      setState(() { _details = d; _loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = PmsReservationService.extractErrorMessage(e); });
    }
  }

  double _balanceDue(PmsReservationFullDetails? d) {
    if (d == null) return 0;
    final folioBal = double.tryParse((d.folio?['balance_due'] ?? d.folio?['balance'] ?? '').toString());
    if (folioBal != null) return folioBal;
    return (d.summary.totalAmount - d.summary.advanceAmount).clamp(0, double.infinity);
  }

  Future<void> _submit() async {
    setState(() { _submitting = true; _error = null; });
    try {
      final res = await PmsReservationService.checkOut(
        reservationId: widget.reservationId,
        paymentAmount: _payCtrl.text.trim().isEmpty ? '0.00' : _payCtrl.text.trim(),
        paymentMode: _paymentMode,
        referenceNo: _refCtrl.text.trim().isEmpty ? null : _refCtrl.text.trim(),
        markRoomDirty: _markRoomDirty,
      );
      if (!mounted) return;
      widget.onSuccess();
      setState(() { _submitting = false; _completedResult = res; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _submitting = false; _error = PmsReservationService.extractErrorMessage(e); });
    }
  }

  Future<void> _openReceipt(String rawUrl) async {
    if (rawUrl.isEmpty) return;
    final full = rawUrl.startsWith('http') ? rawUrl : '${ApiConstants.baseUrl}$rawUrl';
    final uri = Uri.tryParse(full);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final d = _details;
    final bal = _balanceDue(d);
    final receiptUrl = (_completedResult?['receipt_url'] ?? '').toString();

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.logout_rounded, color: Color(0xFFEA580C)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _completedResult != null ? 'Check-Out Completed' : 'Check-Out & Folio Settlement',
              style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 460,
        child: _loading
            ? const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(8)),
                        child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (_completedResult != null) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(10)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Guest Checked Out & Folio Settled', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF15803D))),
                            const SizedBox(height: 4),
                            Text('Booking: ${d?.summary.bookingCode ?? ''} • ${d?.summary.guestName ?? ''}', style: const TextStyle(fontSize: 12.5)),
                            Text('Room Status: ${_markRoomDirty ? "Dirty (Housekeeping notified)" : "Available"}', style: const TextStyle(fontSize: 12.5)),
                          ],
                        ),
                      ),
                      if (receiptUrl.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () => _openReceipt(receiptUrl),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                          icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
                          label: const Text('Open Final PDF Receipt'),
                        ),
                      ],
                    ] else if (d != null) ...[
                      Text('${d.summary.guestName} • ${d.summary.bookingCode} (${d.summary.source})', style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(
                        'Room: ${d.summary.roomNumber ?? 'Assigned'} • ${d.summary.checkInDate} → ${d.summary.checkOutDate} (${d.summary.nights}N)',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      const Divider(height: 18),
                      _kv('Total Charges', '₹${(d.folio?['total_charges'] ?? d.summary.totalAmount).toString()}'),
                      _kv('Paid So Far', '₹${(d.folio?['total_payments'] ?? d.summary.advanceAmount).toString()}'),
                      _kv('Balance Due', '₹${bal.toStringAsFixed(2)}', bold: true, color: bal > 0 ? const Color(0xFFDC2626) : const Color(0xFF16A34A)),
                      const Divider(height: 18),
                      TextField(
                        controller: _payCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Collect Payment Now (₹)', isDense: true, border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _paymentMode,
                              decoration: const InputDecoration(labelText: 'Mode', isDense: true, border: OutlineInputBorder()),
                              items: const ['Cash', 'UPI', 'Card', 'BankTransfer'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                              onChanged: (v) { if (v != null) setState(() => _paymentMode = v); },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _refCtrl,
                              decoration: const InputDecoration(labelText: 'Reference No', isDense: true, border: OutlineInputBorder()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Mark room Dirty for Housekeeping', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                        value: _markRoomDirty,
                        onChanged: (v) => setState(() => _markRoomDirty = v),
                      ),
                    ],
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.pop(context, _completedResult != null),
          child: Text(_completedResult != null ? 'Done' : 'Cancel'),
        ),
        if (_completedResult == null && d != null)
          ElevatedButton.icon(
            onPressed: _submitting ? null : _submit,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEA580C), foregroundColor: Colors.white),
            icon: _submitting
                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.logout_rounded, size: 16),
            label: const Text('Confirm Check-Out'),
          ),
      ],
    );
  }

  Widget _kv(String k, String v, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
          Text(v, style: TextStyle(fontSize: 13, fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
