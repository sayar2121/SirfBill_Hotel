/// Property Edit Form Widget
library;

import 'package:material_ui/material_ui.dart';
import '../../../shared/widgets/app_card.dart' show AppCard;

class PropertyEditForm extends StatelessWidget {
  final TextEditingController nameCtrl;
  final TextEditingController codeCtrl;
  final TextEditingController addressCtrl;
  final TextEditingController cityCtrl;
  final TextEditingController stateCtrl;
  final TextEditingController gstinCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController checkInCtrl;
  final TextEditingController checkOutCtrl;
  final TextEditingController cformConfigCtrl;
  final TextEditingController taxConfigCtrl;
  final TextEditingController cancellationPolicyCtrl;
  final bool isActive;
  final ValueChanged<bool> onActiveChanged;
  final VoidCallback onPickCheckIn;
  final VoidCallback onPickCheckOut;
  final bool isSaving;
  final Color textPrimary;
  final Color textSecondary;
  final Color inputBg;
  final Color borderColor;

  const PropertyEditForm({
    super.key,
    required this.nameCtrl,
    required this.codeCtrl,
    required this.addressCtrl,
    required this.cityCtrl,
    required this.stateCtrl,
    required this.gstinCtrl,
    required this.phoneCtrl,
    required this.emailCtrl,
    required this.checkInCtrl,
    required this.checkOutCtrl,
    required this.cformConfigCtrl,
    required this.taxConfigCtrl,
    required this.cancellationPolicyCtrl,
    required this.isActive,
    required this.onActiveChanged,
    required this.onPickCheckIn,
    required this.onPickCheckOut,
    required this.isSaving,
    required this.textPrimary,
    required this.textSecondary,
    required this.inputBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final timeRegex = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');

    return Column(
      children: [
        _SectionCard(
          title: 'Basic Information',
          icon: Icons.info_outline_rounded,
          children: [
            _FormField(
              label: 'Property Name *',
              controller: nameCtrl,
              hint: 'e.g., Grand Hotel',
              inputBg: inputBg,
              borderColor: borderColor,
              validator: (v) => v?.trim().isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            _FormField(
              label: 'Property Code',
              controller: codeCtrl,
              hint: 'e.g., GH01',
              inputBg: inputBg,
              borderColor: borderColor,
              maxLength: 50,
            ),
            const SizedBox(height: 12),
            _FormField(
              label: 'Address *',
              controller: addressCtrl,
              hint: 'Street address',
              inputBg: inputBg,
              borderColor: borderColor,
              maxLines: 2,
              validator: (v) => v?.trim().isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _FormField(
                    label: 'City',
                    controller: cityCtrl,
                    hint: 'e.g., Kolkata',
                    inputBg: inputBg,
                    borderColor: borderColor,
                    maxLength: 100,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _FormField(
                    label: 'State',
                    controller: stateCtrl,
                    hint: 'e.g., West Bengal',
                    inputBg: inputBg,
                    borderColor: borderColor,
                    maxLength: 100,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Contact & Tax',
          icon: Icons.contact_phone_outlined,
          children: [
            _FormField(
              label: 'GSTIN',
              controller: gstinCtrl,
              hint: '15-char GSTIN (max 20 chars)',
              inputBg: inputBg,
              borderColor: borderColor,
              maxLength: 20,
              helperText:
                  'Standard GSTIN is 15 characters. Max 20 enforced to prevent DB truncation.',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _FormField(
                    label: 'Phone',
                    controller: phoneCtrl,
                    hint: '+91 98765 43210',
                    inputBg: inputBg,
                    borderColor: borderColor,
                    maxLength: 30,
                    keyboardType: TextInputType.phone,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _FormField(
                    label: 'Email',
                    controller: emailCtrl,
                    hint: 'info@hotel.com',
                    inputBg: inputBg,
                    borderColor: borderColor,
                    maxLength: 150,
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Check-in / Check-out Times (24-hour HH:mm)',
          icon: Icons.access_time_rounded,
          children: [
            Row(
              children: [
                Expanded(
                  child: _TimeField(
                    label: 'Check-in Time *',
                    controller: checkInCtrl,
                    onTap: onPickCheckIn,
                    inputBg: inputBg,
                    borderColor: borderColor,
                    validator: (v) => timeRegex.hasMatch(v?.trim() ?? '')
                        ? null
                        : 'Use HH:mm format',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimeField(
                    label: 'Check-out Time *',
                    controller: checkOutCtrl,
                    onTap: onPickCheckOut,
                    inputBg: inputBg,
                    borderColor: borderColor,
                    validator: (v) => timeRegex.hasMatch(v?.trim() ?? '')
                        ? null
                        : 'Use HH:mm format',
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'C-Form Configuration (JSON)',
          icon: Icons.description_outlined,
          children: [
            _JsonTextField(
              label: 'C-Form Config',
              controller: cformConfigCtrl,
              inputBg: inputBg,
              borderColor: borderColor,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Tax / GST Configuration (JSON)',
          icon: Icons.receipt_long_outlined,
          children: [
            _JsonTextField(
              label: 'Tax Config',
              controller: taxConfigCtrl,
              inputBg: inputBg,
              borderColor: borderColor,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Cancellation Policy (JSON)',
          icon: Icons.rule_outlined,
          children: [
            _JsonTextField(
              label: 'Cancellation Policy',
              controller: cancellationPolicyCtrl,
              inputBg: inputBg,
              borderColor: borderColor,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Status',
          icon: Icons.toggle_on_outlined,
          children: [
            SwitchListTile(
              title: const Text('Property Active',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle:
                  const Text('Inactive properties are hidden from operations'),
              value: isActive,
              onChanged: onActiveChanged,
              activeThumbColor: const Color(0xFF16A34A),
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  const _SectionCard(
      {required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFF1D4ED8)),
              const SizedBox(width: 8),
              Text(title,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: textPrimary)),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final int? maxLength;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final String? helperText;
  final Color inputBg;
  final Color borderColor;

  const _FormField({
    required this.label,
    required this.controller,
    this.hint,
    this.maxLength,
    this.maxLines = 1,
    this.keyboardType,
    this.validator,
    this.helperText,
    required this.inputBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLength: maxLength,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            helperText: helperText,
            isDense: true,
            filled: true,
            fillColor: inputBg,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: borderColor)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: borderColor)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: Color(0xFF1D4ED8), width: 2)),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFEF4444))),
            counterText: '',
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ],
    );
  }
}

class _TimeField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final VoidCallback onTap;
  final String? Function(String?)? validator;
  final Color inputBg;
  final Color borderColor;

  const _TimeField({
    required this.label,
    required this.controller,
    required this.onTap,
    this.validator,
    required this.inputBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          readOnly: true,
          onTap: onTap,
          validator: validator,
          decoration: InputDecoration(
            hintText: 'HH:mm',
            suffixIcon: const Icon(Icons.access_time_rounded, size: 18),
            isDense: true,
            filled: true,
            fillColor: inputBg,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: borderColor)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: borderColor)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: Color(0xFF1D4ED8), width: 2)),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFEF4444))),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ],
    );
  }
}

class _JsonTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Color inputBg;
  final Color borderColor;

  const _JsonTextField({
    required this.label,
    required this.controller,
    required this.inputBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: 6,
          minLines: 4,
          decoration: InputDecoration(
            hintText: '{}',
            isDense: true,
            filled: true,
            fillColor: inputBg,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: borderColor)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: borderColor)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: Color(0xFF1D4ED8), width: 2)),
            contentPadding: const EdgeInsets.all(12),
          ),
          style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
        ),
      ],
    );
  }
}
