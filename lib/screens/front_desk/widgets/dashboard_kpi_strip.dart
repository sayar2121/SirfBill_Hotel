/// Dashboard KPI Strip Widget
library;

import 'package:material_ui/material_ui.dart';

class RoomKpiStrip extends StatelessWidget {
  final int totalRooms;
  final int availableRooms;
  final int occupiedRooms;
  final int dirtyRooms;
  final int cleaningRooms;
  final int inspectedRooms;
  final int oooRooms;
  final String occupancyRate;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const RoomKpiStrip({
    super.key,
    required this.totalRooms,
    required this.availableRooms,
    required this.occupiedRooms,
    required this.dirtyRooms,
    required this.cleaningRooms,
    required this.inspectedRooms,
    required this.oooRooms,
    required this.occupancyRate,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _KpiCard(
          label: 'Total Rooms',
          value: totalRooms.toString(),
          color: const Color(0xFF1E3A8A),
          icon: Icons.meeting_room_rounded,
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        _KpiCard(
          label: 'Available',
          value: availableRooms.toString(),
          color: const Color(0xFF16A34A),
          icon: Icons.check_circle_rounded,
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        _KpiCard(
          label: 'Occupied',
          value: occupiedRooms.toString(),
          color: const Color(0xFF2563EB),
          icon: Icons.person_rounded,
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        _KpiCard(
          label: 'Dirty',
          value: dirtyRooms.toString(),
          color: const Color(0xFFD97706),
          icon: Icons.cleaning_services_rounded,
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        _KpiCard(
          label: 'Cleaning',
          value: cleaningRooms.toString(),
          color: const Color(0xFF8B5CF6),
          icon: Icons.local_laundry_service_rounded,
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        _KpiCard(
          label: 'Inspected',
          value: inspectedRooms.toString(),
          color: const Color(0xFF06B6D4),
          icon: Icons.verified_rounded,
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        _KpiCard(
          label: 'OOO/Maint.',
          value: oooRooms.toString(),
          color: const Color(0xFFDC2626),
          icon: Icons.build_rounded,
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        _KpiCard(
          label: 'Occupancy',
          value: '$occupancyRate%',
          color: const Color(0xFF6366F1),
          icon: Icons.trending_up_rounded,
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 18, color: color),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11.5, color: textSecondary)),
        ],
      ),
    );
  }
}
