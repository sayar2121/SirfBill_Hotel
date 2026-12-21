import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../reservation_form_widgets.dart';

class ReservationDetailsSection extends StatelessWidget {
  final DateTime checkIn;
  final DateTime checkOut;
  final String guestType;
  final ValueChanged<DateTime> onCheckInChanged;
  final ValueChanged<DateTime> onCheckOutChanged;
  final ValueChanged<String> onGuestTypeChanged;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;

  const ReservationDetailsSection({
    super.key,
    required this.checkIn,
    required this.checkOut,
    required this.guestType,
    required this.onCheckInChanged,
    required this.onCheckOutChanged,
    required this.onGuestTypeChanged,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
  });

  int get nights => checkOut.difference(checkIn).inDays.clamp(1, 365);

  Future<void> _pickDate(BuildContext context, bool isCheckIn) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isCheckIn ? checkIn : checkOut,
      firstDate: isCheckIn ? DateTime.now() : checkIn.add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF1D4ED8),
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: Color(0xFF0F172A),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      if (isCheckIn) {
        onCheckInChanged(picked);
      } else {
        onCheckOutChanged(picked);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ReservationSectionCard(
      title: 'Reservation Details',
      icon: Icons.calendar_month_rounded,
      cardBg: cardBg,
      borderColor: borderColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildDatePickerField(
                  'Check-in Date *',
                  checkIn,
                  Icons.login_rounded,
                  () => _pickDate(context, true),
                  context,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Text('Nights', style: TextStyle(fontSize: 10.5, color: textSecondary)),
                    Text('$nights', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textPrimary)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDatePickerField(
                  'Check-out Date *',
                  checkOut,
                  Icons.logout_rounded,
                  () => _pickDate(context, false),
                  context,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Reservation Type', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              'Walk-in',
              'Phone',
              'Website',
              'OTA',
              'Corporate',
              'Travel Agent',
              'Group',
              'Repeat Guest',
            ].map((t) {
              return _AnimatedChoiceChip(
                label: t,
                selected: t == '',
                onSelected: (_) {},
                selectedColor: const Color(0xFF1D4ED8),
                textStyle: TextStyle(
                  color: t == '' ? Colors.white : const Color(0xFF64748B),
                  fontSize: 11.5,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePickerField(
    String label,
    DateTime date,
    IconData icon,
    VoidCallback onTap,
    BuildContext context,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          prefixIcon: Icon(icon, size: 18, color: textSecondary),
          suffixIcon: Icon(Icons.calendar_today_outlined, size: 18, color: textSecondary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF334155)
              : const Color(0xFFFAFAFA),
        ),
        child: Text(
          DateFormat('dd/MM/yyyy (EEE)').format(date),
          style: TextStyle(fontSize: 13.5, color: textPrimary),
        ),
      ),
    );
  }
}

class _AnimatedChoiceChip extends StatefulWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final Color selectedColor;
  final TextStyle textStyle;

  const _AnimatedChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    required this.selectedColor,
    required this.textStyle,
  });

  @override
  State<_AnimatedChoiceChip> createState() => _AnimatedChoiceChipState();
}

class _AnimatedChoiceChipState extends State<_AnimatedChoiceChip>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 150), vsync: this);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    if (widget.selected) _controller.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant _AnimatedChoiceChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected) {
      if (widget.selected) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: ChoiceChip(
        label: Text(widget.label),
        selected: widget.selected,
        onSelected: widget.onSelected,
        selectedColor: widget.selectedColor,
        labelStyle: widget.textStyle,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(
          color: widget.selected ? widget.selectedColor : const Color(0xFFE2E8F0),
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E293B)
            : Colors.white,
      ),
    );
  }
}