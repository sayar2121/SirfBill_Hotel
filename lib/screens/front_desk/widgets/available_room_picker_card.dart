import 'package:material_ui/material_ui.dart';
import '../models/front_desk_booking_models.dart';

class AvailableRoomPickerCard extends StatefulWidget {
  final DateTime checkIn;
  final DateTime checkOut;
  final ValueChanged<DateTime> onCheckInChanged;
  final ValueChanged<DateTime> onCheckOutChanged;
  final List<AvailableRoomOption> availableRooms;
  final bool loadingRooms;
  final String? roomsError;
  final AvailableRoomOption? selectedRoom;
  final ValueChanged<AvailableRoomOption> onRoomSelected;
  final bool assignRoomLater;
  final ValueChanged<bool>? onAssignRoomLaterChanged;
  final String? selectedCategoryId;
  final ValueChanged<String>? onCategorySelected;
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
    this.assignRoomLater = false,
    this.onAssignRoomLaterChanged,
    this.selectedCategoryId,
    this.onCategorySelected,
    required this.nightlyRateCtrl,
    required this.discountCtrl,
    required this.cardBg,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  State<AvailableRoomPickerCard> createState() => _AvailableRoomPickerCardState();
}

class _AvailableRoomPickerCardState extends State<AvailableRoomPickerCard> {
  String _statusFilter = 'All';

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
      case 'cleaning':
      case 'maintenance':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF475569);
    }
  }

  bool _isBookable(AvailableRoomOption r) {
    final s = r.status.toLowerCase();
    if (s == 'occupied' || s == 'maintenance') return false;
    final isFutureCheckIn = DateUtils.dateOnly(widget.checkIn).isAfter(DateUtils.dateOnly(DateTime.now()));
    if (s == 'dirty' || s == 'cleaning') return isFutureCheckIn;
    return s == 'available' || s == 'clean' || s == 'inspected' || s == 'reserved';
  }

  List<AvailableRoomOption> _filteredRooms() {
    if (_statusFilter == 'All') return widget.availableRooms;
    return widget.availableRooms.where((r) {
      final s = r.status.toLowerCase();
      return switch (_statusFilter) {
        'Available' => _isBookable(r),
        'Occupied' => s == 'occupied',
        'Reserved' => s == 'reserved' || (r.reservedUntil != null && r.reservedUntil!.isNotEmpty && s != 'occupied'),
        'Maintenance' => s == 'maintenance' || s == 'dirty',
        _ => true,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final checkInDay = DateUtils.dateOnly(widget.checkIn);
    final checkOutDay = DateUtils.dateOnly(widget.checkOut);
    final nights = checkOutDay.difference(checkInDay).inDays;
    final filtered = _filteredRooms();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: widget.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: widget.border),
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
                child: Text('Room & Dates', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: widget.textPrimary)),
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
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final first = DateUtils.dateOnly(DateTime.now()).subtract(const Duration(days: 7));
                  final last = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 365));
                  final init = checkInDay.isBefore(first) ? first : (checkInDay.isAfter(last) ? last : checkInDay);
                  final picked = await showDatePicker(context: context, initialDate: init, firstDate: first, lastDate: last);
                  if (picked != null) widget.onCheckInChanged(DateUtils.dateOnly(picked));
                },
                icon: const Icon(Icons.login_rounded, size: 16),
                label: Text('Check-In: ${_fmt(checkInDay)}'),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final first = checkInDay.add(const Duration(days: 1));
                  final last = checkInDay.add(const Duration(days: 365));
                  final init = checkOutDay.isBefore(first) ? first : (checkOutDay.isAfter(last) ? last : checkOutDay);
                  final picked = await showDatePicker(context: context, initialDate: init, firstDate: first, lastDate: last);
                  if (picked != null) widget.onCheckOutChanged(DateUtils.dateOnly(picked));
                },
                icon: const Icon(Icons.logout_rounded, size: 16),
                label: Text('Check-Out: ${_fmt(checkOutDay)}'),
              ),
              if (widget.onAssignRoomLaterChanged != null)
                FilterChip(
                  label: const Text('Assign Room Later', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  selected: widget.assignRoomLater,
                  selectedColor: const Color(0xFFFEF3C7),
                  onSelected: widget.onAssignRoomLaterChanged,
                ),
            ],
          ),
          if (widget.assignRoomLater) ...[
            const SizedBox(height: 12),
            Builder(builder: (_) {
              final cats = <String, ({String id, String name, double price})>{};
              for (final r in widget.availableRooms) {
                if (r.categoryId.isNotEmpty) {
                  cats.putIfAbsent(r.categoryId, () => (id: r.categoryId, name: r.categoryName, price: r.basePrice));
                }
              }
              final catList = cats.values.toList();
              final val = catList.any((c) => c.id == widget.selectedCategoryId)
                  ? widget.selectedCategoryId
                  : (catList.isNotEmpty ? catList.first.id : null);
              return DropdownButtonFormField<String>(
                initialValue: val,
                decoration: const InputDecoration(
                  labelText: 'Room Category (Room Not Assigned yet)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: catList
                    .map((c) => DropdownMenuItem(value: c.id, child: Text('${c.name} (₹${c.price.toStringAsFixed(0)}/night)')))
                    .toList(),
                onChanged: (v) {
                  if (v != null && widget.onCategorySelected != null) widget.onCategorySelected!(v);
                },
              );
            }),
          ],
          if (!widget.assignRoomLater) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(Icons.filter_list_rounded, size: 16, color: widget.textSecondary),
              ...['All', 'Available', 'Occupied', 'Reserved', 'Maintenance'].map((f) {
                final active = _statusFilter == f;
                return ChoiceChip(
                  label: Text(f, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: active ? Colors.white : widget.textPrimary)),
                  selected: active,
                  selectedColor: const Color(0xFF1E3A8A),
                  onSelected: (_) => setState(() => _statusFilter = f),
                );
              }),
            ],
          ),
          const SizedBox(height: 12),
          if (widget.loadingRooms)
            const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Center(child: CircularProgressIndicator()))
          else if (widget.roomsError != null)
            Text(widget.roomsError!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5))
          else if (filtered.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: widget.border)),
              child: Text('No $_statusFilter rooms found for these dates.', style: TextStyle(color: widget.textSecondary, fontSize: 12.5)),
            )
          else
            SizedBox(
              height: 148,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, idx) {
                  final r = filtered[idx];
                  final bookable = _isBookable(r);
                  final isSel = widget.selectedRoom?.id == r.id;
                  final statusColor = _statusColor(r.status);
                  final accent = isSel ? const Color(0xFF4F46E5) : statusColor;
                  final tillText = (r.reservedUntil != null && r.reservedUntil!.isNotEmpty)
                      ? '${r.status.toLowerCase() == 'occupied' ? 'Occupied' : 'Reserved'} till ${r.reservedUntil}'
                      : null;

                  return Opacity(
                    opacity: bookable ? 1.0 : 0.72,
                    child: InkWell(
                      onTap: bookable ? () => widget.onRoomSelected(r) : null,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 190,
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
                                  child: Text('Room ${r.roomNumber}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: widget.textPrimary)),
                                ),
                                if (isSel) const Icon(Icons.check_circle_rounded, size: 17, color: Color(0xFF4F46E5)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(6)),
                                  child: Text(
                                    r.status.isEmpty ? 'Available' : r.status,
                                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: statusColor),
                                  ),
                                ),
                                if ((r.status.toLowerCase() == 'dirty' || r.status.toLowerCase() == 'cleaning') &&
                                    r.reservedUntil != null &&
                                    r.reservedUntil!.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: const Color(0xFF7C3AED).withValues(alpha: 0.14), borderRadius: BorderRadius.circular(6)),
                                    child: const Text('Reserved', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: Color(0xFF7C3AED))),
                                  ),
                              ],
                            ),
                            if (tillText != null) ...[
                              const SizedBox(height: 3),
                              Text(tillText, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: statusColor)),
                            ],
                            const Spacer(),
                            Text(r.categoryName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accent)),
                            Text('${r.bedConfig} • Fl ${r.floorNumber}', style: TextStyle(fontSize: 11, color: widget.textSecondary)),
                            Row(
                              children: [
                                Text('₹${r.basePrice.toStringAsFixed(0)}/night', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: widget.textPrimary)),
                                if (r.defaultBasePrice != null && (r.defaultBasePrice! - r.basePrice).abs() > 0.01) ...[
                                  const SizedBox(width: 5),
                                  Text(
                                    '₹${r.defaultBasePrice!.toStringAsFixed(0)}',
                                    style: TextStyle(fontSize: 10.5, decoration: TextDecoration.lineThrough, color: widget.textSecondary),
                                  ),
                                ],
                              ],
                            ),
                            if (r.appliedRuleName != null && r.appliedRuleName!.isNotEmpty)
                              Text(r.appliedRuleName!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8))),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          if (widget.assignRoomLater || widget.selectedRoom != null) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                SizedBox(
                  width: 160,
                  child: TextFormField(
                    controller: widget.nightlyRateCtrl,
                    decoration: InputDecoration(labelText: 'Nightly Rate (₹)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: TextFormField(
                    controller: widget.discountCtrl,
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
