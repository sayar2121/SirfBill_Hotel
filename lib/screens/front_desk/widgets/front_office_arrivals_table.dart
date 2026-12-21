import 'package:material_ui/material_ui.dart';
import 'guest_check_in_dialog.dart';
import 'guest_check_out_dialog.dart';

class FrontOfficeMovement {
  final String name;
  final String room;
  final String type;
  final String status;
  final String time;

  const FrontOfficeMovement(this.name, this.room, this.type, this.status, this.time);
}

class FrontOfficeArrivalsTable extends StatelessWidget {
  final List<FrontOfficeMovement> movements;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;

  const FrontOfficeArrivalsTable({
    super.key,
    required this.movements,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.swap_horiz_rounded, size: 18, color: Color(0xFF1D4ED8)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Today's Arrivals & Departures", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(
                      'Live guest movement schedule',
                      style: TextStyle(fontSize: 11.5, color: isDark ? Colors.white54 : const Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D4ED8).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${movements.length} Today',
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final headerStyle = TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                    letterSpacing: 0.3,
                    color: isDark ? Colors.white60 : const Color(0xFF64748B),
                  );
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: constraints.maxWidth),
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
                        ),
                        headingRowHeight: 42,
                        dataRowMinHeight: 58,
                        dataRowMaxHeight: 58,
                        dividerThickness: 0.6,
                        horizontalMargin: 16,
                        columnSpacing: 24,
                        columns: [
                          DataColumn(label: Text('GUEST', style: headerStyle)),
                          DataColumn(label: Text('ROOM', style: headerStyle)),
                          DataColumn(label: Text('TYPE', style: headerStyle)),
                          DataColumn(label: Text('STATUS', style: headerStyle)),
                          DataColumn(label: Text('CHECK-IN / OUT', style: headerStyle)),
                          DataColumn(label: Text('ACTION', style: headerStyle)),
                        ],
                        rows: movements.map((m) {
                          final isCheckIn = m.type == 'Check-In';
                          final isDelayed = m.status == 'Delayed';
                          final statusColor = isDelayed ? const Color(0xFFDC2626) : const Color(0xFF16A34A);
                          final typeColor = isCheckIn ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
                          final initials = m.name
                              .trim()
                              .split(' ')
                              .where((p) => p.isNotEmpty)
                              .take(2)
                              .map((p) => p[0].toUpperCase())
                              .join();
                          return DataRow(cells: [
                            DataCell(Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: (isCheckIn ? const Color(0xFF1D4ED8) : const Color(0xFF7C3AED)).withValues(alpha: 0.12),
                                  child: Text(
                                    initials,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: isCheckIn ? const Color(0xFF1D4ED8) : const Color(0xFF7C3AED),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                              ],
                            )),
                            DataCell(Text(m.room, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500))),
                            DataCell(Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: typeColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                              child: Text(m.type, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: typeColor)),
                            )),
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
                                  Text(m.status, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: statusColor)),
                                ],
                              ),
                            )),
                            DataCell(Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.schedule_rounded, size: 13, color: isDark ? Colors.white54 : const Color(0xFF64748B)),
                                const SizedBox(width: 6),
                                Text(m.time, style: const TextStyle(fontSize: 12)),
                              ],
                            )),
                            DataCell(Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Tooltip(
                                  message: 'Check in ${m.name}',
                                  child: ElevatedButton.icon(
                                    onPressed: () => GuestCheckInDialog.show(
                                      context,
                                      initialGuestName: m.name,
                                      initialRoom: m.room,
                                    ),
                                    icon: const Icon(Icons.login_rounded, size: 15),
                                    label: const Text('Check-In', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF16A34A),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      minimumSize: const Size(0, 36),
                                      tapTargetSize: MaterialTapTargetSize.padded,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Tooltip(
                                  message: 'Check out ${m.name}',
                                  child: OutlinedButton.icon(
                                    onPressed: () => GuestCheckOutDialog.show(
                                      context,
                                      guestName: m.name,
                                      roomNo: m.room,
                                    ),
                                    icon: const Icon(Icons.logout_rounded, size: 15),
                                    label: const Text('Check-Out', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: isDark ? Colors.white : const Color(0xFF1E293B),
                                      side: BorderSide(color: borderColor, width: 1.2),
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      minimumSize: const Size(0, 36),
                                      tapTargetSize: MaterialTapTargetSize.padded,
                                    ),
                                  ),
                                ),
                              ],
                            )),
                          ]);
                        }).toList(),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
