import 'package:material_ui/material_ui.dart';
import '../models/banquet_models.dart';

/// Right-column sticky preview card showing selected hall details & live quotation summary.
class BanquetHallBookingPreviewCard extends StatelessWidget {
  final BanquetHall? hall;
  final String eventType;
  final String dateRangeText;
  final int daysCount;
  final double hallRent;
  final double catering;
  final double decor;
  final double addOns;
  final double discount;
  final double tax;
  final double totalQuotation;
  final double advancePaid;

  const BanquetHallBookingPreviewCard({
    super.key,
    required this.hall,
    required this.eventType,
    required this.dateRangeText,
    required this.daysCount,
    required this.hallRent,
    required this.catering,
    required this.decor,
    required this.addOns,
    required this.discount,
    required this.tax,
    required this.totalQuotation,
    required this.advancePaid,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final balanceDue = (totalQuotation - advancePaid).clamp(0.0, double.infinity);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
          child: hall == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Selected Hall Details', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: textPrimary)),
                    const SizedBox(height: 8),
                    Text('Select an available hall to view its photos, dimensions, seating capacities, amenities, and event pricing.', style: TextStyle(fontSize: 12.5, color: textSecondary)),
                  ],
                )
              : _buildHallInfo(hall!, border, textPrimary, textSecondary),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Live Quotation Summary', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: textPrimary)),
              const SizedBox(height: 4),
              Text('$eventType • $dateRangeText ($daysCount ${daysCount == 1 ? 'day' : 'days'})', style: TextStyle(fontSize: 12, color: textSecondary)),
              const Divider(height: 20),
              _sumRow('Hall Rent ($daysCount d)', '₹${hallRent.toStringAsFixed(0)}', textSecondary, textPrimary),
              _sumRow('Catering', '₹${catering.toStringAsFixed(0)}', textSecondary, textPrimary),
              _sumRow('Decoration', '₹${decor.toStringAsFixed(0)}', textSecondary, textPrimary),
              _sumRow('Packages / Add-ons', '₹${addOns.toStringAsFixed(0)}', textSecondary, textPrimary),
              if (discount > 0) _sumRow('Discount', '-₹${discount.toStringAsFixed(0)}', const Color(0xFF16A34A), const Color(0xFF16A34A)),
              if (tax > 0) _sumRow('Tax', '₹${tax.toStringAsFixed(0)}', textSecondary, textPrimary),
              const Divider(height: 18),
              _sumRow('Total Quotation', '₹${totalQuotation.toStringAsFixed(0)}', textPrimary, textPrimary, bold: true),
              _sumRow('Advance Paid', '₹${advancePaid.toStringAsFixed(0)}', const Color(0xFF16A34A), const Color(0xFF16A34A)),
              _sumRow(
                'Balance Due',
                '₹${balanceDue.toStringAsFixed(0)}',
                balanceDue > 0 ? const Color(0xFFD97706) : const Color(0xFF16A34A),
                balanceDue > 0 ? const Color(0xFFD97706) : const Color(0xFF16A34A),
                bold: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHallInfo(BanquetHall h, Color border, Color textPrimary, Color textSecondary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.villa_rounded, size: 18, color: Color(0xFF7C3AED)),
            const SizedBox(width: 8),
            Expanded(child: Text(h.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textPrimary))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFF16A34A).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
              child: Text(h.hallType, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF16A34A))),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (h.photos.isNotEmpty) ...[
          Text('Photos (${h.photos.length})', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: textSecondary)),
          const SizedBox(height: 6),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: h.photos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  BanquetHall.fullPhotoUrl(h.photos[i]),
                  width: 175,
                  height: 120,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(width: 175, height: 120, color: border, child: Icon(Icons.broken_image_outlined, color: textSecondary)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        _specRow('Status', h.status, textSecondary, textPrimary),
        if (h.nextBookingDate != null && h.nextBookingDate!.isNotEmpty)
          _specRow('Next Event', h.nextBookingDate!, textSecondary, textPrimary),
        _specRow('Location', '${h.buildingName.isNotEmpty ? h.buildingName : 'Property-Wide'}${h.floorNumber != null ? ' • Floor ${h.floorNumber}' : ''}', textSecondary, textPrimary),
        _specRow('Capacity', '${h.capacity} Guests${h.theaterCapacity != null ? ' • Theater: ${h.theaterCapacity}' : ''}${h.banquetCapacity != null ? ' • Banquet: ${h.banquetCapacity}' : ''}', textSecondary, textPrimary),
        if (h.areaSqft != null || h.dimensions.isNotEmpty)
          _specRow('Dimensions', '${h.areaSqft != null ? '${h.areaSqft!.toStringAsFixed(0)} sq.ft' : ''}${h.dimensions.isNotEmpty ? ' (${h.dimensions})' : ''}', textSecondary, textPrimary),
        if (h.parkingSlots != null) _specRow('Parking', '${h.parkingSlots} slots', textSecondary, textPrimary),
        _specRow('Catering Incl.', h.cateringIncluded ? 'Yes' : 'No', textSecondary, textPrimary),
        _specRow('Outdoor / Lawn', h.isOutdoor ? 'Yes' : 'No', textSecondary, textPrimary),
        _specRow('Base Rent', '₹${h.baseRent.toStringAsFixed(0)} / day', textSecondary, textPrimary),
        if (h.description.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(h.description, style: TextStyle(fontSize: 11.5, color: textSecondary)),
        ],
        if (h.pricingByEventType.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text('Event Pricing', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: textSecondary)),
          const SizedBox(height: 4),
          ...h.pricingByEventType.entries.map((e) {
            final rent = (e.value['hall_rent'] ?? h.baseRent).toStringAsFixed(0);
            final plate = e.value['per_plate'] != null ? ' • ₹${e.value['per_plate']!.toStringAsFixed(0)}/plate' : '';
            final decor = e.value['decoration_base'] != null ? ' • Decor ₹${e.value['decoration_base']!.toStringAsFixed(0)}' : '';
            return Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text('${e.key}: ₹$rent$plate$decor', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textPrimary)),
            );
          }),
        ],
        if (h.amenities.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text('Amenities (${h.amenities.length})', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: textSecondary)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: h.amenities.map((a) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
              child: Text(a, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
            )).toList(),
          ),
        ],
      ],
    );
  }

  Widget _specRow(String k, String v, Color textSecondary, Color textPrimary) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 82, child: Text(k, style: TextStyle(fontSize: 11.5, color: textSecondary, fontWeight: FontWeight.w600))),
            Expanded(child: Text(v, style: TextStyle(fontSize: 11.5, color: textPrimary, fontWeight: FontWeight.w700))),
          ],
        ),
      );

  Widget _sumRow(String k, String v, Color kColor, Color vColor, {bool bold = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: TextStyle(fontSize: bold ? 13 : 12, fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: kColor)),
            Text(v, style: TextStyle(fontSize: bold ? 14 : 12.5, fontWeight: bold ? FontWeight.w800 : FontWeight.w700, color: vColor)),
          ],
        ),
      );
}
