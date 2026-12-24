import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/banquet_provider.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../models/banquet_models.dart';
import '../services/banquet_service.dart';
import 'banquet_hall_dialog.dart';

Future<void> showBanquetHallDetailPanel({
  required BuildContext context,
  required BanquetHall hall,
  required String propertyId,
  required List<Map<String, dynamic>> buildings,
  required bool canEdit,
  bool allowStatusOverride = false,
  required VoidCallback onMutated,
}) {
  return showResponsiveDetailPanel<void>(
    context: context,
    barrierLabel: 'Banquet Hall Details',
    desktopWidth: 460,
    dialogMaxWidth: 560,
    child: BanquetHallDetailPanel(
      hall: hall,
      propertyId: propertyId,
      buildings: buildings,
      canEdit: canEdit,
      allowStatusOverride: allowStatusOverride,
      onMutated: onMutated,
    ),
  );
}

class BanquetHallDetailPanel extends ConsumerStatefulWidget {
  final BanquetHall hall;
  final String propertyId;
  final List<Map<String, dynamic>> buildings;
  final bool canEdit;
  final bool allowStatusOverride;
  final VoidCallback onMutated;

  const BanquetHallDetailPanel({
    super.key,
    required this.hall,
    required this.propertyId,
    required this.buildings,
    required this.canEdit,
    this.allowStatusOverride = false,
    required this.onMutated,
  });

  @override
  ConsumerState<BanquetHallDetailPanel> createState() => _BanquetHallDetailPanelState();
}

