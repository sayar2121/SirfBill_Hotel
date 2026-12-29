import 'package:material_ui/material_ui.dart';
import '../../../widgets/app_skeletons.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../models/hotel_room_model.dart';
import '../models/pms_reservation_models.dart';
import '../services/front_desk_booking_service.dart';
import '../services/hotel_rooms_service.dart';
import '../services/pms_reservation_service.dart';
import 'add_folio_charge_dialog.dart';
import 'booking_receipt_modal.dart';
import 'reservation_checkout_dialog.dart';
import 'reservation_edit_dialog.dart';
import 'reservation_housekeeping_section.dart';
import 'reservation_lifecycle_dialogs.dart';

Future<void> showReservationDetailPanel({
  required BuildContext context,
  required String reservationId,
  required VoidCallback onMutated,
}) {
  return showResponsiveDetailPanel<void>(
    context: context,
    barrierLabel: 'Reservation Details',
    desktopWidth: 480,
    child: ReservationDetailPanel(
      reservationId: reservationId,
      onMutated: onMutated,
    ),
  );
}

class ReservationDetailPanel extends StatefulWidget {
  final String reservationId;
  final VoidCallback onMutated;

  const ReservationDetailPanel({
    super.key,
    required this.reservationId,
    required this.onMutated,
  });

  @override
  State<ReservationDetailPanel> createState() => _ReservationDetailPanelState();
}

