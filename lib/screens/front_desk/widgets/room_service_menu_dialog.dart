import 'package:material_ui/material_ui.dart';

class RoomServiceMenuDialog extends StatelessWidget {
  const RoomServiceMenuDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(context: context, builder: (_) => const RoomServiceMenuDialog());
  }

  @override
  Widget build(BuildContext context) {
    const items = [
      ('Club Sandwich & Fries', 'Food Order', '₹320', Color(0xFF16A34A)),
      ('Masala Chai / Filter Coffee', 'Beverage Order', '₹120', Color(0xFF1D4ED8)),
      ('Fresh Fruit Platter', 'Food Order', '₹260', Color(0xFF16A34A)),
      ('Express Laundry (Per Pair)', 'Laundry Request', '₹180', Color(0xFF7C3AED)),
      ('Extra Pillow / Bath Towel', 'Extra Amenities', '₹0 (Complimentary)', Color(0xFF0F766E)),
      ('Wake-up Call (Custom Time)', 'Wake-up Call', '₹0 (Complimentary)', Color(0xFFD97706)),
    ];

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Row(
        children: [
          Icon(Icons.restaurant_menu_rounded, color: Color(0xFF1D4ED8), size: 20),
          SizedBox(width: 10),
          Text('Room Service Menu & Catalog', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700)),
        ],
      ),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: items
              .map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.$1, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              Text(e.$2, style: TextStyle(fontSize: 11, color: e.$4, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        Text(e.$3, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                      ],
                    ),
                  ))
              .toList(),
        ),
      ),
      actions: [ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    );
  }
}