class _BanquetHallDetailPanelState extends ConsumerState<BanquetHallDetailPanel> {
  late BanquetHall _hall;
  bool _deleting = false;
  bool _updatingStatus = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _hall = widget.hall;
  }

  Future<void> _setStatus(String status) async {
    setState(() { _updatingStatus = true; _error = null; });
    try {
      final updated = await BanquetService.updateHallStatus(_hall.id, status);
      if (!mounted) return;
      setState(() { _hall = updated; _updatingStatus = false; });
      widget.onMutated();
    } catch (e) {
      if (!mounted) return;
      setState(() { _updatingStatus = false; _error = BanquetService.extractErrorMessage(e); });
    }
  }

  Future<void> _deleteHall() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${widget.hall.name}?'),
        content: const Text('Halls with active/upcoming Confirmed, Quoted, or Enquiry bookings cannot be deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() { _deleting = true; _error = null; });
    try {
      await BanquetService.deleteHall(widget.hall.id);
      if (!mounted) return;
      Navigator.pop(context);
      widget.onMutated();
    } catch (e) {
      if (!mounted) return;
      setState(() { _deleting = false; _error = BanquetService.extractErrorMessage(e); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = _hall;
    final hallBookings = ref
        .watch(banquetProvider)
        .bookings
        .where((b) => b.hallId == h.id && b.status.toLowerCase() != 'cancelled')
        .toList()
      ..sort((a, b) => a.eventDate.compareTo(b.eventDate));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const accent = Color(0xFF7C3AED);

    return Material(
      color: bg,
      elevation: 16,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 10, 16),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: isDark ? 0.2 : 0.09),
                border: Border(bottom: BorderSide(color: border)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.villa_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(h.name, style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800, color: textPrimary)),
                        Text('${h.hallType} • ${h.status}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: accent)),
                      ],
                    ),
                  ),
                  if (widget.canEdit)
                    IconButton(
                      tooltip: 'Edit Hall',
                      onPressed: () async {
                        await showDialog<void>(
                          context: context,
                          builder: (_) => BanquetHallDialog(
                            propertyId: widget.propertyId,
                            buildings: widget.buildings,
                            existing: h,
                            onSaved: () {
                              Navigator.pop(context);
                              widget.onMutated();
                            },
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_outlined, color: Color(0xFF1D4ED8)),
                    ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: textSecondary)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_error != null) ...[
                      Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
                      const SizedBox(height: 10),
                    ],
                    if (h.photos.isNotEmpty) ...[
                      Text('Photos (${h.photos.length})', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textSecondary)),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 135,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: h.photos.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, i) => ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              BanquetHall.fullPhotoUrl(h.photos[i]),
                              width: 195,
                              height: 135,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(width: 195, height: 135, color: border, child: Icon(Icons.broken_image_outlined, color: textSecondary)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    _row('Status', h.status, textPrimary, textSecondary),
                    if (h.nextBookingDate != null && h.nextBookingDate!.isNotEmpty)
                      _row('Next Booking', h.nextBookingDate!, textPrimary, textSecondary),
                    _row('Building', h.buildingName.isNotEmpty ? h.buildingName : 'Property-Wide', textPrimary, textSecondary),
                    if (h.floorNumber != null) _row('Floor', 'Floor ${h.floorNumber}', textPrimary, textSecondary),
                    _row('Base Rent', '₹${h.baseRent.toStringAsFixed(0)} / day', textPrimary, textSecondary),
                    _row('Max Capacity', '${h.capacity} Guests', textPrimary, textSecondary),
                    if (h.areaSqft != null) _row('Area', '${h.areaSqft!.toStringAsFixed(0)} sq.ft', textPrimary, textSecondary),
                    if (h.dimensions.isNotEmpty) _row('Dimensions', h.dimensions, textPrimary, textSecondary),
                    if (h.theaterCapacity != null) _row('Theater Cap.', '${h.theaterCapacity} Guests', textPrimary, textSecondary),
                    if (h.banquetCapacity != null) _row('Banquet Cap.', '${h.banquetCapacity} Guests', textPrimary, textSecondary),
                    if (h.parkingSlots != null) _row('Parking Slots', '${h.parkingSlots}', textPrimary, textSecondary),
                    _row('Catering Incl.', h.cateringIncluded ? 'Yes' : 'No', textPrimary, textSecondary),
                    _row('Outdoor / Lawn', h.isOutdoor ? 'Yes' : 'No', textPrimary, textSecondary),
                    if (h.description.isNotEmpty) _row('Description', h.description, textPrimary, textSecondary),
                    if (h.pricingByEventType.isNotEmpty) ...[
                      const Divider(height: 22),
                      Text('Pricing by Event Type', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                      const SizedBox(height: 8),
                      ...h.pricingByEventType.entries.map((e) {
                        final rent = (e.value['hall_rent'] ?? h.baseRent).toStringAsFixed(0);
                        final plate = e.value['per_plate'] != null ? ' • ₹${e.value['per_plate']!.toStringAsFixed(0)}/plate' : '';
                        final decor = e.value['decoration_base'] != null ? ' • Decor ₹${e.value['decoration_base']!.toStringAsFixed(0)}' : '';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text('${e.key}: Rent ₹$rent$plate$decor', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textPrimary)),
                        );
                      }),
                    ],
                    if (h.amenities.isNotEmpty) ...[
                      const Divider(height: 22),
                      Text('Amenities (${h.amenities.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                      const SizedBox(height: 6),
                      Wrap(spacing: 6, runSpacing: 6, children: h.amenities.map((a) => Chip(label: Text(a, style: const TextStyle(fontSize: 11.5)))).toList()),
                    ],
                    const Divider(height: 22),
                    Text('Booking Details (${hallBookings.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                    const SizedBox(height: 8),
                    if (hallBookings.isEmpty)
                      Text('No active or upcoming bookings for this hall.', style: TextStyle(fontSize: 12, color: textSecondary))
                    else
                      ...hallBookings.map((b) => Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        b.eventTitle.isNotEmpty ? b.eventTitle : '${b.clientName} • ${b.eventType}',
                                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textPrimary),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
                                      child: Text(b.status, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: accent)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${b.eventEndDate.isNotEmpty && b.eventEndDate != b.eventDate ? '${b.eventDate} → ${b.eventEndDate} (${b.daysCount}d)' : b.eventDate}${b.startTime.isNotEmpty ? ' • ${b.startTime}-${b.endTime}' : ''}',
                                  style: TextStyle(fontSize: 11.5, color: textSecondary, fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  'Client: ${b.clientName} (${b.clientPhone}) • ${b.expectedGuests} Guests • Payment: ${b.paymentStatus}',
                                  style: TextStyle(fontSize: 11.5, color: textSecondary),
                                ),
                              ],
                            ),
                          )),
                    if (widget.canEdit || widget.allowStatusOverride) ...[
                      const Divider(height: 22),
                      Text('Manual Status Override', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: ['Available', 'Maintenance', 'Inactive'].map((s) {
                          final sel = h.manualStatus.toLowerCase() == s.toLowerCase();
                          return ChoiceChip(
                            label: Text(s, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: sel ? Colors.white : textPrimary)),
                            selected: sel,
                            selectedColor: const Color(0xFF1E3A8A),
                            onSelected: _updatingStatus ? null : (_) => _setStatus(s),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (widget.canEdit)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: border))),
                child: Row(
                  children: [
                    TextButton.icon(
                      onPressed: _deleting ? null : _deleteHall,
                      style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                      icon: const Icon(Icons.delete_outline_rounded, size: 17),
                      label: Text(_deleting ? 'Deleting...' : 'Delete Hall'),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: () async {
                        await showDialog<void>(
                          context: context,
                          builder: (_) => BanquetHallDialog(
                            propertyId: widget.propertyId,
                            buildings: widget.buildings,
                            existing: h,
                            onSaved: () {
                              Navigator.pop(context);
                              widget.onMutated();
                            },
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit Details'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(String k, String v, Color textPrimary, Color textSecondary) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 115, child: Text(k, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary))),
            Expanded(child: Text(v, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textPrimary))),
          ],
        ),
      );
}