class _ReservationDetailPanelState extends State<ReservationDetailPanel> {
  bool _loading = true;
  String? _error;
  PmsReservationFullDetails? _details;
  List<HotelRoomItem> _workspaceRooms = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final details = await PmsReservationService.fetchDetails(widget.reservationId);
      List<HotelRoomItem> rooms = const [];
      try {
        final ws = await HotelRoomsService.loadWorkspace();
        rooms = ws.rooms;
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _details = details;
        _workspaceRooms = rooms;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = PmsReservationService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _openCheckIn(PmsReservationFullDetails d) async {
    final candidates = _workspaceRooms
        .where((r) => ['available', 'reserved', 'clean', 'inspected'].contains(r.status.toLowerCase()))
        .toList();
    final preRoomId = d.rooms.isNotEmpty ? d.rooms.first['room_id']?.toString() : d.summary.roomId;
    await showDialog<bool>(
      context: context,
      builder: (_) => ReservationCheckInDialog(
        reservationId: d.summary.id,
        candidateRooms: candidates,
        preselectedRoomId: preRoomId,
        isEarlyCheckIn: d.summary.checkInDate.compareTo(DateTime.now().toIso8601String().split('T').first) > 0,
        onSuccess: () {
          widget.onMutated();
          _load();
        },
      ),
    );
  }

  Future<void> _openTransfer(PmsReservationFullDetails d) async {
    final candidates = _workspaceRooms
        .where((r) => ['available', 'clean', 'inspected'].contains(r.status.toLowerCase()))
        .toList();
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No Available, Clean, or Inspected rooms available for transfer.')),
      );
      return;
    }
    final picked = await showDialog<HotelRoomItem>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Transfer Guest to Room'),
        children: candidates
            .map((r) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, r),
                  child: Text('Room ${r.roomNumber} — ${r.categoryName} (${r.status})'),
                ))
            .toList(),
      ),
    );
    if (picked == null || !mounted) return;
    try {
      await PmsReservationService.transferRoom(reservationId: d.summary.id, newRoomId: picked.id);
      if (!mounted) return;
      widget.onMutated();
      _load();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Transferred to Room ${picked.roomNumber}.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(PmsReservationService.extractErrorMessage(e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final d = _details;
    final status = d?.summary.status ?? '';
    final lowerStatus = status.toLowerCase();
    final canCheckIn = lowerStatus == 'confirmed' || lowerStatus == 'tentative';
    final canTransfer = lowerStatus == 'checkedin' || lowerStatus == 'checked_in';
    final canEdit = lowerStatus != 'checkedout' && lowerStatus != 'checked_out' && lowerStatus != 'cancelled';
    final canDelete = ['tentative', 'confirmed', 'cancelled'].contains(lowerStatus);
    final canCancel = lowerStatus != 'checkedin' &&
        lowerStatus != 'checked_in' &&
        lowerStatus != 'checkedout' &&
        lowerStatus != 'checked_out' &&
        lowerStatus != 'cancelled';

    return Material(
      color: bg,
      elevation: 16,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 10, 16),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: border))),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long_rounded, color: Color(0xFF1E3A8A)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      d != null ? d.summary.bookingCode : 'Reservation Details',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: textPrimary),
                    ),
                  ),
                  if (d != null && canEdit)
                    IconButton(
                      tooltip: 'Edit Reservation',
                      onPressed: () => showDialog<bool>(
                        context: context,
                        builder: (_) => ReservationEditDialog(
                          details: d,
                          workspaceRooms: _workspaceRooms,
                          onSuccess: () {
                            widget.onMutated();
                            _load();
                          },
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined, color: Color(0xFF1D4ED8)),
                    ),
                  IconButton(onPressed: _load, icon: Icon(Icons.refresh_rounded, color: textSecondary)),
                  IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: textSecondary)),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const AppDetailPanelSkeleton()
                  : _error != null
                      ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626)))))
                      : d == null
                          ? const Center(child: Text('Not found'))
                          : SingleChildScrollView(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _row('Status', d.summary.status, textPrimary, textSecondary),
                                  _row('Source', d.summary.source, textPrimary, textSecondary),
                                  _row('Guest', d.summary.guestName, textPrimary, textSecondary),
                                  if (d.guest?['phone'] != null) _row('Phone', d.guest!['phone'].toString(), textPrimary, textSecondary),
                                  _row('Check-In', d.summary.checkInDate, textPrimary, textSecondary),
                                  _row('Check-Out', d.summary.checkOutDate, textPrimary, textSecondary),
                                  _row('Nights', '${d.summary.nights}', textPrimary, textSecondary),
                                  _row('Occupancy', '${d.summary.adults} Adults, ${d.summary.children} Children', textPrimary, textSecondary),
                                  _row('Total Amount', '₹${d.summary.totalAmount.toStringAsFixed(2)}', textPrimary, textSecondary),
                                  _row('Advance Paid', '₹${d.summary.advanceAmount.toStringAsFixed(2)}', textPrimary, textSecondary),
                                  if ((d.summary.specialRequests ?? '').isNotEmpty)
                                    _row('Requests', d.summary.specialRequests!, textPrimary, textSecondary),
                                  if ((d.rawReservation['internal_notes']?.toString() ?? '').isNotEmpty)
                                    _row('Internal Notes', d.rawReservation['internal_notes'].toString(), textPrimary, textSecondary),
                                  if (d.partner != null) _row(d.partnerType ?? 'Partner', (d.partner!['name'] ?? d.partner!['group_name'] ?? '').toString(), textPrimary, textSecondary),
                                  if (d.folio != null) ...[
                                    const Divider(height: 22),
                                    Row(
                                      children: [
                                        Expanded(child: Text('Folio', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary))),
                                        if ((d.folio!['id'] ?? '').toString().isNotEmpty)
                                          TextButton.icon(
                                            onPressed: () async {
                                              final ok = await showAddFolioChargeDialog(
                                                context,
                                                folioId: d.folio!['id'].toString(),
                                                bookingCode: d.summary.bookingCode,
                                              );
                                              if (ok) {
                                                await _load();
                                                widget.onMutated();
                                              }
                                            },
                                            icon: const Icon(Icons.add_rounded, size: 15),
                                            label: const Text('Add Charge', style: TextStyle(fontSize: 12)),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    _row('Folio Number', (d.folio!['folio_number'] ?? '—').toString(), textPrimary, textSecondary),
                                    _row('Folio Status', (d.folio!['status'] ?? '—').toString(), textPrimary, textSecondary),
                                    _row('Balance', '₹${(d.folio!['balance'] ?? d.folio!['total_amount'] ?? '0').toString()}', textPrimary, textSecondary),
                                  ],
                                  ReservationHousekeepingSection(
                                    details: d,
                                    textPrimary: textPrimary,
                                    textSecondary: textSecondary,
                                  ),
                                  if (d.rooms.isNotEmpty) ...[
                                    const Divider(height: 22),
                                    Text('Assigned Rooms (${d.rooms.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                                    const SizedBox(height: 6),
                                    ...d.rooms.map((rm) => Padding(
                                          padding: const EdgeInsets.only(bottom: 6),
                                          child: Text(
                                            'Room ${rm['room_number'] ?? 'Unassigned'} • Rate ₹${rm['nightly_rate'] ?? '0'}',
                                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: textPrimary),
                                          ),
                                        )),
                                  ],
                                ],
                              ),
                            ),
            ),
            if (d != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: border))),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        try {
                          final receipt = await FrontDeskBookingService.fetchReceipt(d.summary.id);
                          if (!context.mounted) return;
                          await showDialog<void>(context: context, builder: (_) => BookingReceiptModal(initialResult: receipt));
                          widget.onMutated();
                          _load();
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(FrontDeskBookingService.extractErrorMessage(e))),
                          );
                        }
                      },
                      icon: const Icon(Icons.receipt_long_rounded, size: 16),
                      label: const Text('Receipt / Collect Due'),
                    ),
                    if (canCheckIn)
                      ElevatedButton.icon(
                        onPressed: () => _openCheckIn(d),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                        icon: const Icon(Icons.login_rounded, size: 16),
                        label: Text(
                          d.summary.checkInDate.compareTo(DateTime.now().toIso8601String().split('T').first) > 0
                              ? 'Early Check-In'
                              : 'Check-In',
                        ),
                      ),
                    if (canTransfer)
                      ElevatedButton.icon(
                        onPressed: () => showDialog<bool>(
                          context: context,
                          builder: (_) => ReservationCheckOutDialog(
                            reservationId: d.summary.id,
                            onSuccess: () {
                              widget.onMutated();
                              _load();
                            },
                          ),
                        ),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEA580C), foregroundColor: Colors.white),
                        icon: const Icon(Icons.logout_rounded, size: 16),
                        label: Text(
                          d.summary.checkOutDate.compareTo(DateTime.now().toIso8601String().split('T').first) > 0
                              ? 'Early Check-Out'
                              : 'Check-Out',
                        ),
                      ),
                    if (canTransfer)
                      OutlinedButton.icon(
                        onPressed: () => _openTransfer(d),
                        icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                        label: const Text('Transfer Room'),
                      ),
                    if (canCheckIn || canTransfer)
                      OutlinedButton.icon(
                        onPressed: () => showDialog<bool>(
                          context: context,
                          builder: (_) => ReservationExtendStayDialog(
                            reservationId: d.summary.id,
                            currentCheckOutDate: d.summary.checkOutDate,
                            onSuccess: () {
                              widget.onMutated();
                              _load();
                            },
                          ),
                        ),
                        icon: const Icon(Icons.date_range_rounded, size: 16),
                        label: const Text('Extend Stay'),
                      ),
                    if (canCancel)
                      TextButton.icon(
                        onPressed: () => showDialog<bool>(
                          context: context,
                          builder: (_) => ReservationCancelDialog(
                            reservationId: d.summary.id,
                            onSuccess: () {
                              widget.onMutated();
                              Navigator.pop(context);
                            },
                          ),
                        ),
                        style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                        icon: const Icon(Icons.cancel_outlined, size: 16),
                        label: const Text('Cancel'),
                      ),
                    if (canDelete)
                      TextButton.icon(
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete Reservation'),
                              content: Text('Permanently delete ${d.summary.bookingCode}? Associated folio/payments will be removed.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white),
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );
                          if (ok != true || !context.mounted) return;
                          try {
                            await PmsReservationService.deleteReservation(d.summary.id);
                            if (!context.mounted) return;
                            widget.onMutated();
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Deleted ${d.summary.bookingCode}.')),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(PmsReservationService.extractErrorMessage(e))),
                            );
                          }
                        },
                        style: TextButton.styleFrom(foregroundColor: const Color(0xFFB91C1C)),
                        icon: const Icon(Icons.delete_outline_rounded, size: 16),
                        label: const Text('Delete'),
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
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 115, child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary))),
          Expanded(child: SelectableText(value.isEmpty ? '—' : value, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textPrimary))),
        ],
      ),
    );
  }
}
