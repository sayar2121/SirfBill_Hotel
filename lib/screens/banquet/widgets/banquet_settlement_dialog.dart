import 'package:material_ui/material_ui.dart';
import '../models/banquet_models.dart';
import '../services/banquet_service.dart';

class BanquetSettlementDialog extends StatefulWidget {
  final String bookingId;
  final VoidCallback onMutated;

  const BanquetSettlementDialog({
    super.key,
    required this.bookingId,
    required this.onMutated,
  });

  @override
  State<BanquetSettlementDialog> createState() => _BanquetSettlementDialogState();
}

class _BanquetSettlementDialogState extends State<BanquetSettlementDialog> {
  bool _loading = true;
  bool _busy = false;
  bool _editing = false;
  String? _error;
  BanquetBooking? _booking;

  final _payAmtCtrl = TextEditingController();
  final _payRefCtrl = TextEditingController();
  String _payMode = 'UPI';
  bool _settleComplete = true;

  late TextEditingController _rentCtrl;
  late TextEditingController _cateringCtrl;
  late TextEditingController _decorCtrl;
  late TextEditingController _discountCtrl;
  late TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _rentCtrl = TextEditingController();
    _cateringCtrl = TextEditingController();
    _decorCtrl = TextEditingController();
    _discountCtrl = TextEditingController();
    _notesCtrl = TextEditingController();
    _load();
  }

  @override
  void dispose() {
    _payAmtCtrl.dispose();
    _payRefCtrl.dispose();
    _rentCtrl.dispose();
    _cateringCtrl.dispose();
    _decorCtrl.dispose();
    _discountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final b = await BanquetService.fetchBookingDetail(widget.bookingId);
      if (!mounted) return;
      _syncCtrls(b);
      setState(() { _booking = b; _loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = BanquetService.extractErrorMessage(e); });
    }
  }

  void _syncCtrls(BanquetBooking b) {
    _payAmtCtrl.text = b.balanceDue > 0 ? b.balanceDue.toStringAsFixed(0) : '';
    _rentCtrl.text = b.hallRent.toStringAsFixed(0);
    _cateringCtrl.text = b.cateringAmount.toStringAsFixed(0);
    _decorCtrl.text = b.decorationAmount.toStringAsFixed(0);
    _discountCtrl.text = b.discountAmount.toStringAsFixed(0);
    _notesCtrl.text = b.notes;
  }

  Future<void> _collectPayment() async {
    final amt = double.tryParse(_payAmtCtrl.text.trim());
    if (amt == null || amt <= 0) {
      setState(() => _error = 'Enter a valid payment amount.');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      final updated = await BanquetService.collectPayment(widget.bookingId, {
        'amount': amt.toStringAsFixed(2),
        'mode': _payMode,
        if (_payRefCtrl.text.trim().isNotEmpty) 'reference_no': _payRefCtrl.text.trim(),
        'settle_and_complete': _settleComplete,
      });
      if (!mounted) return;
      _syncCtrls(updated);
      setState(() { _booking = updated; _busy = false; });
      widget.onMutated();
    } catch (e) {
      if (!mounted) return;
      setState(() { _busy = false; _error = BanquetService.extractErrorMessage(e); });
    }
  }

  Future<void> _saveEdit() async {
    setState(() { _busy = true; _error = null; });
    try {
      final updated = await BanquetService.updateBooking(widget.bookingId, {
        'hall_rent': _rentCtrl.text.trim(),
        'catering_amount': _cateringCtrl.text.trim(),
        'decoration_amount': _decorCtrl.text.trim(),
        'discount_amount': _discountCtrl.text.trim(),
        'notes': _notesCtrl.text.trim(),
      });
      if (!mounted) return;
      _syncCtrls(updated);
      setState(() { _booking = updated; _busy = false; _editing = false; });
      widget.onMutated();
    } catch (e) {
      if (!mounted) return;
      setState(() { _busy = false; _error = BanquetService.extractErrorMessage(e); });
    }
  }

  Future<void> _cancelBooking() async {
    setState(() { _busy = true; _error = null; });
    try {
      final updated = await BanquetService.cancelBooking(widget.bookingId);
      if (!mounted) return;
      setState(() { _booking = updated; _busy = false; });
      widget.onMutated();
    } catch (e) {
      if (!mounted) return;
      setState(() { _busy = false; _error = BanquetService.extractErrorMessage(e); });
    }
  }

  Future<void> _deleteBooking() async {
    setState(() { _busy = true; _error = null; });
    try {
      await BanquetService.deleteBooking(widget.bookingId);
      if (!mounted) return;
      Navigator.pop(context);
      widget.onMutated();
    } catch (e) {
      if (!mounted) return;
      setState(() { _busy = false; _error = BanquetService.extractErrorMessage(e); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = _booking;
    return AlertDialog(
      title: Text(b != null ? '${b.bookingCode} • ${b.eventTitle}' : 'Event Quotation & Settlement'),
      content: SizedBox(
        width: 540,
        child: _loading
            ? const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null)
                      Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5))),
                    if (b != null) ...[
                      _kv('Client', '${b.clientName} (${b.clientPhone})'),
                      _kv('Hall & Date', '${b.hallName} • ${b.eventDate} (${b.expectedGuests} guests)'),
                      _kv('Status', '${b.status} • Payment: ${b.paymentStatus}'),
                      const Divider(height: 18),
                      if (_editing) ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            SizedBox(width: 120, child: TextField(controller: _rentCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Hall Rent', isDense: true, border: OutlineInputBorder()))),
                            SizedBox(width: 120, child: TextField(controller: _cateringCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Catering', isDense: true, border: OutlineInputBorder()))),
                            SizedBox(width: 120, child: TextField(controller: _decorCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Decor', isDense: true, border: OutlineInputBorder()))),
                            SizedBox(width: 120, child: TextField(controller: _discountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Discount', isDense: true, border: OutlineInputBorder()))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(controller: _notesCtrl, decoration: const InputDecoration(labelText: 'Notes', isDense: true, border: OutlineInputBorder())),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(onPressed: () => setState(() => _editing = false), child: const Text('Cancel')),
                            ElevatedButton(onPressed: _busy ? null : _saveEdit, child: const Text('Save Quotation')),
                          ],
                        ),
                      ] else ...[
                        _kv('Total Quotation', '₹${b.totalQuotation.toStringAsFixed(0)}'),
                        _kv('Advance Paid', '₹${b.advancePaid.toStringAsFixed(0)}'),
                        _kv('Balance Due', '₹${b.balanceDue.toStringAsFixed(0)}'),
                      ],
                      if (b.balanceDue > 0 && b.status != 'Cancelled') ...[
                        const Divider(height: 20),
                        const Text('Collect Payment / Final Settlement', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            SizedBox(width: 150, child: TextField(controller: _payAmtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (₹)', isDense: true, border: OutlineInputBorder()))),
                            SizedBox(
                              width: 140,
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: _payMode,
                                decoration: const InputDecoration(labelText: 'Mode', isDense: true, border: OutlineInputBorder()),
                                items: const ['Cash', 'UPI', 'Card', 'BankTransfer', 'Online'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                                onChanged: (v) { if (v != null) setState(() => _payMode = v); },
                              ),
                            ),
                            SizedBox(width: 190, child: TextField(controller: _payRefCtrl, decoration: const InputDecoration(labelText: 'Reference No', isDense: true, border: OutlineInputBorder()))),
                          ],
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Settle & Mark Completed if balance becomes 0', style: TextStyle(fontSize: 12)),
                          value: _settleComplete,
                          onChanged: (v) => setState(() => _settleComplete = v ?? true),
                        ),
                        ElevatedButton.icon(
                          onPressed: _busy ? null : _collectPayment,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                          icon: const Icon(Icons.payments_outlined, size: 16),
                          label: const Text('Record Payment'),
                        ),
                      ],
                      if (b.payments.isNotEmpty) ...[
                        const Divider(height: 20),
                        Text('Payment History (${b.payments.length})', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                        const SizedBox(height: 6),
                        ...b.payments.map((p) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text('• ₹${p.amount.toStringAsFixed(0)} via ${p.mode}${p.referenceNo.isNotEmpty ? ' (${p.referenceNo})' : ''}', style: const TextStyle(fontSize: 12)),
                            )),
                      ],
                    ],
                  ],
                ),
              ),
      ),
      actions: [
        if (b != null && b.status != 'Completed' && b.status != 'Cancelled')
          TextButton(onPressed: _busy ? null : () => setState(() => _editing = !_editing), child: Text(_editing ? 'Close Edit' : 'Edit Quote')),
        if (b != null && b.status != 'Completed' && b.status != 'Cancelled')
          TextButton(onPressed: _busy ? null : _cancelBooking, style: TextButton.styleFrom(foregroundColor: const Color(0xFFD97706)), child: const Text('Cancel Event')),
        if (b != null && b.status != 'Completed')
          TextButton(onPressed: _busy ? null : _deleteBooking, style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)), child: const Text('Delete')),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
      ],
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            SizedBox(width: 120, child: Text(k, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)))),
            Expanded(child: Text(v, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700))),
          ],
        ),
      );
}
