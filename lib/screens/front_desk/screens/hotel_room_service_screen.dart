import 'package:flutter/material.dart';
import '../widgets/room_service_menu_dialog.dart';
import 'new_service_request_dialog.dart';

class HotelRoomServiceScreen extends StatefulWidget {
  const HotelRoomServiceScreen({super.key});

  @override
  State<HotelRoomServiceScreen> createState() =>
      _HotelRoomServiceScreenState();
}

class _HotelRoomServiceScreenState extends State<HotelRoomServiceScreen> {
  String _tab = 'All Requests';
  String _search = '';
  int _selectedIdx = 0;

  final List<_ServiceReq> _requests = [
    _ServiceReq('SR-1048', '101', 'Rahul Sharma', '+91 98765 43210', 'Tea & Coffee', 1, '₹150', 'In Progress', '10:24 AM', 'Please deliver before 11 AM.'),
    _ServiceReq('SR-1047', '203', 'Priya Mehta', '+91 87654 32109', 'Food Order', 2, '₹680', 'Preparing', '10:20 AM', 'Extra spicy.'),
    _ServiceReq('SR-1046', '305', 'Amit Kumar', '+91 76543 21098', 'Extra Towels', 3, '₹0', 'Completed', '09:58 AM', 'Pool towels.'),
    _ServiceReq('SR-1045', '102', 'Sneha Das', '+91 65432 10987', 'Mineral Water', 1, '₹40', 'Completed', '09:45 AM', 'Chilled.'),
    _ServiceReq('SR-1044', '201', 'Rohan Gupta', '+91 54321 09876', 'Laundry Service', 1, '₹450', 'In Progress', '09:30 AM', 'Express press.'),
    _ServiceReq('SR-1043', '404', 'Ananya Roy', '+91 43210 98765', 'Pillow', 2, '₹0', 'Completed', '09:15 AM', 'Soft pillows.'),
    _ServiceReq('SR-1041', '208', 'Neha Kapoor', '+91 21098 76543', 'Ironing Service', 1, '₹120', 'Cancelled', '08:30 AM', 'Cancelled by guest.'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final isWide = MediaQuery.of(context).size.width >= 1050;

    final filtered = _requests.where((r) {
      final matchesTab = _tab == 'All Requests' || r.status == _tab;
      final q = _search.trim().toLowerCase();
      final matchesQ = q.isEmpty || r.guest.toLowerCase().contains(q) || r.room.contains(q) || r.service.toLowerCase().contains(q);
      return matchesTab && matchesQ;
    }).toList();

    final selected = _requests[_selectedIdx.clamp(0, _requests.length - 1)];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildKpis(cardBg, borderColor, isDark),
          const SizedBox(height: 16),
          _buildFilterRow(cardBg, borderColor, isDark),
          const SizedBox(height: 16),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: _buildTable(filtered, cardBg, borderColor)),
                const SizedBox(width: 16),
                Expanded(flex: 4, child: _buildDetailsPanel(selected, cardBg, borderColor)),
              ],
            )
          else ...[
            _buildTable(filtered, cardBg, borderColor),
            const SizedBox(height: 16),
            _buildDetailsPanel(selected, cardBg, borderColor),
          ],
        ],
      ),
    );
  }

  Widget _buildKpis(Color cardBg, Color borderColor, bool isDark) {
    const kpis = [
      ('Total Requests', '48', '↑ 12%', Icons.room_service_rounded, Color(0xFF2563EB)),
      ('Completed', '42', '↑ 8%', Icons.check_circle_rounded, Color(0xFF16A34A)),
      ('In Progress', '4', '↓ 20%', Icons.access_time_filled_rounded, Color(0xFF2563EB)),
      ('Cancelled', '2', '↓ 0%', Icons.cancel_rounded, Color(0xFFDC2626)),
      ('Avg. Response', '3 min', '↓ 25%', Icons.timer_outlined, Color(0xFF16A34A)),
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

  Widget _buildFilterRow(Color cardBg, Color borderColor, bool isDark) {
    final segmentBg = isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF1F5F9);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            height: 38,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: segmentBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: ['All Requests', 'In Progress', 'Completed', 'Cancelled'].map((t) {
                final sel = _tab == t;
                return GestureDetector(
                  onTap: () => setState(() => _tab = t),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: sel ? const Color(0xFF0F172A) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      t,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: sel ? FontWeight.w600 : FontWeight.w500,
                        color: sel ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF475569)),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          SizedBox(
            width: 260,
            height: 38,
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: 'Search requests...',
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                filled: true,
                fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(List<_ServiceReq> items, Color cardBg, Color borderColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerStyle = TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 11.5,
      letterSpacing: 0.3,
      color: isDark ? Colors.white60 : const Color(0xFF64748B),
    );
    return Container(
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(
                    isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
                  ),
                  headingRowHeight: 42,
                  dataRowMinHeight: 54,
                  dataRowMaxHeight: 54,
                  dividerThickness: 0.6,
                  horizontalMargin: 16,
                  columnSpacing: 22,
                  columns: [
                    DataColumn(label: Text('REQ ID', style: headerStyle)),
                    DataColumn(label: Text('ROOM', style: headerStyle)),
                    DataColumn(label: Text('GUEST NAME', style: headerStyle)),
                    DataColumn(label: Text('SERVICE', style: headerStyle)),
                    DataColumn(label: Text('QTY', style: headerStyle)),
                    DataColumn(label: Text('STATUS', style: headerStyle)),
                    DataColumn(label: Text('TIME', style: headerStyle)),
                    DataColumn(label: Text('ACTION', style: headerStyle)),
                  ],
                  rows: items.map((r) {
                    final idx = _requests.indexOf(r);
                    final statusColor = _statusColor(r.status);
                    return DataRow(
                      selected: idx == _selectedIdx,
                      onSelectChanged: (_) => setState(() => _selectedIdx = idx),
                      cells: [
                        DataCell(Text(r.id, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5))),
                        DataCell(_pill(r.room, const Color(0xFF2563EB))),
                        DataCell(Text(r.guest, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600))),
                        DataCell(Text(r.service, style: const TextStyle(fontSize: 12.5))),
                        DataCell(Text('${r.qty}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600))),
                        DataCell(Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(width: 6, height: 6, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                              const SizedBox(width: 6),
                              Text(r.status, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: statusColor)),
                            ],
                          ),
                        )),
                        DataCell(Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.schedule_rounded, size: 13, color: isDark ? Colors.white54 : const Color(0xFF64748B)),
                            const SizedBox(width: 6),
                            Text(r.time, style: const TextStyle(fontSize: 12)),
                          ],
                        )),
                        DataCell(
                          OutlinedButton.icon(
                            onPressed: () => setState(() => _selectedIdx = idx),
                            icon: const Icon(Icons.visibility_outlined, size: 14),
                            label: const Text('View', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: borderColor),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              minimumSize: const Size(0, 34),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailsPanel(_ServiceReq r, Color cardBg, Color borderColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subBg = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);
    final statusColor = _statusColor(r.status);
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
                    child: const Icon(Icons.receipt_long_rounded, size: 17, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 8),
                  const Text('Request Details', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => RoomServiceMenuDialog.show(context),
                    icon: const Icon(Icons.restaurant_menu_rounded, size: 16),
                    label: const Text('Menu', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _openNewRequestDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('New Request', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: subBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.hotel_rounded, size: 22, color: Color(0xFF1D4ED8)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Room ${r.room}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                      const SizedBox(height: 2),
                      Text('${r.guest} • ${r.phone}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 6, height: 6, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text(r.status, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: statusColor)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Service Items', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: subBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.service, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    Text('Qty: ${r.qty}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                  ],
                ),
                Text(r.amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text('Special Request', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
            child: Text(r.note, style: const TextStyle(fontSize: 12)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.print_outlined, size: 15), label: const Text('Print Bill', style: TextStyle(fontSize: 11.5)))),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => setState(() => r.status = 'Completed'),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
                  icon: const Icon(Icons.check_rounded, size: 15),
                  label: const Text('Mark Done', style: TextStyle(fontSize: 11.5)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }

  Color _statusColor(String status) {
    return switch (status) {
      'Completed' => const Color(0xFF16A34A),
      'In Progress' => const Color(0xFF2563EB),
      'Preparing' => const Color(0xFFD97706),
      'Cancelled' => const Color(0xFFDC2626),
      _ => const Color(0xFF64748B),
    };
  }

  void _openNewRequestDialog() {
    showDialog(
      context: context,
      builder: (_) => NewServiceRequestDialog(
        onSubmit: (room, service, qty, amount, note) {
          setState(() {
            _requests.insert(0, _ServiceReq('SR-${1049 + _requests.length}', room, 'Rahul Sharma', '+91 98765 43210', service, qty, amount, 'In Progress', 'Just now', note));
            _selectedIdx = 0;
          });
        },
      ),
    );
  }
}

class _ServiceReq {
  final String id, room, guest, phone, service, amount, time, note;
  final int qty;
  String status;
  _ServiceReq(this.id, this.room, this.guest, this.phone, this.service, this.qty, this.amount, this.status, this.time, this.note);
}
