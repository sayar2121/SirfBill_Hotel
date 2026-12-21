import 'package:material_ui/material_ui.dart';
import '../models/front_desk_booking_models.dart';

class AvailableRoomPickerCard extends StatelessWidget {
  final DateTime checkIn;
  final DateTime checkOut;
  final ValueChanged<DateTime> onCheckInChanged;
  final ValueChanged<DateTime> onCheckOutChanged;
  final List<AvailableRoomOption> availableRooms;
  final bool loadingRooms;
  final String? roomsError;
  final AvailableRoomOption? selectedRoom;
  final ValueChanged<AvailableRoomOption> onRoomSelected;
  final TextEditingController nightlyRateCtrl;
  final TextEditingController discountCtrl;
  final Color cardBg;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;

  const AvailableRoomPickerCard({
    super.key,
    required this.checkIn,
    required this.checkOut,
    required this.onCheckInChanged,
    required this.onCheckOutChanged,
    required this.availableRooms,
    required this.loadingRooms,
    this.roomsError,
    required this.selectedRoom,
    required this.onRoomSelected,
    required this.nightlyRateCtrl,
    required this.discountCtrl,
    required this.cardBg,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
  });

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
      case 'clean':
      case 'inspected':
        return const Color(0xFF16A34A);
      case 'occupied':
        return const Color(0xFFDC2626);
      case 'reserved':
        return const Color(0xFF7C3AED);
      case 'dirty':
      case 'maintenance':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF475569);
    }
  }

  @override
  Widget build(BuildContext context) {
    final checkInDay = DateUtils.dateOnly(checkIn);
    final checkOutDay = DateUtils.dateOnly(checkOut);
    final nights = checkOutDay.difference(checkInDay).inDays;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: const Color(0xFF1E3A8A).withValues(alpha: 0.14),
                child: const Text('2', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF1E3A8A))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Room & Dates', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: textPrimary)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${nights > 0 ? nights : 0} Night(s)', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF0284C7))),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final first = DateUtils.dateOnly(DateTime.now()).subtract(const Duration(days: 7));
                  final last = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 365));
                  final init = checkInDay.isBefore(first) ? first : (checkInDay.isAfter(last) ? last : checkInDay);
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: init,
                    firstDate: first,
                    lastDate: last,
                  );
                  if (picked != null) onCheckInChanged(DateUtils.dateOnly(picked));
                },
                icon: const Icon(Icons.login_rounded, size: 16),
                label: Text('Check-In: ${_fmt(checkInDay)}'),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final first = checkInDay.add(const Duration(days: 1));
                  final last = checkInDay.add(const Duration(days: 365));
                  final init = checkOutDay.isBefore(first)
                      ? first
                      : (checkOutDay.isAfter(last) ? last : checkOutDay);
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: init,
                    firstDate: first,
                    lastDate: last,
                  );
                  if (picked != null) onCheckOutChanged(DateUtils.dateOnly(picked));
                },
                icon: const Icon(Icons.logout_rounded, size: 16),
                label: Text('Check-Out: ${_fmt(checkOutDay)}'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (loadingRooms)
            const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Center(child: CircularProgressIndicator()))
          else if (roomsError != null)
            Text(roomsError!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5))
          else if (availableRooms.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: border)),
              child: Text('No available rooms found for these dates.', style: TextStyle(color: textSecondary, fontSize: 12.5)),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: availableRooms.map((r) {
                final isSel = selectedRoom?.id == r.id;
                final accent = isSel ? const Color(0xFF4F46E5) : const Color(0xFF10B981);
                final statusColor = _statusColor(r.status);
                return InkWell(
                  onTap: () => onRoomSelected(r),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 185,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isSel ? 0.14 : 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: accent, width: isSel ? 1.8 : 1.0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('Room ${r.roomNumber}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: textPrimary)),
                            ),
                            if (isSel)
                              const Icon(Icons.check_circle_rounded, size: 17, color: Color(0xFF4F46E5)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            r.status.isEmpty ? 'Available' : r.status,
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: statusColor),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(r.categoryName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accent)),
                        Text('${r.bedConfig} • Fl ${r.floorNumber}', style: TextStyle(fontSize: 11, color: textSecondary)),
                        const SizedBox(height: 4),
                        Text('₹${r.basePrice.toStringAsFixed(0)}/night', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: textPrimary)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          if (selectedRoom != null) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                SizedBox(
                  width: 160,
                  child: TextFormField(
                    controller: nightlyRateCtrl,
                    decoration: InputDecoration(labelText: 'Nightly Rate (₹)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: TextFormField(
                    controller: discountCtrl,
                    decoration: InputDecoration(labelText: 'Discount (₹)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
