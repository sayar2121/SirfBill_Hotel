import 'package:material_ui/material_ui.dart';

class HousekeepingLinenMinibarTab extends StatefulWidget {
  final Color cardBg;
  final Color borderColor;
  final bool isDark;

  const HousekeepingLinenMinibarTab({
    super.key,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
  });

  @override
  State<HousekeepingLinenMinibarTab> createState() => _HousekeepingLinenMinibarTabState();
}

class _HousekeepingLinenMinibarTabState extends State<HousekeepingLinenMinibarTab> {
  final _linen = [
    ('Bed Sheets (King)', 140, 28, 'In Stock'),
    ('Bath Towels', 220, 45, 'In Stock'),
    ('Pillow Covers', 180, 34, 'Low Stock'),
    ('Duvet Covers', 95, 18, 'In Stock'),
  ];

  final _minibarChecks = [
    ('104 Deluxe', '2x Soda, 1x Cashews', '₹380', 'Billed to Folio'),
    ('203 Deluxe', '1x Mineral Water', '₹60', 'Checked'),
    ('301 Premium', 'No consumption', '₹0', 'Verified'),
  ];

  @override
  Widget build(BuildContext context) {
    final linenPanel = _panel(
      title: 'Linen Management',
      icon: Icons.dry_cleaning_rounded,
      child: Column(
        children: _linen.map((l) {
          final low = l.$4 == 'Low Stock';
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.$1, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      Text('Clean: ${l.$2}  •  Laundry: ${l.$3}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                _badge(l.$4, low ? const Color(0xFFD97706) : const Color(0xFF16A34A)),
              ],
            ),
          );
        }).toList(),
      ),
    );

    final minibarPanel = _panel(
      title: 'Minibar Checking',
      icon: Icons.local_bar_rounded,
      child: Column(
        children: _minibarChecks.map((m) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Room ${m.$1}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      Text('${m.$2} (${m.$3})', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                _badge(m.$4, const Color(0xFF1D4ED8)),
              ],
            ),
          );
        }).toList(),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 650) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              linenPanel,
              const SizedBox(height: 14),
              minibarPanel,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: linenPanel),
            const SizedBox(width: 16),
            Expanded(child: minibarPanel),
          ],
        );
      },
    );
  }

  Widget _panel({required String title, required IconData icon, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: widget.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: widget.borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, size: 17, color: const Color(0xFF1D4ED8)),
              ),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
      child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }
}

class HousekeepingLostAndDamageTab extends StatefulWidget {
  final Color cardBg;
  final Color borderColor;

  const HousekeepingLostAndDamageTab({super.key, required this.cardBg, required this.borderColor});

  @override
  State<HousekeepingLostAndDamageTab> createState() => _HousekeepingLostAndDamageTabState();
}

class _HousekeepingLostAndDamageTabState extends State<HousekeepingLostAndDamageTab> {
  final _lostItems = [
    ('iPhone Charger', 'Room 104', 'Found by Ramesh K.', 'At Front Desk'),
    ('Gold Watch', 'Room 301', 'Found by Sunita D.', 'Claimed'),
  ];

  final _damages = [
    ('Broken Lamp Shade', 'Room 202', 'High', 'Maintenance Notified'),
    ('Stained Carpet', 'Room 105', 'Medium', 'Deep Cleaning'),
  ];

  @override
  Widget build(BuildContext context) {
    final lostCard = _card(
      title: 'Lost & Found Log',
      icon: Icons.inventory_2_outlined,
      accent: const Color(0xFF7C3AED),
      items: _lostItems,
    );
    final damageCard = _card(
      title: 'Damage Reporting',
      icon: Icons.report_problem_outlined,
      accent: const Color(0xFFDC2626),
      items: _damages,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 650) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              lostCard,
              const SizedBox(height: 14),
              damageCard,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: lostCard),
            const SizedBox(width: 16),
            Expanded(child: damageCard),
          ],
        );
      },
    );
  }

  Widget _card({required String title, required IconData icon, required Color accent, required List<(String, String, String, String)> items}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: widget.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: widget.borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(color: accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, size: 17, color: accent),
              ),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
            ],
          ),
          const SizedBox(height: 14),
          ...items.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${e.$1} (${e.$2})', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          Text(e.$3, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                      child: Text(e.$4, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: accent)),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
