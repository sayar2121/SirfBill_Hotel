import 'package:material_ui/material_ui.dart';

class ReservationHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback onClearForm;
  final Color textPrimary;
  final Color textSecondary;
  final Color cardBg;
  final Color borderColor;

  const ReservationHeader({
    super.key,
    this.onBack,
    required this.onClearForm,
    required this.textPrimary,
    required this.textSecondary,
    required this.cardBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.bed_rounded, size: 24, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('New Reservation', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textPrimary)),
                Text('Book room(s) for your guest', style: TextStyle(fontSize: 12.5, color: textSecondary)),
              ],
            ),
          ),
          if (onBack != null)
            OutlinedButton.icon(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('Back to Reservations'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: onClearForm,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Clear Form'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}