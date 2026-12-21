import 'package:material_ui/material_ui.dart';
import '../models/inventory_models.dart';
import '../models/stock_transfer_models.dart';

class InventoryAlertBanners extends StatelessWidget {
  final List<Ingredient> lowStockItems;
  final List<StockTransferHeader> incomingTransfers;
  final List<StockTransferHeader> outboundVariances;
  final VoidCallback onOpenLowStock;
  final VoidCallback onReceiveTransfer;
  final VoidCallback onViewTransfer;
  final bool isDark;

  const InventoryAlertBanners({
    super.key,
    required this.lowStockItems,
    required this.incomingTransfers,
    required this.outboundVariances,
    required this.onOpenLowStock,
    required this.onReceiveTransfer,
    required this.onViewTransfer,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (incomingTransfers.isNotEmpty)
          _IncomingTransferBanner(
            transfer: incomingTransfers.first,
            onReceive: onReceiveTransfer,
            isDark: isDark,
          ),
        if (outboundVariances.isNotEmpty)
          _VarianceAlertBanner(
            transfer: outboundVariances.first,
            onView: onViewTransfer,
            isDark: isDark,
          ),
        if (lowStockItems.isNotEmpty)
          _LowStockAlertBanner(
            lowStockItems: lowStockItems,
            onOpen: onOpenLowStock,
            isDark: isDark,
          ),
      ],
    );
  }
}

class _LowStockAlertBanner extends StatelessWidget {
  final List<Ingredient> lowStockItems;
  final VoidCallback onOpen;
  final bool isDark;

  const _LowStockAlertBanner({required this.lowStockItems, required this.onOpen, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final count = lowStockItems.length;
    final itemNames = lowStockItems.map((e) => e.name).take(3).join(', ');
    final suffix = count > 3 ? ' +${count - 3} more' : '';

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF7F1D1D).withValues(alpha: 0.35) : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: const Color(0xFFEF4444), borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Critical Par Alert: $count item${count > 1 ? 's' : ''} ($itemNames$suffix) below minimum threshold.',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: isDark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            onPressed: onOpen,
            icon: const Icon(Icons.shopping_cart_checkout, size: 14),
            label: const Text('Review & Reorder'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _VarianceAlertBanner extends StatelessWidget {
  final StockTransferHeader transfer;
  final VoidCallback onView;
  final bool isDark;

  const _VarianceAlertBanner({required this.transfer, required this.onView, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final lossCount = transfer.varianceItems.length;
    final totalLossVal = transfer.varianceItems.fold<double>(0.0, (sum, i) => sum + (i.quantityVariance * i.unitCost));

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF7C2D12).withValues(alpha: 0.35) : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.6), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: const Color(0xFFF59E0B), borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.report_problem_rounded, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Discrepancy Alert: Transfer ${transfer.transferNumber} received at ${transfer.toOutletName} with $lossCount short item(s) (Shortage Value: ₹${totalLossVal.toStringAsFixed(2)}).',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: isDark ? const Color(0xFFFDE68A) : const Color(0xFFB45309)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            onPressed: onView,
            icon: const Icon(Icons.receipt_long_rounded, size: 14),
            label: const Text('View Challan & Variance'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD97706),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _IncomingTransferBanner extends StatelessWidget {
  final StockTransferHeader transfer;
  final VoidCallback onReceive;
  final bool isDark;

  const _IncomingTransferBanner({required this.transfer, required this.onReceive, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E3A8A).withValues(alpha: 0.35) : const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.5), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: const Color(0xFF3B82F6), borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.local_shipping_rounded, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Incoming Delivery: Transfer ${transfer.transferNumber} from ${transfer.fromOutletName} is In-Transit (${transfer.vehicleNumber.isNotEmpty ? transfer.vehicleNumber : "Delivery Van"}) • ${transfer.totalItems} commodity line(s).',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E40AF)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            onPressed: onReceive,
            icon: const Icon(Icons.check_circle_outline_rounded, size: 14),
            label: const Text('Receive & Reconcile'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}