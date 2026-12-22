import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/banquet_models.dart';

class BanquetBookingCalendar extends StatefulWidget {
  final List<BanquetBooking> bookings;
  final String? selectedDate;
  final ValueChanged<String?> onDateSelected;
  final ValueChanged<BanquetBooking> onBookingTap;
  final ValueChanged<BanquetBooking>? onEditBooking;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;

  const BanquetBookingCalendar({
    super.key,
    required this.bookings,
    this.selectedDate,
    required this.onDateSelected,
    required this.onBookingTap,
    this.onEditBooking,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
  });

  @override
  State<BanquetBookingCalendar> createState() => _BanquetBookingCalendarState();
}

class _BanquetBookingCalendarState extends State<BanquetBookingCalendar> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month, 1);

  String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  DateTime? _parseDay(String s) {
    final p = DateTime.tryParse(s);
    return p == null ? null : DateTime(p.year, p.month, p.day);
  }

  Color _statusColor(String status) => switch (status.toLowerCase()) {
        'confirmed' => const Color(0xFF16A34A),
        'completed' => const Color(0xFF0284C7),
        'quoted' => const Color(0xFF7C3AED),
        'enquiry' => const Color(0xFFD97706),
        _ => const Color(0xFF64748B),
      };

  List<List<DateTime>> _buildWeeks() {
    final first = DateTime(_month.year, _month.month, 1);
    final last = DateTime(_month.year, _month.month + 1, 0);
    final leading = first.weekday % 7;
    final gridStart = first.subtract(Duration(days: leading));
    final weekCount = ((leading + last.day) / 7).ceil();
    return List.generate(weekCount, (w) => List.generate(7, (d) => gridStart.add(Duration(days: w * 7 + d))));
  }

  @override
  Widget build(BuildContext context) {
    final weeks = _buildWeeks();
    final todayStr = _fmt(DateTime.now());
    final activeBookings = widget.bookings.where((b) => b.status.toLowerCase() != 'cancelled').toList();

    final selectedEvents = widget.selectedDate == null
        ? const <BanquetBooking>[]
        : activeBookings.where((b) {
            final end = b.eventEndDate.isNotEmpty ? b.eventEndDate : b.eventDate;
            return b.eventDate.compareTo(widget.selectedDate!) <= 0 && end.compareTo(widget.selectedDate!) >= 0;
          }).toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: widget.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: widget.borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month_rounded, size: 18, color: Color(0xFF7C3AED)),
              const SizedBox(width: 8),
              const Expanded(child: Text('Event Booking Calendar', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5))),
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded, size: 20),
                onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1, 1)),
              ),
              Text(DateFormat('MMM yyyy').format(_month), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
                onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1, 1)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                .map((d) => Expanded(child: Center(child: Text(d, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF64748B))))))
                .toList(),
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(border: Border.all(color: widget.borderColor), borderRadius: BorderRadius.circular(10)),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: weeks.map((week) {
                return _BanquetWeekRow(
                  week: week,
                  currentMonth: _month.month,
                  todayStr: todayStr,
                  selectedDate: widget.selectedDate,
                  bookings: activeBookings,
                  fmt: _fmt,
                  parseDay: _parseDay,
                  statusColor: _statusColor,
                  borderColor: widget.borderColor,
                  isDark: widget.isDark,
                  onDateSelected: widget.onDateSelected,
                  onBookingTap: widget.onBookingTap,
                );
              }).toList(),
            ),
          ),
          if (widget.selectedDate != null) ...[
            const Divider(height: 18),
            Row(
              children: [
                Expanded(child: Text('Events on ${widget.selectedDate}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800))),
                TextButton(onPressed: () => widget.onDateSelected(null), child: const Text('Clear', style: TextStyle(fontSize: 11.5))),
              ],
            ),
            if (selectedEvents.isEmpty)
              const Text('All halls are free on this date.', style: TextStyle(fontSize: 12, color: Color(0xFF16A34A), fontWeight: FontWeight.w600))
            else
              ...selectedEvents.map((e) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    onTap: () => widget.onBookingTap(e),
                    title: Text('${e.eventTitle} (${e.hallName})', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                    subtitle: Text('${e.clientName} • ${e.eventDate}${e.daysCount > 1 ? ' → ${e.eventEndDate}' : ''}', style: const TextStyle(fontSize: 11)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(e.status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _statusColor(e.status))),
                        if (widget.onEditBooking != null && e.status != 'Cancelled')
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            onPressed: () => widget.onEditBooking!(e),
                          ),
                      ],
                    ),
                  )),
          ],
        ],
      ),
    );
  }
}

class _EventBar {
  final BanquetBooking booking;
  final int startCol;
  final int endCol;
  final bool startsInWeek;
  final bool endsInWeek;
  final int lane;

  const _EventBar({
    required this.booking,
    required this.startCol,
    required this.endCol,
    required this.startsInWeek,
    required this.endsInWeek,
    required this.lane,
  });
}

