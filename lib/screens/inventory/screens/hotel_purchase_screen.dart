import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_inventory_provider.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/hotel_purchase_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../../../widgets/building_scope_filter.dart';
import '../widgets/hotel_purchase_dialogs.dart';
import '../widgets/hotel_purchase_tab_views.dart';

class HotelPurchaseScreen extends ConsumerStatefulWidget {
  const HotelPurchaseScreen({super.key});

  @override
  ConsumerState<HotelPurchaseScreen> createState() => _HotelPurchaseScreenState();
}

class _HotelPurchaseScreenState extends ConsumerState<HotelPurchaseScreen> {
  int _activeTab = 0;
  static const _workflow = ['Requisition', 'Approval', 'Purchase Order', 'GRN', 'Invoice', 'Payment'];
  static const _tabs = [
    'Vendors',
    'Requisitions',
    'Purchase Orders',
    'GRN',
    'Purchase Invoices',
    'Supplier Payments',
    'Purchase Returns',
    'Vendor Ledger',
    'Purchase Analytics',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(hotelPurchaseProvider.notifier).ensureLoaded();
      ref.read(hotelInventoryProvider.notifier).ensureLoaded();
    });
  }

  void _refreshBoth() {
    ref.read(hotelPurchaseProvider.notifier).loadAll();
    ref.read(hotelInventoryProvider.notifier).loadAll();
  }

  @override
  Widget build(BuildContext context) {
    final propCtx = ref.watch(hotelPropertyContextProvider);
    final pState = ref.watch(hotelPurchaseProvider);
    final invState = ref.watch(hotelInventoryProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    final kpis = [
      ('Active Vendors', '${pState.vendors.length}', Icons.storefront_outlined, const Color(0xFF1D4ED8)),
      ('Pending POs', '${pState.analytics.pendingPos}', Icons.shopping_cart_checkout_rounded, const Color(0xFFD97706)),
      ('Pending GRNs', '${pState.analytics.pendingGrns}', Icons.inventory_outlined, const Color(0xFF0F766E)),
      ('Total Payables', '₹${pState.analytics.totalPayables.toStringAsFixed(0)}', Icons.account_balance_wallet_outlined, const Color(0xFFDC2626)),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFF0F766E).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.local_shipping_rounded, size: 22, color: Color(0xFF0F766E)),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Purchase & Vendor Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('Requisitions, approvals, POs, GRN stock-in, invoices & vendor ledgers', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    ],
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  BuildingScopeFilter(
                    propCtx: propCtx,
                    selectedBuildingId: pState.selectedBuildingId,
                    onChanged: ref.read(hotelPurchaseProvider.notifier).setBuilding,
                    width: 185,
                  ),
                  OutlinedButton.icon(onPressed: pState.loading ? null : _refreshBoth, icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Refresh')),
                  ElevatedButton.icon(
                    onPressed: () => HotelPurchaseDialogs.showRequisitionDialog(context, propertyId: propCtx.propertyId, inv: invState, onSaved: _refreshBoth),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('New Requisition'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (_, c) {
              final cols = c.maxWidth >= 900 ? 4 : (c.maxWidth >= 460 ? 2 : 1);
              final w = (c.maxWidth - 12 * (cols - 1)) / cols;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: kpis.map((k) => SizedBox(
                      width: w,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: k.$4.withValues(alpha: isDark ? 0.3 : 0.18)),
                          gradient: isDark ? null : LinearGradient(colors: [Colors.white, k.$4.withValues(alpha: 0.07)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(radius: 19, backgroundColor: k.$4.withValues(alpha: 0.12), child: Icon(k.$3, color: k.$4, size: 19)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(k.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                                  Text(k.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )).toList(),
              );
            },
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Workflow:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                ..._workflow.map((w) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(color: const Color(0xFF0F766E).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                          child: Text(w, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF0F766E))),
                        ),
                        if (w != 'Payment') const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.arrow_forward_rounded, size: 13, color: Color(0xFF94A3B8))),
                      ],
                    )),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List.generate(_tabs.length, (i) => ChoiceChip(
              label: Text(_tabs[i], style: TextStyle(fontSize: 11.5, color: _activeTab == i ? Colors.white : null)),
              selected: _activeTab == i,
              selectedColor: const Color(0xFF0F172A),
              onSelected: (_) => setState(() => _activeTab = i),
            )),
          ),
          if (pState.error != null) ...[
            const SizedBox(height: 12),
            Text(pState.error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 13)),
          ],
          const SizedBox(height: 14),
          if (pState.loading && !pState.initialized)
            const AppTableSkeleton(rows: 6, columns: 6)
          else
            HotelPurchaseTabViews(
              activeTab: _activeTab,
              propertyId: propCtx.propertyId,
              state: pState,
              invState: invState,
              isDark: isDark,
              cardBg: cardBg,
              borderColor: borderColor,
              onRefresh: _refreshBoth,
            ),
        ],
      ),
    );
  }
}
