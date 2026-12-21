import 'package:material_ui/material_ui.dart';

class HotelRoomConfigScreen extends StatefulWidget {
  const HotelRoomConfigScreen({super.key});

  @override
  State<HotelRoomConfigScreen> createState() => _HotelRoomConfigScreenState();
}

class _HotelRoomConfigScreenState extends State<HotelRoomConfigScreen> {
  final _roomNoCtrl = TextEditingController(text: '101');
  final _sizeCtrl = TextEditingController(text: '320');
  final _maxGuestsCtrl = TextEditingController(text: '2');
  final _descCtrl = TextEditingController(
    text: 'Spacious and comfortable room with modern amenities.',
  );
  final _notesCtrl = TextEditingController();

  String _selectedCategory = 'Standard';
  String _floor = 'Ground Floor';
  String _bedType = 'King Size Bed';
  bool _status = true;
  bool _allowOnline = true;
  bool _roomLock = true;

  static const _categories = [
    (name: 'Standard', count: 45),
    (name: 'Deluxe', count: 40),
    (name: 'Suite', count: 15),
    (name: 'Premium', count: 10),
  ];

  final Map<String, bool> _features = {
    'Wi-Fi': true,
    'AC': true,
    'TV': true,
    'Room Service': true,
    'Hot Water': true,
    'Tea & Coffee Maker': true,
    'Hair Dryer': true,
    'In-Room Safe': true,
  };

  @override
  void dispose() {
    _roomNoCtrl.dispose();
    _sizeCtrl.dispose();
    _maxGuestsCtrl.dispose();
    _descCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final isWide = MediaQuery.of(context).size.width >= 950;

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
                    child: const Icon(Icons.tune_rounded, size: 22, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Room Configuration', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('Manage room categories, types and details', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.upload_file_outlined, size: 17),
                    label: const Text('Import', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => setState(() {
                      _roomNoCtrl.clear();
                      _notesCtrl.clear();
                    }),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Room', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 240, child: _buildCategoriesPanel(cardBg, borderColor, isDark)),
                const SizedBox(width: 16),
                Expanded(child: _buildDetailsPanel(cardBg, borderColor, isDark)),
              ],
            )
          else ...[
            _buildCategoriesPanel(cardBg, borderColor, isDark),
            const SizedBox(height: 16),
            _buildDetailsPanel(cardBg, borderColor, isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoriesPanel(Color cardBg, Color borderColor, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Room Categories', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D4ED8).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_categories.length} Types',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF1D4ED8)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ..._categories.map((c) {
            final sel = _selectedCategory == c.name;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => setState(() => _selectedCategory = c.name),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: sel
                        ? const Color(0xFF1D4ED8).withValues(alpha: 0.08)
                        : (isDark ? Colors.white.withValues(alpha: 0.02) : const Color(0xFFF8FAFC)),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: sel ? const Color(0xFF1D4ED8) : borderColor,
                      width: sel ? 1.4 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: sel ? const Color(0xFF1D4ED8) : const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.hotel_rounded,
                          size: 19,
                          color: sel ? Colors.white : const Color(0xFF1D4ED8),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                                color: sel ? const Color(0xFF1D4ED8) : null,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text('${c.count} Rooms', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: sel ? const Color(0xFF1D4ED8) : const Color(0xFF94A3B8),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDetailsPanel(Color cardBg, Color borderColor, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.bed_outlined, size: 17, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 10),
                  const Text('Room Details', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D4ED8).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _selectedCategory,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF1D4ED8)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 200,
                height: 176,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF1D4ED8).withValues(alpha: 0.13),
                      const Color(0xFF3B82F6).withValues(alpha: 0.04),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: const Color(0xFF1D4ED8).withValues(alpha: 0.16)),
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
                      bottom: 10,
                      left: 24,
                      right: 24,
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          backgroundColor: cardBg,
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.camera_alt_outlined, size: 14),
                        label: const Text('Change Photo', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _input(_roomNoCtrl, 'Room Number *')),
                        const SizedBox(width: 10),
                        Expanded(child: _input(_sizeCtrl, 'Room Size (sq.ft)')),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _dropdown('Room Type *', _selectedCategory, const ['Standard', 'Deluxe', 'Suite', 'Premium'], (v) => setState(() => _selectedCategory = v))),
                        const SizedBox(width: 10),
                        Expanded(child: _dropdown('Bed Type', _bedType, const ['King Size Bed', 'Queen Size Bed', 'Twin Beds'], (v) => setState(() => _bedType = v))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _dropdown('Floor *', _floor, const ['Ground Floor', '1st Floor', '2nd Floor', '3rd Floor', '4th Floor'], (v) => setState(() => _floor = v))),
                        const SizedBox(width: 10),
                        Expanded(child: _input(_maxGuestsCtrl, 'Max Guests *')),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _input(_descCtrl, 'Room Description', maxLines: 2),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Room Features', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _features.keys.map((k) {
              final sel = _features[k] ?? false;
              return FilterChip(
                label: Text(k, style: const TextStyle(fontSize: 12)),
                selected: sel,
                selectedColor: const Color(0xFF1D4ED8).withValues(alpha: 0.14),
                checkmarkColor: const Color(0xFF1D4ED8),
                onSelected: (v) => setState(() => _features[k] = v),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const Text('Room Status & Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.03) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    children: [
                      _switchRow('Status', _status, (v) => setState(() => _status = v)),
                      Divider(height: 1, color: borderColor),
                      _switchRow('Allow Online Booking', _allowOnline, (v) => setState(() => _allowOnline = v)),
                      Divider(height: 1, color: borderColor),
                      _switchRow('Room Lock', _roomLock, (v) => setState(() => _roomLock = v)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(child: _input(_notesCtrl, 'Notes (Optional)', maxLines: 4)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                onPressed: () => setState(() => _roomNoCtrl.text = '101'),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Reset Changes', style: TextStyle(fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved Room ${_roomNoCtrl.text} ($_selectedCategory)'))),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.save_outlined, size: 16),
                label: const Text('Save Configuration'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _switchRow(String label, bool val, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12.5)),
        Switch(value: val, activeThumbColor: const Color(0xFF16A34A), onChanged: onChanged),
      ],
    );
  }

  InputDecoration _fieldDecoration(String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    return InputDecoration(
      labelText: label,
      isDense: true,
      filled: true,
      fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF1D4ED8), width: 1.4),
      ),
    );
  }

  Widget _input(TextEditingController ctrl, String label, {int maxLines = 1}) {
    return TextField(controller: ctrl, maxLines: maxLines, style: const TextStyle(fontSize: 13), decoration: _fieldDecoration(label));
  }

  Widget _dropdown(String label, String val, List<String> items, ValueChanged<String> onChanged) {
    return DropdownButtonFormField<String>(
      initialValue: val,
      decoration: _fieldDecoration(label),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13)))).toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}
