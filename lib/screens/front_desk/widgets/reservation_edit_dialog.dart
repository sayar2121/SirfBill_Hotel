import 'package:material_ui/material_ui.dart';
import '../models/hotel_room_model.dart';
import '../models/pms_reservation_models.dart';
import '../services/pms_reservation_service.dart';

class ReservationEditDialog extends StatefulWidget {
  final PmsReservationFullDetails details;
  final List<HotelRoomItem> workspaceRooms;
  final VoidCallback onSuccess;

  const ReservationEditDialog({
    super.key,
    required this.details,
    required this.workspaceRooms,
    required this.onSuccess,
  });

  @override
  State<ReservationEditDialog> createState() => _ReservationEditDialogState();
}

class _ReservationEditDialogState extends State<ReservationEditDialog> {
  late DateTime _checkIn;
  late DateTime _checkOut;
  late int _adults;
  late int _children;
  late String _status;
  String? _roomId;
  late bool _isComplimentary;
  late TextEditingController _rateCtrl;
  late TextEditingController _discountCtrl;
  late TextEditingController _requestsCtrl;
  late TextEditingController _notesCtrl;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final s = widget.details.summary;
    final firstRoom = widget.details.rooms.isNotEmpty ? widget.details.rooms.first : const <String, dynamic>{};
    _checkIn = DateUtils.dateOnly(DateTime.tryParse(s.checkInDate) ?? DateTime.now());
    _checkOut = DateUtils.dateOnly(DateTime.tryParse(s.checkOutDate) ?? _checkIn.add(const Duration(days: 1)));
    if (!_checkOut.isAfter(_checkIn)) _checkOut = _checkIn.add(const Duration(days: 1));
    _adults = s.adults < 1 ? 1 : s.adults;
    _children = s.children < 0 ? 0 : s.children;
    _status = s.status;
    _roomId = (firstRoom['room_id'] ?? s.roomId)?.toString();
    if (_roomId != null && _roomId!.isEmpty) _roomId = null;
    _isComplimentary = firstRoom['is_complimentary'] == true;
    _rateCtrl = TextEditingController(text: (firstRoom['nightly_rate'] ?? '0').toString());
    _discountCtrl = TextEditingController(text: (firstRoom['discount_amount'] ?? '0').toString());
    _requestsCtrl = TextEditingController(text: s.specialRequests ?? '');
    final notes = widget.details.rawReservation['internal_notes']?.toString() ?? '';
    _notesCtrl = TextEditingController(text: notes);
  }

  @override
  void dispose() {
    _rateCtrl.dispose();
    _discountCtrl.dispose();
    _requestsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _save() async {
    if (!_checkOut.isAfter(_checkIn)) {
      setState(() => _error = 'Check-out date must be after check-in date.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final rate = double.tryParse(_rateCtrl.text.trim());
      final discount = double.tryParse(_discountCtrl.text.trim());
      await PmsReservationService.updateReservation(
        reservationId: widget.details.summary.id,
        payload: {
          'check_in_date': _fmt(_checkIn),
          'check_out_date': _fmt(_checkOut),
          'adults': _adults,
          'children': _children,
          'status': _status,
          if (_roomId != null && _roomId!.isNotEmpty) 'room_id': _roomId,
          if (rate != null) 'nightly_rate': rate,
          if (discount != null) 'discount_amount': discount,
          'is_complimentary': _isComplimentary,
          'special_requests': _requestsCtrl.text.trim(),
          'internal_notes': _notesCtrl.text.trim(),
        },
      );
      if (!mounted) return;
      Navigator.pop(context, true);
      widget.onSuccess();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = PmsReservationService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusOptions = <String>{'Confirmed', 'Tentative', 'CheckedIn', 'NoShow', _status}.toList();
    final roomOptions = widget.workspaceRooms;
    final hasRoom = _roomId != null && roomOptions.any((r) => r.id == _roomId);

    return AlertDialog(
      title: Text('Edit ${widget.details.summary.bookingCode}'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
                ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _checkIn,
                        firstDate: DateUtils.dateOnly(DateTime.now()).subtract(const Duration(days: 30)),
                        lastDate: DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setState(() {
                          _checkIn = DateUtils.dateOnly(picked);
                          if (!_checkOut.isAfter(_checkIn)) {
                            _checkOut = _checkIn.add(const Duration(days: 1));
                          }
                        });
                      }
                    },
                    icon: const Icon(Icons.login_rounded, size: 16),
                    label: Text('In: ${_fmt(_checkIn)}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final first = _checkIn.add(const Duration(days: 1));
                      final last = _checkIn.add(const Duration(days: 365));
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _checkOut.isBefore(first) ? first : (_checkOut.isAfter(last) ? last : _checkOut),
                        firstDate: first,
                        lastDate: last,
                      );
                      if (picked != null) setState(() => _checkOut = DateUtils.dateOnly(picked));
                    },
                    icon: const Icon(Icons.logout_rounded, size: 16),
                    label: Text('Out: ${_fmt(_checkOut)}'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _status,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                      items: statusOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _status = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 85,
                    child: TextFormField(
                      initialValue: '$_adults',
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Adults', border: OutlineInputBorder()),
                      onChanged: (v) => _adults = int.tryParse(v) ?? _adults,
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 85,
                    child: TextFormField(
                      initialValue: '$_children',
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Children', border: OutlineInputBorder()),
                      onChanged: (v) => _children = int.tryParse(v) ?? _children,
                    ),
                  ),
                ],
              ),
              if (roomOptions.isNotEmpty) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: hasRoom ? _roomId : null,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Assigned Room', border: OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('Keep Unassigned')),
                    ...roomOptions.map(
                      (r) => DropdownMenuItem<String?>(
                        value: r.id,
                        child: Text('Room ${r.roomNumber} — ${r.categoryName} (${r.status})'),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _roomId = v),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _rateCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Nightly Rate (₹)', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _discountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Discount (₹)', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Complimentary Room', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                value: _isComplimentary,
                onChanged: (v) => setState(() => _isComplimentary = v),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _requestsCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Special Requests', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Internal Notes', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context, false), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving...' : 'Save Changes'),
        ),
      ],
    );
  }
}
