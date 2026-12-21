import 'package:material_ui/material_ui.dart';
import '../models/pms_reservation_models.dart';
import 'reservation_detail_panel.dart';

class MonthlyReservationCalendar extends StatelessWidget {
  final DateTime monthDate;
  final List<PmsReservationSummary> reservations;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;
  final VoidCallback onMutated;

  const MonthlyReservationCalendar({
    super.key,
    required this.monthDate,
    required this.reservations,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
    required this.onMutated,
  });

  static const _weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  DateTime? _parseDay(String s) {
    final parsed = DateTime.tryParse(s);
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  List<List<DateTime>> _buildWeeks() {
    final firstOfMonth = DateTime(monthDate.year, monthDate.month, 1);
    final lastOfMonth = DateTime(monthDate.year, monthDate.month + 1, 0);
    final leading = firstOfMonth.weekday % 7; // Sunday = 0
    final gridStart = firstOfMonth.subtract(Duration(days: leading));
    final totalDays = leading + lastOfMonth.day;
    final weekCount = (totalDays / 7).ceil();

    return List.generate(weekCount, (w) {
      return List.generate(7, (d) => gridStart.add(Duration(days: w * 7 + d)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final weeks = _buildWeeks();
    final today = DateUtils.dateOnly(DateTime.now());
    final mutedText = isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8);
    final primaryText = isDark ? Colors.white : const Color(0xFF0F172A);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gridWidth = constraints.maxWidth < 700 ? 700.0 : constraints.maxWidth;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: gridWidth,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withValues(alpha: 0.03) : const Color(0xFFF8FAFC),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                      border: Border(bottom: BorderSide(color: borderColor)),
                    ),
                    child: Row(
                      children: _weekdays.map((w) {
                        return Expanded(
                          child: Center(
                            child: Text(
                              w,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: primaryText),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  ...weeks.map((week) {
                    return _WeekRow(
                      week: week,
                      currentMonth: monthDate.month,
                      today: today,
                      reservations: reservations,
                      parseDay: _parseDay,
                      borderColor: borderColor,
                      primaryText: primaryText,
                      mutedText: mutedText,
                      isDark: isDark,
                      onMutated: onMutated,
                    );
                  }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WeekBar {
  final PmsReservationSummary reservation;
  final int startCol;
  final int endCol;
  final bool startsInWeek;
  final bool endsInWeek;
  final int lane;

  const _WeekBar({
    required this.reservation,
    required this.startCol,
    required this.endCol,
    required this.startsInWeek,
    required this.endsInWeek,
    required this.lane,
  });
}

class _WeekRow extends StatelessWidget {
  final List<DateTime> week;
  final int currentMonth;
  final DateTime today;
  final List<PmsReservationSummary> reservations;
  final DateTime? Function(String) parseDay;
  final Color borderColor;
  final Color primaryText;
  final Color mutedText;
  final bool isDark;
  final VoidCallback onMutated;

  const _WeekRow({
    required this.week,
    required this.currentMonth,
    required this.today,
    required this.reservations,
    required this.parseDay,
    required this.borderColor,
    required this.primaryText,
    required this.mutedText,
    required this.isDark,
    required this.onMutated,
  });

  List<_WeekBar> _layoutBars() {
    final weekStart = week.first;
    final weekEnd = week.last;
    final candidates = <_WeekBar>[];

    for (final res in reservations) {
      final start = parseDay(res.checkInDate);
      final rawEnd = parseDay(res.checkOutDate);
      if (start == null || rawEnd == null) continue;
      final end = rawEnd.isBefore(start) ? start : rawEnd;
      if (end.isBefore(weekStart) || start.isAfter(weekEnd)) continue;

      final startCol = start.isBefore(weekStart) ? 0 : start.difference(weekStart).inDays;
      final endCol = end.isAfter(weekEnd) ? 6 : end.difference(weekStart).inDays;
      candidates.add(_WeekBar(
        reservation: res,
        startCol: startCol.clamp(0, 6),
        endCol: endCol.clamp(0, 6),
        startsInWeek: !start.isBefore(weekStart),
        endsInWeek: !end.isAfter(weekEnd),
        lane: 0,
      ));
    }

    candidates.sort((a, b) {
      final cmp = a.startCol.compareTo(b.startCol);
      return cmp != 0 ? cmp : b.endCol.compareTo(a.endCol);
    });

    final laneEnds = <int>[];
    final placed = <_WeekBar>[];
    for (final item in candidates) {
      var assigned = -1;
      for (var i = 0; i < laneEnds.length; i++) {
        if (laneEnds[i] < item.startCol) {
          assigned = i;
          laneEnds[i] = item.endCol;
          break;
        }
      }
      if (assigned == -1) {
        assigned = laneEnds.length;
        laneEnds.add(item.endCol);
      }
      placed.add(_WeekBar(
        reservation: item.reservation,
        startCol: item.startCol,
        endCol: item.endCol,
        startsInWeek: item.startsInWeek,
        endsInWeek: item.endsInWeek,
        lane: assigned,
      ));
    }
    return placed;
  }

  @override
  Widget build(BuildContext context) {
    final bars = _layoutBars();
    final laneCount = bars.isEmpty ? 0 : bars.map((b) => b.lane).reduce((a, b) => a > b ? a : b) + 1;
    const double headerH = 30;
    const double barH = 24;
    const double barGap = 4;
    final rowH = (headerH + 8 + laneCount * (barH + barGap)).clamp(92.0, 420.0);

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
                  final inMonth = d.month == currentMonth;
                  final isToday = d == today;
                  return Container(
                    width: colW,
                    height: rowH,
                    padding: const EdgeInsets.only(top: 6, left: 8, right: 6),
                    decoration: BoxDecoration(
                      color: isToday
                          ? const Color(0xFF1D4ED8).withValues(alpha: isDark ? 0.14 : 0.05)
                          : null,
                      border: Border(left: BorderSide(color: borderColor)),
                    ),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: isToday
                            ? BoxDecoration(color: const Color(0xFF1D4ED8), borderRadius: BorderRadius.circular(10))
                            : null,
                        child: Text(
                          '${d.day}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                            color: isToday ? Colors.white : (inMonth ? primaryText : mutedText),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              ...bars.map((bar) {
                final color = reservationStatusColor(bar.reservation.status);
                final left = bar.startCol * colW + (bar.startsInWeek ? 4 : 0);
                final rightMargin = bar.endsInWeek ? 4.0 : 0.0;
                final width = (bar.endCol - bar.startCol + 1) * colW - (bar.startsInWeek ? 4 : 0) - rightMargin;
                final top = headerH + bar.lane * (barH + barGap);
                final roomNo = bar.reservation.roomNumber ?? '';
                final roomLabel = roomNo.isNotEmpty ? ' • Rm $roomNo' : '';

                return Positioned(
                  left: left,
                  top: top,
                  width: width > 12 ? width : 12,
                  height: barH,
                  child: InkWell(
                    onTap: () => showReservationDetailPanel(
                      context: context,
                      reservationId: bar.reservation.id,
                      onMutated: onMutated,
                    ),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: isDark ? 0.28 : 0.16),
                        border: Border.all(color: color),
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(bar.startsInWeek ? 6 : 0),
                          right: Radius.circular(bar.endsInWeek ? 6 : 0),
                        ),
                      ),
                      child: Text(
                        '${bar.reservation.guestName}$roomLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color),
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
