import 'package:material_ui/material_ui.dart';
import '../models/hotel_room_model.dart';
import '../services/pms_reservation_service.dart';

class ReservationCheckInDialog extends StatefulWidget {
  final String reservationId;
  final List<HotelRoomItem> candidateRooms;
  final String? preselectedRoomId;
  final bool isEarlyCheckIn;
  final VoidCallback onSuccess;

  const ReservationCheckInDialog({
    super.key,
    required this.reservationId,
    required this.candidateRooms,
    this.preselectedRoomId,
    this.isEarlyCheckIn = false,
    required this.onSuccess,
  });

  @override
  State<ReservationCheckInDialog> createState() => _ReservationCheckInDialogState();
}

class _ReservationCheckInDialogState extends State<ReservationCheckInDialog> {
  String? _roomId;
  final _depositCtrl = TextEditingController(text: '0.00');
  final _earlyFeeCtrl = TextEditingController(text: '0.00');
  String _paymentMode = 'Cash';
  final _idTypeCtrl = TextEditingController();
  final _idNumberCtrl = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _roomId = widget.preselectedRoomId;
    if (_roomId == null || !widget.candidateRooms.any((r) => r.id == _roomId)) {
      _roomId = widget.candidateRooms.isNotEmpty ? widget.candidateRooms.first.id : null;
    }
  }

  @override
  void dispose() {
    _depositCtrl.dispose();
    _earlyFeeCtrl.dispose();
    _idTypeCtrl.dispose();
    _idNumberCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_roomId == null || _roomId!.isEmpty) {
      setState(() => _error = 'Please select an Available/Reserved/Clean/Inspected room.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final idType = _idTypeCtrl.text.trim();
    final idNumber = _idNumberCtrl.text.trim();
    try {
      await PmsReservationService.checkIn(
        reservationId: widget.reservationId,
        roomId: _roomId!,
        depositAmount: _depositCtrl.text.trim().isEmpty ? '0.00' : _depositCtrl.text.trim(),
        paymentMode: _paymentMode,
        earlyCheckInFee: widget.isEarlyCheckIn && _earlyFeeCtrl.text.trim().isNotEmpty
            ? _earlyFeeCtrl.text.trim()
            : '0.00',
        idDocument: (idType.isNotEmpty && idNumber.isNotEmpty)
            ? {'id_type': idType, 'id_number': idNumber}
            : null,
      );
      if (!mounted) return;
      widget.onSuccess();
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = PmsReservationService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Text(widget.isEarlyCheckIn ? 'Early Check-In Guest' : 'Check-In Guest'),
          if (widget.isEarlyCheckIn) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFF0284C7).withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)),
              child: const Text('Early Check-In', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF0284C7))),
            ),
          ],
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_error != null) ...[
                Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
                const SizedBox(height: 10),
              ],
              DropdownButtonFormField<String>(
                initialValue: _roomId,
                decoration: const InputDecoration(labelText: 'Assign Room *', border: OutlineInputBorder()),
                items: widget.candidateRooms
                    .map((r) => DropdownMenuItem(value: r.id, child: Text('Room ${r.roomNumber} (${r.categoryName} • ${r.status})')))
                    .toList(),
                onChanged: (v) => setState(() => _roomId = v),
              ),
              const SizedBox(height: 12),
              TextField(controller: _depositCtrl, decoration: const InputDecoration(labelText: 'Deposit Amount', border: OutlineInputBorder())),
              if (widget.isEarlyCheckIn) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _earlyFeeCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Early Check-In Fee (₹, optional)', border: OutlineInputBorder()),
                ),
              ],
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _paymentMode,
                decoration: const InputDecoration(labelText: 'Payment Mode', border: OutlineInputBorder()),
                items: const ['Cash', 'Card', 'UPI', 'BankTransfer']
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _paymentMode = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(controller: _idTypeCtrl, decoration: const InputDecoration(labelText: 'ID Type (optional)', hintText: 'Passport / Aadhaar', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: _idNumberCtrl, decoration: const InputDecoration(labelText: 'ID Number (optional)', border: OutlineInputBorder())),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _submitting ? null : () => Navigator.pop(context, false), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _submitting ? null : _submit,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
          child: Text(_submitting ? 'Checking In...' : 'Confirm Check-In'),
        ),
      ],
    );
  }
}

class ReservationExtendStayDialog extends StatefulWidget {
  final String reservationId;
  final String currentCheckOutDate;
  final VoidCallback onSuccess;

  const ReservationExtendStayDialog({
    super.key,
    required this.reservationId,
    required this.currentCheckOutDate,
    required this.onSuccess,
  });

  @override
  State<ReservationExtendStayDialog> createState() => _ReservationExtendStayDialogState();
}

class _ReservationExtendStayDialogState extends State<ReservationExtendStayDialog> {
  late DateTime _newDate;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final parsed = DateTime.tryParse(widget.currentCheckOutDate) ?? DateTime.now();
    _newDate = parsed.add(const Duration(days: 1));
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await PmsReservationService.extendStay(
        reservationId: widget.reservationId,
        newCheckOutDate: _fmt(_newDate),
      );
      if (!mounted) return;
      widget.onSuccess();
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = PmsReservationService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentParsed = DateTime.tryParse(widget.currentCheckOutDate) ?? DateTime.now();
    return AlertDialog(
      title: const Text('Extend Stay'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_error != null) ...[
            Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
            const SizedBox(height: 10),
          ],
          Text('Current Check-Out: ${widget.currentCheckOutDate}'),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _newDate,
                firstDate: currentParsed.add(const Duration(days: 1)),
                lastDate: currentParsed.add(const Duration(days: 365)),
              );
              if (picked != null) setState(() => _newDate = picked);
            },
            icon: const Icon(Icons.calendar_today_rounded, size: 16),
            label: Text('New Check-Out: ${_fmt(_newDate)}'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: _submitting ? null : () => Navigator.pop(context, false), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _submitting ? null : _submit,
          child: Text(_submitting ? 'Saving...' : 'Extend Stay'),
        ),
      ],
    );
  }
}

class ReservationCancelDialog extends StatefulWidget {
  final String reservationId;
  final VoidCallback onSuccess;

  const ReservationCancelDialog({
    super.key,
    required this.reservationId,
    required this.onSuccess,
  });

  @override
  State<ReservationCancelDialog> createState() => _ReservationCancelDialogState();
}

class _ReservationCancelDialogState extends State<ReservationCancelDialog> {
  final _reasonCtrl = TextEditingController();
  final _feeCtrl = TextEditingController(text: '0.00');
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    _feeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_reasonCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Cancellation reason is required.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await PmsReservationService.cancelReservation(
        reservationId: widget.reservationId,
        reason: _reasonCtrl.text.trim(),
        cancellationFee: _feeCtrl.text.trim().isEmpty ? '0.00' : _feeCtrl.text.trim(),
      );
      if (!mounted) return;
      widget.onSuccess();
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = PmsReservationService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cancel Reservation'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_error != null) ...[
              Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
              const SizedBox(height: 10),
            ],
            TextField(
              controller: _reasonCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Cancellation Reason *', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _feeCtrl,
              decoration: const InputDecoration(labelText: 'Cancellation Fee', border: OutlineInputBorder()),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _submitting ? null : () => Navigator.pop(context, false), child: const Text('Back')),
        ElevatedButton(
          onPressed: _submitting ? null : _submit,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white),
          child: Text(_submitting ? 'Cancelling...' : 'Confirm Cancel'),
        ),
      ],
    );
  }
}
