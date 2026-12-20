part of 'hotel_property_details_screen.dart';

class _LoadingScreen extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;
  const _LoadingScreen({required this.cardBg, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor)),
        child: const Column(mainAxisSize: MainAxisSize.min, children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading properties…',
              style: TextStyle(color: Color(0xFF64748B))),
        ]),
      ),
    );
  }
}

class _LoadingDetails extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;
  const _LoadingDetails({required this.cardBg, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor)),
        child: const Column(mainAxisSize: MainAxisSize.min, children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading property details…',
              style: TextStyle(color: Color(0xFF64748B))),
        ]),
      ),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  const _ErrorScreen({
    required this.error,
    required this.onRetry,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.error_outline_rounded,
              size: 48, color: Color(0xFFEF4444)),
          const SizedBox(height: 12),
          Text('Error',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: textPrimary)),
          const SizedBox(height: 8),
          Text(error,
              style: TextStyle(color: textSecondary),
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          AppButton(
            type: ButtonType.primary,
            onPressed: onRetry,
            label: 'Retry',
            icon: Icons.refresh_rounded,
          ),
        ]),
      ),
    );
  }
}

class _PropertyStatusChip extends StatelessWidget {
  final bool isActive;
  const _PropertyStatusChip({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (isActive ? const Color(0xFF16A34A) : const Color(0xFFEF4444))
            .withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: isActive ? const Color(0xFF16A34A) : const Color(0xFFEF4444),
        ),
      ),
    );
  }
}

class _PropertyBasicInfo extends StatelessWidget {
  final HotelPropertyDetails property;
  final Color textSecondary;
  const _PropertyBasicInfo(
      {required this.property, required this.textSecondary});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 24,
      runSpacing: 8,
      children: [
        if (property.code.isNotEmpty)
          _InfoChip(
              label: 'Code',
              value: property.code,
              textSecondary: textSecondary),
        if (property.adminLoginId != null)
          _InfoChip(
              label: 'Admin Login',
              value: property.adminLoginId!,
              textSecondary: textSecondary),
        _InfoChip(
            label: 'Buildings',
            value: property.buildingsCount.toString(),
            textSecondary: textSecondary),
        _InfoChip(
            label: 'Rooms',
            value: property.roomsCount.toString(),
            textSecondary: textSecondary),
        if (property.createdAt != null)
          _InfoChip(
              label: 'Created',
              value: _formatDate(property.createdAt!),
              textSecondary: textSecondary),
      ],
    );
  }

  String _formatDate(String iso) {
    try {
      return DateFormat('MMM d, yyyy').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  final Color textSecondary;
  const _InfoChip(
      {required this.label, required this.value, required this.textSecondary});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label: ',
            style: TextStyle(
                fontSize: 12,
                color: textSecondary,
                fontWeight: FontWeight.w600)),
        Text(value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
