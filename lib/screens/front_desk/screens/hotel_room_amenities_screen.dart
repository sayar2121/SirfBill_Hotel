import 'package:material_ui/material_ui.dart';

class HotelRoomAmenitiesScreen extends StatefulWidget {
  const HotelRoomAmenitiesScreen({super.key});

  @override
  State<HotelRoomAmenitiesScreen> createState() =>
      _HotelRoomAmenitiesScreenState();
}

class _HotelRoomAmenitiesScreenState extends State<HotelRoomAmenitiesScreen> {
  String _category = 'All Amenities';
  String _search = '';
  String _selectedRoom = 'Room 101 • Standard Room';

  static const _roomOptions = [
    'Room 101 • Standard Room',
    'Room 102 • Standard Room',
    'Room 104 • Deluxe Room',
    'Room 201 • Suite',
    'Room 301 • Premium Room',
  ];

  final List<_AmenityItem> _amenities = [
    _AmenityItem('Free Wi-Fi', Icons.wifi_rounded, 'Essentials', true),
    _AmenityItem('Smart TV', Icons.tv_rounded, 'Entertainment', true),
    _AmenityItem('Air Conditioner', Icons.ac_unit_rounded, 'Comfort', true),
    _AmenityItem('King Size Bed', Icons.king_bed_rounded, 'Comfort', true),
    _AmenityItem('Hot Water Shower', Icons.shower_rounded, 'Essentials', true),
    _AmenityItem('Fresh Towels', Icons.dry_cleaning_rounded, 'Essentials', true),
    _AmenityItem('Toiletries', Icons.soap_rounded, 'Essentials', true),
    _AmenityItem('Room Service', Icons.room_service_rounded, 'Comfort', true),
    _AmenityItem('Minibar', Icons.kitchen_rounded, 'Entertainment', true),
    _AmenityItem('In-Room Safe', Icons.lock_outline_rounded, 'Essentials', true),
    _AmenityItem('Tea & Coffee Maker', Icons.coffee_rounded, 'Comfort', true),
    _AmenityItem('Hair Dryer', Icons.air_rounded, 'Essentials', true),
    _AmenityItem('Laundry Service', Icons.local_laundry_service_rounded, 'Comfort', true),
    _AmenityItem('Parking', Icons.local_parking_rounded, 'Essentials', true),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final isWide = MediaQuery.of(context).size.width >= 1050;

    final filtered = _amenities.where((a) {
      final matchesCat = _category == 'All Amenities' || a.category == _category;
      final matchesQ = _search.trim().isEmpty || a.name.toLowerCase().contains(_search.trim().toLowerCase());
      return matchesCat && matchesQ;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.room_preferences_rounded, size: 22, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Room Amenities', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('Manage amenities for all room types', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    ],
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF16A34A).withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(color: Color(0xFF16A34A), shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${_amenities.where((a) => a.enabled).length} / ${_amenities.length} Active',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF16A34A)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: _openAddAmenityDialog,
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text('Add Amenity', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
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
                    color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: ['All Amenities', 'Essentials', 'Comfort', 'Entertainment'].map((c) {
                      final sel = _category == c;
                      return GestureDetector(
                        onTap: () => setState(() => _category = c),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: sel ? const Color(0xFF0F172A) : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            c,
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
                SizedBox(
                  width: 240,
                  height: 38,
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: InputDecoration(
                      hintText: 'Search amenities...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 18),
                      filled: true,
                      fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: _buildAmenityGrid(filtered, cardBg, borderColor)),
                const SizedBox(width: 16),
                Expanded(flex: 3, child: _buildRoomPreview(cardBg, borderColor)),
              ],
            )
          else ...[
            _buildAmenityGrid(filtered, cardBg, borderColor),
            const SizedBox(height: 16),
            _buildRoomPreview(cardBg, borderColor),
          ],
        ],
      ),
    );
  }

  Widget _buildAmenityGrid(List<_AmenityItem> items, Color cardBg, Color borderColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: items.map((a) {
        final accent = a.enabled ? const Color(0xFF1D4ED8) : const Color(0xFF64748B);
        return Container(
          width: 190,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: a.enabled ? const Color(0xFF16A34A).withValues(alpha: 0.25) : borderColor,
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(a.icon, size: 20, color: accent),
                  ),
                  Switch(
                    value: a.enabled,
                    activeThumbColor: const Color(0xFF16A34A),
                    onChanged: (v) => setState(() => a.enabled = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                a.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (a.enabled ? const Color(0xFF16A34A) : const Color(0xFF64748B)).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  a.category,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: a.enabled ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRoomPreview(Color cardBg, Color borderColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabled = _amenities.where((a) => a.enabled).toList();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 126,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF1D4ED8).withValues(alpha: 0.14),
                  const Color(0xFF3B82F6).withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: const Color(0xFF1D4ED8).withValues(alpha: 0.14)),
            ),
            child: Stack(
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: isDark ? 0.1 : 0.85),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.hotel_rounded, size: 38, color: Color(0xFF1D4ED8)),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 12,
                  child: Text(
                    'Room Preview',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white70 : const Color(0xFF1E3A8A),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('Available', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _selectedRoom,
            isDense: true,
            decoration: InputDecoration(
              labelText: 'Select Room',
              prefixIcon: const Icon(Icons.meeting_room_outlined, size: 18, color: Color(0xFF64748B)),
              filled: true,
              fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
            ),
            items: _roomOptions
                .map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selectedRoom = v);
            },
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Included Amenities', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${enabled.length}',
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF16A34A)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: enabled.map((a) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF16A34A).withValues(alpha: 0.18)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF16A34A)),
                    const SizedBox(width: 6),
                    Text(a.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _openAddAmenityDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Amenity'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Amenity Name', isDense: true)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              setState(() => _amenities.add(_AmenityItem(ctrl.text.trim(), Icons.star_outline_rounded, 'Comfort', true)));
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _AmenityItem {
  final String name;
  final IconData icon;
  final String category;
  bool enabled;
  _AmenityItem(this.name, this.icon, this.category, this.enabled);
}
