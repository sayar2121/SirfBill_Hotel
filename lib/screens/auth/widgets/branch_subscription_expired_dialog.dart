import 'package:material_ui/material_ui.dart';

class BranchSubscriptionExpiredDialog {
  static Future<void> show(
    BuildContext context, {
    String? outletId,
    String? outletName,
    required String message,
    VoidCallback? onRenewed,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706)),
            SizedBox(width: 8),
            Text('Subscription Expired'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (outletName != null && outletName.isNotEmpty)
              Text(
                outletName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 6),
            Text(message),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          if (onRenewed != null)
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                onRenewed();
              },
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }
}
