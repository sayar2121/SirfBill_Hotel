import 'package:material_ui/material_ui.dart';
import '../../admin/models/room_category_model.dart';
import '../models/hotel_room_model.dart';

class ReservationRoomLine {
  String categoryId;
  String? roomId;
  final TextEditingController rateCtrl;
  final TextEditingController discountCtrl;
  bool isComplimentary;

  ReservationRoomLine({
    required this.categoryId,
    required String rate,
  })  : rateCtrl = TextEditingController(text: rate),
        discountCtrl = TextEditingController(text: '0.00'),
        isComplimentary = false;

  void dispose() {
    rateCtrl.dispose();
    discountCtrl.dispose();
  }
}

class NewReservationRoomsCard extends StatelessWidget {
  final List<ReservationRoomLine> roomLines;
  final List<RoomCategoryItem> categories;
  final List<HotelRoomItem> rooms;
  final Color cardBg;
  final Color border;
  final Color textPrimary;
  final VoidCallback onChanged;

  const NewReservationRoomsCard({
    super.key,
    required this.roomLines,
    required this.categories,
    required this.rooms,
    required this.cardBg,
    required this.border,
    required this.textPrimary,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Rooms (${roomLines.length}) *',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: textPrimary),
              ),
              if (categories.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () {
                    roomLines.add(ReservationRoomLine(
                      categoryId: categories.first.id,
                      rate: categories.first.basePrice.toStringAsFixed(2),
                    ));
                    onChanged();
                  },
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Add Room Line'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(roomLines.length, (i) {
            final line = roomLines[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 220,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: line.categoryId,
                      decoration: const InputDecoration(labelText: 'Category *', border: OutlineInputBorder()),
                      items: categories
                          .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) {
                        if (v == null) return;
                        final cat = categories.where((c) => c.id == v).firstOrNull;
                        line.categoryId = v;
                        if (cat != null) line.rateCtrl.text = cat.basePrice.toStringAsFixed(2);
                        onChanged();
                      },
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    child: DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: line.roomId,
                      decoration: const InputDecoration(labelText: 'Assign Room (opt.)', border: OutlineInputBorder()),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('Assign at Check-In')),
                        ...rooms
                            .where((r) => r.categoryId == line.categoryId)
                            .map((r) => DropdownMenuItem<String?>(value: r.id, child: Text('Room ${r.roomNumber} (${r.status})', overflow: TextOverflow.ellipsis))),
                      ],
                      onChanged: (v) {
                        line.roomId = v;
                        onChanged();
                      },
                    ),
                  ),
                  SizedBox(width: 120, child: TextFormField(controller: line.rateCtrl, decoration: const InputDecoration(labelText: 'Rate *', border: OutlineInputBorder()))),
                  SizedBox(width: 110, child: TextFormField(controller: line.discountCtrl, decoration: const InputDecoration(labelText: 'Discount', border: OutlineInputBorder()))),
                  if (roomLines.length > 1)
                    IconButton(
                      onPressed: () {
                        roomLines.removeAt(i).dispose();
                        onChanged();
                      },
                      icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFDC2626)),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
