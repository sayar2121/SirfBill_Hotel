import 'package:material_ui/material_ui.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../models/hotel_room_model.dart';
import '../services/hotel_floor_room_service.dart';
import '../services/hotel_rooms_service.dart';
import 'room_amenities_editor.dart';
import 'room_occupancy_badge.dart';

Future<void> showRoomDetailDrawer({
  required BuildContext context,
  required HotelRoomItem room,
  RoomOccupancyInfo? occupancyInfo,
  required List<RoomCategoryOption> categories,
  List<HotelRoomItem> transferCandidates = const [],
  required ValueChanged<HotelRoomItem> onUpdated,
  required ValueChanged<String> onDeleted,
  VoidCallback? onTransferred,
}) {
  return showResponsiveDetailPanel<void>(
    context: context,
    barrierLabel: 'Room Details',
    desktopWidth: 440,
    dialogMaxWidth: 560,
    child: RoomDetailDrawer(
      room: room,
      occupancyInfo: occupancyInfo,
      categories: categories,
      transferCandidates: transferCandidates,
      onUpdated: onUpdated,
      onDeleted: onDeleted,
      onTransferred: onTransferred,
    ),
  );
}

class RoomDetailDrawer extends StatefulWidget {
  final HotelRoomItem room;
  final RoomOccupancyInfo? occupancyInfo;
  final List<RoomCategoryOption> categories;
  final List<HotelRoomItem> transferCandidates;
  final ValueChanged<HotelRoomItem> onUpdated;
  final ValueChanged<String> onDeleted;
  final VoidCallback? onTransferred;

  const RoomDetailDrawer({
    super.key,
    required this.room,
    this.occupancyInfo,
    required this.categories,
    this.transferCandidates = const [],
    required this.onUpdated,
    required this.onDeleted,
    this.onTransferred,
  });

  @override
  State<RoomDetailDrawer> createState() => _RoomDetailDrawerState();
}

class _RoomDetailDrawerState extends State<RoomDetailDrawer> {
  late HotelRoomItem _room;
  bool _isEditing = false;
  bool _isSaving = false;
  bool _loadingStay = false;
  ActiveStaySummary? _activeStay;
  String? _message;
  bool _isError = false;

  late final TextEditingController _roomNumberCtrl;
  late final TextEditingController _bedConfigCtrl;
  late final TextEditingController _amenitiesCtrl;
  late String _editCategoryId;
  late String _editStatus;

  @override
  void initState() {
    super.initState();
    _room = widget.room;
    _roomNumberCtrl = TextEditingController(text: _room.roomNumber);
    _bedConfigCtrl = TextEditingController(text: _room.bedConfig);
    _amenitiesCtrl = TextEditingController(text: _room.amenities.join(', '));
    _editCategoryId = _room.categoryId;
    _editStatus = hotelRoomStatuses.contains(_room.status) ? _room.status : 'Available';
    if (_room.status.toLowerCase() == 'occupied') {
      _loadActiveStay();
    }
  }

