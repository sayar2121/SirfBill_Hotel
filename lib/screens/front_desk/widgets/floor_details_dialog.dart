import 'package:flutter/material.dart';
import '../models/hotel_floor_model.dart';

class FloorDetailsDialog extends StatelessWidget {
  final HotelFloorItem floor;
  final String buildingLabel;
  final VoidCallback onAddRoom;
  final VoidCallback onEditFloor;
  final ValueChanged<FloorRoomSummary> onRoomTap;

  const FloorDetailsDialog({
    super.key,
    required this.floor,
    required this.buildingLabel,
    required this.onAddRoom,
    required this.onEditFloor,
    required this.onRoomTap,
  });

  String _formatDate(String? iso) {
    if (iso == null || iso.trim().isEmpty) return '—';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    final y = dt.year.toString();
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final displayName = floor.name.trim().isNotEmpty
        ? floor.name
        : (floor.floorNumber == 0 ? 'Ground Floor' : 'Floor ${floor.floorNumber}');

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: borderColor)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E3A8A).withValues(alpha: isDark ? 0.25 : 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'F${floor.floorNumber}',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E3A8A)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(displayName, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: textPrimary)),
                        Text('Building: $buildingLabel', style: TextStyle(fontSize: 12, color: textSecondary)),
                      ],
                    ),
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: textSecondary)),
                ],
              ),
            ),
            Divider(height: 1, color: borderColor),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _row('Floor Number', '${floor.floorNumber}', textPrimary, textSecondary),
                    _row('Status', floor.isActive ? 'Active' : 'Inactive', textPrimary, textSecondary),
                    _row('Description', floor.description.trim().isEmpty ? '—' : floor.description, textPrimary, textSecondary),
                    _row('Floor ID', floor.id, textPrimary, textSecondary),
                    _row('Created At', _formatDate(floor.createdAt), textPrimary, textSecondary),
                    _row('Updated At', _formatDate(floor.updatedAt), textPrimary, textSecondary),
                    const SizedBox(height: 14),
                    Text('Rooms (${floor.roomsCount})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                    const SizedBox(height: 8),
                    if (floor.rooms.isEmpty)
                      Text('No rooms added on this floor yet.', style: TextStyle(fontSize: 12.5, color: textSecondary))
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: floor.rooms.map((r) {
                          final lower = r.status.toLowerCase();
                          final color = switch (lower) {
                            'available' || 'clean' || 'inspected' => const Color(0xFF16A34A),
                            'occupied' => const Color(0xFF2563EB),
                            'dirty' => const Color(0xFFD97706),
                            _ => const Color(0xFFDC2626),
                          };
                          return InkWell(
                            onTap: () {
                              Navigator.pop(context);
                              onRoomTap(r);
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: color.withValues(alpha: 0.5)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                                  const SizedBox(width: 6),
                                  Text('${r.roomNumber} · ${r.status}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary)),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: borderColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      onEditFloor();
                    },
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: const Text('Edit Floor'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      onAddRoom();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F766E), foregroundColor: Colors.white),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Add Room'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, Color textPrimary, Color textSecondary) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 115, child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary))),
          Expanded(child: SelectableText(value, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: textPrimary))),
        ],
      ),
    );
  }
}
