import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../reservation_form_widgets.dart';

class AvailabilityCalendarSection extends StatelessWidget {
  final DateTime checkIn;
  final DateTime checkOut;
  final ValueChanged<DateTime> onDateTap;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;

  const AvailabilityCalendarSection({
    super.key,
    required this.checkIn,
    required this.checkOut,
    required this.onDateTap,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return ReservationSectionCard(
      title: 'Availability Calendar',
      icon: Icons.calendar_view_month_rounded,
      cardBg: cardBg,
      borderColor: borderColor,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('MMMM yyyy').format(checkIn),
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: textPrimary),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.chevron_left_rounded, color: textPrimary),
                    tooltip: 'Previous month',
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.chevron_right_rounded, color: textPrimary),
                    tooltip: 'Next month',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          _AvailabilityCalendar(
            checkIn: checkIn,
            checkOut: checkOut,
            onDateTap: onDateTap,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _buildLegendDot(Colors.white, 'Available', textSecondary),
              _buildLegendDot(const Color(0xFF1D4ED8), 'Check-in', textSecondary),
              _buildLegendDot(const Color(0xFF16A34A), 'Stay', textSecondary),
              _buildLegendDot(const Color(0xFFDC2626), 'Booked', textSecondary),
              _buildLegendDot(const Color(0xFFD97706), 'Check-out', textSecondary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label, Color textSecondary) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: color == Colors.white ? Border.all(color: borderColor) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11, color: textSecondary)),
      ],
    );
  }
}

class _AvailabilityCalendar extends StatelessWidget {
  final DateTime checkIn;
  final DateTime checkOut;
  final ValueChanged<DateTime> onDateTap;
  final Color textPrimary;
  final Color textSecondary;
  final bool isDark;

  const _AvailabilityCalendar({
    required this.checkIn,
    required this.checkOut,
    required this.onDateTap,
    required this.textPrimary,
    required this.textSecondary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(checkIn.year, checkIn.month, 1);
    final lastDayOfMonth = DateTime(checkIn.year, checkIn.month + 1, 0);
    final firstWeekday = firstDayOfMonth.weekday % 7;
    final daysInMonth = lastDayOfMonth.day;

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    return Column(
      children: [
        Row(
          children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
              .map((d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textSecondary),
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 6),
        ...List.generate((firstWeekday + daysInMonth + 6) ~/ 7, (week) {
          return Row(
            children: List.generate(7, (day) {
              final dayIndex = week * 7 + day - firstWeekday;
              if (dayIndex < 1 || dayIndex > daysInMonth) {
                return const Expanded(child: SizedBox(height: 36));
              }
              final date = DateTime(checkIn.year, checkIn.month, dayIndex);
              final isToday = date == todayDate;
              final isCheckIn = date == checkIn;
              final isCheckOut = date == checkOut;
              final isInStay = date.isAfter(checkIn) && date.isBefore(checkOut);
              final isPast = date.isBefore(todayDate);
              final isBooked = _isMockBooked(date);

              Color bgColor;
              Color textColor = textPrimary;
              FontWeight fontWeight = FontWeight.normal;

              if (isPast || isBooked) {
                bgColor = isBooked ? const Color(0xFFDC2626).withValues(alpha: 0.15) : Colors.transparent;
                textColor = textSecondary.withValues(alpha: 0.5);
              } else if (isCheckIn) {
                bgColor = const Color(0xFF1D4ED8);
                textColor = Colors.white;
                fontWeight = FontWeight.bold;
              } else if (isCheckOut) {
                bgColor = const Color(0xFFD97706);
                textColor = Colors.white;
                fontWeight = FontWeight.bold;
              } else if (isInStay) {
                bgColor = const Color(0xFF16A34A).withValues(alpha: 0.15);
                textColor = const Color(0xFF16A34A);
                fontWeight = FontWeight.w600;
              } else if (isToday) {
                bgColor = const Color(0xFF1D4ED8).withValues(alpha: 0.1);
                textColor = const Color(0xFF1D4ED8);
                fontWeight = FontWeight.w600;
              } else {
                bgColor = Colors.transparent;
              }

              return Expanded(
                child: InkWell(
                  onTap: isPast || isBooked ? null : () => onDateTap(date),
                  borderRadius: BorderRadius.circular(8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 36,
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(8),
                      border: isToday && !isCheckIn && !isCheckOut && !isInStay
                          ? Border.all(color: const Color(0xFF1D4ED8), width: 1.5)
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        '$dayIndex',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: fontWeight,
                          color: textColor,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          );
        }),
      ],
    );
  }

  bool _isMockBooked(DateTime date) {
    final bookedDays = [5, 12, 19, 26];
    return bookedDays.contains(date.day) && date.month == checkIn.month && date.year == checkIn.year;
  }
}