  @override
  void dispose() {
    _roomNumberCtrl.dispose();
    _bedConfigCtrl.dispose();
    _amenitiesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadActiveStay() async {
    setState(() => _loadingStay = true);
    try {
      final stay = await HotelFloorRoomService.fetchActiveStay(
        roomNumber: _room.roomNumber,
        propertyId: _room.propertyId,
      );
      if (!mounted) return;
      setState(() {
        _activeStay = stay;
        _loadingStay = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingStay = false);
    }
  }

  Future<void> _saveEdits() async {
    final nextNumber = _roomNumberCtrl.text.trim();
    if (nextNumber.isEmpty) {
      setState(() { _isError = true; _message = 'Room number is required.'; });
      return;
    }
    final proceed = await confirmOccupiedStatusOverride(
      context,
      currentStatus: _room.status,
      nextStatus: _editStatus,
      guestName: _activeStay?.guestName ?? widget.occupancyInfo?.guestName,
    );
    if (!proceed || !mounted) return;

    setState(() { _isSaving = true; _message = null; _isError = false; });

    final nextAmenities = _amenitiesCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    try {
      final warning = await HotelRoomsService.updateRoomDetails(
        original: _room,
        roomNumber: nextNumber,
        categoryId: _editCategoryId,
        status: _editStatus,
        bedConfig: _bedConfigCtrl.text.trim(),
        amenities: nextAmenities,
      );
      if (!mounted) return;

      final catName = widget.categories
              .where((c) => c.id == _editCategoryId)
              .firstOrNull
              ?.name ??
          _room.categoryName;
      final updated = warning == null
          ? _room.copyWith(
              roomNumber: nextNumber,
              categoryId: _editCategoryId,
              categoryName: catName,
              status: _editStatus,
              bedConfig: _bedConfigCtrl.text.trim(),
              amenities: nextAmenities,
            )
          : _room.copyWith(status: _editStatus);

      setState(() {
        _room = updated;
        _isSaving = false;
        _isEditing = false;
        _isError = false;
        _message = warning ?? 'Room updated successfully.';
      });
      if (_room.status.toLowerCase() != _editStatus.toLowerCase()) {
        await saveRoomStatusActor(_room.id);
      }
      widget.onUpdated(updated);
      if (updated.status.toLowerCase() == 'occupied') {
        _loadActiveStay();
      } else {
        setState(() => _activeStay = null);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _isError = true;
        _message = HotelRoomsService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _openTransferDialog() async {
    final stay = _activeStay;
    if (stay == null || stay.reservationId.isEmpty) return;
    final candidates = widget.transferCandidates
        .where((r) => r.id != _room.id)
        .toList();
    if (candidates.isEmpty) {
      setState(() {
        _isError = true;
        _message = 'No Available, Clean, or Inspected rooms available for transfer.';
      });
      return;
    }
    final target = await showDialog<HotelRoomItem>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('Transfer ${stay.guestName} to Room'),
        children: candidates.map((r) {
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, r),
            child: Text('Room ${r.roomNumber} — ${r.categoryName} (${r.floorName} • ${r.status})'),
          );
        }).toList(),
      ),
    );
    if (target == null || !mounted) return;
    setState(() {
      _isSaving = true;
      _message = null;
    });
    try {
      await HotelRoomsService.transferGuestRoom(
        reservationId: stay.reservationId,
        newRoomId: target.id,
      );
      if (!mounted) return;
      widget.onTransferred?.call();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Transferred ${stay.guestName} to Room ${target.roomNumber}.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _isError = true;
        _message = HotelRoomsService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Room ${_room.roomNumber}?'),
        content: Text('Remove Room ${_room.roomNumber} (${_room.categoryName}) from ${_room.buildingName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await HotelRoomsService.deleteRoom(_room.id);
      if (!mounted) return;
      widget.onDeleted(_room.id);
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() { _isError = true; _message = HotelRoomsService.extractErrorMessage(e); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final accent = roomStatusColor(_room.status);

    return Material(
      color: bg,
      elevation: 16,
      child: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 10, 16),
                decoration: BoxDecoration(color: accent.withValues(alpha: isDark ? 0.2 : 0.1), border: Border(bottom: BorderSide(color: border))),
                child: Row(
                  children: [
                    Container(width: 42, height: 42, alignment: Alignment.center, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.bed_rounded, color: Colors.white, size: 22)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Room ${_room.roomNumber}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
                        Text('${_room.categoryName} • ${_room.status}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: accent)),
                      ]),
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
                      if (_message != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: (_isError ? const Color(0xFFDC2626) : const Color(0xFF0F766E)).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(_message!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _isError ? const Color(0xFFDC2626) : const Color(0xFF0F766E))),
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (!_isEditing) ...[
                        RoomOccupancyBanner(roomStatus: _room.status, info: widget.occupancyInfo, accent: accent, onReservationMutated: () => widget.onUpdated(_room)),
                        if (widget.occupancyInfo != null || ['occupied', 'reserved'].contains(_room.status.toLowerCase()))
                          const SizedBox(height: 10),
                        if (_room.photos.isNotEmpty) _photoSection('Room Photos', _room.photos, border, textSecondary),
                        if (_room.categoryPhotos.isNotEmpty) _photoSection('Category Photos', _room.categoryPhotos, border, textSecondary),
                        _infoRow('Category', _room.categoryName, textPrimary, textSecondary),
                        if (_room.basePrice > 0) _infoRow('Rate / Night', '₹${_room.basePrice.toStringAsFixed(2)}', textPrimary, textSecondary),
                        _infoRow('Occupancy', '${_room.maxAdults} Adults, ${_room.maxChildren} Children', textPrimary, textSecondary),
                        if (_room.extraBedCharge > 0) _infoRow('Extra Bed', '₹${_room.extraBedCharge.toStringAsFixed(2)}', textPrimary, textSecondary),
                        _infoRow('Building', _room.buildingName, textPrimary, textSecondary),
                        _infoRow('Floor', _room.floorName, textPrimary, textSecondary),
                        _infoRow('Status', _room.status, textPrimary, textSecondary),
                        _infoRow('Bed Config', _room.bedConfig, textPrimary, textSecondary),
                        _infoRow('Active', _room.isActive ? 'Yes' : 'No', textPrimary, textSecondary),
                        const SizedBox(height: 10),
                        RoomAmenitiesEditor(
                          amenities: _room.amenities,
                          busy: _isSaving,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          onChanged: (next) async {
                            setState(() { _isSaving = true; _message = null; });
                            try {
                              final warn = await HotelRoomsService.updateRoomDetails(
                                original: _room,
                                roomNumber: _room.roomNumber,
                                categoryId: _room.categoryId,
                                status: _room.status,
                                bedConfig: _room.bedConfig,
                                amenities: next,
                              );
                              if (!mounted) return;
                              final updated = _room.copyWith(amenities: next);
                              _amenitiesCtrl.text = next.join(', ');
                              setState(() { _room = updated; _isSaving = false; _isError = false; _message = warn; });
                              widget.onUpdated(updated);
                            } catch (e) {
                              if (!mounted) return;
                              setState(() { _isSaving = false; _isError = true; _message = HotelRoomsService.extractErrorMessage(e); });
                            }
                          },
                        ),
                        if (_room.status.toLowerCase() == 'occupied') ...[
                          const SizedBox(height: 16),
                          Divider(height: 1, color: border),
                          const SizedBox(height: 12),
                          Text('Active Stay', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                          const SizedBox(height: 8),
                          if (_loadingStay)
                            const LinearProgressIndicator(minHeight: 2)
                          else if (_activeStay != null) ...[
                            _infoRow('Guest', _activeStay!.guestName, textPrimary, textSecondary),
                            _infoRow('Booking Code', _activeStay!.bookingCode, textPrimary, textSecondary),
                            _infoRow('Stay Status', _activeStay!.status, textPrimary, textSecondary),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: _isSaving ? null : _openTransferDialog,
                              icon: const Icon(Icons.swap_horiz_rounded, size: 17),
                              label: const Text('Transfer Guest to Another Room'),
                            ),
                          ] else
                            Text('No active stay found.', style: TextStyle(fontSize: 12, color: textSecondary)),
                        ],
                      ] else ...[
                        TextFormField(
                          controller: _roomNumberCtrl,
                          style: TextStyle(fontSize: 13.5, color: textPrimary),
                          decoration: InputDecoration(labelText: 'Room Number', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: widget.categories.any((c) => c.id == _editCategoryId) ? _editCategoryId : null,
                          dropdownColor: bg,
                          style: TextStyle(fontSize: 13.5, color: textPrimary),
                          decoration: InputDecoration(labelText: 'Category', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                          items: widget.categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _editCategoryId = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        Text('Room Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textSecondary)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: hotelRoomStatuses.map((s) {
                            final sel = _editStatus.toLowerCase() == s.toLowerCase();
                            final c = roomStatusColor(s);
                            return ChoiceChip(
                              label: Text(s),
                              selected: sel,
                              onSelected: (_) => setState(() => _editStatus = s),
                              selectedColor: c.withValues(alpha: 0.2),
                              labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? c : textPrimary),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _bedConfigCtrl,
                          style: TextStyle(fontSize: 13.5, color: textPrimary),
                          decoration: InputDecoration(labelText: 'Bed Configuration', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _amenitiesCtrl,
                          style: TextStyle(fontSize: 13.5, color: textPrimary),
                          decoration: InputDecoration(labelText: 'Amenities (comma separated)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: border))),
                child: _isEditing
                    ? Row(
                        children: [
                          TextButton(onPressed: _isSaving ? null : () => setState(() => _isEditing = false), child: const Text('Cancel')),
                          const Spacer(),
                          ElevatedButton.icon(
                            onPressed: _isSaving ? null : _saveEdits,
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                            icon: _isSaving ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.save_rounded, size: 16),
                            label: Text(_isSaving ? 'Saving...' : 'Save Changes'),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          TextButton.icon(onPressed: _confirmDelete, style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)), icon: const Icon(Icons.delete_outline_rounded, size: 16), label: const Text('Delete')),
                          const Spacer(),
                          ElevatedButton.icon(
                            onPressed: () => setState(() { _message = null; _isEditing = true; }),
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Edit'),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoSection(String title, List<String> photos, Color border, Color textSecondary) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textSecondary)),
          const SizedBox(height: 6),
          SizedBox(
            height: 130,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(HotelRoomItem.fullPhotoUrl(photos[i]), width: 190, height: 130, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 190, height: 130, color: border, child: Icon(Icons.broken_image_outlined, color: textSecondary))),
              ),
            ),
          ),
        ]),
      );

  Widget _infoRow(String label, String value, Color textPrimary, Color textSecondary) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 110, child: Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: textSecondary))),
          Expanded(child: Text(value.isEmpty ? '—' : value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textPrimary))),
        ]),
      );
}
