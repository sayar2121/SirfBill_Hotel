import 'package:material_ui/material_ui.dart';

class FrontOfficeMovement {
  final String reservationId;
  final String bookingCode;
  final String name;
  final String source;
  final String room;
  final String? roomId;
  final String type; // 'Check-In' | 'Check-Out'
  final String status; // 'Expected' | 'Overdue' | 'Due Today' | 'Delayed'
  final String time;
  final bool canCheckIn;
  final bool canCheckOut;
  final bool isEarlyCheckIn;
  final bool isEarlyCheckOut;

  const FrontOfficeMovement({
    required this.reservationId,
    required this.bookingCode,
    required this.name,
    required this.source,
    required this.room,
    this.roomId,
    required this.type,
    required this.status,
    required this.time,
    this.canCheckIn = false,
    this.canCheckOut = false,
    this.isEarlyCheckIn = false,
    this.isEarlyCheckOut = false,
  });

  bool get isThirdParty => const {'ota', 'website', 'travelagent', 'corporate'}.contains(source.toLowerCase());
}

class FrontOfficeArrivalsTable extends StatefulWidget {
  final List<FrontOfficeMovement> movements;
  final bool loading;
  final VoidCallback onRefresh;
  final ValueChanged<FrontOfficeMovement> onCheckIn;
  final ValueChanged<FrontOfficeMovement> onCheckOut;
  final ValueChanged<FrontOfficeMovement> onRowTap;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;

  const FrontOfficeArrivalsTable({
    super.key,
    required this.movements,
    this.loading = false,
    required this.onRefresh,
    required this.onCheckIn,
    required this.onCheckOut,
    required this.onRowTap,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
  });

  @override
  State<FrontOfficeArrivalsTable> createState() => _FrontOfficeArrivalsTableState();
}

class _FrontOfficeArrivalsTableState extends State<FrontOfficeArrivalsTable> {
  String _filter = 'All';

  List<FrontOfficeMovement> get _filtered {
    return switch (_filter) {
      'Check-In' => widget.movements.where((m) => m.type == 'Check-In' && !m.isEarlyCheckIn).toList(),
      'Check-Out' => widget.movements.where((m) => m.type == 'Check-Out').toList(),
      'Booked (Upcoming)' => widget.movements.where((m) => m.isEarlyCheckIn).toList(),
      'OTA / Web' => widget.movements.where((m) => m.isThirdParty).toList(),
      _ => widget.movements,
    };
  }

