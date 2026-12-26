import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../config/api_constants.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../models/hotel_purchase_models.dart';
import 'hotel_purchase_dialogs.dart';

/// Side detail panel showing all registered Vendor / Supplier details.
Future<void> showVendorDetailPanel(
  BuildContext context, {
  required PurchaseVendor vendor,
  required String propertyId,
  required VoidCallback onMutated,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
  final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
  final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
  final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  const accent = Color(0xFF1D4ED8);

  return showResponsiveDetailPanel<void>(
    context: context,
    barrierLabel: 'Vendor Details',
    desktopWidth: 440,
    child: Material(
      color: bg,
      elevation: 16,
      child: SafeArea(
        child: Column(
          children: [
            DetailPanelHeader(
              title: vendor.name,
              subtitle: '${vendor.vendorCode} • ${vendor.category.isNotEmpty ? vendor.category : 'Supplier'}',
              icon: Icons.storefront_rounded,
              accent: accent,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _kv('Vendor Code', vendor.vendorCode, textPrimary, textSecondary),
                    _kv('Phone', vendor.phone, textPrimary, textSecondary),
                    _kv('Email', vendor.email, textPrimary, textSecondary),
                    _kv('GSTIN', vendor.gstin, textPrimary, textSecondary),
                    _kv('Category', vendor.category, textPrimary, textSecondary),
                    _kv('Payment Terms', vendor.paymentTerms, textPrimary, textSecondary),
                    _kv('Contact Person', vendor.contactPerson, textPrimary, textSecondary),
                    _kv('PAN Number', vendor.panNumber, textPrimary, textSecondary),
                    _kv('Bank Name', vendor.bankName, textPrimary, textSecondary),
                    _kv('Account No', vendor.accountNumber, textPrimary, textSecondary),
                    _kv('IFSC Code', vendor.ifscCode, textPrimary, textSecondary),
                    _kv('Business Address', vendor.address, textPrimary, textSecondary),
                    _kv('Notes', vendor.notes, textPrimary, textSecondary),
                    _kv('Opening Balance', '₹${vendor.openingBalance.toStringAsFixed(2)}', textPrimary, textSecondary),
                    _kv('Outstanding', '₹${vendor.outstandingBalance.toStringAsFixed(2)}', textPrimary, textSecondary),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: border))),
              child: Row(
                children: [
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      HotelPurchaseDialogs.showVendorLedgerDialog(context, vendorId: vendor.id, propertyId: propertyId);
                    },
                    child: const Text('View Ledger'),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      HotelPurchaseDialogs.showVendorDialog(context, propertyId: propertyId, existing: vendor, onSaved: onMutated);
                    },
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit Vendor'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Side detail panel showing all Goods Received Note (GRN) details, GST breakdown, items, and invoice attachment.
Future<void> showGrnDetailPanel(
  BuildContext context, {
  required Map<String, dynamic> grn,
  required String vendorName,
  required String storeName,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
  final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
  final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  const accent = Color(0xFF16A34A);

  final fileUrl = (grn['invoice_file_url'] ?? '').toString();
  final fullUrl = fileUrl.isEmpty ? '' : (fileUrl.startsWith('http') ? fileUrl : '${ApiConstants.baseUrl}$fileUrl');
  final items = grn['items'] is List ? (grn['items'] as List).whereType<Map>().toList() : const <Map>[];

  return showResponsiveDetailPanel<void>(
    context: context,
    barrierLabel: 'GRN Details',
    desktopWidth: 440,
    child: Material(
      color: bg,
      elevation: 16,
      child: SafeArea(
        child: Column(
          children: [
            DetailPanelHeader(
              title: (grn['grn_number'] ?? 'GRN').toString(),
              subtitle: '$vendorName • ${(grn['received_date'] ?? '').toString().split('T').first}',
              icon: Icons.receipt_long_rounded,
              accent: accent,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _kv('Vendor', vendorName, textPrimary, textSecondary),
                    _kv('Store', storeName, textPrimary, textSecondary),
                    _kv('Received Date', (grn['received_date'] ?? '-').toString().split('T').first, textPrimary, textSecondary),
                    _kv('Invoice Number', (grn['invoice_number'] ?? grn['invoice_ref'] ?? '-').toString(), textPrimary, textSecondary),
                    _kv('Supplier GSTIN', (grn['gstin'] ?? '-').toString(), textPrimary, textSecondary),
                    _kv('Subtotal', '₹${((grn['subtotal'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)}', textPrimary, textSecondary),
                    _kv('GST %', '${((grn['gst_percentage'] as num?)?.toDouble() ?? 0).toStringAsFixed(1)}%', textPrimary, textSecondary),
                    _kv('GST Amount', '₹${((grn['gst_amount'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)}', textPrimary, textSecondary),
                    _kv('Grand Total', '₹${((grn['total_amount'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)}', textPrimary, textSecondary),
                    _kv('Notes', (grn['notes'] ?? '-').toString(), textPrimary, textSecondary),
                    if (fullUrl.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: () => launchUrl(Uri.parse(fullUrl), mode: LaunchMode.externalApplication),
                        icon: const Icon(Icons.attach_file_rounded, size: 16),
                        label: const Text('Open Uploaded Invoice'),
                      ),
                    ],
                    if (items.isNotEmpty) ...[
                      const Divider(height: 24),
                      Text('Received Items (${items.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                      const SizedBox(height: 8),
                      ...items.map((it) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              '• Qty: ${it['received_qty'] ?? 0} @ ₹${it['unit_cost'] ?? 0}${it['batch_number'] != null ? ' • Batch ${it['batch_number']}' : ''}',
                              style: TextStyle(fontSize: 12.5, color: textPrimary),
                            ),
                          )),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _kv(String k, String v, Color textPrimary, Color textSecondary) => Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 125, child: Text(k, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary))),
          Expanded(child: Text(v.isEmpty ? '-' : v, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textPrimary))),
        ],
      ),
    );
