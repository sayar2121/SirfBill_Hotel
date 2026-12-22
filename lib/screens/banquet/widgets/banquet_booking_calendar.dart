import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/banquet_models.dart';

class BanquetBookingCalendar extends StatefulWidget {
  final List<BanquetBooking> bookings;
  final String? selectedDate;
  final ValueChanged<String?> onDateSelected;
  final ValueChanged<BanquetBooking> onBookingTap;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;

  const BanquetBookingCalendar({
    super.key,
    required this.bookings,
    this.selectedDate,
    required this.onDateSelected,
    required this.onBookingTap,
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

  Color _dotColor(String status) => switch (status.toLowerCase()) {
        'confirmed' => const Color(0xFF16A34A),
        'completed' => const Color(0xFF0284C7),
        'quoted' => const Color(0xFF7C3AED),
        'enquiry' => const Color(0xFFD97706),
        _ => const Color(0xFF64748B),
      };

  @override
  Widget build(BuildContext context) {
    final first = DateTime(_month.year, _month.month, 1);
    final last = DateTime(_month.year, _month.month + 1, 0);
    final leading = first.weekday % 7;
    final totalCells = leading + last.day;
    final weeks = (totalCells / 7).ceil();
    final todayStr = _fmt(DateTime.now());

    final byDate = <String, List<BanquetBooking>>{};
    for (final b in widget.bookings) {
      if (b.status.toLowerCase() == 'cancelled') continue;
      final s = DateTime.tryParse(b.eventDate);
      final e = DateTime.tryParse(b.eventEndDate.isNotEmpty ? b.eventEndDate : b.eventDate);
      if (s == null || e == null) {
        byDate.putIfAbsent(b.eventDate, () => []).add(b);
      } else {
        var cur = DateUtils.dateOnly(s);
        final end = DateUtils.dateOnly(e);
        while (!cur.isAfter(end)) {
          byDate.putIfAbsent(_fmt(cur), () => []).add(b);
          cur = cur.add(const Duration(days: 1));
        }
      }
    }
    final selectedEvents = widget.selectedDate != null ? (byDate[widget.selectedDate!] ?? const <BanquetBooking>[]) : const <BanquetBooking>[];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: widget.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: widget.borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month_rounded, size: 18, color: Color(0xFF7C3AED)),
              const SizedBox(width: 8),
              const Expanded(child: Text('Event Calendar', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5))),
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
          const SizedBox(height: 8),
          Row(
            children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                .map((d) => Expanded(child: Center(child: Text(d, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF64748B))))))
                .toList(),
          ),
          const SizedBox(height: 6),
          ...List.generate(weeks, (w) {
            return Row(
              children: List.generate(7, (col) {
                final dayNum = w * 7 + col - leading + 1;
                if (dayNum < 1 || dayNum > last.day) return const Expanded(child: SizedBox(height: 40));
                final day = DateTime(_month.year, _month.month, dayNum);
                final ds = _fmt(day);
                final events = byDate[ds] ?? const [];
                final isSel = widget.selectedDate == ds;
                final isToday = ds == todayStr;

                return Expanded(
                  child: InkWell(
                    onTap: () => widget.onDateSelected(isSel ? null : ds),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      height: 40,
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: isSel
                            ? const Color(0xFF7C3AED).withValues(alpha: 0.16)
                            : (isToday ? const Color(0xFF1D4ED8).withValues(alpha: 0.08) : null),
                        borderRadius: BorderRadius.circular(8),
                        border: isSel
                            ? Border.all(color: const Color(0xFF7C3AED), width: 1.4)
                            : (isToday ? Border.all(color: const Color(0xFF1D4ED8).withValues(alpha: 0.5)) : null),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('$dayNum', style: TextStyle(fontSize: 12, fontWeight: isSel || isToday ? FontWeight.w800 : FontWeight.w600)),
                          if (events.isNotEmpty)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: events
                                  .take(3)
                                  .map((e) => Container(
                                        width: 5,
                                        height: 5,
                                        margin: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
                                        decoration: BoxDecoration(color: _dotColor(e.status), shape: BoxShape.circle),
                                      ))
                                  .toList(),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            );
          }),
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
                    title: Text(e.eventTitle, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                    subtitle: Text('${e.hallName} • ${e.clientName}', style: const TextStyle(fontSize: 11)),
                    trailing: Text(e.status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _dotColor(e.status))),
                  )),
          ],
        ],
      ),
    );
  }
}
