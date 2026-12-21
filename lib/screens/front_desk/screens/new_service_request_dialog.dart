import 'package:material_ui/material_ui.dart';

class NewServiceRequestDialog extends StatefulWidget {
  final void Function(String room, String service, int qty, String amount, String note) onSubmit;

  const NewServiceRequestDialog({super.key, required this.onSubmit});

  @override
  State<NewServiceRequestDialog> createState() =>
      _NewServiceRequestDialogState();
}

class _NewServiceRequestDialogState extends State<NewServiceRequestDialog> {
  String _room = '101 - Deluxe Room';
  String _requestType = 'In-Room';
  String _priority = 'Normal';
  String _selectedService = 'Food & Beverage';
  String _staff = 'Ramesh Kumar';
  String _schedule = 'Now';
  int _qty = 1;
  bool _addToBill = true;
  final _priceCtrl = TextEditingController(text: '150');
  final _noteCtrl = TextEditingController(text: 'Please deliver within 15 minutes.');

  static const _services = [
    ('Food & Beverage', Icons.restaurant_rounded),
    ('Tea & Coffee', Icons.coffee_rounded),
    ('Extra Towels', Icons.dry_cleaning_rounded),
    ('Toiletries', Icons.soap_rounded),
    ('Laundry Service', Icons.local_laundry_service_rounded),
    ('Pillow', Icons.bed_rounded),
    ('Mineral Water', Icons.water_drop_outlined),
    ('Room Service', Icons.room_service_rounded),
    ('Minibar', Icons.kitchen_rounded),
    ('Ironing Service', Icons.iron_rounded),
    ('Wake-Up Call', Icons.alarm_rounded),
    ('Room Cleaning', Icons.cleaning_services_rounded),
    ('Dental Kit', Icons.medical_services_outlined),
    ('Flower Bouquet', Icons.local_florist_outlined),
    ('Custom Request', Icons.inventory_2_outlined),
  ];

  @override
  void dispose() {
    _priceCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final price = int.tryParse(_priceCtrl.text.trim()) ?? 0;
    final total = price * _qty;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 1080,
        height: 680,
        child: Scaffold(
          backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 7,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.room_service_rounded, size: 28, color: Color(0xFF1D4ED8)),
                              SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('New Service Request', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  Text('Create a new service request for guest', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                ],
                              ),
                            ],
                          ),
                          IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(
                            width: 190,
                            child: DropdownButtonFormField<String>(
                              initialValue: _room,
                              decoration: const InputDecoration(labelText: 'Room Number *', isDense: true, border: OutlineInputBorder()),
                              items: const ['101 - Deluxe Room', '203 - Suite', '305 - Premium']
                                  .map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 12))))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _room = v);
                              },
                            ),
                          ),
                          const Chip(avatar: Icon(Icons.person_rounded, size: 16), label: Text('Rahul Sharma', style: TextStyle(fontSize: 12))),
                          ...['In-Room', 'Other', 'Maintenance'].map((t) => ChoiceChip(
                                label: Text(t, style: TextStyle(fontSize: 11.5, color: _requestType == t ? Colors.white : null)),
                                selected: _requestType == t,
                                selectedColor: const Color(0xFF1D4ED8),
                                onSelected: (_) => setState(() => _requestType = t),
                              )),
                          ...['Normal', 'High', 'Urgent'].map((p) => ChoiceChip(
                                label: Text(p, style: TextStyle(fontSize: 11.5, color: _priority == p ? Colors.white : null)),
                                selected: _priority == p,
                                selectedColor: const Color(0xFF0F172A),
                                onSelected: (_) => setState(() => _priority = p),
                              )),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Select Service', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: _services.map((s) {
                                      final sel = _selectedService == s.$1;
                                      return InkWell(
                                        onTap: () => setState(() => _selectedService = s.$1),
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                          width: 108,
                                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                                          decoration: BoxDecoration(
                                            color: sel ? const Color(0xFF1D4ED8).withValues(alpha: 0.1) : Colors.transparent,
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(color: sel ? const Color(0xFF1D4ED8) : borderColor),
                                          ),
                                          child: Column(
                                            children: [
                                              Icon(s.$2, size: 22, color: sel ? const Color(0xFF1D4ED8) : const Color(0xFF475569)),
                                              const SizedBox(height: 4),
                                              Text(s.$1, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600)),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 4,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Service Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      IconButton(onPressed: () => setState(() => _qty = (_qty - 1).clamp(1, 20)), icon: const Icon(Icons.remove_circle_outline, size: 20)),
                                      Text('$_qty', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                      IconButton(onPressed: () => setState(() => _qty++), icon: const Icon(Icons.add_circle_outline, size: 20)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: TextField(
                                          controller: _priceCtrl,
                                          onChanged: (_) => setState(() {}),
                                          decoration: const InputDecoration(labelText: 'Price (₹)', isDense: true, border: OutlineInputBorder()),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  TextField(
                                    controller: _noteCtrl,
                                    maxLines: 3,
                                    decoration: const InputDecoration(labelText: 'Special Instructions', border: OutlineInputBorder()),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
                        child: Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _staff,
                                decoration: const InputDecoration(labelText: 'Assign Staff', isDense: true, border: OutlineInputBorder()),
                                items: const ['Ramesh Kumar', 'Sunita Devi', 'Anil Meena']
                                    .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12.5))))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _staff = v);
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _schedule,
                                decoration: const InputDecoration(labelText: 'Schedule Time', isDense: true, border: OutlineInputBorder()),
                                items: const ['Now', 'In 30 mins', 'In 1 hour']
                                    .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12.5))))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _schedule = v);
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text('Add to Bill', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                            Switch(value: _addToBill, activeThumbColor: const Color(0xFF1D4ED8), onChanged: (v) => setState(() => _addToBill = v)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 260,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Request Summary', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 14),
                        const Center(child: CircleAvatar(radius: 38, child: Icon(Icons.hotel_rounded, size: 36))),
                        const SizedBox(height: 12),
                        Text('Room ${_room.split(' ').first}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const Text('Deluxe Room • VIP', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                        const Divider(height: 20),
                        const Text('Guest: Rahul Sharma', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                        const Text('+91 98765 43210', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                        const Divider(height: 20),
                        Text(_selectedService, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('Qty: $_qty  •  $_priority Priority', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.w600)),
                              Text('₹$total', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              widget.onSubmit(_room.split(' ').first, _selectedService, _qty, '₹$total', _noteCtrl.text.trim());
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
                            icon: const Icon(Icons.send_rounded, size: 16),
                            label: const Text('Submit Request'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
