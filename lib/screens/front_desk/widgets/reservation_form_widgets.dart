import 'package:material_ui/material_ui.dart';

class ReservationSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color cardBg;
  final Color borderColor;
  final Widget child;

  const ReservationSectionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.cardBg,
    required this.borderColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: const Color(0xFF0F172A)),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

Widget reservationInput(TextEditingController ctrl, String label, {int maxLines = 1, ValueChanged<String>? onChanged}) {
  return TextField(
    controller: ctrl,
    maxLines: maxLines,
    onChanged: onChanged,
    decoration: InputDecoration(
      labelText: label,
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

Widget reservationReadOnlyBox(String label, String val, IconData icon) {
  return InputDecorator(
    decoration: InputDecoration(
      labelText: label,
      isDense: true,
      prefixIcon: Icon(icon, size: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    ),
    child: Text(val, style: const TextStyle(fontSize: 13)),
  );
}

Widget reservationSummaryRow(String label, String val) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        Text(val, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    ),
  );
}
