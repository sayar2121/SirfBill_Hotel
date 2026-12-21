import 'package:material_ui/material_ui.dart';

class GuestCheckInDialog extends StatefulWidget {
  final String? initialGuestName;
  final String? initialRoom;
  final void Function(String bookingId, String guestName, String roomNo)? onCompleted;

  const GuestCheckInDialog({super.key, this.initialGuestName, this.initialRoom, this.onCompleted});

  static Future<void> show(
    BuildContext context, {
    String? initialGuestName,
    String? initialRoom,
    void Function(String bookingId, String guestName, String roomNo)? onCompleted,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => GuestCheckInDialog(
        initialGuestName: initialGuestName,
        initialRoom: initialRoom,
        onCompleted: onCompleted,
      ),
    );
  }

  @override
  State<GuestCheckInDialog> createState() => _GuestCheckInDialogState();
}

class _GuestCheckInDialogState extends State<GuestCheckInDialog> {
  int _step = 0;
  int _selectedBooking = 0;

  final _reservations = const [
    ('BK4285', 'Ananya Sharma', '+91 98765 43210', 'ananya@gmail.com', '204 Deluxe', '04 Dec – 06 Dec', '₹8,000'),
    ('BK4281', 'Sneha Roy', '+91 87654 32109', 'sneha.roy@gmail.com', '205 Deluxe', '06 Dec – 08 Dec', '₹7,000'),
    ('BK4282', 'Vikram Singh', '+91 76543 21098', 'vikram.s@gmail.com', '101 Standard', '05 Dec – 06 Dec', '₹3,500'),
  ];

  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  String _idType = 'Aadhaar Card';
  final _idNumCtrl = TextEditingController(text: '4829 1940 7721');
  final List<String> _accompanying = ['Rohan Sharma (Adult)'];
  final _extraGuestCtrl = TextEditingController();
  String _assignedRoom = '204';
  final _availableRooms = const ['101 (Standard)', '105 (Standard)', '201 (Suite)', '204 (Deluxe)', '302 (Premium)'];
  String _paymentMode = 'UPI / QR';
  final _depositCtrl = TextEditingController(text: '2000');
  bool _regCardGenerated = false;
  bool _bookingCheckedIn = false;
  bool _roomOccupied = false;

  static const _stepTitles = [
    '1. Select Reservation',
    '2. Verify Guest',
    '3. Capture ID',
    '4. Accompanying',
    '5. Assign Room',
    '6. Collect Deposit',
    '7. Reg. Card',
    '8. Check-In Status',
    '9. Room Occupied',
  ];