class _BanquetWeekRow extends StatelessWidget {
  final List<DateTime> week;
  final int currentMonth;
  final String todayStr;
  final String? selectedDate;
  final List<BanquetBooking> bookings;
  final String Function(DateTime) fmt;
  final DateTime? Function(String) parseDay;
  final Color Function(String) statusColor;
  final Color borderColor;
  final bool isDark;
  final ValueChanged<String?> onDateSelected;
  final ValueChanged<BanquetBooking> onBookingTap;

  const _BanquetWeekRow({
    required this.week,
    required this.currentMonth,
    required this.todayStr,
    required this.selectedDate,
    required this.bookings,
    required this.fmt,
    required this.parseDay,
    required this.statusColor,
    required this.borderColor,
    required this.isDark,
    required this.onDateSelected,
    required this.onBookingTap,
  });

  List<_EventBar> _layoutBars() {
    final weekStart = week.first;
    final weekEnd = week.last;
    final items = <_EventBar>[];

    for (final b in bookings) {
      final start = parseDay(b.eventDate);
      final rawEnd = parseDay(b.eventEndDate.isNotEmpty ? b.eventEndDate : b.eventDate);
      if (start == null || rawEnd == null) continue;
      final end = rawEnd.isBefore(start) ? start : rawEnd;
      if (end.isBefore(weekStart) || start.isAfter(weekEnd)) continue;

      final startCol = start.isBefore(weekStart) ? 0 : start.difference(weekStart).inDays;
      final endCol = end.isAfter(weekEnd) ? 6 : end.difference(weekStart).inDays;
      items.add(_EventBar(
        booking: b,
        startCol: startCol.clamp(0, 6),
        endCol: endCol.clamp(0, 6),
        startsInWeek: !start.isBefore(weekStart),
        endsInWeek: !end.isAfter(weekEnd),
        lane: 0,
      ));
    }

    items.sort((a, b) {
      final c = a.startCol.compareTo(b.startCol);
      return c != 0 ? c : b.endCol.compareTo(a.endCol);
    });

    final laneEnds = <int>[];
    final placed = <_EventBar>[];
    for (final it in items) {
      var lane = -1;
      for (var i = 0; i < laneEnds.length; i++) {
        if (laneEnds[i] < it.startCol) {
          lane = i;
          laneEnds[i] = it.endCol;
          break;
        }
      }
      if (lane == -1) {
        lane = laneEnds.length;
        laneEnds.add(it.endCol);
      }
      placed.add(_EventBar(
        booking: it.booking,
        startCol: it.startCol,
        endCol: it.endCol,
        startsInWeek: it.startsInWeek,
        endsInWeek: it.endsInWeek,
        lane: lane,
      ));
    }
    return placed;
  }

  @override
  Widget build(BuildContext context) {
    final bars = _layoutBars();
    final laneCount = bars.isEmpty ? 0 : bars.map((b) => b.lane).reduce((a, b) => a > b ? a : b) + 1;
    const double headerH = 24;
    const double barH = 20;
    const double barGap = 3;
    final rowH = (headerH + 6 + laneCount * (barH + barGap)).clamp(64.0, 260.0);

    return Container(
      height: rowH,
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: borderColor))),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final colW = constraints.maxWidth / 7;
          return Stack(
            children: [
              Row(
                children: week.map((d) {
                  final ds = fmt(d);
                  final inMonth = d.month == currentMonth;
                  final isSel = selectedDate == ds;
                  final isToday = ds == todayStr;
                  return InkWell(
                    onTap: () => onDateSelected(isSel ? null : ds),
                    child: Container(
                      width: colW,
                      height: rowH,
                      padding: const EdgeInsets.only(top: 4, left: 5),
                      decoration: BoxDecoration(
                        color: isSel
                            ? const Color(0xFF7C3AED).withValues(alpha: 0.14)
                            : (isToday ? const Color(0xFF1D4ED8).withValues(alpha: 0.06) : null),
                        border: Border(left: BorderSide(color: borderColor)),
                      ),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text(
                          '${d.day}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSel || isToday ? FontWeight.w800 : FontWeight.w600,
                            color: isToday
                                ? const Color(0xFF1D4ED8)
                                : (inMonth ? (isDark ? Colors.white : const Color(0xFF0F172A)) : const Color(0xFF94A3B8)),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              ...bars.map((bar) {
                final color = statusColor(bar.booking.status);
                final left = bar.startCol * colW + (bar.startsInWeek ? 2 : 0);
                final rightMargin = bar.endsInWeek ? 2.0 : 0.0;
                final width = (bar.endCol - bar.startCol + 1) * colW - (bar.startsInWeek ? 2 : 0) - rightMargin;
                final top = headerH + bar.lane * (barH + barGap);
                return Positioned(
                  left: left,
                  top: top,
                  width: width > 10 ? width : 10,
                  height: barH,
                  child: InkWell(
                    onTap: () => onBookingTap(bar.booking),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: isDark ? 0.3 : 0.16),
                        border: Border.all(color: color),
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(bar.startsInWeek ? 5 : 0),
                          right: Radius.circular(bar.endsInWeek ? 5 : 0),
                        ),
                      ),
                      child: Text(
                        '${bar.booking.eventTitle} (${bar.booking.hallName})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color),
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
