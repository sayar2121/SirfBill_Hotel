import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/banquet_provider.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../../housekeeping/widgets/room_maintenance_info_section.dart';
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
  List<BanquetBooking>? _hallBookings;
  bool _loadingBookings = false;
  bool _deleting = false;
  bool _updatingStatus = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _hall = widget.hall;
    _loadHallBookings();
  }

  Future<void> _loadHallBookings() async {
    if (widget.propertyId.isEmpty) return;
    setState(() => _loadingBookings = true);
    try {
      final res = await BanquetService.fetchBookings(
        propertyId: widget.propertyId,
        hallId: _hall.id,
        limit: 50,
      );
      if (!mounted) return;
      setState(() {
        _hallBookings = res.bookings;
        _loadingBookings = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingBookings = false);
    }
  }

  Future<void> _setStatus(String status) async {
    setState(() { _updatingStatus = true; _error = null; });
    try {
      final updated = await BanquetService.updateHallStatus(_hall.id, status);
      if (!mounted) return;
      setState(() { _hall = updated; _updatingStatus = false; });
      ref.read(banquetProvider.notifier).loadAll();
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
    final bState = ref.watch(banquetProvider);
    final liveStatus = bState.effectiveHallStatus(h);
    final sourceBookings = _hallBookings ?? bState.bookings.where((b) => b.hallId == h.id).toList();
    final todayStr = DateTime.now().toIso8601String().split('T').first;
    final hallBookings = sourceBookings.where((b) {
      final st = b.status.toLowerCase();
      if (st == 'cancelled' || st == 'completed') return false;
      final end = b.eventEndDate.trim().isNotEmpty ? b.eventEndDate.trim() : b.eventDate.trim();
      if (end.isNotEmpty && end.compareTo(todayStr) < 0) return false;
      return true;
    }).toList()
      ..sort((a, b) => a.eventDate.compareTo(b.eventDate));
    final hkAssignedStaff = bState.hallAssignedStaff[h.id] ?? '';
    final hkCleaningType = bState.hallCleaningTypes[h.id] ?? '';
    final showHkAssignment = const {'dirty', 'assigned', 'cleaning', 'inspection'}.contains(liveStatus.toLowerCase()) || hkAssignedStaff.isNotEmpty;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final accent = hallStatusColor(liveStatus);

    return Material(
      color: bg,
      elevation: 16,
      child: SafeArea(
        child: Column(
          children: [
            DetailPanelHeader(
              title: h.name,
              subtitle: '${h.hallType} • $liveStatus',
              icon: Icons.villa_rounded,
              accent: accent,
              trailingActions: [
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
              ],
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
                    _row('Status', liveStatus, textPrimary, textSecondary),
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
                    if (showHkAssignment) ...[
                      Text('Current Assignment', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E3A8A).withValues(alpha: 0.25) : const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isDark ? const Color(0xFF3B82F6).withValues(alpha: 0.4) : const Color(0xFFBFDBFE)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.cleaning_services_rounded, size: 15, color: Color(0xFF1D4ED8)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    hkCleaningType.isNotEmpty ? hkCleaningType : 'Housekeeping & Setup',
                                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: textPrimary),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(color: accent.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999)),
                                  child: Text(liveStatus, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: accent)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Assigned Staff: ${hkAssignedStaff.isNotEmpty ? hkAssignedStaff : 'Unassigned'}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8)),
                            ),
                          ],
                        ),
                      ),
                    ],
                    RoomMaintenanceInfoSection(propertyId: widget.propertyId, hallName: h.name),
                    Text('Reservation Details (${hallBookings.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                    const SizedBox(height: 8),
                    if (_loadingBookings && hallBookings.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('Loading reservations...', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      )
                    else if (hallBookings.isEmpty)
                      Text('No active or upcoming reservations for this hall.', style: TextStyle(fontSize: 12, color: textSecondary))
                    else
                      ...hallBookings.map((b) {
                        final bColor = switch (b.status.toLowerCase()) {
                          'confirmed' => const Color(0xFF16A34A),
                          'quoted' => const Color(0xFF7C3AED),
                          'enquiry' => const Color(0xFF2563EB),
                          'completed' => const Color(0xFF475569),
                          _ => accent,
                        };
                        final payColor = b.paymentStatus.toLowerCase() == 'paid'
                            ? const Color(0xFF16A34A)
                            : (b.paymentStatus.toLowerCase() == 'partial' ? const Color(0xFFD97706) : const Color(0xFFDC2626));
                        return Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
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
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(color: bColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
                                    child: Text(b.status, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: bColor)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${b.bookingCode.isNotEmpty ? '${b.bookingCode} • ' : ''}${b.eventType} • ${b.eventEndDate.isNotEmpty && b.eventEndDate != b.eventDate ? '${b.eventDate} → ${b.eventEndDate} (${b.daysCount}d)' : b.eventDate}${b.startTime.isNotEmpty ? ' • ${b.startTime}-${b.endTime}' : ''}',
                                style: TextStyle(fontSize: 11.5, color: textSecondary, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Client: ${b.clientName}${b.clientPhone.isNotEmpty ? ' (${b.clientPhone})' : ''}${b.clientEmail.isNotEmpty ? ' • ${b.clientEmail}' : ''}',
                                style: TextStyle(fontSize: 11.5, color: textPrimary, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    '${b.expectedGuests} Guests • Total: ₹${b.totalQuotation.toStringAsFixed(0)} • Paid: ₹${b.advancePaid.toStringAsFixed(0)} • Bal: ₹${b.balanceDue.toStringAsFixed(0)}',
                                    style: TextStyle(fontSize: 11.5, color: textSecondary),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(color: payColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                                    child: Text('Payment: ${b.paymentStatus}', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: payColor)),
                                  ),
                                ],
                              ),
                              if (b.notes.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text('Notes: ${b.notes}', style: TextStyle(fontSize: 11, color: textSecondary, fontStyle: FontStyle.italic)),
                              ],
                            ],
                          ),
                        );
                      }),
                    if (widget.canEdit || widget.allowStatusOverride) ...[
                      const Divider(height: 22),
                      Text('Manual Status Override', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: ['Available', 'Reserved', 'Dirty', 'Assigned', 'Cleaning', 'Inspection', 'Clean', 'Maintenance', 'Inactive'].map((s) {
                          final sel = liveStatus.toLowerCase() == s.toLowerCase();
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
