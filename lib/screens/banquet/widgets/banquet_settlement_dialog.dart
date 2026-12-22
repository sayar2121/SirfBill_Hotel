import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../config/api_constants.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../../front_desk/widgets/guest_identity_documents_section.dart';
import '../models/banquet_models.dart';
import '../services/banquet_service.dart';

Future<void> showBanquetBookingDetailPanel({
  required BuildContext context,
  required String bookingId,
  String? initialReceiptUrl,
  bool initialEditing = false,
  required VoidCallback onMutated,
}) {
  return showResponsiveDetailPanel<void>(
    context: context,
    barrierLabel: 'Event Booking Details',
    desktopWidth: 500,
    dialogMaxWidth: 600,
    child: BanquetSettlementDialog(
      bookingId: bookingId,
      initialReceiptUrl: initialReceiptUrl,
      initialEditing: initialEditing,
      asSidePanel: true,
      onMutated: onMutated,
    ),
  );
}

class BanquetSettlementDialog extends StatefulWidget {
  final String bookingId;
  final String? initialReceiptUrl;
  final bool initialEditing;
  final bool asSidePanel;
  final VoidCallback onMutated;

  const BanquetSettlementDialog({
    super.key,
    required this.bookingId,
    this.initialReceiptUrl,
    this.initialEditing = false,
    this.asSidePanel = false,
    required this.onMutated,
  });

  @override
  State<BanquetSettlementDialog> createState() => _BanquetSettlementDialogState();
}

class _BanquetSettlementDialogState extends State<BanquetSettlementDialog> {
  static const _eventTypes = ['Wedding', 'Corporate', 'Birthday', 'Anniversary', 'Conference'];
  static const _statuses = ['Enquiry', 'Quoted', 'Confirmed', 'Completed'];

  bool _loading = true;
  bool _busy = false;
  late bool _editing;
  bool _showUploadDocs = false;
  String? _error;
  BanquetBooking? _booking;
  String? _receiptUrl;

  final _payAmtCtrl = TextEditingController();
  final _payRefCtrl = TextEditingController();
  String _payMode = 'UPI';
  final List<PendingGuestDoc> _extraDocs = [];

