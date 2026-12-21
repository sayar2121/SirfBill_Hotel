import 'package:material_ui/material_ui.dart';

class FooterInfoSection extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;
  final Color textSecondary;

  const FooterInfoSection({
    super.key,
    required this.cardBg,
    required this.borderColor,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.schedule_rounded, size: 16, color: Color(0xFF1D4ED8)),
              const SizedBox(width: 8),
              Text('Check-in: 02:00 PM • Check-out: 11:00 AM', style: TextStyle(fontSize: 12, color: textSecondary)),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified_user_outlined, size: 16, color: Color(0xFF16A34A)),
              const SizedBox(width: 8),
              Text('Valid Govt. Photo ID required at check-in', style: TextStyle(fontSize: 12, color: textSecondary)),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFFD97706)),
              const SizedBox(width: 8),
              Text('Free cancellation up to 24 hours before arrival', style: TextStyle(fontSize: 12, color: textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}