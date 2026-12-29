import 'package:material_ui/material_ui.dart';
import '../../housekeeping/services/housekeeping_service.dart';
import '../services/pms_reservation_service.dart';

/// Shared dialog for sending a payment request / police complaint warning email to a guest.
Future<bool> showDamageNoticeEmailDialog(
  BuildContext context, {
  required String propertyId,
  required String reservationId,
  required String guestName,
  required String guestEmail,
  String bookingCode = '',
  String roomNumber = '',
  String stayDates = '',
  String? defaultDesc,
  double? defaultAmount,
}) async {
  final emailCtrl = TextEditingController(text: guestEmail.trim());
  final itemsCtrl = TextEditingController(text: defaultDesc ?? 'Damaged / Missing Room Property');
  final amountCtrl = TextEditingController(text: (defaultAmount ?? 0).toStringAsFixed(0));
  final subjectCtrl = TextEditingController(
    text: 'Urgent: Damage / Missing Item Payment Request${bookingCode.isNotEmpty ? ' — $bookingCode' : ''}${roomNumber.isNotEmpty ? ' (Room $roomNumber)' : ''}',
  );
  final bodyCtrl = TextEditingController(
    text: 'Dear $guestName,\n\n'
        'During housekeeping inspection${roomNumber.isNotEmpty ? ' of Room $roomNumber' : ''}'
        '${bookingCode.isNotEmpty ? ' for your stay ($bookingCode${stayDates.isNotEmpty ? ': $stayDates' : ''})' : ''}, '
        'the following damage / missing item(s) were recorded:\n'
        '- Item / Details: ${defaultDesc ?? 'Damaged / Missing Room Property'}\n'
        '- Amount Payable: ₹${(defaultAmount ?? 0).toStringAsFixed(2)}\n\n'
        'Please settle this amount within 48 hours. Failure to pay or respond will compel us to file a formal police complaint along with your stay and ID records.\n\n'
        'Regards,\nHotel Management & Housekeeping',
  );
  bool sending = false;
  bool sent = false;
  String? err;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.email_outlined, color: Color(0xFFDC2626)),
            SizedBox(width: 8),
            Expanded(child: Text('Send Payment Request / Warning Email', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800))),
          ],
        ),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Guest Email *', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(flex: 2, child: TextField(controller: itemsCtrl, decoration: const InputDecoration(labelText: 'Item / Damage Details *', border: OutlineInputBorder(), isDense: true))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: amountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (₹) *', border: OutlineInputBorder(), isDense: true))),
                ]),
                const SizedBox(height: 10),
                TextField(controller: subjectCtrl, decoration: const InputDecoration(labelText: 'Email Subject *', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                TextField(controller: bodyCtrl, maxLines: 7, decoration: const InputDecoration(labelText: 'Message *', border: OutlineInputBorder(), isDense: true)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: sending ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton.icon(
            onPressed: sending
                ? null
                : () async {
                    if (emailCtrl.text.trim().isEmpty || !emailCtrl.text.contains('@')) {
                      setS(() => err = 'Valid guest email is required.');
                      return;
                    }
                    setS(() { sending = true; err = null; });
                    try {
                      await HousekeepingService.sendDamageNoticeEmail({
                        'property_id': propertyId,
                        'reservation_id': reservationId,
                        'room_number': roomNumber,
                        'guest_name': guestName,
                        'guest_email': emailCtrl.text.trim(),
                        'amount': double.tryParse(amountCtrl.text.trim()) ?? 0,
                        'item_details': itemsCtrl.text.trim(),
                        'subject': subjectCtrl.text.trim(),
                        'message': bodyCtrl.text.trim(),
                      });
                      sent = true;
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                    } catch (e) {
                      setS(() { sending = false; err = PmsReservationService.extractErrorMessage(e); });
                    }
                  },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white),
            icon: const Icon(Icons.send_rounded, size: 16),
            label: Text(sending ? 'Sending...' : 'Send Email'),
          ),
        ],
      ),
    ),
  );

  emailCtrl.dispose();
  itemsCtrl.dispose();
  amountCtrl.dispose();
  subjectCtrl.dispose();
  bodyCtrl.dispose();
  return sent;
}
