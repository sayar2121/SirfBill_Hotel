import 'package:material_ui/material_ui.dart';
import '../models/hotel_amenities_catalog.dart';

class BuildingAmenitiesPicker extends StatefulWidget {
  final Set<String> selectedAmenities;
  final TextEditingController customAmenitiesController;
  final ValueChanged<Set<String>> onChanged;

  const BuildingAmenitiesPicker({
    super.key,
    required this.selectedAmenities,
    required this.customAmenitiesController,
    required this.onChanged,
  });

  @override
  State<BuildingAmenitiesPicker> createState() => _BuildingAmenitiesPickerState();
}

class _BuildingAmenitiesPickerState extends State<BuildingAmenitiesPicker> {
  void _toggle(String item, bool checked) {
    final next = Set<String>.from(widget.selectedAmenities);
    if (checked) {
      next.add(item);
    } else {
      next.remove(item);
    }
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Hotel Amenities (${widget.selectedAmenities.length} selected)',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: textPrimary),
                ),
              ),
              if (widget.selectedAmenities.isNotEmpty)
                TextButton(
                  onPressed: () => widget.onChanged(<String>{}),
                  child: const Text('Clear All', style: TextStyle(fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          ...hotelAmenityCategories.map((cat) {
            final selectedInCat = cat.items.where(widget.selectedAmenities.contains).length;
            return ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 6),
              childrenPadding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
              dense: true,
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      cat.title,
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textPrimary),
                    ),
                  ),
                  if (selectedInCat > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A8A).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$selectedInCat',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E3A8A),
                        ),
                      ),
                    ),
                ],
              ),
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: cat.items.map((item) {
                    final checked = widget.selectedAmenities.contains(item);
                    return FilterChip(
                      label: Text(item),
                      selected: checked,
                      onSelected: (v) => _toggle(item, v),
                      selectedColor: const Color(0xFF1E3A8A),
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: checked ? Colors.white : textPrimary,
                      ),
                      side: BorderSide(color: checked ? const Color(0xFF1E3A8A) : borderColor),
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
              ],
            );
          }),
          const SizedBox(height: 10),
          TextFormField(
            controller: widget.customAmenitiesController,
            decoration: InputDecoration(
              labelText: 'Custom Amenities (comma-separated)',
              hintText: 'e.g. Helipad, Private Beach, Rooftop Bar',
              helperText: 'Add any extra amenities not listed above',
              helperStyle: TextStyle(fontSize: 11, color: textSecondary),
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}