  final _titleCtrl = TextEditingController();
  final _clientNameCtrl = TextEditingController();
  final _clientPhoneCtrl = TextEditingController();
  final _guestsCtrl = TextEditingController();
  final _rentCtrl = TextEditingController();
  final _cateringCtrl = TextEditingController();
  final _decorCtrl = TextEditingController();
  final _discountPctCtrl = TextEditingController();
  final _discountAmtCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _editEventType = 'Wedding';
  String _editStatus = 'Confirmed';
  DateTime _editStartDate = DateUtils.dateOnly(DateTime.now());
  DateTime _editEndDate = DateUtils.dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    _editing = widget.initialEditing;
    _receiptUrl = widget.initialReceiptUrl;
    _load();
  }

  @override
  void dispose() {
    for (final c in [
      _payAmtCtrl, _payRefCtrl, _titleCtrl, _clientNameCtrl, _clientPhoneCtrl,
      _guestsCtrl, _rentCtrl, _cateringCtrl, _decorCtrl, _discountPctCtrl, _discountAmtCtrl, _notesCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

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
    _titleCtrl.text = b.eventTitle;
    _clientNameCtrl.text = b.clientName;
    _clientPhoneCtrl.text = b.clientPhone;
    _guestsCtrl.text = '${b.expectedGuests}';
    _rentCtrl.text = b.hallRent.toStringAsFixed(0);
    _cateringCtrl.text = b.cateringAmount.toStringAsFixed(0);
    _decorCtrl.text = b.decorationAmount.toStringAsFixed(0);
    _discountPctCtrl.text = b.discountPercentage.toStringAsFixed(0);
    _discountAmtCtrl.text = b.discountAmount.toStringAsFixed(0);
    _notesCtrl.text = b.notes;
    _editEventType = _eventTypes.contains(b.eventType) ? b.eventType : 'Wedding';
    _editStatus = _statuses.contains(b.status) ? b.status : 'Confirmed';
    _editStartDate = DateUtils.dateOnly(DateTime.tryParse(b.eventDate) ?? DateTime.now());
    _editEndDate = DateUtils.dateOnly(DateTime.tryParse(b.eventEndDate) ?? _editStartDate);
    if (_editEndDate.isBefore(_editStartDate)) _editEndDate = _editStartDate;
    if (b.receiptUrl != null && b.receiptUrl!.isNotEmpty) _receiptUrl = b.receiptUrl;
  }

  Future<void> _openReceiptPdf() async {
    var raw = _receiptUrl ?? '';
    if (raw.isEmpty) {
      setState(() => _busy = true);
      try {
        raw = await BanquetService.fetchBookingReceiptUrl(widget.bookingId);
        if (mounted) setState(() { _receiptUrl = raw; _busy = false; });
      } catch (e) {
        if (mounted) setState(() { _busy = false; _error = BanquetService.extractErrorMessage(e); });
        return;
      }
    }
    if (raw.isEmpty) return;
    final full = raw.startsWith('http') ? raw : '${ApiConstants.baseUrl}$raw';
    final uri = Uri.tryParse(full);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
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
        'settle_and_complete': false,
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
        'event_title': _titleCtrl.text.trim(),
        'client_name': _clientNameCtrl.text.trim(),
        'client_phone': _clientPhoneCtrl.text.trim(),
        'event_type': _editEventType,
        'status': _editStatus,
        'event_date': _fmt(_editStartDate),
        'event_end_date': _fmt(_editEndDate),
        'expected_guests': int.tryParse(_guestsCtrl.text.trim()) ?? 50,
        'hall_rent': _rentCtrl.text.trim(),
        'catering_amount': _cateringCtrl.text.trim(),
        'decoration_amount': _decorCtrl.text.trim(),
        'discount_percentage': _discountPctCtrl.text.trim(),
        'discount_amount': _discountAmtCtrl.text.trim(),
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

  Future<void> _uploadDocs() async {
    final ready = _extraDocs.where((d) => d.bytes != null).toList();
    if (ready.isEmpty) return;
    setState(() { _busy = true; _error = null; });
    try {
      await BanquetService.uploadBookingDocuments(
        bookingId: widget.bookingId,
        documents: ready.map((d) => (bytes: d.bytes!, fileName: d.fileName, idType: d.idType, idNumber: d.idNumber, customDetails: d.customDetails)).toList(),
      );
      _extraDocs.clear();
      _showUploadDocs = false;
      await _load();
      if (mounted) setState(() => _busy = false);
    } catch (e) {
      if (mounted) setState(() { _busy = false; _error = BanquetService.extractErrorMessage(e); });
    }
  }

  Future<void> _runAction(Future<void> Function() fn, {bool closeAfter = false}) async {
    setState(() { _busy = true; _error = null; });
    try {
      await fn();
      if (!mounted) return;
      widget.onMutated();
      if (closeAfter) { Navigator.pop(context); } else { await _load(); setState(() => _busy = false); }
    } catch (e) {
      if (mounted) setState(() { _busy = false; _error = BanquetService.extractErrorMessage(e); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = _booking;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final headerRow = Row(
      children: [
        Expanded(child: Text(b != null ? '${b.hallName.isNotEmpty ? b.hallName : b.bookingCode} • ${b.eventTitle}' : 'Event Quotation & Settlement', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: textPrimary))),
        if (b != null && b.status != 'Cancelled')
          IconButton(
            tooltip: _editing ? 'Close Edit' : 'Edit Booking',
            onPressed: _busy ? null : () => setState(() => _editing = !_editing),
            icon: Icon(_editing ? Icons.edit_off_outlined : Icons.edit_outlined, color: const Color(0xFF1D4ED8)),
          ),
        if (widget.asSidePanel)
          IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: textSecondary)),
      ],
    );

    final bodyContent = _loading
        ? const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
        : SingleChildScrollView(
            padding: widget.asSidePanel ? const EdgeInsets.all(20) : EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                    if (_error != null)
                      Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5))),
                    if (b != null) ...[
                      _kv('Client', '${b.clientName} (${b.clientPhone})'),
                      _kv('Hall & Date', '${b.hallName} • ${b.eventDate}${b.daysCount > 1 ? ' → ${b.eventEndDate} (${b.daysCount}D)' : ''} (${b.expectedGuests} guests)'),
                      _kv('Status', '${b.status} • Payment: ${b.paymentStatus}'),
                      const Divider(height: 18),
                      if (_editing) ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            SizedBox(width: 275, child: TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Event Title', isDense: true, border: OutlineInputBorder()))),
                            SizedBox(width: 145, child: TextField(controller: _clientNameCtrl, decoration: const InputDecoration(labelText: 'Client Name', isDense: true, border: OutlineInputBorder()))),
                            SizedBox(width: 140, child: TextField(controller: _clientPhoneCtrl, decoration: const InputDecoration(labelText: 'Client Phone', isDense: true, border: OutlineInputBorder()))),
                            SizedBox(
                              width: 145,
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: _editEventType,
                                decoration: const InputDecoration(labelText: 'Event Type', isDense: true, border: OutlineInputBorder()),
                                items: _eventTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                                onChanged: (v) { if (v != null) setState(() => _editEventType = v); },
                              ),
                            ),
                            SizedBox(
                              width: 140,
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: _editStatus,
                                decoration: const InputDecoration(labelText: 'Status', isDense: true, border: OutlineInputBorder()),
                                items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                                onChanged: (v) { if (v != null) setState(() => _editStatus = v); },
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final p = await showDatePicker(context: context, initialDate: _editStartDate, firstDate: DateTime(2024), lastDate: DateTime.now().add(const Duration(days: 730)));
                                if (p != null) setState(() { _editStartDate = DateUtils.dateOnly(p); if (_editEndDate.isBefore(_editStartDate)) _editEndDate = _editStartDate; });
                              },
                              icon: const Icon(Icons.calendar_today_rounded, size: 15),
                              label: Text('Start: ${_fmt(_editStartDate)}'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final p = await showDatePicker(context: context, initialDate: _editEndDate.isBefore(_editStartDate) ? _editStartDate : _editEndDate, firstDate: _editStartDate, lastDate: _editStartDate.add(const Duration(days: 365)));
                                if (p != null) setState(() => _editEndDate = DateUtils.dateOnly(p));
                              },
                              icon: const Icon(Icons.event_rounded, size: 15),
                              label: Text('End: ${_fmt(_editEndDate)}'),
                            ),
                            SizedBox(width: 95, child: TextField(controller: _guestsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Guests', isDense: true, border: OutlineInputBorder()))),
                            SizedBox(width: 120, child: TextField(controller: _rentCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Hall Rent', isDense: true, border: OutlineInputBorder()))),
                            SizedBox(width: 120, child: TextField(controller: _cateringCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Catering', isDense: true, border: OutlineInputBorder()))),
                            SizedBox(width: 120, child: TextField(controller: _decorCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Decor', isDense: true, border: OutlineInputBorder()))),
                            SizedBox(width: 110, child: TextField(controller: _discountPctCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Disc %', isDense: true, border: OutlineInputBorder()))),
                            SizedBox(width: 120, child: TextField(controller: _discountAmtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Disc Amt (₹)', isDense: true, border: OutlineInputBorder()))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(controller: _notesCtrl, decoration: const InputDecoration(labelText: 'Notes', isDense: true, border: OutlineInputBorder())),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(onPressed: () => setState(() => _editing = false), child: const Text('Cancel')),
                            ElevatedButton(onPressed: _busy ? null : _saveEdit, child: const Text('Save Changes')),
                          ],
                        ),
                      ] else ...[
                        _kv('Total Quotation', '₹${b.totalQuotation.toStringAsFixed(0)}${b.discountAmount > 0 ? ' (after ₹${b.discountAmount.toStringAsFixed(0)} discount)' : ''}'),
                        _kv('Advance Paid', '₹${b.advancePaid.toStringAsFixed(0)}'),
                        _kv('Balance Due', '₹${b.balanceDue.toStringAsFixed(0)}'),
                      ],
                      const Divider(height: 18),
                      Row(
                        children: [
                          Expanded(child: Text('Client Documents (${b.clientDocuments.length})', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))),
                          TextButton.icon(
                            onPressed: () => setState(() => _showUploadDocs = !_showUploadDocs),
                            icon: const Icon(Icons.upload_file_rounded, size: 16),
                            label: Text(_showUploadDocs ? 'Hide' : '+ Add Documents'),
                          ),
                        ],
                      ),
                      if (b.clientDocuments.isNotEmpty)
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: List.generate(b.clientDocuments.length, (i) {
                            final d = b.clientDocuments[i];
                            return InputChip(
                              avatar: const Icon(Icons.open_in_new_rounded, size: 15),
                              label: Text('${d.idType} ${d.maskedNumber}${d.customDetails.isNotEmpty ? ' • ${d.customDetails}' : ''}', style: const TextStyle(fontSize: 11.5)),
                              onPressed: d.documentUrl != null
                                  ? () async {
                                      final u = d.documentUrl!.startsWith('http') ? d.documentUrl! : '${ApiConstants.baseUrl}${d.documentUrl}';
                                      final uri = Uri.tryParse(u);
                                      if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
                                    }
                                  : null,
                              onDeleted: _busy ? null : () => _runAction(() => BanquetService.deleteBookingDocument(b.id, i)),
                            );
                          }),
                        ),
                      if (_showUploadDocs) ...[
                        const SizedBox(height: 8),
                        GuestIdentityDocumentsSection(
                          title: 'Upload Client Documents',
                          rows: _extraDocs,
                          onChanged: () => setState(() {}),
                          border: border,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          uploading: _busy,
                          onUploadBatch: _uploadDocs,
                        ),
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
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'Full payment marks the booking as Paid. Hall remains booked & status stays Confirmed until the event end date passes.',
                            style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _busy ? null : _collectPayment,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                          icon: const Icon(Icons.payments_outlined, size: 16),
                          label: const Text('Record Payment & Update Receipt'),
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
              );

    final actionButtons = <Widget>[
      if (b != null)
        ElevatedButton.icon(
          onPressed: _busy ? null : _openReceiptPdf,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
          icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
          label: const Text('PDF Receipt'),
        ),
      if (b != null && b.status != 'Completed' && b.status != 'Cancelled')
        TextButton(onPressed: _busy ? null : () => _runAction(() => BanquetService.cancelBooking(b.id)), style: TextButton.styleFrom(foregroundColor: const Color(0xFFD97706)), child: const Text('Cancel Event')),
      if (b != null && b.status != 'Completed')
        TextButton(onPressed: _busy ? null : () => _runAction(() => BanquetService.deleteBooking(b.id), closeAfter: true), style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)), child: const Text('Delete')),
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
    ];

    if (widget.asSidePanel) {
      final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
      return Material(
        color: bg,
        elevation: 16,
        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 10, 14),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: border))),
                child: headerRow,
              ),
              Expanded(child: bodyContent),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: border))),
                child: Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.end, children: actionButtons),
              ),
            ],
          ),
        ),
      );
    }

    return AlertDialog(
      title: headerRow,
      content: SizedBox(width: 590, child: bodyContent),
      actions: actionButtons,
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
