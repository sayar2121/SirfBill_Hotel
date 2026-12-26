import 'package:material_ui/material_ui.dart';
import '../../../widgets/module_screen_header.dart';
import '../widgets/room_service_menu_dialog.dart';
import 'new_service_request_dialog.dart';

part 'hotel_room_service_helpers.dart';
part 'hotel_room_service_builders.dart';
part 'hotel_room_service_tables.dart';

class HotelRoomServiceScreen extends StatefulWidget {
  const HotelRoomServiceScreen({super.key});

  @override
  State<HotelRoomServiceScreen> createState() => _HotelRoomServiceScreenState();
}

class _HotelRoomServiceScreenState extends State<HotelRoomServiceScreen>
    with _HotelRoomServiceBuildersMixin, _HotelRoomServiceTableMixin {
  @override
  String _tab = 'All Requests';
  @override
  String _search = '';
  @override
  int _selectedIdx = 0;

  @override
  final List<_ServiceReq> _requests = [
    _ServiceReq(
        'SR-1048',
        '101',
        'Rahul Sharma',
        '+91 98765 43210',
        'Tea & Coffee',
        1,
        '₹150',
        'In Progress',
        '10:24 AM',
        'Please deliver before 11 AM.'),
    _ServiceReq('SR-1047', '203', 'Priya Mehta', '+91 87654 32109',
        'Food Order', 2, '₹680', 'Preparing', '10:20 AM', 'Extra spicy.'),
    _ServiceReq('SR-1046', '305', 'Amit Kumar', '+91 76543 21098',
        'Extra Towels', 3, '₹0', 'Completed', '09:58 AM', 'Pool towels.'),
    _ServiceReq('SR-1045', '102', 'Sneha Das', '+91 65432 10987',
        'Mineral Water', 1, '₹40', 'Completed', '09:45 AM', 'Chilled.'),
    _ServiceReq(
        'SR-1044',
        '201',
        'Rohan Gupta',
        '+91 54321 09876',
        'Laundry Service',
        1,
        '₹450',
        'In Progress',
        '09:30 AM',
        'Express press.'),
    _ServiceReq('SR-1043', '404', 'Ananya Roy', '+91 43210 98765', 'Pillow', 2,
        '₹0', 'Completed', '09:15 AM', 'Soft pillows.'),
    _ServiceReq(
        'SR-1041',
        '208',
        'Neha Kapoor',
        '+91 21098 76543',
        'Ironing Service',
        1,
        '₹120',
        'Cancelled',
        '08:30 AM',
        'Cancelled by guest.'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final isWide = MediaQuery.of(context).size.width >= 1050;

    final filtered = _requests.where((r) {
      final matchesTab = _tab == 'All Requests' || r.status == _tab;
      final q = _search.trim().toLowerCase();
      final matchesQ = q.isEmpty ||
          r.guest.toLowerCase().contains(q) ||
          r.room.contains(q) ||
          r.service.toLowerCase().contains(q);
      return matchesTab && matchesQ;
    }).toList();

    final selected = _requests[_selectedIdx.clamp(0, _requests.length - 1)];

    return Localizations.override(
      context: context,
      delegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Material(
        type: MaterialType.transparency,
        child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleScreenHeader(
            icon: Icons.room_service_rounded,
            title: 'Room Service',
            subtitle: 'In-room dining orders, amenity requests & delivery tracking',
          ),
          const SizedBox(height: 16),
          _buildKpis(cardBg, borderColor, isDark),
          const SizedBox(height: 16),
          _buildFilterRow(cardBg, borderColor, isDark),
          const SizedBox(height: 16),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    flex: 6, child: _buildTable(filtered, cardBg, borderColor)),
                const SizedBox(width: 16),
                Expanded(
                    flex: 4,
                    child: _buildDetailsPanel(selected, cardBg, borderColor)),
              ],
            )
          else ...[
            _buildTable(filtered, cardBg, borderColor),
            const SizedBox(height: 16),
            _buildDetailsPanel(selected, cardBg, borderColor),
          ],
        ],
      ),
      ),
      ),
    );
  }

  @override
    void _openNewRequestDialog() {
    showDialog(
      context: context,
      builder: (_) => NewServiceRequestDialog(
        onSubmit: (room, service, qty, amount, note) {
          setState(() {
            _requests.insert(
                0,
                _ServiceReq(
                    'SR-${1049 + _requests.length}',
                    room,
                    'Rahul Sharma',
                    '+91 98765 43210',
                    service,
                    qty,
                    amount,
                    'In Progress',
                    'Just now',
                    note));
            _selectedIdx = 0;
          });
        },
      ),
    );
  }
}
