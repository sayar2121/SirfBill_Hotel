import 'package:material_ui/material_ui.dart';

class BanquetQuotationDialog extends StatefulWidget {
  final String eventName;
  final String hallName;
  final int hallRent;
  final int catering;
  final int decoration;
  final int additionalServices;
  final int advancePaid;
  final int eventExpenses;

  const BanquetQuotationDialog({
    super.key,
    this.eventName = 'Sharma Wedding Reception',
    this.hallName = 'Grand Maharaja Banquet Hall',
    this.hallRent = 50000,
    this.catering = 80000,
    this.decoration = 20000,
    this.additionalServices = 10000,
    this.advancePaid = 60000,
    this.eventExpenses = 42000,
  });

  static Future<void> show(
    BuildContext context, {
    String eventName = 'Sharma Wedding Reception',
    String hallName = 'Grand Maharaja Banquet Hall',
    int hallRent = 50000,
    int catering = 80000,
    int decoration = 20000,
    int additionalServices = 10000,
    int advancePaid = 60000,
    int eventExpenses = 42000,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => BanquetQuotationDialog(
        eventName: eventName,
        hallName: hallName,
        hallRent: hallRent,
        catering: catering,
        decoration: decoration,
        additionalServices: additionalServices,
        advancePaid: advancePaid,
        eventExpenses: eventExpenses,
      ),
    );
  }

  @override
  State<BanquetQuotationDialog> createState() => _BanquetQuotationDialogState();
}

class _BanquetQuotationDialogState extends State<BanquetQuotationDialog> {
  String _paymentMode = 'UPI / Bank Transfer';

  int get _total => widget.hallRent + widget.catering + widget.decoration + widget.additionalServices;
  int get _remaining => _total - widget.advancePaid;
  int get _netMargin => _total - widget.eventExpenses;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final subBg = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Container(
        width: 680,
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
                    decoration: BoxDecoration(color: const Color(0xFF7C3AED).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.celebration_rounded, size: 20, color: Color(0xFF7C3AED)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Event Quotation, Invoice & Final Settlement', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700)),
                        Text('${widget.eventName}  •  ${widget.hallName}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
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
                  children: [
                    _row('Hall Rent', '₹${widget.hallRent}'),
                    _row('Catering Package', '₹${widget.catering}'),
                    _row('Decoration Package', '₹${widget.decoration}'),
                    _row('Additional Services & Equipment', '₹${widget.additionalServices}'),
                    Divider(height: 18, color: borderColor),
                    _row('Total Quotation / Final Bill', '₹$_total', bold: true),
                    _row('Advance Payment Received', '- ₹${widget.advancePaid}', color: const Color(0xFF16A34A)),
                    _row('Remaining Balance Due', '₹$_remaining', bold: true, color: const Color(0xFF1D4ED8)),
                    Divider(height: 18, color: borderColor),
                    _row('Tracked Event Expenses', '₹${widget.eventExpenses}', color: const Color(0xFFD97706)),
                    _row('Estimated Net Event Margin', '₹$_netMargin', bold: true, color: const Color(0xFF16A34A)),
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
                ),
                items: const ['UPI / Bank Transfer', 'Credit Card', 'Cash', 'Cheque']
                    .map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontSize: 13))))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _paymentMode = v);
                },
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Generated Event Invoice for ${widget.eventName}')));
                    },
                    icon: const Icon(Icons.print_rounded, size: 16),
                    label: const Text('Print Invoice'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Settled ₹$_remaining via $_paymentMode for ${widget.eventName}')),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.check_circle_rounded, size: 17),
                    label: const Text('Final Settlement', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String val, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12.5, fontWeight: bold ? FontWeight.w700 : FontWeight.w500)),
          Text(val, style: TextStyle(fontSize: bold ? 14 : 12.5, fontWeight: bold ? FontWeight.w700 : FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
