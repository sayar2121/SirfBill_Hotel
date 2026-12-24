import 'package:material_ui/material_ui.dart';

/// Categorized 40-item Banquet Amenities selector with custom amenity creation.
class BanquetAmenitiesSelector extends StatefulWidget {
  final List<String> selectedAmenities;
  final ValueChanged<List<String>> onChanged;

  const BanquetAmenitiesSelector({
    super.key,
    required this.selectedAmenities,
    required this.onChanged,
  });

  static const Map<String, List<String>> categorizedAmenities = {
    'General': [
      'Air Conditioning',
      'Wi-Fi',
      'Power Backup',
      'Generator',
      'Lift / Elevator',
      'Washroom Facility',
      'Parking Facility',
      'Security Service',
    ],
    'Furniture': [
      'Banquet Chairs',
      'Round Tables',
      'Dining Tables',
      'Sofa Seating',
      'VIP Seating',
    ],
    'Decoration': [
      'Stage Setup',
      'Flower Decoration',
      'LED Lighting',
      'Backdrop Decoration',
      'Red Carpet',
      'Welcome Stand',
      'Dance Floor',
    ],
    'Audio & Visual': [
      'Sound System',
      'Wireless Microphone',
      'Projector',
      'LED Screen',
      'DJ System',
      'Speakers',
    ],
    'Food & Beverage': [
      'Buffet Counter',
      'Food Warmers',
      'Chafing Dishes',
      'Crockery & Cutlery',
      'Water Dispenser',
      'Tea / Coffee Station',
    ],
    'Guest Facilities': [
      'Bridal Room',
      'Changing Room',
      'Reception Desk',
      'Guest Registration Desk',
    ],
    'Services': [
      'Housekeeping Service',
      'Event Coordinator',
      'Valet Parking',
      'First Aid Facility',
    ],
  };

  @override
  State<BanquetAmenitiesSelector> createState() => _BanquetAmenitiesSelectorState();
}

class _BanquetAmenitiesSelectorState extends State<BanquetAmenitiesSelector> {
  final TextEditingController _customCtrl = TextEditingController();
  String _activeCategory = 'All';

  static final Set<String> _builtInSet = BanquetAmenitiesSelector
      .categorizedAmenities.values
      .expand((e) => e)
      .toSet();

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  void _toggle(String item, bool selected) {
    final next = List<String>.from(widget.selectedAmenities);
    if (selected) {
      if (!next.contains(item)) next.add(item);
    } else {
      next.remove(item);
    }
    widget.onChanged(next);
  }

  void _addCustom() {
    final raw = _customCtrl.text.trim();
    if (raw.isEmpty) return;
    final next = List<String>.from(widget.selectedAmenities);
    if (!next.any((e) => e.toLowerCase() == raw.toLowerCase())) {
      next.add(raw);
      widget.onChanged(next);
    }
    _customCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final bg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final categories = ['All', ...BanquetAmenitiesSelector.categorizedAmenities.keys];
    final customSelected = widget.selectedAmenities.where((a) => !_builtInSet.contains(a)).toList();

    final visibleEntries = _activeCategory == 'All'
        ? BanquetAmenitiesSelector.categorizedAmenities.entries
        : BanquetAmenitiesSelector.categorizedAmenities.entries
            .where((e) => e.key == _activeCategory);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Amenities & Facilities',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
              const SizedBox(width: 6),
              const Tooltip(
                message: 'Select from 40 standard banquet amenities or add your own custom items',
                child: Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF64748B)),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF4F46E5).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${widget.selectedAmenities.length} selected',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4F46E5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((cat) {
                final active = _activeCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(cat, style: const TextStyle(fontSize: 11.5)),
                    selected: active,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => setState(() => _activeCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          ...visibleEntries.map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: entry.value.map((item) {
                        final selected = widget.selectedAmenities.contains(item);
                        return FilterChip(
                          label: Text(item, style: const TextStyle(fontSize: 11.5)),
                          selected: selected,
                          visualDensity: VisualDensity.compact,
                          onSelected: (v) => _toggle(item, v),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              )),
          if (customSelected.isNotEmpty) ...[
            const Text(
              'Custom Amenities',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: customSelected
                  .map((item) => InputChip(
                        label: Text(item, style: const TextStyle(fontSize: 11.5)),
                        onDeleted: () => _toggle(item, false),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customCtrl,
                  onSubmitted: (_) => _addCustom(),
                  decoration: const InputDecoration(
                    labelText: 'Add Custom Amenity',
                    hintText: 'e.g. Helipad Access, Live Counter, Mandap Setup',
                    isDense: true,
                    border: OutlineInputBorder(),
                    suffixIcon: Tooltip(
                      message: 'Type any extra facility not listed above and click Add',
                      child: Icon(Icons.info_outline_rounded, size: 16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _addCustom,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
