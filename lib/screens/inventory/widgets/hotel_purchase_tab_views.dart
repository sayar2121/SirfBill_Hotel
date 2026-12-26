import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../config/api_constants.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../../../notifiers/hotel_purchase_notifier.dart';
import '../services/hotel_purchase_service.dart';
import 'hotel_inventory_dialogs.dart';
import 'hotel_purchase_detail_panels.dart';
import 'hotel_purchase_dialogs.dart';

class HotelPurchaseTabViews extends StatelessWidget {
  final int activeTab;
  final String propertyId;
  final HotelPurchaseState state;
  final HotelInventoryState invState;
  final bool isDark;
  final Color cardBg;
  final Color borderColor;
  final VoidCallback onRefresh;

  const HotelPurchaseTabViews({
    super.key,
    required this.activeTab,
    required this.propertyId,
    required this.state,
    required this.invState,
    required this.isDark,
    required this.cardBg,
    required this.borderColor,
    required this.onRefresh,
  });

  Widget _shell({required String title, Widget? trailing, required List<DataColumn> columns, required List<DataRow> rows, String empty = 'No records found.'}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Expanded(child: Text(title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700))), if (trailing != null) trailing]),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 28), child: Center(child: Text(empty)))
          else
            LayoutBuilder(
              builder: (_, c) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: c.maxWidth),
                  child: DataTable(
                    showCheckboxColumn: false,
                    headingRowColor: WidgetStateProperty.all(isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                    columns: columns,
                    rows: rows,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _badge(String t, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
        child: Text(t, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c)),
      );

  Color _statusColor(String s) {
    final l = s.toLowerCase();
    if (l.contains('reject') || l.contains('cancel') || l.contains('unpaid')) return const Color(0xFFDC2626);
    if (l.contains('approv') || l.contains('paid') || l.contains('receiv')) return const Color(0xFF16A34A);
    if (l.contains('partial') || l.contains('pending')) return const Color(0xFFD97706);
    return const Color(0xFF2563EB);
  }

  @override
  Widget build(BuildContext context) {
    return switch (activeTab) {
      0 => _buildVendors(context),
      1 => _buildRequisitions(context),
      2 => _buildOrders(context),
      3 => _buildGrns(context),
      4 => _buildInvoices(context),
      5 => _buildMapTab('Supplier Payments (${state.payments.length})', state.payments, ['payment_date', 'vendor_name', 'amount', 'payment_mode', 'reference_no']),
      6 => _buildReturns(context),
      7 => _buildOutstanding(context),
      8 => _buildAnalytics(),
      _ => _buildVendors(context),
    };
  }

  Widget _buildVendors(BuildContext context) => _shell(
        title: 'Registered Vendors (${state.vendors.length})',
        trailing: ElevatedButton.icon(
          onPressed: () => HotelPurchaseDialogs.showVendorDialog(context, propertyId: propertyId, onSaved: onRefresh),
          icon: const Icon(Icons.add_rounded, size: 16),
          label: const Text('Register Vendor'),
        ),
        columns: const [DataColumn(label: Text('CODE')), DataColumn(label: Text('VENDOR')), DataColumn(label: Text('PHONE')), DataColumn(label: Text('GSTIN')), DataColumn(label: Text('CATEGORY')), DataColumn(label: Text('OUTSTANDING')), DataColumn(label: Text('ACTIONS'))],
        rows: state.vendors.map((v) => DataRow(
              onSelectChanged: (_) => showVendorDetailPanel(context, vendor: v, propertyId: propertyId, onMutated: onRefresh),
              cells: [
                DataCell(Text(v.vendorCode, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
                DataCell(Text(v.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                DataCell(Text(v.phone)),
                DataCell(Text(v.gstin.isEmpty ? '-' : v.gstin)),
                DataCell(Text(v.category.isEmpty ? '-' : v.category)),
                DataCell(Text('₹${v.outstandingBalance.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.w700, color: v.outstandingBalance > 0 ? const Color(0xFFDC2626) : const Color(0xFF16A34A)))),
                DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                  TextButton(onPressed: () => HotelPurchaseDialogs.showVendorLedgerDialog(context, vendorId: v.id, propertyId: propertyId), child: const Text('Ledger', style: TextStyle(fontSize: 11.5))),
                  IconButton(icon: const Icon(Icons.edit_outlined, size: 17), onPressed: () => HotelPurchaseDialogs.showVendorDialog(context, propertyId: propertyId, existing: v, onSaved: onRefresh)),
                ])),
              ],
            )).toList(),
      );

  Widget _buildRequisitions(BuildContext context) => _shell(
        title: 'Purchase Requisitions (${state.requisitions.length})',
        trailing: ElevatedButton.icon(
          onPressed: () => HotelPurchaseDialogs.showRequisitionDialog(context, propertyId: propertyId, inv: invState, onSaved: onRefresh),
          icon: const Icon(Icons.add_rounded, size: 16),
          label: const Text('New Requisition'),
        ),
        columns: const [DataColumn(label: Text('REQ CODE')), DataColumn(label: Text('DEPT')), DataColumn(label: Text('PRIORITY')), DataColumn(label: Text('ITEMS')), DataColumn(label: Text('STATUS')), DataColumn(label: Text('WORKFLOW ACTION'))],
        rows: state.requisitions.map((r) {
          final st = r.status.toLowerCase();
          return DataRow(cells: [
            DataCell(Text(r.reqCode.isNotEmpty ? r.reqCode : r.createdAt, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
            DataCell(Text(r.department)),
            DataCell(_badge(r.priority, _statusColor(r.priority))),
            DataCell(Text('${r.items.length} item(s)')),
            DataCell(_badge(r.status, _statusColor(r.status))),
            DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
              if (st == 'pending') ...[
                ElevatedButton(onPressed: () async { await HotelPurchaseService.decideRequisition(r.id, 'Approved'); onRefresh(); }, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white), child: const Text('Approve', style: TextStyle(fontSize: 11))),
                const SizedBox(width: 6),
                OutlinedButton(onPressed: () async { await HotelPurchaseService.decideRequisition(r.id, 'Rejected'); onRefresh(); }, child: const Text('Reject', style: TextStyle(fontSize: 11))),
              ] else if (st == 'approved')
                ElevatedButton(onPressed: () => HotelPurchaseDialogs.showOrderDialog(context, propertyId: propertyId, state: state, inv: invState, fromReq: r, onSaved: onRefresh), child: const Text('Convert to PO', style: TextStyle(fontSize: 11))),
            ])),
          ]);
        }).toList(),
      );

  Widget _buildOrders(BuildContext context) => _shell(
        title: 'Purchase Orders (${state.orders.length})',
        trailing: ElevatedButton.icon(
          onPressed: () => HotelPurchaseDialogs.showOrderDialog(context, propertyId: propertyId, state: state, inv: invState, onSaved: onRefresh),
          icon: const Icon(Icons.add_rounded, size: 16),
          label: const Text('Create PO'),
        ),
        columns: const [DataColumn(label: Text('PO NUMBER')), DataColumn(label: Text('VENDOR')), DataColumn(label: Text('DATE')), DataColumn(label: Text('TOTAL')), DataColumn(label: Text('STATUS')), DataColumn(label: Text('ACTION'))],
        rows: state.orders.map((po) {
              final vName = po.vendorName.isNotEmpty ? po.vendorName : (state.vendors.where((v) => v.id == po.vendorId).firstOrNull?.name ?? '-');
              return DataRow(cells: [
              DataCell(Text(po.poNumber, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
              DataCell(Text(vName)),
              DataCell(Text(po.orderDate)),
              DataCell(Text('₹${po.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700))),
              DataCell(_badge(po.status, _statusColor(po.status))),
              DataCell(Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Download / Share PO PDF',
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 18, color: Color(0xFF1D4ED8)),
                    onPressed: () async {
                      try {
                        final bytes = await HotelPurchaseService.downloadOrderPdfBytes(po.id);
                        await Printing.sharePdf(bytes: bytes, filename: '${po.poNumber}.pdf');
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(HotelPurchaseService.extractError(e))));
                        }
                      }
                    },
                  ),
                  IconButton(
                    tooltip: po.emailSent ? 'Resend PO Email' : 'Email PO to Vendor',
                    icon: Icon(po.emailSent ? Icons.mark_email_read_outlined : Icons.email_outlined, size: 18, color: po.emailSent ? const Color(0xFF16A34A) : const Color(0xFF475569)),
                    onPressed: () async {
                      try {
                        await HotelPurchaseService.sendOrderEmail(po.id);
                        onRefresh();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('PO ${po.poNumber} emailed to vendor.')));
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(HotelPurchaseService.extractError(e))));
                        }
                      }
                    },
                  ),
                  if (po.status.toLowerCase() != 'received' && po.status.toLowerCase() != 'cancelled')
                    ElevatedButton(
                      onPressed: () => HotelPurchaseDialogs.showGrnDialog(context, propertyId: propertyId, state: state, inv: invState, fromPo: po, onSaved: onRefresh),
                      child: const Text('Receive GRN', style: TextStyle(fontSize: 11)),
                    )
                  else
                    const Text('Completed', style: TextStyle(fontSize: 11.5, color: Color(0xFF16A34A))),
                ],
              )),
            ]);
            }).toList(),
      );

  Widget _buildGrns(BuildContext context) => _shell(
        title: 'Goods Received Notes (${state.grns.length})',
        trailing: ElevatedButton.icon(
          onPressed: () => HotelPurchaseDialogs.showGrnDialog(context, propertyId: propertyId, state: state, inv: invState, onSaved: onRefresh),
          icon: const Icon(Icons.add_rounded, size: 16),
          label: const Text('New GRN'),
        ),
        columns: const [
          DataColumn(label: Text('GRN #')),
          DataColumn(label: Text('VENDOR')),
          DataColumn(label: Text('INVOICE #')),
          DataColumn(label: Text('GSTIN')),
          DataColumn(label: Text('GST AMT')),
          DataColumn(label: Text('TOTAL')),
          DataColumn(label: Text('DATE')),
          DataColumn(label: Text('INVOICE FILE')),
        ],
        rows: state.grns.map((g) {
          final invNo = (g['invoice_number'] ?? g['invoice_ref'] ?? '-').toString();
          final vName = _resolveMapValue(g, 'vendor_name');
          final sName = _resolveMapValue(g, 'store_name');
          final fileUrl = (g['invoice_file_url'] ?? '').toString();
          final fullUrl = fileUrl.isEmpty ? '' : (fileUrl.startsWith('http') ? fileUrl : '${ApiConstants.baseUrl}$fileUrl');
          return DataRow(
            onSelectChanged: (_) => showGrnDetailPanel(context, grn: g, vendorName: vName, storeName: sName),
            cells: [
              DataCell(Text((g['grn_number'] ?? '-').toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
              DataCell(Text(vName)),
              DataCell(Text(invNo.isEmpty ? '-' : invNo)),
              DataCell(Text((g['gstin'] ?? '-').toString())),
              DataCell(Text('₹${((g['gst_amount'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)} (${((g['gst_percentage'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}%)')),
              DataCell(Text('₹${((g['total_amount'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700))),
              DataCell(Text((g['received_date'] ?? '-').toString().split('T').first)),
              DataCell(fullUrl.isEmpty
                  ? const Text('-', style: TextStyle(color: Color(0xFF94A3B8)))
                  : IconButton(
                      tooltip: 'View Uploaded Invoice',
                      icon: const Icon(Icons.attach_file_rounded, size: 18, color: Color(0xFF1D4ED8)),
                      onPressed: () => launchUrl(Uri.parse(fullUrl), mode: LaunchMode.externalApplication),
                    )),
            ],
          );
        }).toList(),
      );

  Widget _buildInvoices(BuildContext context) => _shell(
        title: 'Purchase Invoices (${state.invoices.length})',
        trailing: state.vendors.isEmpty
            ? null
            : ElevatedButton.icon(
                onPressed: () => HotelInventoryDialogs.showSimpleFormDialog(
                  context,
                  title: 'Add Purchase Invoice (${state.vendors.first.name})',
                  fields: [
                    (key: 'no', label: 'Invoice Number *', initial: 'INV-${DateTime.now().millisecondsSinceEpoch % 10000}'),
                    (key: 'sub', label: 'Subtotal (₹)', initial: '1000'),
                    (key: 'tax', label: 'Tax (₹)', initial: '180'),
                  ],
                  onSubmit: (v) async {
                    final sub = double.tryParse(v['sub'] ?? '0') ?? 0;
                    final tax = double.tryParse(v['tax'] ?? '0') ?? 0;
                    await HotelPurchaseService.createInvoice({
                      'property_id': propertyId,
                      'vendor_id': state.vendors.first.id,
                      'invoice_number': v['no'],
                      'invoice_date': DateTime.now().toIso8601String().split('T').first,
                      'subtotal': sub,
                      'tax_amount': tax,
                      'total_amount': sub + tax,
                      'paid_amount': 0,
                    });
                    onRefresh();
                  },
                ),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Add Invoice'),
              ),
        columns: const [DataColumn(label: Text('INVOICE #')), DataColumn(label: Text('VENDOR')), DataColumn(label: Text('DATE')), DataColumn(label: Text('TOTAL')), DataColumn(label: Text('BALANCE')), DataColumn(label: Text('STATUS')), DataColumn(label: Text('ACTION'))],
        rows: state.invoices.map((inv) {
              final vName = inv.vendorName.isNotEmpty ? inv.vendorName : (state.vendors.where((v) => v.id == inv.vendorId).firstOrNull?.name ?? '-');
              return DataRow(cells: [
              DataCell(Text(inv.invoiceNumber, style: const TextStyle(fontWeight: FontWeight.w700))),
              DataCell(Text(vName)),
              DataCell(Text(inv.invoiceDate)),
              DataCell(Text('₹${inv.totalAmount.toStringAsFixed(0)}')),
              DataCell(Text('₹${inv.balanceDue.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700))),
              DataCell(_badge(inv.paymentStatus, _statusColor(inv.paymentStatus))),
              DataCell(inv.balanceDue > 0
                  ? ElevatedButton(
                      onPressed: () => HotelInventoryDialogs.showSimpleFormDialog(
                        context,
                        title: 'Pay ${inv.invoiceNumber}',
                        fields: [
                          (key: 'amt', label: 'Amount (₹)', initial: inv.balanceDue.toStringAsFixed(0)),
                          (key: 'mode', label: 'Mode (BankTransfer/Cash/UPI)', initial: 'UPI'),
                          (key: 'ref', label: 'Reference No', initial: ''),
                        ],
                        onSubmit: (v) async {
                          await HotelPurchaseService.createPayment({
                            'property_id': propertyId,
                            'vendor_id': inv.vendorId,
                            'invoice_id': inv.id,
                            'amount': double.tryParse(v['amt'] ?? '0') ?? 0,
                            'payment_mode': v['mode'] ?? 'UPI',
                            if ((v['ref'] ?? '').isNotEmpty) 'reference_no': v['ref'],
                            'payment_date': DateTime.now().toIso8601String().split('T').first,
                          });
                          onRefresh();
                        },
                      ),
                      child: const Text('Pay', style: TextStyle(fontSize: 11)),
                    )
                  : const Text('Paid', style: TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.w600))),
            ]);
            }).toList(),
      );

  Widget _buildReturns(BuildContext context) => _buildMapTab(
        'Purchase Returns / Debit Notes (${state.returns.length})',
        state.returns,
        ['return_number', 'vendor_name', 'total_return_amount', 'notes', 'created_at'],
        trailing: (state.vendors.isEmpty || invState.stores.isEmpty || invState.items.isEmpty)
            ? null
            : OutlinedButton.icon(
                onPressed: () => HotelInventoryDialogs.showSimpleFormDialog(
                  context,
                  title: 'Create Purchase Return (${invState.items.first.name})',
                  fields: [
                    (key: 'qty', label: 'Return Qty', initial: '1'),
                    (key: 'reason', label: 'Reason', initial: 'Damaged on delivery'),
                  ],
                  onSubmit: (v) async {
                    final q = double.tryParse(v['qty'] ?? '1') ?? 1;
                    final item = invState.items.first;
                    await HotelPurchaseService.createReturn({
                      'property_id': propertyId,
                      'vendor_id': state.vendors.first.id,
                      'store_id': item.storeId ?? invState.stores.first.id,
                      'items': [{'item_id': item.id, 'quantity': q, 'unit_cost': item.unitCost, 'reason': v['reason'] ?? 'Damaged'}],
                      'total_return_amount': q * item.unitCost,
                    });
                    onRefresh();
                  },
                ),
                icon: const Icon(Icons.assignment_return_outlined, size: 15),
                label: const Text('New Return'),
              ),
      );

  Widget _buildOutstanding(BuildContext context) => _shell(
        title: 'Vendor Outstanding & Ledgers (${state.outstanding.length})',
        columns: const [DataColumn(label: Text('CODE')), DataColumn(label: Text('VENDOR')), DataColumn(label: Text('PHONE')), DataColumn(label: Text('OUTSTANDING')), DataColumn(label: Text('LEDGER'))],
        rows: state.outstanding.map((o) => DataRow(cells: [
              DataCell(Text('${o['vendor_code'] ?? '-'}', style: const TextStyle(fontWeight: FontWeight.w700))),
              DataCell(Text('${o['name'] ?? '-'}')),
              DataCell(Text('${o['phone'] ?? '-'}')),
              DataCell(Text('₹${o['outstanding_balance'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFDC2626)))),
              DataCell(TextButton(onPressed: () => HotelPurchaseDialogs.showVendorLedgerDialog(context, vendorId: '${o['vendor_id']}', propertyId: propertyId), child: const Text('View Ledger'))),
            ])).toList(),
      );

  Widget _buildAnalytics() => Column(
        children: [
          _buildMapTab('Top Vendors by Spend (Payables: ₹${state.analytics.totalPayables.toStringAsFixed(0)})', state.analytics.topVendors, ['vendor_name', 'total_spend']),
          const SizedBox(height: 16),
          _buildMapTab('Monthly Spend', state.analytics.monthlySpend, ['month', 'amount']),
        ],
      );

  String _resolveMapValue(Map<String, dynamic> m, String key) {
    final raw = m[key];
    if (raw != null && raw.toString().trim().isNotEmpty) {
      final s = raw.toString().trim();
      if (key.contains('date') || key.endsWith('_at')) {
        return s.split('T').first;
      }
      return s;
    }
    if (key == 'vendor_name') {
      final id = m['vendor_id']?.toString();
      final match = state.vendors.where((v) => v.id == id).firstOrNull;
      if (match != null) return match.name;
    } else if (key == 'store_name') {
      final id = m['store_id']?.toString();
      final match = invState.stores.where((s) => s.id == id).firstOrNull;
      if (match != null) return match.name;
    }
    return '-';
  }

  Widget _buildMapTab(String title, List<Map<String, dynamic>> items, List<String> keys, {Widget? trailing}) => _shell(
        title: title,
        trailing: trailing,
        columns: keys.map((k) => DataColumn(label: Text(k.replaceAll('_', ' ').toUpperCase()))).toList(),
        rows: items.map((m) => DataRow(cells: keys.map((k) => DataCell(Text(_resolveMapValue(m, k), style: const TextStyle(fontSize: 12)))).toList())).toList(),
      );
}
