import 'package:material_ui/material_ui.dart';

class HotelPropertySetupScreen extends StatefulWidget {
  final int initialSection; // 0 = Property Details, 1 = Building Management, 2 = Floor Management

  const HotelPropertySetupScreen({super.key, this.initialSection = 0});

  @override
  State<HotelPropertySetupScreen> createState() => _HotelPropertySetupScreenState();
}

class _HotelPropertySetupScreenState extends State<HotelPropertySetupScreen> {
  final _hotelNameCtrl = TextEditingController(text: 'Grand SirfBill Hotel & Residency');
  final _addressCtrl = TextEditingController(text: '12 Park Street, Kolkata - 700016');
  final _phoneCtrl = TextEditingController(text: '+91 62891 71798');
  final _gstinCtrl = TextEditingController(text: '19AABCS1234F1Z5');

  final _buildings = [
    ('Main Tower (Building 1)', 'Admin: Rajesh Sharma (+91 98765 11111)', 'Subscription: Pro Plan • Active (Exp: Dec 2027)', '4 Floors • 80 Rooms', 'Active'),
    ('Heritage Wing (Building 2)', 'Admin: Priya Nair (+91 98765 22222)', 'Subscription: Enterprise Plan • Active (Exp: Dec 2027)', '2 Floors • 40 Rooms', 'Active'),
  ];

  final _floors = [
    ('Ground Floor', 'Main Tower', '20 Rooms (101–120)', 'Reception & Lobby'),
    ('1st Floor', 'Main Tower', '20 Rooms (201–220)', 'Standard & Deluxe'),
    ('2nd Floor', 'Main Tower', '20 Rooms (301–320)', 'Deluxe & Suite'),
    ('3rd Floor', 'Heritage Wing', '12 Rooms (401–412)', 'Premium & Suite'),
  ];

  @override
  void dispose() {
    _hotelNameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _gstinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final subBg = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);

    final titles = [
      ('Property Details', 'Hotel name, address, contact & GSTIN', Icons.apartment_rounded),
      ('Building Management', 'Manage hotel towers, wings & annexes', Icons.domain_rounded),
      ('Floor Management', 'Configure floors, room ranges & categories', Icons.layers_rounded),
    ];
    final meta = titles[widget.initialSection.clamp(0, 2)];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                      child: Icon(meta.$3, size: 22, color: const Color(0xFF1D4ED8)),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(meta.$1, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                        Text(meta.$2, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      ],
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved ${meta.$1}'))),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
                  icon: const Icon(Icons.save_outlined, size: 17),
                  label: const Text('Save Changes'),
                ),
              ],
            ),
            const Divider(height: 28),
            if (widget.initialSection == 0) ...[
              TextFormField(controller: _hotelNameCtrl, decoration: const InputDecoration(labelText: 'Property / Hotel Name', isDense: true)),
              const SizedBox(height: 12),
              TextFormField(controller: _addressCtrl, decoration: const InputDecoration(labelText: 'Property Address', isDense: true)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: TextFormField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Contact Number', isDense: true))),
                  const SizedBox(width: 12),
                  Expanded(child: TextFormField(controller: _gstinCtrl, decoration: const InputDecoration(labelText: 'GSTIN', isDense: true))),
                ],
              ),
            ] else if (widget.initialSection == 1) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D4ED8).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Hierarchy: 1 Property → 2 Buildings (Each with Building Admin & Subscription) → Assign Floors → Assign Rooms',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1D4ED8)),
                ),
              ),
              ..._buildings.map((b) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: subBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
                    child: Row(
                      children: [
                        const Icon(Icons.domain_rounded, color: Color(0xFF1D4ED8), size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(b.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                              const SizedBox(height: 2),
                              Text('${b.$2}  •  ${b.$4}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                              const SizedBox(height: 2),
                              Text(b.$3, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF1D4ED8))),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: const Color(0xFF16A34A).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                          child: Text(b.$5, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF16A34A))),
                        ),
                      ],
                    ),
                  )),
            ] else ...[
              ..._floors.map((f) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: subBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
                    child: Row(
                      children: [
                        const Icon(Icons.layers_rounded, color: Color(0xFF7C3AED)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${f.$1} (${f.$2})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                              Text('${f.$3}  •  ${f.$4}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }
}
