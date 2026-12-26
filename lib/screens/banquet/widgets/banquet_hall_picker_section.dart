import 'package:material_ui/material_ui.dart';
import '../../../widgets/app_skeletons.dart';
import '../models/banquet_models.dart';

/// Horizontal hall & banquet selector showing ALL halls with live availability/status badges (matching Room Booking UX).
class BanquetHallPickerSection extends StatefulWidget {
  final List<BanquetHall> allHalls;
  final Set<String> availableHallIds;
  final Map<String, BanquetHall> availableById;
  final BanquetHall? selectedHall;
  final String eventType;
  final bool isTodayBooking;
  final bool loading;
  final ValueChanged<BanquetHall> onSelectHall;

  const BanquetHallPickerSection({
    super.key,
    required this.allHalls,
    required this.availableHallIds,
    required this.availableById,
    required this.selectedHall,
    required this.eventType,
    this.isTodayBooking = true,
    required this.loading,
    required this.onSelectHall,
  });

  @override
  State<BanquetHallPickerSection> createState() => _BanquetHallPickerSectionState();
}

class _BanquetHallPickerSectionState extends State<BanquetHallPickerSection> {
  String _filter = 'All';
  static const _filters = ['All', 'Available', 'Banquet Hall', 'Conference Room', 'Lawn & Hall', 'Boardroom'];

  static const _hkBlockedStatuses = {'dirty', 'assigned', 'cleaning', 'inspection'};

  String _statusFor(BanquetHall h) {
    final st = h.status.toLowerCase();
    if (st == 'maintenance' || st == 'inactive') return h.status;
    if (widget.isTodayBooking && _hkBlockedStatuses.contains(st)) return h.status;
    if (widget.availableHallIds.contains(h.id)) return 'Available';
    return st == 'quoted' ? 'Quoted' : 'Booked';
  }

  Color _statusColor(String status) => switch (status.toLowerCase()) {
        'available' || 'clean' => const Color(0xFF16A34A),
        'booked' => const Color(0xFFDC2626),
        'dirty' => const Color(0xFFEF4444),
        'assigned' || 'cleaning' => const Color(0xFFD97706),
        'inspection' => const Color(0xFF6366F1),
        'reserved' => const Color(0xFF2563EB),
        'quoted' => const Color(0xFF7C3AED),
        'maintenance' => const Color(0xFFD97706),
        _ => const Color(0xFF64748B),
      };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final border = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final filtered = widget.allHalls.where((h) {
      if (_filter == 'All') return true;
      if (_filter == 'Available') return _statusFor(h) == 'Available';
      return h.hallType.toLowerCase() == _filter.toLowerCase();
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.villa_outlined, size: 17, color: Color(0xFF4F46E5)),
            const SizedBox(width: 6),
            Text('Select Hall / Banquet (${widget.allHalls.length})', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: textPrimary)),
            const Spacer(),
            if (widget.selectedHall != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF4F46E5).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
                child: Text('Selected: ${widget.selectedHall!.name}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF4F46E5))),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _filters.map((f) {
            final sel = _filter == f;
            return ChoiceChip(
              label: Text(f, style: TextStyle(fontSize: 11.5, color: sel ? Colors.white : textSecondary)),
              selected: sel,
              selectedColor: const Color(0xFF1D4ED8),
              visualDensity: VisualDensity.compact,
              onSelected: (_) => setState(() => _filter = f),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        if (widget.loading)
          const AppHorizontalCardsSkeleton(height: 235, cardWidth: 245)
        else if (filtered.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: border)),
            child: Text('No halls or banquets match "$_filter".', style: TextStyle(fontSize: 12.5, color: textSecondary)),
          )
        else
          SizedBox(
            height: 235,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final h = widget.availableById[filtered[i].id] ?? filtered[i];
                final status = _statusFor(h);
                final stColor = _statusColor(status);
                final isAvailable = status == 'Available';
                final isSelected = widget.selectedHall?.id == h.id;
                final rate = (h.suggestedPricing?['hall_rent'] ?? h.pricingByEventType[widget.eventType]?['hall_rent'] ?? h.baseRent).toStringAsFixed(0);

                return InkWell(
                  onTap: () {
                    if (!isAvailable) {
                      final isHk = _hkBlockedStatuses.contains(status.toLowerCase());
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isHk
                                ? '${h.name} is currently $status. Housekeeping must mark it Clean/Available before booking for today.'
                                : '${h.name} is currently $status for the selected dates.',
                          ),
                        ),
                      );
                      return;
                    }
                    widget.onSelectHall(h);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 245,
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF4F46E5).withValues(alpha: 0.08) : cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF4F46E5) : border,
                        width: isSelected ? 1.8 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
                              child: h.photos.isNotEmpty
                                  ? Image.network(
                                      BanquetHall.fullPhotoUrl(h.photos.first),
                                      width: double.infinity,
                                      height: 82,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(height: 82, color: border, child: Center(child: Icon(Icons.villa_rounded, color: textSecondary))),
                                    )
                                  : Container(height: 82, color: border.withValues(alpha: 0.5), child: Center(child: Icon(Icons.villa_rounded, size: 28, color: textSecondary))),
                            ),
                            Positioned(
                              top: 6,
                              left: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(color: stColor, borderRadius: BorderRadius.circular(999)),
                                child: Text(status, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
                              ),
                            ),
                            if (isSelected)
                              const Positioned(
                                top: 6,
                                right: 6,
                                child: CircleAvatar(radius: 10, backgroundColor: Colors.white, child: Icon(Icons.check_circle_rounded, size: 18, color: Color(0xFF4F46E5))),
                              ),
                          ],
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(h.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: textPrimary)),
                                const SizedBox(height: 2),
                                Text(
                                  '${h.hallType} • ${h.buildingName.isNotEmpty ? h.buildingName : 'Property-Wide'}${h.floorNumber != null ? ' • Fl ${h.floorNumber}' : ''}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 11, color: textSecondary),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${h.capacity} Guests${h.areaSqft != null ? ' • ${h.areaSqft!.toStringAsFixed(0)} sq.ft' : ''}${h.dimensions.isNotEmpty ? ' • ${h.dimensions}' : ''}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textPrimary),
                                ),
                                if (h.nextBookingDate != null && h.nextBookingDate!.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    'Reserved: ${h.nextBookingDate}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: isAvailable ? const Color(0xFF2563EB) : stColor),
                                  ),
                                ],
                                const Spacer(),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('₹$rate / day', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF1D4ED8))),
                                    if (h.amenities.isNotEmpty)
                                      Text('${h.amenities.length} amenities', style: TextStyle(fontSize: 10.5, color: textSecondary, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
