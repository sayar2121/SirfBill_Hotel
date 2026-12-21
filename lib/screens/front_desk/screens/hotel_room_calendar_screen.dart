import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'new_reservation_screen.dart';

class HotelRoomCalendarScreen extends StatefulWidget {
  const HotelRoomCalendarScreen({super.key});

  @override
  State<HotelRoomCalendarScreen> createState() =>
      _HotelRoomCalendarScreenState();
}

class _HotelRoomCalendarScreenState extends State<HotelRoomCalendarScreen> {
  String _viewMode = 'Week';
  String _roomTypeFilter = 'All Room Types';
  int _monthOffset = 0;

  static const _months = ['Dec 2026', 'Jan 2027', 'Feb 2027', 'Mar 2027'];

  List<String> get _visibleDates {
    final base = DateTime(2026, 12 + _monthOffset, 4);
    final count = _viewMode == 'Day'
        ? 1
        : _viewMode == 'Month'
            ? 30
            : 7;
    return List.generate(count, (i) {
      final d = base.add(Duration(days: i));
      return DateFormat('EEE\nMMM d').format(d);
    });
  }

  static const _rows = [
    (no: '101', type: 'Standard', bars: [(start: 0, span: 2, label: 'Rahul Mehta (Check-in: Dec 4)', color: Color(0xFF2563EB)), (start: 4, span: 3, label: 'Ananya Sharma (Check-out: Dec 8)', color: Color(0xFF16A34A))]),
    (no: '102', type: 'Standard', bars: [(start: 1, span: 3, label: 'Priya Das (Check-in: Dec 5)', color: Color(0xFF2563EB))]),
    (no: '103', type: 'Standard', bars: [(start: 2, span: 3, label: 'Vikram Singh (Check-in: Dec 6)', color: Color(0xFF7C3AED))]),
    (no: '104', type: 'Deluxe', bars: [(start: 0, span: 3, label: 'Sneha Roy (Check-in: Dec 5)', color: Color(0xFF16A34A))]),
    (no: '105', type: 'Deluxe', bars: [(start: 4, span: 3, label: 'Amit Kumar (Check-in: Dec 8)', color: Color(0xFF2563EB))]),
    (no: '106', type: 'Deluxe', bars: [(start: 1, span: 2, label: 'Maintenance', color: Color(0xFFD97706))]),
    (no: '201', type: 'Suite', bars: [(start: 3, span: 3, label: 'Rohan Patel (Check-in: Dec 7)', color: Color(0xFF7C3AED))]),
    (no: '202', type: 'Suite', bars: [(start: 2, span: 3, label: 'Neha Kapoor (Check-in: Dec 6)', color: Color(0xFF16A34A))]),
    (no: '203', type: 'Suite', bars: [(start: 5, span: 2, label: 'Kunal Das (Check-in: Dec 9)', color: Color(0xFF2563EB))]),
    (no: '204', type: 'Premium', bars: [(start: 0, span: 4, label: 'Riya Sharma (Check-in: Dec 4)', color: Color(0xFF16A34A))]),
    (no: '205', type: 'Premium', bars: [(start: 3, span: 3, label: 'Sourav Ghosh (Check-in: Dec 7)', color: Color(0xFF7C3AED))]),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    final filtered = _rows
        .where((r) => _roomTypeFilter == 'All Room Types' || r.type == _roomTypeFilter)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopKpis(cardBg, borderColor, isDark),
          const SizedBox(height: 16),
          _buildControlsBar(cardBg, borderColor, isDark),
          const SizedBox(height: 16),
          _buildTimelineGrid(filtered, cardBg, borderColor, isDark),
          const SizedBox(height: 14),
          _buildBottomSummary(cardBg, borderColor),
        ],
      ),
    );
  }

  Widget _buildTopKpis(Color cardBg, Color borderColor, bool isDark) {
    const kpis = [
      ('Total Rooms', '120', Icons.hotel_rounded, Color(0xFF2563EB)),
      ('Available', '38', Icons.check_circle_rounded, Color(0xFF16A34A)),
      ('Occupied', '68', Icons.bed_rounded, Color(0xFFDC2626)),
      ('Reserved', '9', Icons.calendar_today_rounded, Color(0xFF7C3AED)),
      ('Maintenance', '5', Icons.build_rounded, Color(0xFFD97706)),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 250,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.calendar_month_rounded, size: 22, color: Color(0xFF1D4ED8)),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Room Calendar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text('View and manage room bookings', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                ],
              ),
            ],
          ),
        ),
        ...kpis.map((k) {
          return Container(
            width: 175,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: k.$4.withValues(alpha: isDark ? 0.3 : 0.18)),
              gradient: isDark
                  ? null
                  : LinearGradient(
                      colors: [Colors.white, k.$4.withValues(alpha: 0.07)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: k.$4.withValues(alpha: 0.08),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: k.$4.withValues(alpha: 0.12),
                  child: Icon(k.$3, color: k.$4, size: 19),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(k.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                      Text(
                        k.$2,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildControlsBar(Color cardBg, Color borderColor, bool isDark) {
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
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: segmentBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => setState(() => _monthOffset = (_monthOffset - 1).clamp(0, _months.length - 1)),
                      borderRadius: BorderRadius.circular(6),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.chevron_left_rounded, size: 18),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.calendar_today_outlined, size: 14, color: Color(0xFF1D4ED8)),
                    const SizedBox(width: 6),
                    Text(_months[_monthOffset], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => setState(() => _monthOffset = (_monthOffset + 1).clamp(0, _months.length - 1)),
                      borderRadius: BorderRadius.circular(6),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.chevron_right_rounded, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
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
                  children: ['Day', 'Week', 'Month', 'List'].map((m) {
                    final sel = _viewMode == m;
                    return GestureDetector(
                      onTap: () => setState(() => _viewMode = m),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: sel ? const Color(0xFF0F172A) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          m,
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
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: segmentBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _roomTypeFilter,
                    isDense: true,
                    items: const ['All Room Types', 'Standard', 'Deluxe', 'Suite', 'Premium']
                        .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500))))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _roomTypeFilter = v);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => Dialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  clipBehavior: Clip.antiAlias,
                  child: SizedBox(
                    width: 1100,
                    height: 700,
                    child: NewReservationScreen(onBack: () => Navigator.of(context).pop()),
                  ),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('New Reservation'),
            ),
          ],
        ),
      ],
      ),
    );
  }

  Widget _buildTimelineGrid(
    List<({String no, String type, List<({int start, int span, String label, Color color})> bars})> rows,
    Color cardBg,
    Color borderColor,
    bool isDark,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final dates = _visibleDates;
          final dayCount = dates.length;
          final dayColWidth = _viewMode == 'Month'
              ? 110.0
              : ((constraints.maxWidth - 190) / dayCount).clamp(110.0, 400.0);
          final gridWidth = 190.0 + (dayColWidth * dayCount);

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: gridWidth,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A).withValues(alpha: isDark ? 0.4 : 0.04),
                      border: Border(bottom: BorderSide(color: borderColor)),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 80, child: Center(child: Text('Room No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))),
                        const SizedBox(width: 110, child: Center(child: Text('Room Type', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))),
                        ...dates.map((d) => SizedBox(
                              width: dayColWidth,
                              child: Text(d, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
                            )),
                      ],
                    ),
                  ),
                  ...rows.map((r) {
                    return Container(
                      height: 44,
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: borderColor))),
                      child: Row(
                        children: [
                          SizedBox(width: 80, child: Center(child: Text(r.no, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)))),
                          SizedBox(
                            width: 110,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: _typeColor(r.type).withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(r.type, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _typeColor(r.type))),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Stack(
                              children: [
                                Row(
                                  children: List.generate(
                                    dayCount,
                                    (_) => Expanded(
                                      child: Container(decoration: BoxDecoration(border: Border(left: BorderSide(color: borderColor)))),
                                    ),
                                  ),
                                ),
                                ...r.bars.map((b) {
                                  return Positioned(
                                    left: b.start * dayColWidth + 4,
                                    top: 6,
                                    bottom: 6,
                                    width: b.span * dayColWidth - 8,
                                    child: InkWell(
                                      onTap: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Room ${r.no} (${r.type}): ${b.label}')),
                                        );
                                      },
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                        decoration: BoxDecoration(
                                          color: b.color.withValues(alpha: 0.16),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: b.color.withValues(alpha: 0.45)),
                                        ),
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          b.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF0F172A)),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],
                      ),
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

  Color _typeColor(String type) {
    return switch (type) {
      'Standard' => const Color(0xFF2563EB),
      'Deluxe' => const Color(0xFF16A34A),
      'Suite' => const Color(0xFF7C3AED),
      _ => const Color(0xFFD97706),
    };
  }

  Widget _buildBottomSummary(Color cardBg, Color borderColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: const Wrap(
        spacing: 20,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            spacing: 16,
            children: [
              _LegendDot('Booked', Color(0xFF2563EB)),
              _LegendDot('Reserved', Color(0xFF7C3AED)),
              _LegendDot('Maintenance', Color(0xFFD97706)),
              _LegendDot('Available', Color(0xFF16A34A)),
            ],
          ),
          Wrap(
            spacing: 20,
            children: [
              Text('Occupancy Rate: 76%', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              Text('Total Bookings: 12', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              Text('Revenue: ₹1,24,000', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF16A34A))),
            ],
          ),
        ],
      ),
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
        Container(width: 9, height: 9, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
      ],
    );
  }
}
