part of 'hotel_room_service_screen.dart';

mixin _HotelRoomServiceBuildersMixin on State<HotelRoomServiceScreen> {
  String get _tab;
  set _tab(String value);
  set _search(String value);

  Widget _buildKpis(Color cardBg, Color borderColor, bool isDark) {
    const kpis = [
      (
        'Total Requests',
        '48',
        '↑ 12%',
        Icons.room_service_rounded,
        Color(0xFF2563EB)
      ),
      (
        'Completed',
        '42',
        '↑ 8%',
        Icons.check_circle_rounded,
        Color(0xFF16A34A)
      ),
      (
        'In Progress',
        '4',
        '↓ 20%',
        Icons.access_time_filled_rounded,
        Color(0xFF2563EB)
      ),
      ('Cancelled', '2', '↓ 0%', Icons.cancel_rounded, Color(0xFFDC2626)),
      (
        'Avg. Response',
        '3 min',
        '↓ 25%',
        Icons.timer_outlined,
        Color(0xFF16A34A)
      ),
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
                  border: Border.all(
                      color: k.$5.withValues(alpha: isDark ? 0.3 : 0.18)),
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
                    CircleAvatar(
                        radius: 19,
                        backgroundColor: k.$5.withValues(alpha: 0.12),
                        child: Icon(k.$4, color: k.$5, size: 19)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(k.$1,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 11.5, color: Color(0xFF64748B))),
                          Text(k.$2,
                              style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF0F172A))),
                          Text(k.$3,
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: k.$5)),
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
    final segmentBg =
        isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF1F5F9);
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
              children: [
                'All Requests',
                'In Progress',
                'Completed',
                'Cancelled'
              ].map((t) {
                final sel = _tab == t;
                return GestureDetector(
                  onTap: () => setState(() => _tab = t),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: sel ? const Color(0xFF0F172A) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      t,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: sel ? FontWeight.w600 : FontWeight.w500,
                        color: sel
                            ? Colors.white
                            : (isDark
                                ? Colors.white70
                                : const Color(0xFF475569)),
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
            child: Material(
              type: MaterialType.transparency,
              child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: 'Search requests...',
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                filled: true,
                fillColor: isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : const Color(0xFFF8FAFC),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: borderColor)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: borderColor)),
              ),
            ),
            ),
          ),
        ],
      ),
    );
  }
}
