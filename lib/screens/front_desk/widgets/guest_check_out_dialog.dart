import 'package:material_ui/material_ui.dart';

class GuestCheckOutDialog extends StatefulWidget {
  final String guestName;
  final String roomNo;
  final String bookingId;

  const GuestCheckOutDialog({
    super.key,
    this.guestName = 'Priya Sharma',
    this.roomNo = '105 Deluxe',
    this.bookingId = 'BK4285',
  });

  static Future<void> show(
    BuildContext context, {
    String guestName = 'Priya Sharma',
    String roomNo = '105 Deluxe',
    String bookingId = 'BK4285',
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => GuestCheckOutDialog(guestName: guestName, roomNo: roomNo, bookingId: bookingId),
    );
  }

  @override
  State<GuestCheckOutDialog> createState() => _GuestCheckOutDialogState();
}

class _GuestCheckOutDialogState extends State<GuestCheckOutDialog> {
  String _paymentMode = 'UPI / QR';
  bool _markRoomDirty = true;
  bool _printInvoice = true;

  static const _folioItems = [
    ('Room Tariff (2 Nights × ₹4,000)', 'Room', 8000),
    ('Room Service — Dinner & Beverages', 'Food Transfer', 1450),
    ('Minibar Consumption (2x Soda, Cashews)', 'Minibar', 380),
    ('Laundry & Ironing Service', 'Service', 320),
  ];

  int get _subtotal => _folioItems.fold(0, (sum, e) => sum + e.$3);
  int get _gst => (_subtotal * 0.12).round();
  int get _advancePaid => 2000;
  int get _balanceDue => _subtotal + _gst - _advancePaid;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final subBg = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Container(
        width: 720,
        padding: const EdgeInsets.all(22),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.receipt_long_rounded, size: 20, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Check-Out & Folio Statement', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                        Text(
                          '${widget.bookingId}  •  ${widget.guestName}  •  Room ${widget.roomNo}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, size: 20)),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: subBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Itemized Folio Charges', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                    const SizedBox(height: 10),
                    ..._folioItems.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(child: Text(item.$1, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500))),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1D4ED8).withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(item.$2, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFF1D4ED8))),
                              ),
                              const SizedBox(width: 14),
                              Text('₹${item.$3}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        )),
                    Divider(height: 20, color: borderColor),
                    _summaryRow('Subtotal', '₹$_subtotal'),
                    _summaryRow('GST (12%)', '₹$_gst'),
                    _summaryRow('Advance Deposit Paid', '- ₹$_advancePaid', valueColor: const Color(0xFF16A34A)),
                    Divider(height: 18, color: borderColor),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Net Balance Due', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
                        Text('₹$_balanceDue', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1D4ED8))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _paymentMode,
                decoration: InputDecoration(
                  labelText: 'Settlement Payment Mode',
                  isDense: true,
                  filled: true,
                  fillColor: subBg,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                ),
                items: const ['UPI / QR', 'Credit Card', 'Cash', 'Debit Card', 'Corporate Bill']
                    .map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontSize: 13))))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _paymentMode = v);
                },
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                value: _markRoomDirty,
                dense: true,
                contentPadding: EdgeInsets.zero,
                activeColor: const Color(0xFF16A34A),
                onChanged: (v) => setState(() => _markRoomDirty = v ?? true),
                title: Text('Mark Room ${widget.roomNo} as Dirty & notify Housekeeping', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
              ),
              CheckboxListTile(
                value: _printInvoice,
                dense: true,
                contentPadding: EdgeInsets.zero,
                activeColor: const Color(0xFF1D4ED8),
                onChanged: (v) => setState(() => _printInvoice = v ?? true),
                title: const Text('Generate & Print Final Tax Invoice', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Checked out ${widget.guestName} • Settled ₹$_balanceDue via $_paymentMode • Room ${widget.roomNo} marked Dirty',
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 17),
                    label: const Text('Settle & Complete Check-Out', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String val, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
          Text(val, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: valueColor)),
        ],
      ),
    );
  }
}
