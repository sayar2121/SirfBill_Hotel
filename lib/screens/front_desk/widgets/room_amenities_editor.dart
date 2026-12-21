import 'package:material_ui/material_ui.dart';

class RoomAmenitiesEditor extends StatefulWidget {
  final List<String> amenities;
  final bool busy;
  final Color textPrimary;
  final Color textSecondary;
  final ValueChanged<List<String>> onChanged;

  const RoomAmenitiesEditor({
    super.key,
    required this.amenities,
    required this.busy,
    required this.textPrimary,
    required this.textSecondary,
    required this.onChanged,
  });

  @override
  State<RoomAmenitiesEditor> createState() => _RoomAmenitiesEditorState();
}

class _RoomAmenitiesEditorState extends State<RoomAmenitiesEditor> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _addAmenity() {
    final val = _ctrl.text.trim();
    if (val.isEmpty) return;
    final exists = widget.amenities.any((a) => a.toLowerCase() == val.toLowerCase());
    _ctrl.clear();
    if (exists) return;
    widget.onChanged([...widget.amenities, val]);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Amenities (${widget.amenities.length})', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: widget.textSecondary)),
        const SizedBox(height: 6),
        if (widget.amenities.isEmpty)
          Text('No amenities listed yet.', style: TextStyle(fontSize: 12, color: widget.textSecondary))
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List.generate(widget.amenities.length, (i) {
              return InputChip(
                label: Text(widget.amenities[i], style: const TextStyle(fontSize: 11.5)),
                onDeleted: widget.busy
                    ? null
                    : () {
                        final next = [...widget.amenities]..removeAt(i);
                        widget.onChanged(next);
                      },
              );
            }),
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                enabled: !widget.busy,
                style: TextStyle(fontSize: 12.5, color: widget.textPrimary),
                onSubmitted: (_) => _addAmenity(),
                decoration: InputDecoration(
                  hintText: 'Add amenity (e.g. Balcony, Coffee Maker)',
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: widget.busy ? null : _addAmenity,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A8A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('Add', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ],
    );
  }
}
