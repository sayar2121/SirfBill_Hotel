import 'package:material_ui/material_ui.dart';
import '../widgets/guest_profile_panel.dart';

class HotelGuestCrmScreen extends StatefulWidget {
  const HotelGuestCrmScreen({super.key});

  @override
  State<HotelGuestCrmScreen> createState() => _HotelGuestCrmScreenState();
}

class _HotelGuestCrmScreenState extends State<HotelGuestCrmScreen> {
  String _search = '';
  String _filter = 'All';
  int _selectedIdx = 0;
  String _profileTab = 'Overview';

  final List<GuestProfile> _guests = [
    const GuestProfile('Rahul Sharma', '+91 98765 43210', 'rahul.sharma@gmail.com', 'VIP', 12, '₹1,85,600', '12 Nov 2026', '12 Park Street, Kolkata - 700016', '15 Aug 1995 (30 years)', 'Male', 'Indian', 'Aadhaar Card (XXXX-1234)', 'Prefers higher floor and quiet room.'),
    const GuestProfile('Priya Mehta', '+91 87654 32109', 'priya.mehta@gmail.com', 'Regular', 3, '₹28,500', '02 Dec 2026', 'Salt Lake Sector V, Kolkata', '22 Mar 1998', 'Female', 'Indian', 'Passport (XXXX-5678)', 'Vegetarian meals only.'),
    const GuestProfile('Amit Kumar', '+91 76543 21098', 'amit.k@techcorp.in', 'Corporate', 8, '₹1,12,000', '25 Nov 2026', 'Bandra West, Mumbai', '10 Jan 1990', 'Male', 'Indian', 'PAN / Aadhaar', 'Needs GST invoice.'),
    const GuestProfile('Sneha Das', '+91 65432 10987', 'sneha.das@yahoo.com', 'Regular', 2, '₹14,000', '18 Nov 2026', 'New Town, Kolkata', '05 Jul 1996', 'Female', 'Indian', 'Driving License', 'Extra pillows.'),
    const GuestProfile('Rohan Gupta', '+91 54321 09876', 'rohan.g@outlook.com', 'Loyal', 6, '₹64,200', '10 Nov 2026', 'Park Circus, Kolkata', '19 Nov 1992', 'Male', 'Indian', 'Aadhaar Card', 'Late check-out preferred.'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final isWide = MediaQuery.of(context).size.width >= 1020;

    final filtered = _guests.where((g) {
      final matchesFilter = _filter == 'All' || g.category == _filter;
      final q = _search.trim().toLowerCase();
      final matchesQ = q.isEmpty || g.name.toLowerCase().contains(q) || g.phone.contains(q) || g.email.toLowerCase().contains(q);
      return matchesFilter && matchesQ;
    }).toList();

    final selected = _guests[_selectedIdx.clamp(0, _guests.length - 1)];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildKpis(cardBg, borderColor, isDark),
          const SizedBox(height: 16),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 300, child: _buildGuestList(filtered, cardBg, borderColor, isDark)),
                const SizedBox(width: 16),
                Expanded(child: GuestProfilePanel(
                        guest: selected,
                        activeTab: _profileTab,
                        onTabChanged: (t) => setState(() => _profileTab = t),
                        onEditProfile: () => _openGuestDialog(existing: selected, index: _selectedIdx),
                        cardBg: cardBg,
                        borderColor: borderColor,
                        isDark: isDark,
                      )),
              ],
            )
          else ...[
            _buildGuestList(filtered, cardBg, borderColor, isDark),
            const SizedBox(height: 16),
            GuestProfilePanel(
                        guest: selected,
                        activeTab: _profileTab,
                        onTabChanged: (t) => setState(() => _profileTab = t),
                        onEditProfile: () => _openGuestDialog(existing: selected, index: _selectedIdx),
                        cardBg: cardBg,
                        borderColor: borderColor,
                        isDark: isDark,
                      ),
          ],
        ],
      ),
    );
  }

  Widget _buildKpis(Color cardBg, Color borderColor, bool isDark) {
    const kpis = [
      ('Total Guests', '2,480', '↑ 12%', Icons.person_rounded, Color(0xFF2563EB)),
      ('Loyal Guests', '680', '↑ 18%', Icons.workspace_premium_rounded, Color(0xFF16A34A)),
      ('Repeat Guests', '42%', '↑ 5%', Icons.star_rounded, Color(0xFF7C3AED)),
      ('This Month', '1,248', '↑ 14%', Icons.calendar_month_rounded, Color(0xFFEA580C)),
      ('Guest Satisfaction', '4.8/5', '↑ 0.2', Icons.favorite_rounded, Color(0xFF16A34A)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = ((constraints.maxWidth - 48) / 5).clamp(170.0, 280.0);
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: kpis.map((k) {
            return SizedBox(
              width: w,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: k.$5.withValues(alpha: isDark ? 0.3 : 0.18)),
                  gradient: isDark
                      ? null
                      : LinearGradient(
                          colors: [Colors.white, k.$5.withValues(alpha: 0.07)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: k.$5.withValues(alpha: 0.08),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(radius: 19, backgroundColor: k.$5.withValues(alpha: 0.12), child: Icon(k.$4, color: k.$5, size: 19)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(k.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                          Text(k.$2, style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                          Text(k.$3, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: k.$5)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildGuestList(List<GuestProfile> items, Color cardBg, Color borderColor, bool isDark) {
    final fieldFill = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.people_alt_outlined, size: 17, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 8),
                  const Text('Guest List', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => _openGuestDialog(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.add_rounded, size: 15),
                label: const Text('Add Guest', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              hintText: 'Search by name, phone or email...',
              prefixIcon: const Icon(Icons.search_rounded, size: 18),
              isDense: true,
              filled: true,
              fillColor: fieldFill,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: ['All', 'VIP', 'Corporate', 'Loyal', 'Regular'].map((c) {
              final sel = _filter == c;
              return GestureDetector(
                onTap: () => setState(() => _filter = c),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFF0F172A) : fieldFill,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: sel ? const Color(0xFF0F172A) : borderColor),
                  ),
                  child: Text(
                    c,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: sel ? FontWeight.w600 : FontWeight.w500,
                      color: sel ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF475569)),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          ...items.map((g) {
            final realIdx = _guests.indexOf(g);
            final sel = realIdx == _selectedIdx;
            final color = _catColor(g.category);
            final initials = g.name
                .trim()
                .split(' ')
                .where((p) => p.isNotEmpty)
                .take(2)
                .map((p) => p[0].toUpperCase())
                .join();
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => setState(() => _selectedIdx = realIdx),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFF1D4ED8).withValues(alpha: 0.07) : fieldFill,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: sel ? const Color(0xFF1D4ED8) : borderColor,
                      width: sel ? 1.4 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 19,
                        backgroundColor: color.withValues(alpha: 0.14),
                        child: Text(
                          initials,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color),
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(g.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            const SizedBox(height: 2),
                            Text(g.phone, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                        child: Text(g.category, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Color _catColor(String cat) {
    return switch (cat) {
      'VIP' => const Color(0xFF1D4ED8),
      'Corporate' => const Color(0xFF2563EB),
      'Loyal' => const Color(0xFF7C3AED),
      _ => const Color(0xFF16A34A),
    };
  }

  void _openGuestDialog({GuestProfile? existing, int? index}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final addressCtrl = TextEditingController(text: existing?.address ?? '');
    final idCtrl = TextEditingController(text: existing?.idProof ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    String category = existing?.category ?? 'Regular';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add New Guest' : 'Edit Guest Profile'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name *', isDense: true)),
                const SizedBox(height: 10),
                TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone Number *', isDense: true)),
                const SizedBox(height: 10),
                TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email', isDense: true)),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category', isDense: true),
                  items: const ['VIP', 'Corporate', 'Loyal', 'Regular']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) category = v;
                  },
                ),
                const SizedBox(height: 10),
                TextField(controller: addressCtrl, decoration: const InputDecoration(labelText: 'Address', isDense: true)),
                const SizedBox(height: 10),
                TextField(controller: idCtrl, decoration: const InputDecoration(labelText: 'ID Proof', isDense: true)),
                const SizedBox(height: 10),
                TextField(controller: notesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Special Notes', isDense: true)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              final updated = GuestProfile(
                nameCtrl.text.trim(),
                phoneCtrl.text.trim(),
                emailCtrl.text.trim(),
                category,
                existing?.stays ?? 1,
                existing?.totalSpent ?? '₹0',
                existing?.lastStay ?? 'Today',
                addressCtrl.text.trim(),
                existing?.dob ?? '—',
                existing?.gender ?? '—',
                existing?.nationality ?? 'Indian',
                idCtrl.text.trim(),
                notesCtrl.text.trim(),
              );
              setState(() {
                if (index != null) {
                  _guests[index] = updated;
                } else {
                  _guests.insert(0, updated);
                  _selectedIdx = 0;
                }
              });
              Navigator.pop(ctx);
            },
            child: Text(existing == null ? 'Add Guest' : 'Save Changes'),
          ),
        ],
      ),
    );
  }
}

