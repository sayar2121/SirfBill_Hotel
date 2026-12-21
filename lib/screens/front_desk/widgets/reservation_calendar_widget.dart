import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class ReservationCalendarWidget extends StatefulWidget {
  const ReservationCalendarWidget({super.key});

  @override
  State<ReservationCalendarWidget> createState() =>
      _ReservationCalendarWidgetState();
}

class _ReservationCalendarWidgetState extends State<ReservationCalendarWidget> {
  bool _fullMonthCalendar = false;
  int _weekOffset = 0;

  final List<({String room, List<String> cells})> _calendarRows = [
    (room: '101 (Standard)', cells: ['Rohan Mehta', 'Rohan Mehta', 'Available', 'Ananya Sharma', 'Ananya Sharma', 'Available', 'Available']),
    (room: '102 (Standard)', cells: ['Priya Das', 'Priya Das', 'Priya Das', 'Available', 'Sneha Roy', 'Sneha Roy', 'Available']),
    (room: '103 (Deluxe)', cells: ['Vikram Singh', 'Vikram Singh', 'Vikram Singh', 'Available', 'Available', 'Rahul Verma', 'Rahul Verma']),
    (room: '104 (Deluxe)', cells: ['Maintenance', 'Maintenance', 'Available', 'Available', 'Available', 'Available', 'Available']),
    (room: '105 (Suite)', cells: ['Corporate Group', 'Corporate Group', 'Manate Group', 'Available', 'Available', 'Corporate Group', 'Available']),
  ];

  List<String> get _visibleCalendarDates {
    final count = _fullMonthCalendar ? 30 : 7;
    final start = DateTime(2026, 12, 1).add(Duration(days: _weekOffset * 7));
    return List.generate(count, (i) => DateFormat('EEE, d MMM').format(start.add(Duration(days: i))));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 14, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_month_rounded, size: 20),
                  SizedBox(width: 8),
                  Text('Reservation Calendar', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ],
              ),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded, size: 18),
                    onPressed: () => setState(() => _weekOffset--),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  ChoiceChip(
                    label: Text(_weekOffset == 0 ? 'This Week' : 'Week ${_weekOffset > 0 ? '+$_weekOffset' : _weekOffset}', style: const TextStyle(fontSize: 11.5)),
                    selected: !_fullMonthCalendar,
                    onSelected: (_) => setState(() => _fullMonthCalendar = false),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, size: 18),
                    onPressed: () => setState(() => _weekOffset++),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  ChoiceChip(
                    label: const Text('Full Month (30d)', style: TextStyle(fontSize: 11.5)),
                    selected: _fullMonthCalendar,
                    onSelected: (_) => setState(() => _fullMonthCalendar = true),
                  ),
                  const SizedBox(width: 6),
                  const _LegendDot('Occupied', Color(0xFF16A34A)),
                  const _LegendDot('Reserved', Color(0xFF2563EB)),
                  const _LegendDot('Pending', Color(0xFFD97706)),
                  const _LegendDot('Dirty', Color(0xFFDC2626)),
                  const _LegendDot('Available', Color(0xFF94A3B8)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final dates = _visibleCalendarDates;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: Table(
                    defaultColumnWidth: const FixedColumnWidth(135),
                    border: TableBorder.all(color: borderColor, borderRadius: BorderRadius.circular(8)),
                    children: [
                      TableRow(
                        decoration: BoxDecoration(color: const Color(0xFF0F172A).withValues(alpha: isDark ? 0.4 : 0.04)),
                        children: [
                          const Padding(padding: EdgeInsets.all(10), child: Text('Room', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          ...dates.map((d) => Padding(padding: const EdgeInsets.all(10), child: Text(d, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))),
                        ],
                      ),
                      ...List.generate(_calendarRows.length, (rIdx) {
                        final row = _calendarRows[rIdx];
                        return TableRow(
                          children: [
                            Padding(padding: const EdgeInsets.all(10), child: Text(row.room, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                            ...List.generate(
                              dates.length,
                              (cIdx) => _calendarCell(rIdx, cIdx < row.cells.length ? cIdx : 0, cIdx < row.cells.length ? row.cells[cIdx] : 'Available'),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _calendarCell(int rIdx, int cIdx, String text) {
    final isAvail = text == 'Available';
    final isMaint = text == 'Maintenance';
    final isGroup = text.contains('Group');
    final isBlue = text == 'Priya Das' || text == 'Sneha Roy';

    final Color bg = isAvail
        ? const Color(0xFFF1F5F9)
        : isMaint
            ? const Color(0xFFDC2626).withValues(alpha: 0.16)
            : isGroup
                ? const Color(0xFF7C3AED).withValues(alpha: 0.16)
                : isBlue
                    ? const Color(0xFF2563EB).withValues(alpha: 0.16)
                    : const Color(0xFF16A34A).withValues(alpha: 0.18);

    final Color fg = isAvail ? const Color(0xFF64748B) : const Color(0xFF0F172A);

    final box = Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: fg)),
    );

    if (isAvail) {
      return DragTarget<({int row, int col, String guest})>(
        onWillAcceptWithDetails: (_) => true,
        onAcceptWithDetails: (d) {
          setState(() {
            _calendarRows[d.data.row].cells[d.data.col] = 'Available';
            _calendarRows[rIdx].cells[cIdx] = d.data.guest;
          });
        },
        builder: (_, __, ___) => box,
      );
    }

    if (isMaint) return box;

    return Draggable<({int row, int col, String guest})>(
      data: (row: rIdx, col: cIdx, guest: text),
      feedback: Material(color: Colors.transparent, child: SizedBox(width: 120, child: box)),
      childWhenDragging: Opacity(opacity: 0.4, child: box),
      child: box,
    );
  }
}

class _LegendDot extends StatelessWidget {
  final String label;
  final Color color;
  const _LegendDot(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
      ],
    );
  }
}
