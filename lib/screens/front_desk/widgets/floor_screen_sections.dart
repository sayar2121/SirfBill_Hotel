import 'package:flutter/material.dart';

class FloorKpiStrip extends StatelessWidget {
  final String buildingLabel;
  final int totalFloors;
  final int activeFloors;
  final int totalRooms;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final bool isDark;

  const FloorKpiStrip({
    super.key,
    required this.buildingLabel,
    required this.totalFloors,
    required this.activeFloors,
    required this.totalRooms,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cols = width >= 900 ? 4 : (width >= 420 ? 2 : 1);
        final itemWidth = (width - 12 * (cols - 1)) / cols;
        final kpis = [
          ('Building', buildingLabel, Icons.domain_rounded, const Color(0xFF1E3A8A)),
          ('Total Floors', '$totalFloors', Icons.layers_outlined, const Color(0xFF0284C7)),
          ('Active Floors', '$activeFloors', Icons.check_circle_outline_rounded, const Color(0xFF16A34A)),
          ('Total Rooms', '$totalRooms', Icons.bed_outlined, const Color(0xFFD97706)),
        ];
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: kpis.map((k) {
            return SizedBox(
              width: itemWidth,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: k.$4.withValues(alpha: isDark ? 0.22 : 0.12),
                      child: Icon(k.$3, color: k.$4, size: 19),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(k.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textPrimary)),
                          Text(k.$1, style: TextStyle(fontSize: 11.5, color: textSecondary)),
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
}

class FloorSearchAndFilter extends StatelessWidget {
  final ValueChanged<String> onSearchChanged;
  final String statusFilter;
  final ValueChanged<String> onFilterChanged;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const FloorSearchAndFilter({
    super.key,
    required this.onSearchChanged,
    required this.statusFilter,
    required this.onFilterChanged,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 640;
        final searchField = TextField(
          onChanged: onSearchChanged,
          style: TextStyle(fontSize: 13.5, color: textPrimary),
          decoration: InputDecoration(
            hintText: 'Search floor name or number...',
            hintStyle: TextStyle(color: textSecondary, fontSize: 13),
            prefixIcon: Icon(Icons.search_rounded, size: 18, color: textSecondary),
            filled: true,
            fillColor: cardBg,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
          ),
        );
        final chips = Wrap(
          spacing: 8,
          children: ['All', 'Active', 'Inactive'].map((f) {
            final sel = statusFilter == f;
            return ChoiceChip(
              label: Text(f),
              selected: sel,
              onSelected: (_) => onFilterChanged(f),
              selectedColor: const Color(0xFF1E3A8A).withValues(alpha: 0.16),
              labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? const Color(0xFF1E3A8A) : textSecondary),
              backgroundColor: cardBg,
              side: BorderSide(color: sel ? const Color(0xFF1E3A8A) : borderColor),
            );
          }).toList(),
        );
        if (narrow) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [searchField, const SizedBox(height: 10), chips]);
        }
        return Row(children: [SizedBox(width: 300, child: searchField), const SizedBox(width: 14), Expanded(child: Align(alignment: Alignment.centerRight, child: chips))]);
      },
    );
  }
}
