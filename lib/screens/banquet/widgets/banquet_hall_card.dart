import 'package:material_ui/material_ui.dart';
import '../models/banquet_models.dart';

class BanquetHallCard extends StatelessWidget {
  final BanquetHall hall;
  final String? statusLabel;
  final Color? statusColor;
  final Color cardBg;
  final Color borderColor;
  final Color subBg;
  final VoidCallback onTap;

  const BanquetHallCard({
    super.key,
    required this.hall,
    this.statusLabel,
    this.statusColor,
    required this.cardBg,
    required this.borderColor,
    required this.subBg,
    required this.onTap,
  });

  Color _hallStatusColor(String st) => switch (st.toLowerCase()) {
        'available' || 'clean' => const Color(0xFF16A34A),
        'booked' => const Color(0xFFDC2626),
        'dirty' => const Color(0xFFEF4444),
        'assigned' || 'cleaning' => const Color(0xFFD97706),
        'inspection' => const Color(0xFF6366F1),
        'reserved' => const Color(0xFF2563EB),
        'quoted' => const Color(0xFF7C3AED),
        'maintenance' => const Color(0xFFD97706),
        'inactive' => const Color(0xFF64748B),
        _ => const Color(0xFF16A34A),
      };

  @override
  Widget build(BuildContext context) {
    final thumb = hall.photos.isNotEmpty ? BanquetHall.fullPhotoUrl(hall.photos.first) : '';
    final defaultStatus = ((hall.status.toLowerCase() == 'available' || hall.status.toLowerCase() == 'clean') &&
            hall.nextBookingDate != null &&
            hall.nextBookingDate!.isNotEmpty)
        ? 'Reserved'
        : hall.status;
    final effectiveStatus = statusLabel ?? defaultStatus;
    final effectiveColor = statusColor ?? _hallStatusColor(effectiveStatus);
    final specs = [
      '${hall.capacity} Guests',
      if (hall.areaSqft != null) '${hall.areaSqft!.toStringAsFixed(0)} sq.ft',
      if (hall.dimensions.isNotEmpty) hall.dimensions,
      if (hall.parkingSlots != null) '${hall.parkingSlots} Parking',
    ].join(' • ');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 320,
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 145,
                    width: double.infinity,
                    child: thumb.isNotEmpty
                        ? Image.network(thumb, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholder())
                        : _placeholder(),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.65), borderRadius: BorderRadius.circular(8)),
                      child: Text(hall.hallType, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: effectiveColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        effectiveStatus,
                        style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  if (hall.photos.length > 1)
                    Positioned(
                      bottom: 8,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.65), borderRadius: BorderRadius.circular(8)),
                        child: Text('${hall.photos.length} photos', style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600)),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(hall.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 3),
                      Text(
                        '${hall.buildingName.isNotEmpty ? hall.buildingName : 'Property-Wide'}${hall.floorNumber != null ? ' • Floor ${hall.floorNumber}' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 6),
                      Text(specs, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text('Base Rent: ₹${hall.baseRent.toStringAsFixed(0)} / day', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Color(0xFF1D4ED8))),
                      if (hall.nextBookingDate != null && hall.nextBookingDate!.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text('Next booking: ${hall.nextBookingDate}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF7C3AED))),
                      ],
                      const Spacer(),
                      if (hall.pricingByEventType.isNotEmpty)
                        SizedBox(
                          height: 28,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: hall.pricingByEventType.length.clamp(0, 3),
                            separatorBuilder: (_, __) => const SizedBox(width: 6),
                            itemBuilder: (_, idx) {
                              final e = hall.pricingByEventType.entries.elementAt(idx);
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: borderColor),
                                ),
                                child: Text('${e.key}: ₹${(e.value['hall_rent'] ?? hall.baseRent).toStringAsFixed(0)}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600)),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
        color: subBg,
        child: const Center(child: Icon(Icons.villa_outlined, size: 42, color: Color(0xFF7C3AED))),
      );
}
