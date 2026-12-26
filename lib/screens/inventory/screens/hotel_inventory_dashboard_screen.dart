import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_inventory_provider.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/hotel_purchase_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../../../widgets/building_scope_filter.dart';

class HotelInventoryDashboardScreen extends ConsumerStatefulWidget {
  const HotelInventoryDashboardScreen({super.key});

  @override
  ConsumerState<HotelInventoryDashboardScreen> createState() =>
      _HotelInventoryDashboardScreenState();
}

class _HotelInventoryDashboardScreenState
    extends ConsumerState<HotelInventoryDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(hotelInventoryProvider.notifier).ensureLoaded();
      ref.read(hotelPurchaseProvider.notifier).ensureLoaded();
    });
  }

  void _refresh() {
    ref.read(hotelInventoryProvider.notifier).loadAll();
    ref.read(hotelPurchaseProvider.notifier).loadAll();
  }

  @override
  Widget build(BuildContext context) {
    final propCtx = ref.watch(hotelPropertyContextProvider);
    final inv = ref.watch(hotelInventoryProvider);
    final pur = ref.watch(hotelPurchaseProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final loading = (inv.loading && !inv.initialized) || (pur.loading && !pur.initialized);

    final pendingReqs = pur.requisitions.where((r) => r.status.toLowerCase() == 'pending').toList();

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Inventory & Purchase Dashboard', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
                      Text('Multi-store stock valuation, low stock alerts, requisitions & vendor payables', style: TextStyle(fontSize: 12, color: textSecondary)),
                    ],
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    BuildingScopeFilter(
                      propCtx: propCtx,
                      selectedBuildingId: inv.selectedBuildingId,
                      onChanged: (bid) {
                        ref.read(hotelInventoryProvider.notifier).setBuilding(bid);
                        ref.read(hotelPurchaseProvider.notifier).setBuilding(bid);
                      },
                      width: 185,
                    ),
                    OutlinedButton.icon(
                      onPressed: (inv.loading || pur.loading) ? null : _refresh,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('Refresh'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (loading)
              const Column(
                children: [
                  AppKpiStripSkeleton(count: 8),
                  SizedBox(height: 18),
                  AppDashboardSectionsSkeleton(),
                ],
              )
            else ...[
              LayoutBuilder(
                builder: (_, c) {
                  final cols = c.maxWidth >= 900 ? 4 : (c.maxWidth >= 460 ? 2 : 1);
                  final w = (c.maxWidth - 12 * (cols - 1)) / cols;
                  final kpis = [
                    ('Total Items', '${inv.stats.totalItems}', Icons.inventory_2_rounded, const Color(0xFF1D4ED8)),
                    ('Active Stores', '${inv.stats.activeStores}', Icons.store_rounded, const Color(0xFF0F766E)),
                    ('Low Stock Alerts', '${inv.stats.lowStockAlerts}', Icons.warning_amber_rounded, const Color(0xFFD97706)),
                    ('Expiring Soon', '${inv.stats.expiringSoonCount}', Icons.event_busy_rounded, const Color(0xFFDC2626)),
                    ('Stock Valuation', '₹${inv.stats.totalValuation.toStringAsFixed(0)}', Icons.currency_rupee_rounded, const Color(0xFF7C3AED)),
                    ('Active Vendors', '${pur.vendors.length}', Icons.storefront_outlined, const Color(0xFF0284C7)),
                    ('Pending POs / GRNs', '${pur.analytics.pendingPos} / ${pur.analytics.pendingGrns}', Icons.shopping_cart_checkout_rounded, const Color(0xFF0F766E)),
                    ('Total Payables', '₹${pur.analytics.totalPayables.toStringAsFixed(0)}', Icons.account_balance_wallet_outlined, const Color(0xFFDC2626)),
                  ];
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: kpis
                        .map((k) => SizedBox(
                              width: w,
                              child: _kpiCard(k.$1, k.$2, k.$3, k.$4, cardBg, border, textPrimary, textSecondary, isDark),
                            ))
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 18),
              if (inv.valuation.byStore.isNotEmpty) ...[
                Text('Store-Wise Stock Valuation', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textPrimary)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: inv.valuation.byStore.map((s) {
                    return Container(
                      width: 220,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${s['store_name'] ?? 'Store'}', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: textPrimary)),
                          const SizedBox(height: 4),
                          Text('${s['item_count'] ?? 0} item(s)', style: TextStyle(fontSize: 12, color: textSecondary)),
                          Text('₹${((s['valuation'] as num?) ?? 0).toStringAsFixed(0)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F766E))),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
              ],
              LayoutBuilder(
                builder: (_, c) {
                  final wide = c.maxWidth >= 820;
                  final lowCard = _sectionCard(
                    'Low Stock Alerts (${inv.lowStockAlerts.length})',
                    inv.lowStockAlerts.isEmpty
                        ? [Text('All items are above minimum stock levels.', style: TextStyle(fontSize: 12.5, color: textSecondary))]
                        : inv.lowStockAlerts.map((e) => _listRow(e.name, '${e.storeName} • ${e.currentStock.toStringAsFixed(0)} / ${e.minStock.toStringAsFixed(0)} ${e.unit}', e.status, const Color(0xFFD97706), textPrimary, textSecondary, border)).toList(),
                    cardBg,
                    border,
                    textPrimary,
                  );
                  final reqCard = _sectionCard(
                    'Pending Requisitions & Open POs (${pendingReqs.length} / ${pur.orders.length})',
                    pur.orders.isEmpty && pendingReqs.isEmpty
                        ? [Text('No open requisitions or purchase orders.', style: TextStyle(fontSize: 12.5, color: textSecondary))]
                        : [
                            ...pendingReqs.map((r) => _listRow('${r.reqCode.isNotEmpty ? r.reqCode : 'REQ'} • ${r.department}', '${r.items.length} item(s) • Priority: ${r.priority}', r.status, const Color(0xFFD97706), textPrimary, textSecondary, border)),
                            ...pur.orders.map((o) {
                              final vName = o.vendorName.isNotEmpty ? o.vendorName : (pur.vendors.where((v) => v.id == o.vendorId).firstOrNull?.name ?? 'Vendor');
                              return _listRow('${o.poNumber} • $vName', '₹${o.totalAmount.toStringAsFixed(0)} • ${o.orderDate}', o.status, const Color(0xFF2563EB), textPrimary, textSecondary, border);
                            }),
                          ],
                    cardBg,
                    border,
                    textPrimary,
                  );
                  if (!wide) return Column(children: [lowCard, const SizedBox(height: 14), reqCard]);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Expanded(child: lowCard), const SizedBox(width: 14), Expanded(child: reqCard)],
                  );
                },
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (_, c) {
                  final wide = c.maxWidth >= 820;
                  final moveCard = _sectionCard(
                    'Recent Stock Movements (${inv.movements.length})',
                    inv.movements.isEmpty
                        ? [Text('No stock movements recorded yet.', style: TextStyle(fontSize: 12.5, color: textSecondary))]
                        : inv.movements.map((m) {
                            final mType = (m['movement_type'] ?? m['type'] ?? (((m['quantity'] as num?) ?? 0) >= 0 ? 'IN' : 'OUT')).toString();
                            final isIn = mType.toUpperCase() == 'IN' || ((m['quantity'] as num?) ?? 0) >= 0;
                            final itemName = (m['item_name'] ?? inv.items.where((i) => i.id == m['item_id']?.toString()).firstOrNull?.name ?? 'Item').toString();
                            final storeName = (m['store_name'] ?? inv.stores.where((s) => s.id == m['store_id']?.toString()).firstOrNull?.name ?? '').toString();
                            return _listRow(
                              '$itemName (${m['quantity'] ?? 0})',
                              '${m['department'] ?? storeName} • ${(m['created_at'] ?? '').toString().split('T').first}',
                              mType,
                              isIn ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                              textPrimary,
                              textSecondary,
                              border,
                            );
                          }).toList(),
                    cardBg,
                    border,
                    textPrimary,
                  );
                  final vendorCard = _sectionCard(
                    'Vendor Outstanding (${pur.outstanding.length})',
                    pur.outstanding.isEmpty
                        ? [Text('No vendor balances yet.', style: TextStyle(fontSize: 12.5, color: textSecondary))]
                        : pur.outstanding.map((v) => _listRow(
                              '${v['name'] ?? 'Vendor'} (${v['vendor_code'] ?? ''})',
                              'Phone: ${v['phone'] ?? '-'}',
                              '₹${((v['outstanding_balance'] as num?) ?? 0).toStringAsFixed(0)}',
                              const Color(0xFF7C3AED),
                              textPrimary,
                              textSecondary,
                              border,
                            )).toList(),
                    cardBg,
                    border,
                    textPrimary,
                  );
                  if (!wide) return Column(children: [moveCard, const SizedBox(height: 14), vendorCard]);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Expanded(child: moveCard), const SizedBox(width: 14), Expanded(child: vendorCard)],
                  );
                },
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (_, c) {
                  final wide = c.maxWidth >= 820;
                  final transferCard = _sectionCard(
                    'Stock Transfers & Requests (${inv.transfers.length})',
                    inv.transfers.isEmpty
                        ? [Text('No stock transfers or requests yet.', style: TextStyle(fontSize: 12.5, color: textSecondary))]
                        : inv.transfers.map((t) {
                            final st = (t['status'] ?? 'Initiated').toString();
                            final stColor = st.toLowerCase() == 'received'
                                ? const Color(0xFF16A34A)
                                : (st.toLowerCase() == 'rejected' ? const Color(0xFFDC2626) : const Color(0xFFD97706));
                            final from = (t['from_building_name'] ?? t['from_store_name'] ?? '-').toString();
                            final to = (t['to_building_name'] ?? t['to_store_name'] ?? '-').toString();
                            return _listRow(
                              '${t['item_name'] ?? 'Item'} × ${t['quantity'] ?? 0}',
                              '$from → $to • ${(t['created_at'] ?? '').toString().split('T').first}',
                              st,
                              stColor,
                              textPrimary,
                              textSecondary,
                              border,
                            );
                          }).toList(),
                    cardBg,
                    border,
                    textPrimary,
                  );
                  final consCard = _sectionCard(
                    'Dept Consumption & Batches (${inv.consumption.length} / ${inv.batches.length})',
                    inv.consumption.isEmpty && inv.batches.isEmpty
                        ? [Text('No consumption or batch records yet.', style: TextStyle(fontSize: 12.5, color: textSecondary))]
                        : [
                            ...inv.consumption.map((x) => _listRow(
                                  '${x['item_name'] ?? 'Item'} × ${x['quantity'] ?? 0}',
                                  'Dept: ${x['department'] ?? '-'} • ${(x['created_at'] ?? '').toString().split('T').first}',
                                  'Consumed',
                                  const Color(0xFF0284C7),
                                  textPrimary,
                                  textSecondary,
                                  border,
                                )),
                            ...inv.batches.map((b) => _listRow(
                                  '${b['item_name'] ?? 'Item'} • Batch ${b['batch_number'] ?? '-'}',
                                  'Qty: ${b['quantity'] ?? 0} • Exp: ${b['expiry_date'] ?? 'N/A'}',
                                  'Batch',
                                  const Color(0xFF7C3AED),
                                  textPrimary,
                                  textSecondary,
                                  border,
                                )),
                          ],
                    cardBg,
                    border,
                    textPrimary,
                  );
                  if (!wide) return Column(children: [transferCard, const SizedBox(height: 14), consCard]);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Expanded(child: transferCard), const SizedBox(width: 14), Expanded(child: consCard)],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _kpiCard(String label, String value, IconData icon, Color color, Color cardBg, Color border, Color textPrimary, Color textSecondary, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: isDark ? 0.3 : 0.2)),
        gradient: isDark ? null : LinearGradient(colors: [Colors.white, color.withValues(alpha: 0.06)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 19, backgroundColor: color.withValues(alpha: 0.12), child: Icon(icon, color: color, size: 19)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: textSecondary)),
                Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(String title, List<Widget> rows, Color cardBg, Color border, Color textPrimary) => Container(
        width: double.infinity,
        height: 500,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: textPrimary)),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: rows,
              ),
            ),
          ],
        ),
      );

  Widget _listRow(String title, String sub, String badge, Color badgeColor, Color textPrimary, Color textSecondary, Color border) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: border)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textPrimary)),
                  Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: badgeColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
              child: Text(badge, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: badgeColor)),
            ),
          ],
        ),
      );
}