  @override
  void initState() {
    super.initState();
    final r = _reservations[_selectedBooking];
    _nameCtrl = TextEditingController(text: widget.initialGuestName ?? r.$2);
    _phoneCtrl = TextEditingController(text: r.$3);
    _emailCtrl = TextEditingController(text: r.$4);
    if (widget.initialRoom != null && widget.initialRoom!.isNotEmpty) {
      _assignedRoom = widget.initialRoom!.split(' ').first;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _idNumCtrl.dispose();
    _extraGuestCtrl.dispose();
    _depositCtrl.dispose();
    super.dispose();
  }

  void _selectReservation(int idx) {
    final r = _reservations[idx];
    setState(() {
      _selectedBooking = idx;
      _nameCtrl.text = r.$2;
      _phoneCtrl.text = r.$3;
      _emailCtrl.text = r.$4;
      _assignedRoom = r.$5.split(' ').first;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final subBg = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Container(
        width: 760,
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.login_rounded, size: 20, color: Color(0xFF16A34A)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Guest Check-In Workflow', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      Text('Step ${_step + 1} of 9 — ${_stepTitles[_step]}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, size: 20)),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (_step + 1) / 9,
                minHeight: 6,
                backgroundColor: subBg,
                color: const Color(0xFF16A34A),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_stepTitles.length, (i) {
                  final active = i == _step;
                  final done = i < _step;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: () => setState(() => _step = i),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFF0F172A)
                              : (done ? const Color(0xFF16A34A).withValues(alpha: 0.12) : subBg),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: active ? const Color(0xFF0F172A) : borderColor),
                        ),
                        child: Text(
                          _stepTitles[i],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : (done ? const Color(0xFF16A34A) : const Color(0xFF64748B)),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 230),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: subBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
              child: _buildStepBody(borderColor),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: _step == 0 ? () => Navigator.pop(context) : () => setState(() => _step--),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(_step == 0 ? 'Cancel' : 'Back'),
                ),
                ElevatedButton.icon(
                  onPressed: _handleNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _step == 8 ? const Color(0xFF16A34A) : const Color(0xFF0F172A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: Icon(_step == 8 ? Icons.check_circle_rounded : Icons.arrow_forward_rounded, size: 17),
                  label: Text(_step == 8 ? 'Complete Check-In' : 'Next Step', style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleNext() {
    if (_step == 6) _regCardGenerated = true;
    if (_step == 7) _bookingCheckedIn = true;
    if (_step == 8) {
      _roomOccupied = true;
      final bookingId = _reservations[_selectedBooking].$1;
      widget.onCompleted?.call(bookingId, _nameCtrl.text.trim(), _assignedRoom);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Checked in ${_nameCtrl.text.trim()} ($bookingId) — Room $_assignedRoom is now Occupied')),
      );
      return;
    }
    setState(() => _step++);
  }

  Widget _buildStepBody(Color borderColor) {
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Confirmed Reservation', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 10),
            ...List.generate(_reservations.length, (i) {
              final r = _reservations[i];
              final sel = i == _selectedBooking;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => _selectReservation(i),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: sel ? const Color(0xFF1D4ED8).withValues(alpha: 0.08) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: sel ? const Color(0xFF1D4ED8) : borderColor, width: sel ? 1.4 : 1),
                    ),
                    child: Row(
                      children: [
                        Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off, size: 18, color: const Color(0xFF1D4ED8)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${r.$1} • ${r.$2}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                              Text('${r.$5}  |  ${r.$6}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                            ],
                          ),
                        ),
                        Text(r.$7, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF16A34A))),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Verify Guest Details', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 12),
            TextField(controller: _nameCtrl, decoration: _dec('Full Name *', borderColor)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: _phoneCtrl, decoration: _dec('Phone Number *', borderColor))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: _emailCtrl, decoration: _dec('Email Address', borderColor))),
              ],
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Capture ID Information', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _idType,
              decoration: _dec('ID Proof Type', borderColor),
              items: const ['Aadhaar Card', 'Passport', 'Driving License', 'Voter ID']
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _idType = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(controller: _idNumCtrl, decoration: _dec('ID Number *', borderColor)),
          ],
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Accompanying Guests', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: _extraGuestCtrl, decoration: _dec('Guest Name & Relation', borderColor))),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    if (_extraGuestCtrl.text.trim().isEmpty) return;
                    setState(() {
                      _accompanying.add(_extraGuestCtrl.text.trim());
                      _extraGuestCtrl.clear();
                    });
                  },
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _accompanying
                  .map((g) => Chip(
                        label: Text(g, style: const TextStyle(fontSize: 12)),
                        onDeleted: () => setState(() => _accompanying.remove(g)),
                      ))
                  .toList(),
            ),
          ],
        );
      case 4:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Assign Available Room', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _availableRooms.map((rm) {
                final num = rm.split(' ').first;
                final sel = _assignedRoom == num;
                return ChoiceChip(
                  label: Text(rm),
                  selected: sel,
                  selectedColor: const Color(0xFF16A34A),
                  labelStyle: TextStyle(color: sel ? Colors.white : null, fontWeight: FontWeight.w600),
                  onSelected: (_) => setState(() => _assignedRoom = num),
                );
              }).toList(),
            ),
          ],
        );
      case 5:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Collect Security Deposit', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _paymentMode,
              decoration: _dec('Payment Mode', borderColor),
              items: const ['UPI / QR', 'Credit Card', 'Cash', 'Debit Card']
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _paymentMode = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(controller: _depositCtrl, decoration: _dec('Deposit Amount (₹)', borderColor)),
          ],
        );
      case 6:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Generate Registration Card', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 10),
            Text('Guest: ${_nameCtrl.text} (${_phoneCtrl.text})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            Text('ID: $_idType — ${_idNumCtrl.text} | Room: $_assignedRoom', style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
            Text('Deposit Collected: ₹${_depositCtrl.text} via $_paymentMode', style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => setState(() => _regCardGenerated = true),
              icon: Icon(_regCardGenerated ? Icons.check_circle_rounded : Icons.print_rounded, color: const Color(0xFF16A34A), size: 17),
              label: Text(_regCardGenerated ? 'Registration Card Generated' : 'Generate & Print Reg. Card'),
            ),
          ],
        );
      case 7:
        return Material(
          color: Colors.transparent,
          child: CheckboxListTile(
            value: _bookingCheckedIn,
            activeColor: const Color(0xFF16A34A),
            onChanged: (v) => setState(() => _bookingCheckedIn = v ?? true),
            title: const Text('Mark Booking as Checked-In', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: Text('Booking ${_reservations[_selectedBooking].$1} will be updated to Checked-In'),
          ),
        );
      default:
        return Material(
          color: Colors.transparent,
          child: CheckboxListTile(
            value: _roomOccupied,
            activeColor: const Color(0xFF16A34A),
            onChanged: (v) => setState(() => _roomOccupied = v ?? true),
            title: Text('Change Room $_assignedRoom Status to Occupied', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: const Text('Room status will automatically update across Front Office & Housekeeping'),
          ),
        );
    }
  }

  InputDecoration _dec(String label, Color borderColor) => InputDecoration(
        labelText: label,
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
      );
}