  @override
  Widget build(BuildContext context) {
    final rows = _filtered;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: widget.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: widget.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: widget.isDark ? 0.18 : 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.swap_horiz_rounded, size: 18, color: Color(0xFF1D4ED8)),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Today's Arrivals & Departures", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  Text(
                    'Live guest movement schedule (Walk-In, OTA & Website)',
                    style: TextStyle(fontSize: 11.5, color: widget.isDark ? Colors.white54 : const Color(0xFF64748B)),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              ...['All', 'Check-In', 'Check-Out', 'Booked (Upcoming)', 'OTA / Web'].map((f) {
                final sel = _filter == f;
                return ChoiceChip(
                  label: Text(f, style: TextStyle(fontSize: 11.5, color: sel ? Colors.white : null)),
                  selected: sel,
                  selectedColor: const Color(0xFF1D4ED8),
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _filter = f),
                );
              }),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D4ED8).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${rows.length} Today',
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8)),
                ),
              ),
              if (widget.loading)
                const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              else
                IconButton(
                  tooltip: 'Refresh Arrivals & Departures',
                  onPressed: widget.onRefresh,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (rows.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: widget.borderColor),
              ),
              child: Center(
                child: Text(
                  widget.loading ? 'Loading today\'s arrivals & departures...' : 'No arrivals or departures match this filter for today.',
                  style: TextStyle(fontSize: 12.5, color: widget.isDark ? Colors.white54 : const Color(0xFF64748B)),
                ),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: widget.borderColor),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final headerStyle = TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                      letterSpacing: 0.3,
                      color: widget.isDark ? Colors.white60 : const Color(0xFF64748B),
                    );
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: constraints.maxWidth),
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(
                            widget.isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
                          ),
                          headingRowHeight: 42,
                          dataRowMinHeight: 60,
                          dataRowMaxHeight: 60,
                          dividerThickness: 0.6,
                          horizontalMargin: 16,
                          columnSpacing: 22,
                          columns: [
                            DataColumn(label: Text('GUEST', style: headerStyle)),
                            DataColumn(label: Text('ROOM', style: headerStyle)),
                            DataColumn(label: Text('TYPE', style: headerStyle)),
                            DataColumn(label: Text('STATUS', style: headerStyle)),
                            DataColumn(label: Text('CHECK-IN / OUT', style: headerStyle)),
                            DataColumn(label: Text('ACTION', style: headerStyle)),
                          ],
                          rows: rows.map((m) {
                            final isCheckIn = m.type == 'Check-In';
                            final isDelayed = m.status == 'Delayed' || m.status == 'Overdue';
                            final statusColor = isDelayed ? const Color(0xFFDC2626) : const Color(0xFF16A34A);
                            final typeColor = isCheckIn ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
                            final srcColor = m.isThirdParty ? const Color(0xFF7C3AED) : const Color(0xFF0F766E);
                            final initials = m.name
                                .trim()
                                .split(' ')
                                .where((p) => p.isNotEmpty)
                                .take(2)
                                .map((p) => p[0].toUpperCase())
                                .join();
                            final unassigned = m.room.toLowerCase().contains('not assigned') || m.room.toLowerCase().contains('unassigned');
                            return DataRow(cells: [
                              DataCell(
                                InkWell(
                                  onTap: () => widget.onRowTap(m),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircleAvatar(
                                        radius: 14,
                                        backgroundColor: (isCheckIn ? const Color(0xFF1D4ED8) : const Color(0xFF7C3AED)).withValues(alpha: 0.12),
                                        child: Text(
                                          initials.isEmpty ? 'G' : initials,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: isCheckIn ? const Color(0xFF1D4ED8) : const Color(0xFF7C3AED),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                                          const SizedBox(height: 2),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                                decoration: BoxDecoration(color: srcColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                                                child: Text(m.source, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: srcColor)),
                                              ),
                                              const SizedBox(width: 5),
                                              Text(m.bookingCode, style: TextStyle(fontSize: 10, color: widget.isDark ? Colors.white54 : const Color(0xFF64748B))),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              DataCell(
                                InkWell(
                                  onTap: () => widget.onRowTap(m),
                                  child: unassigned
                                      ? Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(color: const Color(0xFFD97706).withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)),
                                          child: const Text('Room Not Assigned', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFD97706))),
                                        )
                                      : Text(m.room, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                                ),
                              ),
                              DataCell(Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: typeColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                                child: Text(m.type, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: typeColor)),
                              )),
                              DataCell(Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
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
                                  Icon(Icons.schedule_rounded, size: 13, color: widget.isDark ? Colors.white54 : const Color(0xFF64748B)),
                                  const SizedBox(width: 6),
                                  Text(m.time, style: const TextStyle(fontSize: 12)),
                                ],
                              )),
                              DataCell(Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Tooltip(
                                    message: m.canCheckIn ? (m.isEarlyCheckIn ? 'Early Check-In ${m.name}' : 'Check in ${m.name}') : 'Already checked in',
                                    child: ElevatedButton.icon(
                                      onPressed: m.canCheckIn ? () => widget.onCheckIn(m) : null,
                                      icon: const Icon(Icons.login_rounded, size: 15),
                                      label: Text(m.isEarlyCheckIn ? 'Early Check-In' : 'Check-In', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: m.isEarlyCheckIn ? const Color(0xFF0284C7) : const Color(0xFF16A34A),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        minimumSize: const Size(0, 34),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Tooltip(
                                    message: m.canCheckOut ? (m.isEarlyCheckOut ? 'Early Check-Out ${m.name}' : 'Check out & settle folio for ${m.name}') : 'Not checked in yet',
                                    child: OutlinedButton.icon(
                                      onPressed: m.canCheckOut ? () => widget.onCheckOut(m) : null,
                                      icon: const Icon(Icons.logout_rounded, size: 15),
                                      label: Text(m.isEarlyCheckOut ? 'Early Check-Out' : 'Check-Out', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: widget.isDark ? Colors.white : const Color(0xFF1E293B),
                                        side: BorderSide(color: widget.borderColor, width: 1.2),
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        minimumSize: const Size(0, 34),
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
