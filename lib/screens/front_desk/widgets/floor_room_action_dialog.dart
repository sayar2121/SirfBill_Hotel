import 'package:material_ui/material_ui.dart';
import '../models/hotel_floor_model.dart';
import '../services/hotel_floor_room_service.dart';

class FloorRoomActionDialog extends StatefulWidget {
  final FloorRoomSummary room;
  final String propertyId;
  final ValueChanged<String> onStatusUpdated;

  const FloorRoomActionDialog({
    super.key,
    required this.room,
    required this.propertyId,
    required this.onStatusUpdated,
  });

  @override
  State<FloorRoomActionDialog> createState() => _FloorRoomActionDialogState();
}

class _FloorRoomActionDialogState extends State<FloorRoomActionDialog> {
  late String _selectedStatus;
  bool _savingStatus = false;
  bool _loadingStay = false;
  String? _errorText;
  ActiveStaySummary? _activeStay;

  @override
  void initState() {
    super.initState();
    _selectedStatus = hotelRoomStatuses.contains(widget.room.status)
        ? widget.room.status
        : 'Available';
    if (widget.room.status.toLowerCase() == 'occupied') {
      _loadActiveStay();
    }
  }

  Future<void> _loadActiveStay() async {
    setState(() {
      _loadingStay = true;
      _errorText = null;
    });
    try {
      final stay = await HotelFloorRoomService.fetchActiveStay(
        roomNumber: widget.room.roomNumber,
        propertyId: widget.propertyId,
      );
      if (!mounted) return;
      setState(() {
        _activeStay = stay;
        _loadingStay = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingStay = false;
        _errorText = HotelFloorRoomService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() {
      _savingStatus = true;
      _errorText = null;
    });
    try {
      await HotelFloorRoomService.updateRoomStatus(roomId: widget.room.id, status: newStatus);
      if (!mounted) return;
      setState(() {
        _selectedStatus = newStatus;
        _savingStatus = false;
      });
      widget.onStatusUpdated(newStatus);
      if (newStatus.toLowerCase() == 'occupied') {
        _loadActiveStay();
      } else {
        setState(() => _activeStay = null);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Room ${widget.room.roomNumber} marked $newStatus.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _savingStatus = false;
        _errorText = HotelFloorRoomService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: borderColor)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.bed_rounded, color: Color(0xFF1E3A8A)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Room ${widget.room.roomNumber}', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: textPrimary)),
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: textSecondary)),
                ],
              ),
              const SizedBox(height: 8),
              Text('Update Room Status', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: hotelRoomStatuses.map((status) {
                  final sel = _selectedStatus.toLowerCase() == status.toLowerCase();
                  return ChoiceChip(
                    label: Text(status),
                    selected: sel,
                    onSelected: _savingStatus ? null : (_) => _updateStatus(status),
                    selectedColor: const Color(0xFF1E3A8A).withValues(alpha: 0.18),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: sel ? const Color(0xFF1E3A8A) : textPrimary,
                    ),
                    backgroundColor: cardBg,
                    side: BorderSide(color: sel ? const Color(0xFF1E3A8A) : borderColor),
                  );
                }).toList(),
              ),
              if (_savingStatus) ...[
                const SizedBox(height: 10),
                const LinearProgressIndicator(minHeight: 2),
              ],
              if (_errorText != null) ...[
                const SizedBox(height: 12),
                Text(_errorText!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12)),
              ],
              if (_selectedStatus.toLowerCase() == 'occupied') ...[
                const SizedBox(height: 16),
                Divider(height: 1, color: borderColor),
                const SizedBox(height: 12),
                Text('Active Stay Details', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textSecondary)),
                const SizedBox(height: 8),
                if (_loadingStay)
                  const Center(child: Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator(strokeWidth: 2)))
                else if (_activeStay != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _row('Guest', _activeStay!.guestName, textPrimary, textSecondary),
                        _row('Booking Code', _activeStay!.bookingCode, textPrimary, textSecondary),
                        _row('Status', _activeStay!.status, textPrimary, textSecondary),
                        _row('Folio ID', _activeStay!.folioId, textPrimary, textSecondary),
                        _row('Reservation ID', _activeStay!.reservationId, textPrimary, textSecondary),
                      ],
                    ),
                  )
                else
                  Text('No active stay data found.', style: TextStyle(fontSize: 12, color: textSecondary)),
              ],
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, Color textPrimary, Color textSecondary) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: TextStyle(fontSize: 11.5, color: textSecondary, fontWeight: FontWeight.w600))),
          Expanded(child: SelectableText(value.isEmpty ? '—' : value, style: TextStyle(fontSize: 12, color: textPrimary, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
