/// Property Detail View Widget (Read-only)
library;

import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../../../shared/widgets/app_card.dart' show AppCard;
import '../models/hotel_property_model.dart';

class PropertyDetailView extends StatelessWidget {
  final HotelPropertyDetails property;
  final String? adminLoginId;
  final Color textPrimary;
  final Color textSecondary;
  final Color cardBg;
  final Color borderColor;

  const PropertyDetailView({
    super.key,
    required this.property,
    this.adminLoginId,
    required this.textPrimary,
    required this.textSecondary,
    required this.cardBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Read-only fields grouped in cards
        _DetailCard(
          title: 'Basic Information',
          icon: Icons.info_outline_rounded,
          fields: [
            _DetailRow(
                label: 'Property ID', value: property.id, monospace: true),
            _DetailRow(
                label: 'Tenant ID', value: property.tenantId, monospace: true),
            _DetailRow(label: 'Name', value: property.name),
            _DetailRow(
                label: 'Code',
                value: property.code.isEmpty ? '—' : property.code),
            _DetailRow(label: 'Address', value: property.address),
            _DetailRow(
                label: 'City',
                value: property.city.isEmpty ? '—' : property.city),
            _DetailRow(
                label: 'State',
                value: property.state.isEmpty ? '—' : property.state),
            if (property.adminLoginId != null)
              _DetailRow(
                  label: 'Admin Login ID',
                  value: property.adminLoginId!,
                  monospace: true),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: 'Contact & Tax',
          icon: Icons.contact_phone_outlined,
          fields: [
            _DetailRow(
                label: 'GSTIN',
                value: property.gstin.isEmpty ? '—' : property.gstin,
                monospace: true),
            _DetailRow(
                label: 'Phone',
                value: property.phone.isEmpty ? '—' : property.phone),
            _DetailRow(
                label: 'Email',
                value: property.email.isEmpty ? '—' : property.email),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: 'Check-in / Check-out Times',
          icon: Icons.access_time_rounded,
          fields: [
            _DetailRow(label: 'Check-in Time', value: property.checkInTime),
            _DetailRow(label: 'Check-out Time', value: property.checkOutTime),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: 'Status',
          icon: Icons.toggle_on_outlined,
          fields: [
            _DetailRow(
              label: 'Active',
              value: property.isActive ? 'Yes' : 'No',
              valueStyle: TextStyle(
                color: property.isActive
                    ? const Color(0xFF16A34A)
                    : const Color(0xFFEF4444),
                fontWeight: FontWeight.w600,
              ),
            ),
            if (property.createdAt != null)
              _DetailRow(
                  label: 'Created At',
                  value: _formatDateTime(property.createdAt!)),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: 'C-Form Configuration (JSON)',
          icon: Icons.description_outlined,
          fields: [
            _DetailRow(
              label: '',
              value: property.cformConfig.isEmpty
                  ? '{}'
                  : const JsonEncoder.withIndent('  ')
                      .convert(property.cformConfig),
              fullWidth: true,
              monospace: true,
              valueStyle: const TextStyle(fontSize: 11),
            ),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: 'Tax / GST Configuration (JSON)',
          icon: Icons.receipt_long_outlined,
          fields: [
            _DetailRow(
              label: '',
              value: property.taxConfig.isEmpty
                  ? '{}'
                  : const JsonEncoder.withIndent('  ')
                      .convert(property.taxConfig),
              fullWidth: true,
              monospace: true,
              valueStyle: const TextStyle(fontSize: 11),
            ),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: 'Cancellation Policy (JSON)',
          icon: Icons.rule_outlined,
          fields: [
            _DetailRow(
              label: '',
              value: property.cancellationPolicy.isEmpty
                  ? '{}'
                  : const JsonEncoder.withIndent('  ')
                      .convert(property.cancellationPolicy),
              fullWidth: true,
              monospace: true,
              valueStyle: const TextStyle(fontSize: 11),
            ),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: 'Buildings & Rooms Summary',
          icon: Icons.domain_rounded,
          fields: [
            _DetailRow(
                label: 'Total Buildings',
                value: property.buildingsCount.toString()),
            _DetailRow(
                label: 'Total Rooms', value: property.roomsCount.toString()),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
      ],
    );
  }

  String _formatDateTime(String iso) {
    try {
      return DateFormat('MMM d, yyyy • HH:mm').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }
}

class _DetailCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_DetailRow> fields;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _DetailCard({
    required this.title,
    required this.icon,
    required this.fields,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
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
          const SizedBox(height: 12),
          ...fields.map((f) => f),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool monospace;
  final bool fullWidth;
  final TextStyle? valueStyle;

  const _DetailRow({
    required this.label,
    required this.value,
    this.monospace = false,
    this.fullWidth = false,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSecondary = isDark ? Colors.white70 : const Color(0xFF64748B);

    if (fullWidth) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SelectableText(
          value,
          style: valueStyle ??
              TextStyle(
                fontSize: 12,
                color: textSecondary,
                fontFamily: monospace ? 'monospace' : null,
              ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty) ...[
            SizedBox(
              width: 160,
              child: Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      color: textSecondary,
                      fontWeight: FontWeight.w600)),
            ),
          ] else
            const SizedBox(width: 160),
          Expanded(
            child: SelectableText(
              value,
              style: valueStyle ??
                  TextStyle(
                    fontSize: 12,
                    color: textSecondary,
                    fontFamily: monospace ? 'monospace' : null,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
