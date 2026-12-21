import 'package:material_ui/material_ui.dart';

class GuestProfile {
  final String name, phone, email, category, totalSpent, lastStay, address, dob, gender, nationality, idProof, notes;
  final int stays;

  const GuestProfile(
    this.name,
    this.phone,
    this.email,
    this.category,
    this.stays,
    this.totalSpent,
    this.lastStay,
    this.address,
    this.dob,
    this.gender,
    this.nationality,
    this.idProof,
    this.notes,
  );
}

class GuestProfilePanel extends StatelessWidget {
  final GuestProfile guest;
  final String activeTab;
  final ValueChanged<String> onTabChanged;
  final VoidCallback onEditProfile;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;

  const GuestProfilePanel({
    super.key,
    required this.guest,
    required this.activeTab,
    required this.onTabChanged,
    required this.onEditProfile,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
  });

  Color _catColor(String cat) {
    return switch (cat) {
      'VIP' => const Color(0xFF2563EB),
      'Corporate' => const Color(0xFF1D4ED8),
      'Loyal' => const Color(0xFF7C3AED),
      _ => const Color(0xFF16A34A),
    };
  }

  @override
  Widget build(BuildContext context) {
    final catColor = _catColor(guest.category);
    final initials = guest.name
        .trim()
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    return Container(
      padding: const EdgeInsets.all(20),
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
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: catColor.withValues(alpha: 0.14),
                    child: Text(initials, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: catColor)),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(guest.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('${guest.email}  •  ${guest.phone}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children: [
                          _pill(guest.category, catColor),
                          _pill('Loyal Guest', const Color(0xFF16A34A)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _statBox('Total Stays', '${guest.stays}'),
                  const SizedBox(width: 18),
                  _statBox('Total Spent', guest.totalSpent),
                  const SizedBox(width: 18),
                  _statBox('Last Stay', guest.lastStay),
                  const SizedBox(width: 18),
                  ElevatedButton.icon(
                    onPressed: onEditProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 26),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor),
            ),
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: ['Overview', 'Bookings', 'Personal Info', 'Preferences', 'Loyalty', 'Notes', 'Activity Log'].map((tab) {
                final active = tab == activeTab;
                return InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onTabChanged(tab),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                    decoration: BoxDecoration(
                      color: active ? const Color(0xFF0F172A) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      tab,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                        color: active ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF475569)),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          _buildTabBody(),
        ],
      ),
    );
  }

  Widget _buildTabBody() {
    if (activeTab == 'Bookings') {
      return _infoCard(title: 'Booking History', child: _bookingTable());
    }
    if (activeTab == 'Personal Info') {
      return _infoCard(
        title: 'Personal Information',
        child: Column(
          children: [
            _kv('Full Name', guest.name),
            _kv('Phone', guest.phone),
            _kv('Email', guest.email),
            _kv('Address', guest.address),
            _kv('Date of Birth', guest.dob),
            _kv('Gender', guest.gender),
            _kv('Nationality', guest.nationality),
            _kv('ID Proof', guest.idProof),
          ],
        ),
      );
    }
    if (activeTab == 'Preferences') {
      return _infoCard(
        title: 'Room & Stay Preferences',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['Non-Smoking', 'Sea View', 'King Bed', 'Late Check-out', 'High Floor', 'Extra Pillows']
                  .map((p) => Chip(label: Text(p, style: const TextStyle(fontSize: 12))))
                  .toList(),
            ),
            const SizedBox(height: 12),
            Text('Special Request: ${guest.notes}', style: const TextStyle(fontSize: 13, color: Color(0xFF1D4ED8))),
          ],
        ),
      );
    }
    if (activeTab == 'Loyalty') {
      return _infoCard(
        title: 'Loyalty & Stay Statistics',
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  _kv('Membership Tier', guest.category),
                  _kv('Total Bookings', '${guest.stays}'),
                  _kv('Average Stay', '2.8 days'),
                  _kv('Total Spent', guest.totalSpent),
                  _kv('Last Stay', guest.lastStay),
                ],
              ),
            ),
            const SizedBox(width: 24),
            _loyaltyRing(84, 8, 16),
          ],
        ),
      );
    }
    if (activeTab == 'Notes') {
      return _infoCard(
        title: 'Guest Notes',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(guest.notes, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Text('Last updated on ${guest.lastStay}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
          ],
        ),
      );
    }
    if (activeTab == 'Activity Log') {
      return _infoCard(title: 'Activity Log', child: _activityList());
    }

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: _infoCard(
                title: 'Guest Information',
                child: Column(
                  children: [
                    _kv('Full Name', guest.name),
                    _kv('Phone', guest.phone),
                    _kv('Email', guest.email),
                    _kv('Address', guest.address),
                    _kv('Date of Birth', guest.dob),
                    _kv('Gender', guest.gender),
                    _kv('Nationality', guest.nationality),
                    _kv('ID Proof', guest.idProof),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 3,
              child: _infoCard(
                title: 'Stay Statistics',
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          _kv('Total Bookings', '${guest.stays}'),
                          _kv('Average Stay', '2.8 days'),
                          _kv('Total Spent', guest.totalSpent),
                          _kv('Last Stay', guest.lastStay),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _loyaltyRing(68, 7, 14),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 2,
              child: _infoCard(
                title: 'Guest Preferences & Notes',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: ['Non-Smoking', 'Sea View', 'King Bed', 'Late Check-out']
                          .map((p) => Chip(label: Text(p, style: const TextStyle(fontSize: 11)), visualDensity: VisualDensity.compact))
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                    Text(guest.notes, style: const TextStyle(fontSize: 12, color: Color(0xFF1D4ED8))),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 6, child: _infoCard(title: 'Booking History', child: _bookingTable())),
            const SizedBox(width: 14),
            Expanded(flex: 4, child: _infoCard(title: 'Recent Activity', child: _activityList())),
          ],
        ),
      ],
    );
  }

  Widget _loyaltyRing(double size, double stroke, double fontSize) {
    return Column(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(value: 0.85, strokeWidth: stroke, backgroundColor: borderColor, color: const Color(0xFF16A34A)),
              Center(child: Text('85%', style: TextStyle(fontWeight: FontWeight.bold, fontSize: fontSize))),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Text('Loyalty Rate', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
      ],
    );
  }

  Widget _bookingTable() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              headingRowHeight: 34,
              dataRowMinHeight: 36,
              dataRowMaxHeight: 36,
              columnSpacing: 18,
              columns: const [
                DataColumn(label: Text('Booking #', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Check In', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Check Out', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Room', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Amount', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Status', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold))),
              ],
              rows: [
                _historyRow('BK-1024', '12 Nov 2026', '14 Nov 2026', '304', '₹12,000'),
                _historyRow('BK-0987', '01 Sep 2026', '03 Sep 2026', '201', '₹14,500'),
                _historyRow('BK-0876', '15 Jun 2026', '18 Jun 2026', '105', '₹18,000'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _activityList() {
    return Column(
      children: [
        _activityRow('Checked out on 14 Nov 2026 from Room 304', '2 days ago', const Color(0xFFD97706)),
        _activityRow('Checked in on 12 Nov 2026 for 2 nights', '2 days ago', const Color(0xFF16A34A)),
        _activityRow('Updated profile information', '1 month ago', const Color(0xFF2563EB)),
        _activityRow('Subscribed to newsletter', '2 months ago', const Color(0xFF16A34A)),
      ],
    );
  }

  DataRow _historyRow(String id, String ci, String co, String room, String amt) {
    return DataRow(cells: [
      DataCell(Text(id, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5))),
      DataCell(Text(ci, style: const TextStyle(fontSize: 11.5))),
      DataCell(Text(co, style: const TextStyle(fontSize: 11.5))),
      DataCell(Text(room, style: const TextStyle(fontSize: 11.5))),
      DataCell(Text(amt, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5))),
      DataCell(_pill('Completed', const Color(0xFF16A34A))),
    ]);
  }

  Widget _activityRow(String text, String ago, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
          Text(ago, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
        ],
      ),
    );
  }

  Widget _infoCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
          const SizedBox(width: 8),
          Flexible(child: Text(v, textAlign: TextAlign.right, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  Widget _statBox(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
        Text(val, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
