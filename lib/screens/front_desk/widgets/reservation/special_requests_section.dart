import 'package:material_ui/material_ui.dart';
import '../reservation_form_widgets.dart';

class SpecialRequestsSection extends StatelessWidget {
  final TextEditingController requestCtrl;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;

  const SpecialRequestsSection({
    super.key,
    required this.requestCtrl,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return ReservationSectionCard(
      title: 'Special Requests',
      icon: Icons.note_alt_outlined,
      cardBg: cardBg,
      borderColor: borderColor,
      child: TextFormField(
        controller: requestCtrl,
        maxLines: 3,
        decoration: InputDecoration(
          hintText: 'Late check-in, dietary requirements, accessibility needs, etc.',
          hintStyle: TextStyle(fontSize: 13, color: textSecondary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: isDark ? const Color(0xFF334155) : Colors.white,
          prefixIcon: Icon(Icons.note_alt_outlined, size: 18, color: textSecondary),
        ),
        style: TextStyle(fontSize: 13.5, color: textPrimary),
      ),
    );
  }
}