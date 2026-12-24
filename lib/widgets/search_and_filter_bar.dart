import 'package:material_ui/material_ui.dart';

/// Reusable search field + filter ChoiceChips bar matching the Floor Management style.
class SearchAndFilterBar extends StatelessWidget {
  final String searchHint;
  final ValueChanged<String> onSearchChanged;
  final List<String> filters;
  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final Color accentColor;
  final double searchWidth;
  final double breakpoint;

  const SearchAndFilterBar({
    super.key,
    required this.searchHint,
    required this.onSearchChanged,
    required this.filters,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    this.accentColor = const Color(0xFF1E3A8A),
    this.searchWidth = 300,
    this.breakpoint = 640,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < breakpoint;
        final searchField = TextField(
          onChanged: onSearchChanged,
          style: TextStyle(fontSize: 13.5, color: textPrimary),
          decoration: InputDecoration(
            hintText: searchHint,
            hintStyle: TextStyle(color: textSecondary, fontSize: 13),
            prefixIcon: Icon(Icons.search_rounded, size: 18, color: textSecondary),
            filled: true,
            fillColor: cardBg,
            isDense: true,
            constraints: const BoxConstraints.tightFor(height: 40),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
          ),
        );

        final chips = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: filters.map((f) {
            final sel = selectedFilter == f;
            return InkWell(
              onTap: () => onFilterChanged(f),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: sel ? accentColor.withValues(alpha: 0.16) : cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: sel ? accentColor : borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (sel) ...[
                      Icon(Icons.check_rounded, size: 15, color: accentColor),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      f,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: sel ? accentColor : textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );

        if (narrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [searchField, const SizedBox(height: 10), chips],
          );
        }
        return Row(
          children: [
            Expanded(child: searchField),
            const SizedBox(width: 14),
            chips,
          ],
        );
      },
    );
  }
}
