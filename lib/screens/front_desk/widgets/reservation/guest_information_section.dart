import 'package:material_ui/material_ui.dart';
import '../reservation_form_widgets.dart';

class GuestInformationSection extends StatefulWidget {
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController idNumCtrl;
  final TextEditingController guestSearchCtrl;
  final String idProof;
  final String guestType;
  final ValueChanged<String> onIdProofChanged;
  final ValueChanged<String> onGuestTypeChanged;
  final Future<void> Function() onGuestSearch;
  final bool isSearchingGuest;
  final bool guestFound;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;

  const GuestInformationSection({
    super.key,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.emailCtrl,
    required this.idNumCtrl,
    required this.guestSearchCtrl,
    required this.idProof,
    required this.guestType,
    required this.onIdProofChanged,
    required this.onGuestTypeChanged,
    required this.onGuestSearch,
    required this.isSearchingGuest,
    required this.guestFound,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  State<GuestInformationSection> createState() => _GuestInformationSectionState();
}

class _GuestInformationSectionState extends State<GuestInformationSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _searchAnimController;

  @override
  void initState() {
    super.initState();
    _searchAnimController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _searchAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ReservationSectionCard(
      title: 'Guest Information',
      icon: Icons.people_outline_rounded,
      cardBg: widget.cardBg,
      borderColor: widget.borderColor,
      child: Column(
        children: [
          // Guest Search Bar
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: widget.isDark ? const Color(0xFF334155) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: widget.borderColor),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, size: 20, color: widget.textSecondary),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: widget.guestSearchCtrl,
                    decoration: InputDecoration(
                      hintText: 'Search guest by phone number...',
                      hintStyle: TextStyle(fontSize: 13, color: widget.textSecondary),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    keyboardType: TextInputType.phone,
                    onSubmitted: (_) => widget.onGuestSearch(),
                  ),
                ),
                AnimatedBuilder(
                  animation: _searchAnimController,
                  builder: (context, child) {
                    return widget.isSearchingGuest
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1D4ED8)),
                            ),
                          )
                        : widget.guestFound
                            ? const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 22)
                            : TextButton.icon(
                                onPressed: () => widget.onGuestSearch(),
                                icon: const Icon(Icons.person_search_rounded, size: 16),
                                label: const Text('Lookup'),
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFF1D4ED8),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                              );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildValidatedField(
            widget.nameCtrl,
            'Guest Name *',
            Icons.person_outline_rounded,
            validator: (v) => v?.trim().isEmpty == true ? 'Guest name is required' : null,
          ),
          const SizedBox(height: 10),
          _buildValidatedField(
            widget.phoneCtrl,
            'Phone Number *',
            Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: (v) {
              if (v?.trim().isEmpty == true) return 'Phone number is required';
              if (v!.replaceAll(' ', '').length < 10) return 'Enter valid 10-digit number';
              return null;
            },
          ),
          const SizedBox(height: 10),
          _buildValidatedField(
            widget.emailCtrl,
            'Email Address',
            Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v != null && v.isNotEmpty && !v.contains('@')) return 'Enter valid email';
              return null;
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: widget.idProof,
                  decoration: InputDecoration(
                    labelText: 'ID Proof *',
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    filled: true,
                    fillColor: widget.isDark ? const Color(0xFF334155) : Colors.white,
                  ),
                  items: const ['Aadhaar Card', 'Passport', 'Driving License']
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(e, style: TextStyle(fontSize: 12.5, color: widget.textPrimary)),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) widget.onIdProofChanged(v);
                  },
                  validator: (v) => v == null ? 'Select ID proof' : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildValidatedField(
                  widget.idNumCtrl,
                  'ID Number *',
                  Icons.badge_outlined,
                  validator: (v) => v?.trim().isEmpty == true ? 'ID number is required' : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildValidatedField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        prefixIcon: Icon(icon, size: 18, color: widget.textSecondary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF334155)
            : Colors.white,
        errorStyle: const TextStyle(fontSize: 11),
      ),
      style: TextStyle(fontSize: 13.5, color: widget.textPrimary),
    );
  }
}