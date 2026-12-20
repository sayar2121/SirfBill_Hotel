part of 'hotel_guest_management_screen.dart';

class _GuestCard extends StatelessWidget {
  final HotelGuest guest;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onTap;

  const _GuestCard({
    required this.guest,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor)),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
              child: Text(
                guest.fullName.isNotEmpty
                    ? guest.fullName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1D4ED8)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(guest.fullName,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: textPrimary)),
                      const SizedBox(width: 8),
                      if (guest.category != 'Regular')
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: guest.category == 'VIP'
                                ? const Color(0xFF7C3AED)
                                : const Color(0xFF16A34A),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(guest.category,
                              style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(guest.phone,
                      style: TextStyle(fontSize: 12, color: textSecondary)),
                  if (guest.email != null)
                    Text(guest.email!,
                        style: TextStyle(fontSize: 12, color: textSecondary)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('Code: ${guest.guestCode}',
                          style: TextStyle(fontSize: 11, color: textSecondary)),
                      const SizedBox(width: 12),
                      Text('₹${guest.totalSpending.toStringAsFixed(0)} spent',
                          style: TextStyle(fontSize: 11, color: textSecondary)),
                      if (guest.loyaltyPoints > 0) ...[
                        const SizedBox(width: 12),
                        Row(
                          children: [
                            Icon(Icons.stars_rounded,
                                size: 12, color: Colors.amber[700]),
                            const SizedBox(width: 4),
                            Text('${guest.loyaltyPoints} pts',
                                style: TextStyle(
                                    fontSize: 11, color: Colors.amber[700])),
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _ErrorView({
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
            ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
